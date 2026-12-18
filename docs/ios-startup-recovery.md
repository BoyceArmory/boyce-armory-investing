# iOS 27 startup recovery (2.7.1, build 33)

## Why

Apple requires the scene lifecycle for apps built with the iOS 27 SDK.
The previous release explicitly omitted its scene manifest and used legacy
plugin registration. This is a strong launch-failure candidate, but the
app-specific device crash report was unavailable.

## Build and test

1. Select `fix/ios27-startup` (or the merged commit) in Codemagic and run **iOS Release**.
2. Confirm the logs show Flutter 3.50.3, Xcode 27.2, CocoaPods 1.17.0,
   passing analysis/startup tests, and the signed IPA verification step.
3. Retain the generated `ios/Podfile.lock` artifact and check it into source
   control after the first verified native build. Future pod installs preserve
   the lockfile. Retain the archive's dSYM zip for symbolicated crash reports.
4. The workflow uploads to App Store Connect without requesting external beta
   review. When the build finishes processing, assign it to the existing
   internal testing group in TestFlight. The owner confirmed the export
   compliance exemption; revisit that declaration if encryption functionality
   changes.
5. Install 2.7.1 (33) from TestFlight on the affected iPhone. If the build number
   already exists in App Store Connect, increment it before uploading again.

## Physical-device acceptance checklist

- Cold launch and force-quit/relaunch on iOS 27.3: app stays open; login or the
  authenticated home screen appears.
- Launch on an older supported iOS version if available.
- Launch with no network; the app must render independently of backend
  connectivity and present a retry screen if Firebase Core fails.
- Sign in/out, check scanner cards, Firestore data, profile photo access,
  and existing navigation; confirm no trading or backend behavior changed.
- Enable notifications, test foreground/background/cold-start alert routing,
  and confirm tokens register for the correct signed-in account.
- Build Android and repeat login, scanner, and notification smoke tests because
  the FlutterFire dependency upgrade is shared across platforms.

If the native process still exits before Flutter renders, collect the
app-specific TestFlight crash report (not JetsamEvent logs alone) or the
iPhone console entries for the Runner process. Native launch messages use
the `com.boycearmory.investing` subsystem and `startup` category.
The Dart gate emits startup-stage messages; Crashlytics is best-effort and
does not block rendering.

No signing, provisioning, API endpoint, Firebase project identifier, trading
logic, or data schema changes are required. The repository keeps its existing
App Store distribution configuration.
