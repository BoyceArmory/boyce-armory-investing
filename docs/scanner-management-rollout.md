# Scanner management and push templates — review candidate 2.7.2+40

Build 40 consolidates controls from the previous three review phases. No production setting, TradingView alert, notification, database document, or store release was changed while developing this candidate.

## Shared Scanner settings
- Admin > Live scanner > Scanner settings and the Scanner's existing admin shortcut open one shared editor. Day/Swing use the same existing `system_config/watchlist` and `system_config/outlook` documents. SS remains isolated, admin-only, and read-only on this settings page; its existing opt-in switch remains in the SS card.
- Read verified server snapshots; disable controls for cached, pending, unavailable or loading settings. Without a stored override the editor displays app defaults and explicitly warns that the backend environment fallback may differ.
- Validate the nonempty, unique, ordered ticker list (maximum 60, ticker syntax compatible with backend watchlist-config.ts at cdabf23). Load app defaults only fills the editor. Review additions/removals and final list, explicitly confirm, then use a Firestore transaction comparing the opened config before writing. An override can affect backend push eligibility; it does not create/delete TradingView alerts or guarantee data delivery.
- An explicit nonempty override also filters removed historical ticker cards from the visible Day/Swing universe, preserving records and filling placeholders for added symbols. With no override, continue showing observed cards plus app defaults to accommodate a Render environment watchlist. Existing ranking, premium guard, art, grading and alert routing remain unchanged.
- Access changes use the existing admin/all values and an explicit confirmation. "All" means premium users plus admins, not free users. No new visibility options or changes to paid tier rules. Existing older-app write paths/rules remain compatible; stale-write protection and validation are client-side for the new editor.

## Private push templates
- Admin > Push > Push templates: general announcement, market notice, service update. Edit and preview reusable title (60 characters) and body (200 characters), save privately, or use in the existing announcement composer. Saving and previewing never send. No template automation, scheduling, target lists, force flag or deep links.
- Fixed admin-only `admin_push_templates` docs; schema, version increment, server timestamp, actor and max lengths enforced in rules. Transactions reject conflicting edits. Existing announcement composer is prefilled as text with force off; independent review and send confirmation still required. Active-device count is a previously loaded approximate roster, not a delivery estimate. Unavailable counts are not zero.
- The existing admin test push actually broadcasts to **all active devices**. Both the Admin Push tab and Settings duplicate now label this honestly and require explicit confirmation; the customer "Send test push to me" remains unchanged. Existing backend send endpoints, recipient filtering and push contents unchanged. No notification was sent during validation.

## Legacy controls
- Preserve all old tools; label old alert cleanup/demo and detector backtest jobs as legacy, not live Day/Swing/SS. Existing legacy scanner label stays. No jobs invoked or controls removed.

## Validation and release gates
- Strict Flutter analysis: no issues; 43 tests passed, including 8 new settings/template tests.
- Disposable local Firestore emulator: 55 new push-template/settings permission assertions, plus 64 remote-content, 26 scanner-ops, 48 Academy and 125 SS assertions. Test script firebase/tests/push-templates.rules.test.mjs uses demo-boyce-ss-pilot at 127.0.0.1:8187 only and clears disposable data.
- Compare current live rule set and mirror additive Academy, heartbeat, remote content, and push template blocks into backend/firestore.rules (including unmerged SS changes before any later rule deploy). Do not overwrite concurrent production rules. Known legacy self-tier escalation remains a separate issue; self-promotion does not grant administrator access.
- With Jonathan's approval, validate additive rules in a staging/emulator environment and publish the verified production rules. Run Codemagic validation-only then signed iOS 2.7.2 build 40 or higher unused number; test on physical admin and non-admin devices. Exercise watchlist/visibility with a controlled test config, template save/edit/preview/cancel, content and Academy publication flows, SS visibility, offline behavior and previous navigation. Do not send real broadcasts during testing. App Store submission remains Jonathan's step.
- Further work: changelog/UI audit and a consolidated rollout checklist; any production SS backend activation, watchlist or public visibility changes require explicit go-ahead.
