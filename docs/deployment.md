# Deployment

## Cloudflare Worker

From `workers/`:

```powershell
npm install
npm test
npx wrangler login
npx wrangler d1 execute roastdb --remote --file migrations/0002_idempotency_rewards.sql
npx wrangler secret put AZURE_ENDPOINT
npx wrangler secret put AZURE_DEPLOYMENT
npx wrangler secret put AZURE_API_KEY
npm run deploy
```

The Worker uses `KV_CREDITS` for cached public keys and request limits, and D1
for credits, generation idempotency, and unique reward transaction records.
The Wrangler config requires Firebase project number, project ID, and the
Android Firebase App ID; all three are public identifiers, not secrets. App
Check and Firebase Auth verification are enforced by the Worker.

Configure the AdMob rewarded-ad server-side verification callback as:

```text
https://roast-rizz-api.rusobrg.workers.dev/ssv
```

The callback must be configured in AdMob before production rewards are
enabled. The Flutter app sends the Firebase user ID as signed `custom_data`.
Only a valid AdMob signature can add three credits, and repeated transaction
IDs are ignored atomically. Do not expose a client-callable reward claim route.

Use the deployed Worker base URL in Flutter through a build-time define:

```powershell
flutter run --dart-define=CLOUDFLARE_WORKER_URL=https://roast-rizz-api.rusobrg.workers.dev
```

Never commit Azure secrets. The Worker applies per-IP and per-user limits; enable Cloudflare rate-limiting
rules and monitoring before paid traffic is enabled.

## Android debug build

```powershell
flutter clean
flutter pub get
flutter build apk --debug
```

## Android release build

Before publishing, configure a real release keystore in the Android Gradle
configuration or CI secret store. Keep the keystore and passwords outside Git,
then run:

```powershell
flutter build apk --release --build-name=1.0.0 --build-number=1
```

Increment `build-number` for every Play Store upload. Update `build-name` for a
user-visible release version. Confirm the Android `applicationId` is the final
product identity before publishing; it is currently a development-style id.

## Pre-release checklist

- `flutter analyze` passes.
- `flutter test` passes.
- Worker secrets are configured in the target Cloudflare account.
- The app points to the intended Worker environment.
- The Worker endpoint responds with `{ "result": "..." }` for a valid request.
- AdMob SSV is configured for the deployed `/ssv` callback.
- The `KV_CREDITS` binding points to the production credits namespace.
- The D1 idempotency/reward migration has been applied without changing balances.
- Firebase Auth and App Check reject missing, expired, or invalid tokens.
- Rate limiting and monitoring are enabled for public or paid traffic.
- Reward credits are added once per verified AdMob transaction only.
