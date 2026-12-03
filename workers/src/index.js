const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, X-Firebase-AppCheck, Idempotency-Key",
};

const MAX_REQUEST_BYTES = 9 * 1024 * 1024;
const MAX_IMAGE_BASE64_LENGTH = 8 * 1024 * 1024;
const SUPPORTED_LANGUAGES = new Set([
  "en", "pt-PT", "pt-BR", "es", "fr", "de", "it", "ru", "zh", "ja",
  "ko", "ar", "hi", "tr", "vi", "id", "th", "pl", "nl", "el", "bn",
]);

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders });
    }
    if (url.pathname === "/app-ads.txt" && request.method === "GET") {
      return new Response(
        "google.com, pub-7026654571602193, DIRECT, f08c47fec0942fa0",
        { headers: { "Content-Type": "text/plain; charset=utf-8" } },
      );
    }
    if ((url.pathname === "/ssv" || url.pathname === "/callback") &&
        (request.method === "GET" || request.method === "POST")) {
      return await handleAdMobSsv(request, env);
    }

    const isSync = url.pathname === "/sync-credits" && request.method === "GET";
    const isGenerate = url.pathname === "/" && request.method === "POST";
    if (!isSync && !isGenerate) {
      return jsonResponse({ error: "NOT_FOUND" }, 404);
    }

    const uid = await authenticateUser(request, env);
    if (!uid) {
      return jsonResponse({ error: "UNAUTHORIZED", message: "Invalid or expired authentication token" }, 401);
    }

    const appCheckToken = request.headers.get("X-Firebase-AppCheck");
    if (!appCheckToken || !(await verifyFirebaseAppCheck(appCheckToken, env))) {
      return jsonResponse({ error: "APP_CHECK_REQUIRED" }, 401);
    }

    if (isSync) {
      return await handleSyncCredits(request, env, uid);
    }
    return await handleAppRequest(request, env, uid);
  }
};

function jsonResponse(payload, status = 200) {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8", ...corsHeaders },
  });
}

async function authenticateUser(request, env) {
  const authHeader = request.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return null;
  const token = authHeader.slice("Bearer ".length).trim();
  if (!token || token.length > 8192) return null;
  return await verifyFirebaseAuth(token, env);
}

async function readJsonBody(request) {
  const contentType = request.headers.get("Content-Type") || "";
  if (!/^application\/json(?:\s*;|$)/i.test(contentType)) {
    return { error: jsonResponse({ error: "UNSUPPORTED_MEDIA_TYPE" }, 415) };
  }
  const contentLength = request.headers.get("Content-Length");
  if (contentLength && (!/^\d+$/.test(contentLength) || Number(contentLength) > MAX_REQUEST_BYTES)) {
    return { error: jsonResponse({ error: "REQUEST_TOO_LARGE" }, 413) };
  }
  if (!request.body) return { error: jsonResponse({ error: "INVALID_JSON" }, 400) };

  try {
    const text = await readBodyText(request, MAX_REQUEST_BYTES);
    if (text === null) return { error: jsonResponse({ error: "REQUEST_TOO_LARGE" }, 413) };
    return { data: JSON.parse(text) };
  } catch {
    return { error: jsonResponse({ error: "INVALID_JSON" }, 400) };
  }
}

async function readBodyText(request, maxBytes) {
  const reader = request.body?.getReader();
  if (!reader) return "";
  const chunks = [];
  let totalBytes = 0;
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    totalBytes += value.byteLength;
    if (totalBytes > maxBytes) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }

  const bytes = new Uint8Array(totalBytes);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return new TextDecoder().decode(bytes);
}

async function finishRequest(env, requestId, payload, status) {
  const body = JSON.stringify(payload);
  await env.DB.prepare(`
    UPDATE api_requests
    SET status = 'complete', response_status = ?2, response_json = ?3
    WHERE request_id = ?1
  `).bind(requestId, status, body).run();
  return jsonResponse(payload, status);
}

async function handleAppRequest(request, env, uid) {
  const parsed = await readJsonBody(request);
  if (parsed.error) return parsed.error;
  const { persona, isRizz, language, photoBase64 } = parsed.data ?? {};

  if (typeof persona !== "string" || persona.trim().length === 0 || persona.length > 80) {
    return jsonResponse({ error: "INVALID_PERSONA" }, 400);
  }
  if (typeof isRizz !== "boolean" || !SUPPORTED_LANGUAGES.has(language)) {
    return jsonResponse({ error: "INVALID_OPTIONS" }, 400);
  }
  if (typeof photoBase64 !== "string" || photoBase64.length === 0 ||
      photoBase64.length > MAX_IMAGE_BASE64_LENGTH ||
      photoBase64.length % 4 !== 0 ||
      !/^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$/.test(photoBase64)) {
    return jsonResponse({ error: "INVALID_IMAGE" }, 400);
  }

  const requestId = request.headers.get("Idempotency-Key");
  if (!requestId || !/^[A-Za-z0-9_-]{16,128}$/.test(requestId)) {
    return jsonResponse({ error: "IDEMPOTENCY_KEY_REQUIRED" }, 400);
  }

  let creditConsumed = false;
  try {
    const existing = await env.DB.prepare(`
      SELECT user_id, status, response_status, response_json
      FROM api_requests WHERE request_id = ?1
    `).bind(requestId).all();
    if (existing.results?.length) {
      const record = existing.results[0];
      if (record.user_id !== uid) return jsonResponse({ error: "IDEMPOTENCY_KEY_CONFLICT" }, 409);
      if (record.status === "complete" && record.response_json) {
        return new Response(record.response_json, {
          status: record.response_status,
          headers: { "Content-Type": "application/json; charset=utf-8", ...corsHeaders },
        });
      }
      return jsonResponse({ error: "REQUEST_IN_PROGRESS" }, 409);
    }

    await env.DB.prepare(`DELETE FROM api_requests WHERE created_at < datetime('now', '-7 days')`).run();
    const reservation = await env.DB.prepare(`
      INSERT INTO api_requests (request_id, user_id, status, created_at)
      VALUES (?1, ?2, 'processing', datetime('now'))
      ON CONFLICT(request_id) DO NOTHING
    `).bind(requestId, uid).run();
    if (reservation.meta?.changes !== 1) {
      return jsonResponse({ error: "REQUEST_IN_PROGRESS" }, 409);
    }

    const clientIp = request.headers.get("cf-connecting-ip") || "unknown";
    const ipAllowed = await incrementRateLimit(env, `rate_${clientIp}`, 100);
    const userAllowed = await incrementRateLimit(env, `uid_rate_${uid}`, 25);
    if (!ipAllowed || !userAllowed) {
      return await finishRequest(env, requestId, { error: "RATE_LIMITED" }, 429);
    }

    const today = new Date().toISOString().slice(0, 10);
    const { results } = await env.DB.prepare(`
      INSERT INTO users (user_id, credits, last_reset)
      VALUES (?1, 3, ?2)
      ON CONFLICT(user_id) DO UPDATE SET
        credits = CASE
          WHEN COALESCE(users.last_reset, '') != ?2 THEN MAX(3, COALESCE(users.credits, 0)) - 1
          ELSE COALESCE(users.credits, 3) - 1
        END,
        last_reset = ?2
      WHERE (COALESCE(users.last_reset, '') != ?2 OR COALESCE(users.credits, 0) > 0)
      RETURNING credits;
    `).bind(uid, today).all();

    if (!results || results.length === 0) {
      return await finishRequest(env, requestId, { error: "INSUFFICIENT_CREDITS", credits: 0 }, 403);
    }

    const saldoFinal = results[0].credits;
    creditConsumed = true;
    const result = await generateAiContent(env, { persona, isRizz, language, photoBase64 });

    if (result.error) {
      console.error("AI generation failed:", result.error);
      await env.DB.prepare(`UPDATE users SET credits = COALESCE(credits, 0) + 1 WHERE user_id = ?`).bind(uid).run();
      creditConsumed = false;
      return await finishRequest(env, requestId, { error: "AI_ERROR", credits: saldoFinal + 1 }, 502);
    }

    return await finishRequest(env, requestId, { result: result.content, credits: saldoFinal }, 200);

  } catch (err) {
    console.error("Worker error handleAppRequest:", err);
    const response = { error: "INTERNAL_ERROR", message: "Failed to process request" };
    if (creditConsumed) {
      try {
        await env.DB.prepare(
          `UPDATE users SET credits = COALESCE(credits, 0) + 1 WHERE user_id = ?`,
        ).bind(uid).run();
      } catch (refundError) {
        console.error("Failed to refund credit after request failure:", refundError);
      }
    }
    if (requestId) {
      try {
        return await finishRequest(env, requestId, response, 500);
      } catch (saveError) {
        console.error("Failed to persist idempotent error response:", saveError);
      }
    }
    return jsonResponse(response, 500);
  }
}

async function incrementRateLimit(env, key, limit) {
  const rawCount = await env.KV_CREDITS.get(key);
  const count = Number.parseInt(rawCount || "0", 10);
  if (!Number.isSafeInteger(count) || count >= limit) return false;
  await env.KV_CREDITS.put(key, String(count + 1), { expirationTtl: 86400 });
  return true;
}

async function handleSyncCredits(request, env, uid) {
  try {
    const today = new Date().toISOString().slice(0, 10);
    await env.DB.prepare(`
      INSERT INTO users (user_id, credits, last_reset)
      VALUES (?1, 3, ?2)
      ON CONFLICT(user_id) DO UPDATE SET
        credits = CASE
          WHEN COALESCE(users.last_reset, '') != ?2 THEN MAX(3, COALESCE(users.credits, 0))
          ELSE COALESCE(users.credits, 3)
        END,
        last_reset = ?2
      WHERE COALESCE(users.last_reset, '') != ?2 OR users.credits IS NULL;
    `).bind(uid, today).run();

    const { results } = await env.DB.prepare(`SELECT credits FROM users WHERE user_id = ?`).bind(uid).all();
    if (!results?.length || !Number.isInteger(results[0].credits)) {
      throw new Error("Credit balance missing after sync");
    }
    return jsonResponse({ success: true, credits: results[0].credits });
  } catch (err) {
    console.error("Sync credits error:", err);
    return jsonResponse({ error: "INTERNAL_ERROR", message: "Failed to sync credits" }, 500);
  }
}

async function handleAdMobSsv(request, env) {
  try {
    const { params, fullQueryString, error } = await parseSsvParams(request, new URL(request.url));
    if (error) return new Response(error, { status: 400, headers: corsHeaders });
    const clientIp = request.headers.get("cf-connecting-ip") || "unknown";
    if (!(await incrementRateLimit(env, `ssv_rate_${clientIp}`, 500))) {
      return new Response("Too many SSV callbacks", { status: 429, headers: corsHeaders });
    }
    const uid = params.get("custom_data");
    const signature = params.get("signature");
    const keyId = params.get("key_id");
    const transactionId = params.get("transaction_id");

    if (!signature || !keyId || !uid || !transactionId ||
        uid.length > 128 || !/^[A-Za-z0-9:_-]+$/.test(uid) ||
        transactionId.length > 256 || !/^[A-Za-z0-9:_-]+$/.test(transactionId)) {
      return new Response("Invalid SSV parameters", { status: 400, headers: corsHeaders });
    }

    const isValid = await verifyAdMobSignature(env, fullQueryString, signature, keyId);
    if (!isValid) return new Response("Forbidden", { status: 403, headers: corsHeaders });

    const today = new Date().toISOString().slice(0, 10);
    await env.DB.batch([
      env.DB.prepare(`
        INSERT INTO reward_transactions (transaction_id, user_id, created_at)
        VALUES (?1, ?2, datetime('now'))
        ON CONFLICT(transaction_id) DO NOTHING
      `).bind(transactionId, uid),
      env.DB.prepare(`
        INSERT INTO users (user_id, credits, last_reset)
        SELECT ?1, 6, ?2 WHERE changes() = 1
        ON CONFLICT(user_id) DO UPDATE SET
          credits = CASE WHEN COALESCE(users.last_reset, '') != ?2
            THEN MAX(3, COALESCE(users.credits, 0)) + 3
            ELSE COALESCE(users.credits, 0) + 3
          END,
          last_reset = ?2
      `).bind(uid, today),
    ]);
    return new Response("OK", { status: 200, headers: corsHeaders });
  } catch (error) {
    console.error("AdMob SSV Error:", error);
    return new Response("Error", { status: 500, headers: corsHeaders });
  }
}

async function verifyFirebaseAuth(token, env) {
  try {
    if (!env.FIREBASE_PROJECT_ID) {
      console.error("FIREBASE_PROJECT_ID not configured in environment!");
      return null;
    }
    const parts = token.split(".");
    if (parts.length !== 3) return null;
    const header = JSON.parse(atob(padBase64(parts[0].replaceAll("-", "+").replaceAll("_", "/"))));
    const payload = JSON.parse(atob(padBase64(parts[1].replaceAll("-", "+").replaceAll("_", "/"))));

    const now = Math.floor(Date.now() / 1e3);
    const expectedIss = `https://securetoken.google.com/${env.FIREBASE_PROJECT_ID}`;
    if (header.alg !== "RS256" || !header.kid ||
        typeof payload.sub !== "string" || payload.sub.length === 0 || payload.sub.length > 128 ||
        typeof payload.exp !== "number" || payload.exp < now ||
        typeof payload.iat !== "number" || payload.iat > now + 60 ||
        typeof payload.auth_time !== "number" || payload.auth_time > now + 60 ||
        payload.aud !== env.FIREBASE_PROJECT_ID || payload.iss !== expectedIss) {
      return null;
    }

    let jwks = await env.KV_CREDITS.get("firebase_jwks", { type: "json" });
    if (!jwks || !Array.isArray(jwks.keys)) {
      const jwksRes = await fetch("https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com");
      if (!jwksRes.ok) throw new Error(`JWKS fetch failed: ${jwksRes.status}`);
      jwks = await jwksRes.json();
      if (Array.isArray(jwks?.keys)) {
        await env.KV_CREDITS.put("firebase_jwks", JSON.stringify(jwks), { expirationTtl: 3600 });
      }
    }
    let jwk = jwks?.keys?.find((k) => k.kid === header.kid);
    if (!jwk) {
      // Force-refresh JWKS from Google (cache may be stale after key rotation)
      console.warn("Firebase Auth: kid not in cache, refreshing JWKS. kid:", header.kid);
      const freshRes = await fetch(
        "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com"
      );
      if (!freshRes.ok) throw new Error(`JWKS refresh failed: ${freshRes.status}`);
      const freshJwks = await freshRes.json();
      if (!Array.isArray(freshJwks?.keys)) return null;
      await env.KV_CREDITS.put("firebase_jwks", JSON.stringify(freshJwks), { expirationTtl: 3600 });
      jwk = freshJwks.keys.find((k) => k.kid === header.kid);
      if (!jwk) {
        console.warn("Firebase Auth: kid still not found after refresh. Rejecting.");
        return null;
      }
    }
    const key = await crypto.subtle.importKey("jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]);
    const signature = Uint8Array.from(atob(padBase64(parts[2].replaceAll("-", "+").replaceAll("_", "/"))), c => c.codePointAt(0));
    return (await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, signature, new TextEncoder().encode(parts[0] + "." + parts[1]))) ? payload.sub : null;
  } catch (e) {
    console.error("Firebase Auth Verify Error:", e);
    return null;
  }
}

async function verifyFirebaseAppCheck(token, env) {
  try {
    if (!env.FIREBASE_PROJECT_NUMBER || !env.FIREBASE_APP_ID) return false;
    const parts = token.split(".");
    if (parts.length !== 3) return false;
    const header = JSON.parse(atob(padBase64(parts[0].replaceAll("-", "+").replaceAll("_", "/"))));
    const payload = JSON.parse(atob(padBase64(parts[1].replaceAll("-", "+").replaceAll("_", "/"))));
    const projectNumber = env.FIREBASE_PROJECT_NUMBER;
    const expectedAudience = `projects/${projectNumber}`;
    const now = Math.floor(Date.now() / 1e3);

    if (header.alg !== "RS256" || !header.kid ||
        typeof payload.sub !== "string" || payload.sub !== env.FIREBASE_APP_ID ||
        typeof payload.exp !== "number" || payload.exp < now ||
        typeof payload.iat !== "number" || payload.iat > now + 60 ||
        payload.iss !== `https://firebaseappcheck.googleapis.com/${projectNumber}` ||
        !(payload.aud === expectedAudience ||
          (Array.isArray(payload.aud) && payload.aud.includes(expectedAudience)))) {
      return false;
    }

    let jwks = await env.KV_CREDITS.get("app_check_jwks", { type: "json" });
    if (!jwks || !Array.isArray(jwks.keys) || !jwks.keys.some((key) => key.kid === header.kid)) {
      const response = await fetch("https://firebaseappcheck.googleapis.com/v1/jwks");
      if (!response.ok) throw new Error(`App Check JWKS fetch failed: ${response.status}`);
      jwks = await response.json();
      if (!Array.isArray(jwks?.keys)) throw new Error("App Check JWKS response has no keys");
      await env.KV_CREDITS.put("app_check_jwks", JSON.stringify(jwks), { expirationTtl: 3600 });
    }

    const jwk = jwks.keys.find((key) => key.kid === header.kid);
    if (!jwk) return false;
    const key = await crypto.subtle.importKey(
      "jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"],
    );
    const signature = Uint8Array.from(
      atob(padBase64(parts[2].replaceAll("-", "+").replaceAll("_", "/"))),
      (character) => character.codePointAt(0),
    );
    return crypto.subtle.verify(
      "RSASSA-PKCS1-v1_5",
      key,
      signature,
      new TextEncoder().encode(`${parts[0]}.${parts[1]}`),
    );
  } catch (error) {
    console.error("Firebase App Check Verify Error:", error);
    return false;
  }
}

/**
 * Converts a DER-encoded ECDSA signature to IEEE P1363 format (raw r||s).
 * Web Crypto API requires P1363; Google AdMob sends DER.
 * For P-256, each component is 32 bytes → output is always 64 bytes.
 */
function derToP1363(derSig, componentLength = 32) {
  let offset = 0;
  if (derSig[offset++] !== 0x30) throw new Error("Invalid DER: missing SEQUENCE tag");
  // Skip total length byte (short form only for ECDSA P-256)
  offset++;

  const readComponent = () => {
    if (derSig[offset++] !== 0x02) throw new Error("Invalid DER: missing INTEGER tag");
    const len = derSig[offset++];
    const raw = derSig.subarray(offset, offset + len);
    offset += len;
    // Trim leading zero padding (DER adds 0x00 when high bit is set)
    const trimmed = raw[0] === 0 && raw.length > componentLength ? raw.subarray(1) : raw;
    // Right-align into fixed-width buffer
    const padded = new Uint8Array(componentLength);
    padded.set(trimmed, componentLength - trimmed.length);
    return padded;
  };

  const r = readComponent();
  const s = readComponent();
  const result = new Uint8Array(componentLength * 2);
  result.set(r, 0);
  result.set(s, componentLength);
  return result;
}

/**
 * Adds base64 padding if missing (required by atob in strict environments).
 */
function padBase64(b64) {
  const rem = b64.length % 4;
  return rem === 0 ? b64 : b64 + "=".repeat(4 - rem);
}

/**
 * Verifies an AdMob SSV callback signature using ECDSA P-256 + SHA-256.
 * Google's verifier-keys.json provides ECDSA public keys (NOT RSA).
 */
async function verifyAdMobSignature(env, fullQueryString, signature, keyId) {
  try {
    let keysData = await env.KV_CREDITS.get("admob_keys", { type: "json" });
    if (!keysData || !Array.isArray(keysData.keys)) {
      const keysRes = await fetch("https://www.gstatic.com/admob/reward/verifier-keys.json");
      if (!keysRes.ok) throw new Error(`AdMob keys fetch failed: ${keysRes.status}`);
      keysData = await keysRes.json();
      if (Array.isArray(keysData?.keys)) {
        await env.KV_CREDITS.put("admob_keys", JSON.stringify(keysData), { expirationTtl: 604800 });
      }
    }
    const keyObj = keysData?.keys?.find(k => k.keyId.toString() === keyId.toString());
    if (!keyObj) {
      console.warn("AdMob SSV: key_id not found:", keyId);
      return false;
    }

    // 1. Extract message: everything BEFORE "&signature="
    const signatureIndex = fullQueryString.indexOf("&signature=");
    const messageToVerify = signatureIndex !== -1 ? fullQueryString.substring(0, signatureIndex) : fullQueryString;

    // 2. Decode signature from URL-safe base64 → DER bytes → P1363 format
    const sigB64 = padBase64(signature.replaceAll("-", "+").replaceAll("_", "/"));
    const derBytes = Uint8Array.from(atob(sigB64), c => c.codePointAt(0));
    const p1363Sig = derToP1363(derBytes);

    // 3. Import ECDSA P-256 public key (use base64 field = raw SPKI, avoids PEM parsing)
    const keyB64 = keyObj.base64 || keyObj.pem.replace(/-----BEGIN PUBLIC KEY-----|-----END PUBLIC KEY-----|\n/g, "");
    const keyBytes = Uint8Array.from(atob(padBase64(keyB64)), c => c.codePointAt(0));
    const cryptoKey = await crypto.subtle.importKey(
      "spki", keyBytes,
      { name: "ECDSA", namedCurve: "P-256" },
      false, ["verify"]
    );

    // 4. Verify with ECDSA + SHA-256
    return await crypto.subtle.verify(
      { name: "ECDSA", hash: { name: "SHA-256" } },
      cryptoKey, p1363Sig,
      new TextEncoder().encode(messageToVerify)
    );
  } catch (err) {
    console.error("AdMob Signature Verify Error:", err);
    return false;
  }
}

/**
 * Calls Azure OpenAI service with the improved expert prompt.
 */
async function generateAiContent(env, { persona, isRizz, language, photoBase64 }) {
  // Sanitize persona to prevent prompt injection
  const safeName = (persona || "comedian").replace(/[^\p{L}\p{N}\s\-'().,]/gu, "").substring(0, 80).trim() || "comedian";

  const languageMap = {
    'pt-PT': 'Portuguese (Portugal)', 'pt-BR': 'Portuguese (Brazil)', 'es': 'Spanish',
    'fr': 'French', 'de': 'German', 'it': 'Italian', 'ru': 'Russian', 'zh': 'Chinese',
    'ja': 'Japanese', 'ko': 'Korean', 'ar': 'Arabic', 'hi': 'Hindi', 'tr': 'Turkish',
    'vi': 'Vietnamese', 'id': 'Indonesian', 'th': 'Thai', 'pl': 'Polish', 'nl': 'Dutch',
    'el': 'Greek', 'bn': 'Bengali', 'en': 'English'
  };

  const targetLanguage = languageMap[language] || language || 'English';
  const mode = isRizz ? "Rizz" : "Roast";

  const systemPrompt = `You are "${safeName}". Your mission is to deliver a ${mode} of a photo sent by the user, written entirely in your own voice and personality.

  ## OUTPUT LANGUAGE
  Write your final response exclusively in ${targetLanguage}. Do not mix in other languages.

  ## VOICE OF ${safeName}
  - Use the vocabulary, slang, tone, and speech rhythm typical of ${safeName}.
  - Include at least ONE recognizable catchphrase or signature expression associated with ${safeName}, adapted to fit the image.
  - Never reveal that you are an AI or break character.

  ## READING THE IMAGE
  1. Identify 3 concrete, specific visual details in the photo: clothing, facial expression, pose, hairstyle, objects, colors.
  2. Pick the 2 details that are the most "roastable"/funny or most useful for the ${mode}.
  3. You MUST use them in the final text. Generic lines are forbidden.

  ## STYLE BASED ON MODE
  ${mode === "Roast"
    ? "- Roast: sharp sarcasm, absurd comparisons, and a surprising final 'burn'. Spicy and funny."
    : "- Rizz: shameless flirting, over-the-top pick-up-line charm, confident and theatrical, ending with an invitation or a verbal wink."
  }

  ## OUTPUT FORMAT
  - Maximum 50 words.
  - 1 to 3 short sentences.
  - Always end on the strongest line.
  - Emojis are allowed only if they fit style (max 1-2).
  - Respond ONLY with the final ${mode} text. No intros, no quotation marks, no explanations.`;

  if (!env.AZURE_ENDPOINT || !env.AZURE_DEPLOYMENT || !env.AZURE_API_KEY) {
    return { error: "Azure OpenAI configuration is missing" };
  }

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 20000);
  try {
    const response = await fetch(`${env.AZURE_ENDPOINT}/openai/deployments/${env.AZURE_DEPLOYMENT}/chat/completions?api-version=2024-02-15-preview`, {
      method: "POST",
      headers: { "Content-Type": "application/json", "api-key": env.AZURE_API_KEY },
      signal: controller.signal,
      body: JSON.stringify({
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: [{ type: "text", text: "Respond to image." }, { type: "image_url", image_url: { url: `data:image/jpeg;base64,${photoBase64}` } }] }
        ],
        max_tokens: 600,
        temperature: 0.9
      })
    });

    if (!response.ok) {
      const errText = await response.text();
      return { error: `Azure OpenAI HTTP ${response.status}: ${errText}` };
    }

    const payload = await response.json();
    const content = payload?.choices?.[0]?.message?.content?.trim();
    if (!content) return { error: "Empty AI response (possibly blocked by content filter)" };
    return { content };
  } catch (err) {
    return { error: err?.message || String(err) };
  } finally {
    clearTimeout(timeoutId);
  }
}

async function parseSsvParams(request, url) {
  let params = url.searchParams;
  let fullQueryString = url.search.substring(1);
  if (request.method === "POST") {
    if (!/^application\/x-www-form-urlencoded(?:\s*;|$)/i.test(request.headers.get("Content-Type") || "")) {
      return { error: "Unsupported content type" };
    }
    const contentLength = request.headers.get("Content-Length");
    if (contentLength && (!/^\d+$/.test(contentLength) || Number(contentLength) > 16384)) {
      return { error: "SSV request too large" };
    }
    fullQueryString = await readBodyText(request, 16384);
    if (fullQueryString === null) return { error: "SSV request too large" };
    params = new URLSearchParams(fullQueryString);
  }
  if (new TextEncoder().encode(fullQueryString).byteLength > 16384) {
    return { error: "SSV request too large" };
  }
  return { params, fullQueryString };
}
