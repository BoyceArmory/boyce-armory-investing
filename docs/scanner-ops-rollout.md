# Live Scanner Operations — review candidate 2.7.2+38

Build 38 includes Build 37's remote Academy CMS and adds the first, read-only Live scanner admin tab. Legacy controls remain intact. No scoring, alert delivery, ticker list, access setting or backend changes are part of this commit.

## Data and operational meaning
- `system_config/webhook_heartbeat.lastAt` is general accepted webhook traffic; `lastProductionAt` is the separate validated Outlook/Pulse stamp. The latter alone drives a 90-minute warning, with market opening grace and the existing app NYSE holiday/early-close calendar. A recent stamp does not prove every alert succeeded.
- `system_config/watchlist` supplies the expected production tickers (built-in fallback for empty/missing config). `ticker_outlooks` supplies historical Day/Swing trend records, actual 30-minute read times and Pulse write times. Historical coverage is not an active call count. The Track Record link opens the existing direction record. Individual timestamps use ET.
- SS reads keep their existing separate admin-only collections and config; show current fresh checklists, fully confirmed SS matches and preference, not a claim that the SS server or FCM is deployed.
- Cached/pending snapshots, loading and permission errors are not shown as current verified configuration. Server-confirmed absence of data is distinct from an unavailable collection. No heartbeat can be written by a client.

## Validation
- Flutter analyze lib: no issues; full test suite: 30 passed.
- Local Firestore emulator: 26 new heartbeat permission assertions, 48 Academy assertions, and 125 SS regression assertions. Run scanner-ops.rules.test.mjs from a disposable local test directory containing firestore.rules and official firebase/@firebase/rules-unit-testing dependencies. It uses demo-boyce-ss-pilot on 127.0.0.1:8187 only and clears disposable data. Never connect it to production.
- Known pre-existing premium self-tier issue is separate; admin-only heartbeat, SS and Academy draft access are not granted by self-promoting the tier.

## Release gates
1. Verify current app/backend heads and live deployed rules. Mirror the additive Academy and heartbeat rules into backend/firestore.rules (including unmerged SS backend work before any future rule deployment). Never overwrite deployed rules with an older full copy.
2. With Jonathan's approval, publish the verified additive rules. Until then the heartbeat and Academy cloud content may display unavailable; existing scanning remains unchanged.
3. Run Codemagic iOS validation, then a signed version 2.7.2 build 38 (or higher unused number) on TestFlight. Check real admin and non-admin accounts, market-closed/open display, timestamps, cached/offline state, Day/Swing, SS and Academy publish/hide flows on a physical device. No signed build or store submission has been initiated.
4. Jonathan approves any production release. SS backend pilot activation and push delivery require separate validation.
