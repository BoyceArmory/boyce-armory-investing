# AGENTS.md: Boyce Armory app (Flutter)

Shared instructions for every AI assistant working in this repo (Claude, ChatGPT/Codex, Copilot, Grok). Read this before changing anything, and update the "Recent changes" log at the bottom when you finish.

Owner: Jonathan. He makes the product calls. When a request is unclear, or a change affects what users see, what they pay for, or what reaches the App Store or Play Store, ask him first.

## What the app is

Boyce Armory (boycearmory.com) is a stock scanner app for traders. It tells users which way a stock is expected to move, UP or DOWN, and over what window:

- **Day:** by today's close.
- **Swing:** about 10 trading days.

It does **not** pick options. Jonathan decides options himself. Since Dec 18 2026 the scanner is stock direction only.

Related code:

- **Backend:** separate repo `BoyceArmory/boyce-armory-backend`, local path `../backend`. Node/TypeScript on Render. It has its own AGENTS.md.
- **TradingView Pine scripts:** `../tradingview/` (not in git). They send alerts to the backend.

## Product rules (do not undo without Jonathan's OK)

- **UP / DOWN wording only.** No CALL/PUT, contracts, strikes or expirations anywhere users can see. Old trade-alert screens may still say CALL/PUT; don't add new ones.
- **LEAPS is removed** from the Scanner. The tabs are Day and Swing only.
- **Scanner tab:** one permanent card per watchlist ticker (`TrendTickerCard`), always shown, never only when an alert fires. The card art follows the trend:
  - green bull (`CardArt.bullCall`) when UP
  - red bear (`CardArt.bearPut`) when DOWN
  - plain dark card when there is no trend
  An open direction call decides the art; otherwise the Day or week trend read does. Keep Jonathan's artwork and layout (text on the right half).
- **Watchlist (18):** SPY AAPL NFLX AMZN META QQQ AVGO V MSFT PLTR TSLA NVDA ANT SPCX COHR CAT HD UNH. The default is in `outlook_providers.dart` (`kDefaultWatchlist`) and must match the backend's `watchlist-policy.ts`. Admins can save a different list to `system_config/watchlist`.
- **Visibility:** the Scanner cards have an admin switch, "Admin only" or "Everyone" (`system_config/outlook.visibility`).
- **Desk Performance on Home** has two parts:
  1. **My trades:** Jonathan's actual posted trades, from `performance` in `/api/market/home-overview`. Taps to `/performance`.
  2. **Scanner direction calls:** hit rate vs baseline, from `deskDirection`. Taps to the Track Record screen (`RoutePaths.directionRecord` = `/direction-record`).
  Never remove part 1: users need to see his real trades.
- **Honesty:**
  - Show misses as well as hits.
  - Give no verdict on a rule before 30 graded calls.
  - Make no win-rate or profit claims in marketing copy.
  - Keep the "information, not financial advice" note.

## Where things are

- `lib/features/scanner/`: Scanner tab.
  - `screens/scanner_screen.dart`: Day/Swing tabs and the card list.
  - `widgets/trend_ticker_card.dart`: the bull/bear card.
  - `screens/outlook_detail_screen.dart`: tap-through page with direction calls, 5 Ws and history.
  - `providers/live_price_provider.dart`: price and day % from `/api/market/quote/{symbol}`.
- `lib/core/models/ticker_outlook_model.dart`: `ticker_outlooks/{SYMBOL}` docs, written by the backend. Includes `directionLatest.{dip|squeeze|dayvol}` and `directionStats`.
- `lib/core/models/direction_record_model.dart`: Track Record and Desk Performance direction data.
- `lib/features/home/`: Home, including `widgets/desk_performance_card.dart`.
- `lib/features/performance/presentation/screens/direction_track_record_screen.dart`: new Track Record screen. The old `ScannerTrackRecordScreen` keeps the `/track-record` route.
- `lib/core/routing/`: `route_paths.dart` and `app_router.dart`. Check for existing names before adding a route.
- API base URL: `lib/core/constants/api_config.dart`. Production is `https://boyce-armory-backend.onrender.com`; override with `--dart-define=API_BASE_URL=...`.

## Build, test, release

- **Run on the Android emulator:** `flutter devices`, then `flutter run -d emulator-5554`.
- **Before every commit:**
  - `flutter analyze lib` must report **No issues found**.
  - `flutter test` must pass.
- **Version:** the `version:` line in `pubspec.yaml` is `name+build`.
  - The build number must always go up. App Store Connect and Play reject a number they have already received.
  - **Pull first**, so two assistants don't both use the same number.
  - Current version: see "Recent changes" below.
- **Codemagic** (`codemagic.yaml`):
  - `ios-release` builds the IPA and uploads it to TestFlight (Internal Testers). Keep `APP_STORE_CONNECT_ALTOOL_ADDITIONAL_ARGUMENTS: "--apple-id 6763454698"`: newer altool fails with "Unable to find Apple ID for Bundle ID" without it.
  - `android-release` builds an AAB. Jonathan uploads it to Play Console by hand.
  - Builds are started by hand in Codemagic. Pushing to `main` does not start one.
- **App Store:** the bundle ID is `com.boycearmory.investing`. Submitting for review is Jonathan's step.

## Working rules for every assistant

1. **Before starting:** run `git pull --rebase` before you edit. Others push to `main` too.
2. **Scope:** keep changes small and focused, and put a short reason in each commit message.
3. **Secrets:** never commit them (API keys, tokens, `google-services` secrets, keystores, `key.properties`, `.env`). Never paste the dashboard or webhook tokens into code, docs or chat logs.
4. **Data shape:** the backend's data comes first. If you need a new field, add it in the backend (see its AGENTS.md) and keep old fields working for app builds already on phones.
5. **Ask Jonathan first** before you:
   - remove a feature
   - change paid (premium) gating
   - change what notifications send
   - submit to a store
6. **When done:** add one line to "Recent changes" below (date, who, what, version).

## Known issues and backlog

- **Premium access review:** the self-tier escalation flaw is fixed in review Build 42; production remains at risk until the narrow rule change is applied to verified live rules. Audit pre-existing entitlement assignments separately. Admin-only collections remain role-gated.
- **Physical iOS:** confirm the new inline admin destination and welcome tour buttons on device; the floating admin overlay was removed in review Build 41.
- **Still to build** (Jonathan approved, not done yet):
  - home screen widget (needs native iOS WidgetKit / Android widget targets)
  - new App Store screenshots of the bull/bear cards
  - paid premium: the free/premium split already exists (users/{uid}.tier, PremiumGate, firestore.rules isPremium). Keep selling OFF until Jonathan creates a subscription in App Store Connect; then add in-app purchase.
  - referral reward: invite shares are counted (users/{uid}.inviteShares, inviteCode); counting signups needs the website to read `?ref=` codes
  - user price alerts (needs a backend price-check job)
  - market events (Fed, CPI) on cards; earnings dates already show on the ticker page
  - usage report: events now go to Firebase Analytics; a report needs GA4/BigQuery access
  - legal check: Jonathan chose to keep the in-app disclaimers only

## Recent changes

- 2026-12-18 · Claude: Scanner rebuilt as permanent bull/bear ticker cards (Day/Swing); LEAPS and the CALL/PUT feed removed from the Scanner; direction calls on the cards; live price and day %. 2.7.0+32.
- 2026-12-18 · Claude: Codemagic iOS `--apple-id` fix.
- 2026-12-19 · Other assistant: iOS 27 startup repair, Android toolchain updates (JDK 17, target API 36). 2.7.1+33.
- 2026-12-19 · Claude: Desk Performance shows My trades plus Scanner direction calls; new Track Record screen. 2.7.1+34.
- 2026-12-19 · Claude: Lessons: 4 scanner lessons rewritten for UP/DOWN Day/Swing, duplicate removed, 14 new lessons (59 total), 11 new diagrams, 3-question quiz per lesson (2 of 3 completes it), real completion saving, path progress (19083dc).
- 2026-12-19 · Claude: Chat report + block (Apple 1.2), one-time chat rules agreement (non-admins), blocked-users list; emoji split fix in initials (6ea9cde).
- 2026-12-19 · Claude: Settings "Direction calls": Day/Swing call pushes, opt-in call results, 9:15 ET morning brief, Friday recap (5c7bbad).
- 2026-12-19 · Claude: Ticker page: plain-English why, "wrong if it closes below/above", I took it + "Calls I took" on Track Record, Discuss thread per call (room id `call_<callId>`), Learn link; starred tickers first on Scanner (77643cd).
- 2026-12-19 · Claude: welcome tour, rating prompt after a recent Hit, Invite a friend, usage events; added in_app_review + share_plus (7daa451). Still 2.7.1+34 (not released yet).

- Dec 19 2026 (phase 2 cards): open-call progress bar (wrong-if to hit line, time left), event chips (earnings, Fed/CPI from lib/core/data/macro_calendar.dart, update each December), Day/Swing agree chip, rule record chip (all tickers, 'collecting' under 30), steadier art (art.day/week from backend), 5m sparkline and live levels panel from ticker_outlooks.live (Pulse), Scanner summary line + filters + list view, Call guard toggle (callGuard, off by default). Swing window end skips weekends but not market holidays.

- Dec 19 2026: price alerts on the ticker page (PriceAlertsPanel, features/scanner/data/price_alerts.dart) via backend /api/price-alerts; one push when touched, then off.

- 2026-12-23 · ChatGPT (uncommitted draft): isolated SS Grade day-only admin pilot, 20 permanent 5m cards, all six confirmations, private opt-in and admin-only rules. Existing Day/Swing UI and gating unchanged. Public option remains locked pending tier hotfix and authorization. Flutter analyze/test and staging pending.

- 2026-12-23 · ChatGPT: prepare 2.7.2+35 release candidate; SS tab hidden until fresh server admin config, no public access or alert activation. Codemagic validation-only workflow, strict analyze and full Flutter tests before signed upload; Apple submission remains Jonathan’s step.

- 2026-12-23 · ChatGPT (local, not committed): Flutter 3.50.3 / Dart 3.14.3 installed; lockfile aligned to SDK (seven transitive changes), SS lint fixed. All 14 tests pass. Strict analyze blocked by legacy Material import deprecation (111 on main, 112 on SS candidate; no errors or warnings). No release or activation pending compatibility decision.

- 2026-12-23 · ChatGPT (review branch 2.7.2+35): resolved Flutter 3.50.3 Material deprecations using the official standalone material_ui 1.0.0 frozen design package, intl 0.20.3 and a targeted official legacy bridge for third-party charts. Zero strict analyzer diagnostics, 16/16 local tests including SS UI expiry and legacy chart/theme smoke. Codemagic validation-only and physical iOS checks remain pending; no production activation.

- 2026-12-23 · ChatGPT (review candidate 2.7.2+36): added SS Grade six-confirmations educational lesson to Setups & Technicals, with three-question quiz and direct card shortcut within the gated SS tab. Static information only; no ticker, scoring, webhook, notification, access or production rule changes. Build 35's admin preview was confirmed on Jonathan's iPhone.
- 2026-12-23 · ChatGPT: SS lesson candidate passed strict Flutter analysis and full suite 18/18 (new lesson coverage and shortcut navigation tests). No store build started.

- 2026-12-23 · ChatGPT (review candidate 2.7.2+37): Firestore Academy CMS with private drafts, explicit publication/hiding, stable lesson IDs, cloud graphics and quizzes; admin Lesson Manager entry in Academy and Admin. Existing premium rules preserved, legacy scanner labels/shortcuts corrected, no production changes. Strict Flutter analysis clean, 25/25 tests and local emulator 48 Academy + 125 SS permission assertions passed. Physical iOS, Firebase rollout and backend rules mirror remain pending; see docs/academy-admin-rollout.md.

- 2026-12-23 · ChatGPT (review candidate 2.7.2+38): first admin Live scanner tab, with separate general/validated production heartbeat, market-session-aware status, Day/Swing trend coverage, per-ticker timestamps, SS checklist/opt-in monitoring and existing Track Record shortcut. Read-only admin heartbeat rule; no settings, scanner or alert changes. Strict Flutter analysis clean, 30/30 tests, 26 heartbeat + 48 Academy + 125 SS emulator permission assertions. Production rules mirror/deploy and physical iOS validation remain pending (docs/scanner-ops-rollout.md).

- 2026-12-23 · ChatGPT (review candidate 2.7.2+39): Admin Content manager for five remote plain-text member slots (home banner, announcement, market notice, FAQ and getting-started help); private drafts, preview, explicit publish/hide, immutable publication history and restore-to-editor. No pre-published content, notification or scanner changes; existing welcome tour preserved. Strict Flutter analysis clean, 35/35 tests and 64 new + 199 regression emulator assertions; rules mirror/deploy and physical iOS validation pending (docs/remote-content-rollout.md).

- 2026-12-23 · ChatGPT (review candidate 2.7.2+40): consolidated Day/Swing watchlist and visibility editor with fresh reads, delta review and transaction conflict detection; explicit override filters removed historical cards without deleting records. Private three-slot push template editor with preview/regular-composer prefill, explicit broadcast-test confirmation in both admin paths, honest reach and legacy job labels. No setting or send executed, no SS access/scoring changes. Strict analysis clean, 43/43 tests, 55 new + 263 regression emulator assertions. Rule mirror/deploy and physical iOS testing remain pending (docs/scanner-management-rollout.md).

- 2026-12-23 · ChatGPT (combined review candidate 2.7.2+41): current admin tools grouped first, legacy labels retained, Academy shortcut, inline phone Admin tab (no floating overlay), updated 2.7.2 changelog/help. Lock-enforced strict Android gates, combined unsigned iOS workflow, exact IPA version/build verification, reproducible local Firebase rule suite. 46/46 Flutter tests, 3 IPA verifier tests, 318 local emulator assertions; backend rules-only draft PR #6 mirrors app body without removals, CI pending. No production deploy/upload; resolve tier flaw, compare live rules, confirm Apple train/build and physical-device checks before public release. See docs/combined-admin-release-2.7.2-41.md.

- 2026-12-23 · ChatGPT (review candidate 2.7.2+42): owner-approved targeted premium-tier security fix. Registration permits missing/free tier only; self profile edits cannot alter an existing tier, and legacy missing tier may only initialize to free. Admin/backend tier assignment and all existing premium gates preserved. Local emulator 429 permission assertions (111 new + 318 regression) passed; strict Flutter analysis clean, 46/46 Flutter tests and 3/3 IPA verifier tests. No production publish or existing entitlement changes; see docs/premium-tier-security-2.7.2-42.md.

- 2026-12-23 · ChatGPT (review candidate Build 43): initial Phase 6 chat security, Phase 7 reports/restriction admin tab and Phase 8 remote community room editor. Protected ADMIN BUYS and existing defaults. Restored verified locked dependencies/emulator; strict analysis clean, 49/49 Flutter tests, 490 emulator permission checks and 3/3 IPA verifier tests passed. Backend chat endpoint and Storage hardening remain pending; no production deployment or store release. See docs/chat-modernization-build43-draft.md.
