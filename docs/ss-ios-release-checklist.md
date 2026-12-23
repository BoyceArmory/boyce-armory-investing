# Boyce Armory iOS release candidate — 2.7.2 (35)

Date: 2026-12-23. Baseline: app main da0c58787cd232e75ba7721389a9458c971a5a09.
Backend SS draft: PR #5, head 477d327b925965cae6faab2f86a3539b7b0608e2, Node 20 CI 252/252 passing.
Webhook production commit cdabf233553d7ad50244d41783dcc0d8f3c0709e is live separately.

## Build gate
1. Run Codemagic ss-ios-validation on the isolated candidate branch. It resolves
   dependencies, runs strict flutter analyze lib, full flutter test, and
   unsigned release iOS compilation. It has no signing integration or publishing.
2. Fix any failures on that branch; do not relax checks to force an upload.
3. Confirm the current Apple version and highest build number in App Store Connect.
   Candidate 35 exceeds source build 34 and latest observed successful Codemagic
   iOS build 33; Apple itself has not yet been checked. Bump again if necessary.
4. After validation, run ios-release on the approved candidate. This preserves
   existing App Store signing, Apple ID, export exemption, signed-IPA verification
   and symbol retention. The publishing block uploads only; no review submission.
5. Internal TestFlight: verify install/launch on iPhone and iPad, login/logout,
   Day/Swing navigation, home performance, chat report/block, privacy/support,
   and no SS tab under normal user or when admin activation is absent/denied.
   Confirm draft SS cannot affect live production direction or push feeds.

## SS pilot gate
Do not activate public access, new live alerts, or the rules/backend independently
without the release/staging checks. The app hides SS until the signed-in admin
receives a fresh server-confirmed system_config/ss_grade document with
visibility=admin; cached, missing, denied or pending configurations fail closed.
Backend and app rules are mirrored. Verify SS-specific permissions in a disposable
staging/emulator project, Pine compilation / valid 5m data feed, and owner device
FCM delivery. Only then activate admin visibility; private opt-in remains off until
the server and approved device are configured. No existing Day/Swing visibility
or notification policy is changed. Do not publish SS results publicly.

## Apple submission preparation
- Existing bundle: com.boycearmory.investing. Candidate version 2.7.2 (35).
- Retain prior owner-confirmed export exemption unless encryption behavior changes.
- Check actual App Store Connect privacy answers, age rating, screenshots, support
  and privacy URLs, reviewer credentials/instructions and required account deletion
  behavior against the signed build. Do not invent test credentials or legal claims.
- Suggested What's New (for regular users; verify against TestFlight):
  "This update includes improvements to the scanner experience, direction
  call tracking, and app reliability."
- Reviewer notes: "Stock direction information and educational content. This app
  does not execute trades or provide brokerage functionality. The existing
  Day and Swing scanners remain unchanged by the inactive admin-only SS research
  pilot. The pilot is intentionally hidden until validated and enabled by the
  operator. No new public scanner or paid functionality is introduced by the pilot."
- Jonathan selects the processed build and submits for App Review. Do not claim
  Apple acceptance before the actual submission/review state is verified.

## Local validation — 2026-12-23
- Flutter 3.50.3 / Dart 3.14.3, full repo checkout at the baseline above.
- Official package cache populated with lockfile SHA-256 verification; seven
  SDK-pinned transitive dependencies changed during offline resolution.
  Direct dependencies unchanged.
- Full `flutter test --no-pub`: 14/14 passed, including all six SS tests.
- Fixed the SS-only control-flow lint and reran all tests successfully.
- Strict `flutter analyze lib --no-pub`: 112 informational diagnostics, all
  legacy `package:flutter/material.dart` deprecations. Unmodified main on
  the same SDK has 111 identical diagnostics. Zero errors and warnings.
- No lint suppression, commit, push, upload, or SS activation. Resolve the
  SDK Material compatibility gate before the strict validation workflow.
  Migration to material_ui changes dependencies and potentially UI behavior;
  evaluate independently instead of blindly replacing imports.

## Material compatibility resolution — 2026-12-23
- Tested isolated from the SS patch, then integrated into the review candidate.
- Flutter's documented standalone-design migration:
  https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
- Pinned material_ui 1.0.0 (initial framework-equivalent release); intl 0.20.3
  required by SDK localizations. Cupertino is transitive and locked. Google
  Fonts continues to generate the same individual styles; no chart, art, or
  scanner algorithm intentionally changed.
- Official MaterialUiCompatibilityBridge maintains theme/localization for
  legacy third-party widgets. The bridge has one documented, line-scoped
  deprecation ignore; no analyzer configuration or other checks relaxed.
- Strict analyze: No issues found. Full test suite: 16/16 passing, including
  seven SS tests and one modern-theme/legacy-chart compatibility smoke test.
  The SS widget test renders six confirmations and fails closed after expiry.
- Validation and signed iOS workflows enforce the dependency lockfile and do
  not re-resolve packages during analysis, tests or compilation.
- Still required: unsigned iOS compile on Codemagic, physical iPhone/iPad
  visual and functional regression of the design-system migration, signed
  TestFlight validation, App Store Connect build number/reviewer checks, and
  separate staging/owner approval of backend/rules/actual SS activation.
