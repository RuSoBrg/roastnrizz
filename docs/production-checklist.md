# Production checklist

## 1. Cloudflare Worker
- Run `npm install` inside `workers/`
- Run `npm test` inside `workers/`
- Authenticate with `npx wrangler login`
- Apply `workers/migrations/0002_idempotency_rewards.sql` to the production D1 database.
- Set secrets:
  - `npx wrangler secret put AZURE_ENDPOINT`
  - `npx wrangler secret put AZURE_DEPLOYMENT`
  - `npx wrangler secret put AZURE_API_KEY`
- Deploy: `npm run deploy`

## 2. App configuration
- Make sure the Flutter app points to the production worker URL.
- Use `flutter run --dart-define=CLOUDFLARE_WORKER_URL=https://<worker>`
- Keep real values in local `.env` and never commit them.
- Confirm App Check is enforced and its Firebase project/app identifiers match the Android app.

## 3. AdMob
- Configure the production app ID and rewarded ad unit ID in AdMob.
- Configure the rewarded callback on the deployed worker: `https://<worker>/ssv`
- Validate the AdMob SSV flow with the credit system.

## 4. KV and D1
- Verify the configured `KV_CREDITS` namespace exists; it caches Firebase/AdMob
  verification keys and holds best-effort rate-limit counters.
- Keep the existing D1 `users` table and apply the idempotency/reward migration.

## 5. Android release
- Generate a real keystore.
- Configure Gradle signing env vars:
  - `RELEASE_STORE_FILE`
  - `RELEASE_STORE_PASSWORD`
  - `RELEASE_KEY_ALIAS`
  - `RELEASE_KEY_PASSWORD`
- Build the release APK:
  - `flutter build apk --release --build-name=1.0.0 --build-number=1`
- Build the Play Store bundle:
  - `flutter build appbundle --release --build-name=1.0.0 --build-number=1`

## 6. Final validation
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`
- `flutter build appbundle --release`
- `npm test` in `workers/`
- `node --check workers/src/index.js`
- Confirm the production worker base route works with Firebase Auth and App Check.
- Confirm AdMob reward flow works.
- Confirm duplicate SSV transaction IDs award only three credits once.
- Confirm the app is using production worker URL.

## 7. Publish
- Upload the generated APK to Google Play.
- Keep secrets out of Git and out of source control.
