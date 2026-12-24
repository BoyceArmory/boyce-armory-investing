# Academy CMS & admin modernization — Build 37

## Scope
- Academy catalog uses bundled 60 lessons plus valid cloud publications; stable lesson IDs preserve users' existing completion arrays. Same five learning paths; no new paid features or membership changes.
- Admin opens Lesson Manager from Academy or the gold edit icon in Admin. Create/edit, choose a graphic (compressed, max 300 KB), optional three-question quiz, preview, save draft, publish with confirmation, or hide. Basic validation is required before saving a draft. The public image is in a separate on-demand document; draft images are private. No untrusted external image URL or executable remote code.
- Draft updates never replace a published lesson until explicit Publish. Firestore transactions preserve private revisions and atomically publish/hide metadata and images. Hide uses a metadata-only tombstone; no completion data is deleted. Existing bundled lessons stay available during a cloud outage or for older app versions; published/hide changes require Build 37 and synchronization. No historical revision archive beyond the published version and latest private draft.
- Existing premium access policy is preserved; known legacy self-tier escalation must be resolved separately before asserting strong premium isolation. Draft access requires admin role even if a customer self-promotes tier.
- Admin status shortcuts now resolve tab labels, not stale numerical indices; Legacy scanner and Legacy insights labeled, stale legacy run status no longer presented as live TradingView health, backtest health hidden when the legacy detector is disabled. No existing control removed or used.

## Rollout gates
1. Confirm current backend/app heads and live Firebase rules before deploy. Academy changes are additive to the already-published SS rules. Do not restore older rules that omit SS.
2. Mirror the Academy rules block into the backend copy (including the currently unmerged SS backend branch) before any backend rule deployment. App rule file is the authoritative deploy copy.
3. Validate the additive rules in the emulator, then manually compare/publish on Firebase with Jonathan's approval. The local validation is not a production publication.
4. Codemagic iOS validation then signed Build 37; test on physical admin and premium accounts: add private draft, preview, publish, edit without publishing, hide, republish, image, quiz, completion, old lessons, SS card, Day/Swing. Validate a customer cannot read drafts or write content.
5. No App Store submission until Jonathan approves. No production SS feed or notification activation in this change.

## Verification
Local Firestore emulator: 48 Academy permission assertions and 125 SS permission regression assertions passed. The emulator script in firebase/tests/academy.rules.test.mjs requires the official Firebase CLI, firebase, and @firebase/rules-unit-testing in a disposable local test environment; it refuses non-local emulator addresses (127.0.0.1:8187), uses demo-boyce-ss-pilot only, and clears disposable emulator data. Never direct it at a production project.

## Next admin controls (not implemented here)
- Current live webhook / feed health, Day & Swing direction calls and SS research monitoring; distinguish legacy historical detectors from current workflow.
- Draft/preview/publish controls for announcements, home banners, help/FAQs and onboarding. Use strict schema, role checks, stable IDs and an audit log.
- Watchlist control and visibility, existing settings first; avoid changing active alert lists or grading thresholds without separate review, validation and rollback. Notification templates require recipient/audience preview and approval; no automatic broadcasts.
- Preserve Users, posted trades, reporting and audit functions; inspect actual live usage before removing obsolete controls. Remote content/config cannot add new native screens or app capabilities without a build.
