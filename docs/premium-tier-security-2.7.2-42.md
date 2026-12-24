# Premium-tier permission repair — 2.7.2 build 42

Review candidate; supersedes build 41. Jonathan approved the targeted security repair on December 23, 2026.

## What changed
- Firestore self-registration can create only a customer with no tier or explicit free tier.
- Self-service profile writes cannot add, change, or remove an existing tier. Legacy accounts missing tier can initialize to free only.
- Existing role protection remains. Authorized admins and backend service-account writes can still manage entitlements. All feature gates, SS admin-only isolation, existing profiles and other rule paths remain unchanged.
- No user records were modified; prior unauthorized premium assignments are not automatically detected or reverted. Audit their provenance against authorized membership records before making corrections, without blanket downgrades.

## Verification
- Local demo emulator: 429 permission assertions, including 111 new tests, plus the prior 318 regression assertions. Tests cover registration, update/merge/replace, field deletion, atomic batch, cross-user attempts, legacy accounts, profile editing, admin grant and revoke, scanner, outlook, premium chat messages, Academy images/lessons, and admin-only data. SS test now rejects self-escalation.
- Flutter strict analysis: zero issues; 46/46 Flutter tests passed. Synthetic IPA version verifier: 3/3 tests passed, including correct Build 42 and rejection of stale marketing version or old build.
- Existing Build 41 combined release gates remain applicable. This security-only change does not require a new installed client to enforce Firestore rules; Build 42 identifies the new combined review candidate.

## Safe rollout
1. Verify actual live Firebase rules using authorized access and export their current revision for rollback. Apply **only** the users create/update guard change for an independent security hotfix; do not overwrite unrelated live rules with the combined review file. Reconcile with existing SS and any other production changes and rerun the emulator against the exact proposed live source.
2. Publish the verified narrow rules change after owner approval; verify real admin and customer test accounts and revoke only verified unauthorized entitlements. Do not restore the vulnerable rules during unrelated rollback.
3. For the combined app release, use branch `review/admin-modernization-2.7.2-42`, Codemagic **Combined iOS Validation (no upload)**. Verify Apple 2.7.2 train is open and build 42 is unused; then follow the physical device and explicit submission gates in the [combined Build 41 release checklist](combined-admin-release-2.7.2-41.md) using Build 42 instead.
4. Keep SS backend PR #5 separately gated; it must incorporate the updated rules mirror before any future production rule deployment. Do not merge the combined rules PR as a side effect of the emergency narrow rule publication.

No production rules, settings, alerts, notifications, entitlement records, store upload or submission were changed by this review.
