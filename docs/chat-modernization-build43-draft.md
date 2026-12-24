# Chat modernization — Build 43 review candidate, not for deployment

Base verified remote Build 42: 7f9b5d5cc59fe539a4e9087697b73bade4ef05b5. Review candidate only; no production edits, store uploads, or notifications. Phase 6–8 initial implementation, not complete.

## Implemented initial scope
- Message author and admin flag checks; restricted author edit, soft-delete and image-removal fields; own reaction delta; enforce rules acceptance on posting, room access, allowed images and chat posting restrictions. New Flutter messages no longer stamp member email; no non-admin room metadata writes (previously rejected after successful send). Existing admin broadcast behavior untouched.
- Admin Chat tab: open report queue, dismiss or soft-remove with atomic report resolution; timed posting restrictions with explicit confirmation and lift; rule-protected report snapshots and restriction records. Removing a message does not delete the underlying Storage object.
- Remote community configuration: stable room IDs, title, description, order, visibility, posting lock, image flag; existing room defaults, immutable ADMIN BUYS, call discussions preserved. Updates use transactions to catch stale room edits. Hidden room configuration is metadata visible to signed-in users; message reads blocked for members. Old clients may still display static tiles and encounter denied reads/posts. No new rooms precreated.
- Local draft unit/permission tests added.

## Blockers, remaining scope
Restored all 221 locked Dart tool/app packages with SHA-256 verification and the Firestore emulator using the official download and response checksum. Offline lockfile-enforced dependency resolution passed, strict analyzer zero issues, **49/49 Flutter tests**, **490/490 Firestore emulator permission assertions** including 61 new chat tests, and **3/3 synthetic IPA verifier tests**. Added creation-time admin/author, timestamp, reaction and field type constraints, transactional reaction updates, and draft restoration on failed text sends. Review branch: review/chat-modernization-2.7.2-43. Backend rules mirror requires separate review. No physical iOS or Android validation, live user tests, signed archive, or app-store upload. Verify actual live rules and client compatibility before a deployment.
- Backend mention endpoint ownership/room access/replay checks, reports unauthorized-room check, email privacy in mention lookup, push notification compatibility and rate limiting/spam/link moderation pending. Old message email fields and existing spoofed admin badges not retroactively sanitized.
- Storage protection for premium screenshots and existing bearer download URLs, file size/type limits, actual image moderation and orphan cleanup pending. Do not treat soft removal as file deletion.
- Improve moderator UX: visible member restriction notices, complete audit history, report image review, warnings, permanent bans, searchable/paginated queues; no auto-ban or member record change. Config metadata is not secret.
- Chat management intentionally preserves current Premium and notification policies. More channel features (pins, automated protection, per-room notification controls, artwork, drafts) remain pending.
- Separate Build 42 premium hotfix was staged for owner approval and is not confirmed published. No release action taken.

## Validation
Reproduce with locked deps and run `flutter analyze lib`, `flutter test`, local demo Firebase test suite. Validate old and new clients, report moderation, dynamic room creation/locking, member chat-only restrictions and unchanged Premium/ADMIN BUYS notification behavior. Only after tested and owner-approved, compare actual live rules and publish the intended delta. Do not publish this draft.
