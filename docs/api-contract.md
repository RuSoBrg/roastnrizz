# API Contract

The Flutter app sends authenticated requests to the Cloudflare Worker base URL.
`POST /` generates a Roast or Rizz response, and `GET /sync-credits` returns the
server-authoritative credit balance.

## Authentication

Both API routes require:

- `Authorization: Bearer <Firebase Auth ID token>`
- `X-Firebase-AppCheck: <Firebase App Check token>`

The Worker verifies both token signatures, issuers, audiences, and expiration.
App Check enforcement is enabled in the production Wrangler configuration.

## Generate a response

Send `POST /` with `Content-Type: application/json` and a fresh
`Idempotency-Key` header for each user action:

```json
{
  "photoBase64": "...",
  "language": "en",
  "persona": "Gordon Ramsay",
  "isRizz": false
}
```

`photoBase64` must be valid Base64 (up to 6 MiB decoded), `persona` is required
and limited to 80 characters, `language` must be one of the app's supported
language codes, and `isRizz` must be a boolean. Requests are limited to 9 MiB.
The same idempotency key and user receive the original response if a request is
retried; a simultaneous duplicate is rejected without another AI request or
credit debit.

Successful responses use:

```json
{ "result": "Generated response", "credits": 2 }
```

## Credits and rewarded ads

`GET /sync-credits` initializes or returns the caller's daily balance.
Rewarded-ad credits are granted only through a valid, signed AdMob SSV callback
at `/ssv`. The callback transaction ID is stored with a unique constraint, so
replayed callbacks cannot credit the user twice. There is intentionally no
client-callable reward-claim endpoint.

## Errors

JSON errors include `error` and may include a `message` or `credits`. Common
statuses include `400` for invalid input, `401` for invalid authentication or
App Check, `409` for an in-progress duplicate request, `413` for an oversized
request, `415` for an unsupported content type, `429` for rate limiting, and
`502` for an AI service failure. Failed AI requests restore the consumed credit
and are cached against the idempotency key.
