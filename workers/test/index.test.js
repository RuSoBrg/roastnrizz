import assert from "node:assert/strict";
import { afterEach, test } from "node:test";

import worker from "../src/index.js";

const originalFetch = globalThis.fetch;
const encoder = new TextEncoder();
const now = Math.floor(Date.now() / 1000);
const projectId = "test-project";
const projectNumber = "123456789";
const appId = `1:${projectNumber}:android:test-app`;

let authKeys;
let appCheckKeys;
let admobKeys;

async function createKeyPair() {
  return crypto.subtle.generateKey(
    {
      name: "RSASSA-PKCS1-v1_5",
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]),
      hash: "SHA-256",
    },
    true,
    ["sign", "verify"],
  );
}

function encode(value) {
  return Buffer.from(JSON.stringify(value)).toString("base64url");
}

async function createToken(keyPair, kid, payload) {
  const header = encode({ alg: "RS256", typ: "JWT", kid });
  const body = `${header}.${encode(payload)}`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", keyPair.privateKey, encoder.encode(body));
  return `${body}.${Buffer.from(signature).toString("base64url")}`;
}

async function setup() {
  authKeys = await createKeyPair();
  appCheckKeys = await createKeyPair();
  admobKeys = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  const authPublicKey = await crypto.subtle.exportKey("jwk", authKeys.publicKey);
  const appCheckPublicKey = await crypto.subtle.exportKey("jwk", appCheckKeys.publicKey);
  const admobSpki = await crypto.subtle.exportKey("spki", admobKeys.publicKey);
  globalThis.fetch = async (input) => {
    const url = String(input);
    if (url.includes("securetoken@system.gserviceaccount.com")) {
      return Response.json({ keys: [{ ...authPublicKey, kid: "auth-key" }] });
    }
    if (url === "https://firebaseappcheck.googleapis.com/v1/jwks") {
      return Response.json({ keys: [{ ...appCheckPublicKey, kid: "app-check-key" }] });
    }
    if (url === "https://www.gstatic.com/admob/reward/verifier-keys.json") {
      return Response.json({
        keys: [{ keyId: 7, base64: Buffer.from(admobSpki).toString("base64") }],
      });
    }
    if (url.startsWith("https://azure.test/")) {
      state.aiCalls += 1;
      return state.aiHandler();
    }
    throw new Error(`Unexpected fetch: ${url}`);
  };

  const storage = new Map();
  const state = {
    apiRequests: new Map(),
    credits: new Map(),
    rewardTransactions: new Set(),
    aiCalls: 0,
    aiHandler: () => Response.json({
      choices: [{ message: { content: "A test response." } }],
    }),
  };
  const env = {
    FIREBASE_PROJECT_ID: projectId,
    FIREBASE_PROJECT_NUMBER: projectNumber,
    FIREBASE_APP_ID: appId,
    AZURE_ENDPOINT: "https://azure.test",
    AZURE_DEPLOYMENT: "test",
    AZURE_API_KEY: "test-key",
    KV_CREDITS: {
      async get(key, options) {
        const value = storage.get(key);
        return options?.type === "json" && value ? JSON.parse(value) : value ?? null;
      },
      async put(key, value) {
        storage.set(key, value);
      },
    },
    DB: {
      prepare(sql) {
        return {
          sql,
          params: [],
          bind() {
            this.params = [...arguments];
            return this;
          },
          async run() {
            if (this.sql.includes("INSERT INTO api_requests")) {
              const [requestId, userId] = this.params;
              if (state.apiRequests.has(requestId)) return { meta: { changes: 0 } };
              state.apiRequests.set(requestId, {
                user_id: userId,
                status: "processing",
                response_status: null,
                response_json: null,
              });
            } else if (this.sql.includes("UPDATE api_requests")) {
              const [requestId, status, responseJson] = this.params;
              const record = state.apiRequests.get(requestId);
              if (record) {
                record.status = "complete";
                record.response_status = status;
                record.response_json = responseJson;
              }
            } else if (this.sql.includes("INSERT INTO users")) {
              const [userId] = this.params;
              if (!state.credits.has(userId)) state.credits.set(userId, 3);
            } else if (this.sql.includes("UPDATE users SET credits")) {
              const [userId] = this.params;
              state.credits.set(userId, (state.credits.get(userId) ?? 0) + 1);
            }
            return { meta: { changes: 1 } };
          },
          async all() {
            if (this.sql.includes("FROM api_requests")) {
              const record = state.apiRequests.get(this.params[0]);
              return { results: record ? [record] : [] };
            }
            if (this.sql.includes("INSERT INTO users") && this.sql.includes("RETURNING credits")) {
              const [userId] = this.params;
              const credits = state.credits.get(userId) ?? 3;
              if (credits <= 0) return { results: [] };
              state.credits.set(userId, credits - 1);
              return { results: [{ credits: credits - 1 }] };
            }
            return { results: [{ credits: 3 }] };
          },
        };
      },
      async batch(statements) {
        const [receipt, grant] = statements;
        const [transactionId, userId] = receipt.params;
        if (state.rewardTransactions.has(transactionId)) return [];
        state.rewardTransactions.add(transactionId);
        const today = grant.params[1];
        const currentCredits = state.credits.get(userId);
        state.credits.set(
          userId,
          currentCredits === undefined ? 6 : Math.max(3, currentCredits) + 3,
        );
        return [{ meta: { changes: 1 } }, { meta: { changes: 1 }, today }];
      },
    },
  };
  const authToken = await createToken(authKeys, "auth-key", {
    aud: projectId,
    iss: `https://securetoken.google.com/${projectId}`,
    sub: "test-user",
    iat: now,
    auth_time: now,
    exp: now + 3600,
  });
  const appCheckToken = await createToken(appCheckKeys, "app-check-key", {
    aud: `projects/${projectNumber}`,
    iss: `https://firebaseappcheck.googleapis.com/${projectNumber}`,
    sub: appId,
    iat: now,
    exp: now + 3600,
  });

  return { env, authToken, appCheckToken, state };
}

function derEncodeP256Signature(signature) {
  const bytes = Buffer.from(signature);
  const integer = (part) => {
    let value = Buffer.from(part);
    while (value.length > 1 && value[0] === 0) value = value.subarray(1);
    if (value[0] & 0x80) value = Buffer.concat([Buffer.from([0]), value]);
    return Buffer.concat([Buffer.from([0x02, value.length]), value]);
  };
  const sequence = Buffer.concat([
    integer(bytes.subarray(0, 32)),
    integer(bytes.subarray(32)),
  ]);
  return Buffer.concat([Buffer.from([0x30, sequence.length]), sequence]);
}

async function createSsvUrl(transactionId) {
  const signedQuery = `custom_data=test-user&transaction_id=${transactionId}`;
  const signature = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" },
    admobKeys.privateKey,
    encoder.encode(signedQuery),
  );
  const query = new URLSearchParams({
    custom_data: "test-user",
    transaction_id: transactionId,
    signature: derEncodeP256Signature(signature).toString("base64url"),
    key_id: "7",
  });
  return `https://worker.test/ssv?${query}`;
}

afterEach(() => {
  globalThis.fetch = originalFetch;
});

test("requires a valid Firebase App Check token on authenticated routes", async () => {
  const { env, authToken, appCheckToken } = await setup();
  const baseHeaders = { Authorization: `Bearer ${authToken}` };

  const missing = await worker.fetch(
    new Request("https://worker.test/sync-credits", { headers: baseHeaders }),
    env,
  );
  assert.equal(missing.status, 401);
  assert.equal((await missing.json()).error, "APP_CHECK_REQUIRED");

  const invalid = await createToken(authKeys, "app-check-key", {
    aud: `projects/${projectNumber}`,
    iss: `https://firebaseappcheck.googleapis.com/${projectNumber}`,
    sub: appId,
    iat: now,
    exp: now + 3600,
  });
  const rejected = await worker.fetch(
    new Request("https://worker.test/sync-credits", {
      headers: { ...baseHeaders, "X-Firebase-AppCheck": invalid },
    }),
    env,
  );
  assert.equal(rejected.status, 401);

  const accepted = await worker.fetch(
    new Request("https://worker.test/sync-credits", {
      headers: { ...baseHeaders, "X-Firebase-AppCheck": appCheckToken },
    }),
    env,
  );
  assert.equal(accepted.status, 200);
  assert.deepEqual(await accepted.json(), { success: true, credits: 3 });
});

test("rejects unsupported generation content types and the removed reward-claim route", async () => {
  const { env, authToken, appCheckToken } = await setup();
  const headers = {
    Authorization: `Bearer ${authToken}`,
    "X-Firebase-AppCheck": appCheckToken,
  };

  const unsupported = await worker.fetch(
    new Request("https://worker.test/", {
      method: "POST",
      headers: { ...headers, "Content-Type": "text/plain" },
      body: "{}",
    }),
    env,
  );
  assert.equal(unsupported.status, 415);

  const removedClaim = await worker.fetch(
    new Request("https://worker.test/claim-reward", { method: "POST", headers }),
    env,
  );
  assert.equal(removedClaim.status, 404);
});

test("rejects incomplete or malformed SSV callbacks instead of acknowledging them", async () => {
  const { env } = await setup();
  const missingParameters = await worker.fetch(new Request("https://worker.test/ssv"), env);
  assert.equal(missingParameters.status, 400);

  const wrongContentType = await worker.fetch(
    new Request("https://worker.test/ssv", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: "{}",
    }),
    env,
  );
  assert.equal(wrongContentType.status, 400);
});

test("retries with the same idempotency key cannot charge twice or repeat AI generation", async () => {
  const { env, authToken, appCheckToken, state } = await setup();
  const headers = {
    Authorization: `Bearer ${authToken}`,
    "X-Firebase-AppCheck": appCheckToken,
    "Content-Type": "application/json",
    "Idempotency-Key": "request-key-1234567890",
  };
  const createRequest = () => new Request("https://worker.test/", {
    method: "POST",
    headers,
    body: JSON.stringify({
      photoBase64: "YWJj",
      language: "en",
      persona: "Test persona",
      isRizz: false,
    }),
  });

  const first = await worker.fetch(createRequest(), env);
  const firstBody = await first.json();
  const second = await worker.fetch(createRequest(), env);

  assert.equal(first.status, 200);
  assert.equal(second.status, 200);
  assert.deepEqual(await second.json(), firstBody);
  assert.equal(state.aiCalls, 1);
  assert.equal(state.credits.get("test-user"), 2);
});

test("duplicate valid AdMob SSV transaction IDs grant credits once", async () => {
  const { env, state } = await setup();
  const callbackUrl = await createSsvUrl("transaction-123");

  const first = await worker.fetch(new Request(callbackUrl), env);
  const replay = await worker.fetch(new Request(callbackUrl), env);

  assert.equal(first.status, 200);
  assert.equal(replay.status, 200);
  assert.equal(state.rewardTransactions.size, 1);
  assert.equal(state.credits.get("test-user"), 6);
});
