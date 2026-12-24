# Remote member content — review candidate 2.7.2+39

Build 39 carries forward the Academy CMS and live scanner operations dashboard. Admin > Content manages five fixed, plain-text slots. No content is pre-published and no notifications or external messages are sent.

| Slot | Where members see it | Maximum body |
|---|---|---:|
| Home banner | Home above Desk Performance | 600 characters |
| Home announcement | Home above Desk Performance | 1,200 |
| Market notice | Home above Desk Performance | 1,200 |
| FAQ / Help | Profile > Help | 4,000 |
| Getting started | Profile > Help | 4,000 |

All titles are limited to 100 characters. Signed-in members see confirmed published content only. This is supplemental text: no existing home cards, help links, or one-time welcome tour are removed or replaced. No premium access changes. HTML, executable content, external URL actions, graphic uploads, scheduling and targeted audiences are not part of these slots.

## Admin workflow
- Select the slot, edit, preview, and save a private draft. Draft content does not change the live publication.
- Publish or hide requires a confirmation. Hide writes a metadata-only marker, leaving the last saved draft and history intact (unsaved edits are not preserved).
- History shows the latest 20 publication/hide events per slot, revision, time and admin actor. Restore copies a prior publication into the editor; it does not publish automatically. To roll back, confirm a new Publish; the audit trail remains intact. Draft saves are separately revisioned but not individually archived.
- Transactions compare both the opened draft and live revisions, reject stale edits, and atomically write the publication and a new immutable history event. Server-side rules validate field shape, fixed slot, actor, timestamp, sequential revision and paired history. Client-side readers fail closed on pending/cached/unavailable snapshots.
- Neither customer tier can read private drafts or history; public docs contain no admin UID. Text is rendered as text, not HTML or clickable links.

## Validation and rollout gates
- Local Flutter analysis clean; 35 tests passed, including five new remote-content tests.
- Disposable local Firestore emulator: 64 new permission/atomic-history assertions, 26 scanner-ops, 48 Academy and 125 SS regression assertions. Script: firebase/tests/remote-content.rules.test.mjs (requires official Firebase libraries; use demo-boyce-ss-pilot at 127.0.0.1:8187 only).
- Compare live rules before any change. Mirror all additive Academy, scanner heartbeat and content rules in the backend copy; preserve published SS rules and concurrent changes. Do not publish rules or new content without Jonathan's approval.
- Run Codemagic validation then signed TestFlight build 39 or a higher unused number. On physical devices, test admin save, preview, publish, edit-without-publish, hide, restore, offline, non-admin denial, and preservation of old home/help cards. Existing versions do not display new slots.
- App Store submission remains Jonathan's decision. No production release, data write or notification activation is part of this candidate. Existing premium self-tier escalation remains a separate issue; it does not grant admin access.

## Next scope
Consolidate existing watchlist and access controls, preview notification templates without sending, and review remaining legacy admin functionality. Remote text changes cannot add new screens, scanner logic or app capabilities without an app update.
