# AdMob Server-Side Verification

The app grants production rewarded-ad credits only from a verified AdMob
Server-Side Verification (SSV) callback. The callback URL is:

```text
https://roast-rizz-api.rusobrg.workers.dev/ssv
```

In AdMob, configure this URL for the production rewarded ad unit. The app sets
the signed `custom_data` to the current Firebase user ID through
`ServerSideVerificationOptions`. The Worker verifies the callback signature
against Google's ECDSA public keys and records each transaction ID in D1 with a
unique constraint before granting three credits. Repeated callbacks receive
success but cannot credit a transaction twice.

The client does not call a reward-claim endpoint. Debug/profile builds use a
local mock ad and local-only credits; they do not simulate production SSV.
Production balances are refreshed from `/sync-credits` while the signed callback
is processed.

## Setup checklist

1. Set the correct Android AdMob app and rewarded-ad unit IDs in the local
   environment used by the app build.
2. Set the rewarded ad unit's SSV callback URL in AdMob to the URL above.
3. Configure `AZURE_ENDPOINT`, `AZURE_DEPLOYMENT`, and `AZURE_API_KEY` as
   Cloudflare Worker secrets.
4. Apply the D1 migration described in [deployment.md](deployment.md).
5. Confirm the production Worker has Firebase Auth and App Check enabled.
6. Test with AdMob's test ads on a device and confirm the callback appears in
   Cloudflare logs and credits increase once.

Never award server credits from a client callback alone. See
[workers/README.md](../workers/README.md) for Worker tests and deployment.
