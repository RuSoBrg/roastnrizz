# Roast N Rizz Worker

Cloudflare Worker API for the Flutter app. `POST /` forwards validated image
requests to Azure OpenAI Vision; `GET /sync-credits` returns the authenticated
user's current balance. See [the API contract](../docs/api-contract.md).

## Requirements and local development

- Node.js 20 or newer
- Wrangler 4
- A Cloudflare D1 database and KV namespace matching `wrangler.toml`

```bash
npm install
npm test
npm run dev
```

The Worker requires Firebase Auth and App Check tokens for app API routes.
Set the project identifiers and Android app ID in `wrangler.toml` to the Firebase
project used by the app. Keep Azure configuration in Worker secrets:

```bash
npx wrangler secret put AZURE_ENDPOINT
npx wrangler secret put AZURE_DEPLOYMENT
npx wrangler secret put AZURE_API_KEY
```

Apply the additional D1 tables before deploying the Worker:

```bash
npx wrangler d1 execute roastdb --remote --file migrations/0002_idempotency_rewards.sql
```

The migration adds idempotency records for AI requests and unique AdMob reward
transaction records. Keep the existing `users` table and credits when applying
the migration.

The API enforces JSON content, a 9 MiB body limit, valid Base64 images up to
6 MiB decoded, supported languages and modes, 80-character personas, Firebase
Auth and App Check signatures, idempotency, and per-IP/per-user request limits.
The Azure request has a 20-second timeout; the Flutter client uses a 30-second
timeout and retries generation with the same idempotency key.

AdMob SSV callbacks are served at `/ssv`. Configure that callback in AdMob
before enabling production rewarded ads. A valid callback signature and unique
transaction ID are required before three credits are granted. The client cannot
claim server rewards directly.

## Deploy

```bash
npx wrangler login
npm run deploy
```

See [deployment documentation](../docs/deployment.md) for the production
checklist and [API contract](../docs/api-contract.md) for request and response
details. Never put Azure API keys in Wrangler vars or client code.
