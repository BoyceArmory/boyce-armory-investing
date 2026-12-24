#!/usr/bin/env python3
"""Fail the release workflow before upload if the packaged iOS app is incomplete."""
import os
import plistlib
import re
import sys
from pathlib import Path
from zipfile import ZipFile

BUNDLE_ID = "com.boycearmory.investing"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def expected_version(pubspec):
    text = Path(pubspec).read_text(encoding="utf-8")
    versions = re.findall(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([1-9][0-9]*)\s*$",
                          text, flags=re.MULTILINE)
    require(len(versions) == 1, "Expected one version: x.y.z+build in pubspec.yaml")
    return versions[0]


def verify(path, pubspec=Path(__file__).resolve().parent.parent / "pubspec.yaml"):
    version, build = expected_version(pubspec)
    with ZipFile(path) as ipa:
        names = set(ipa.namelist())
        roots = [name for name in names if name.startswith("Payload/")
                 and name.endswith(".app/Info.plist") and name.count("/") == 2]
        require(len(roots) == 1, "Expected one main application bundle")
        prefix = roots[0].removesuffix("Info.plist")
        info = plistlib.loads(ipa.read(roots[0]))
        firebase = plistlib.loads(ipa.read(prefix + "GoogleService-Info.plist"))
        require(info.get("CFBundleIdentifier") == BUNDLE_ID, "App bundle ID mismatch")
        require(info.get("CFBundleShortVersionString") == version,
                f"IPA marketing version does not match pubspec: expected {version}")
        require(info.get("CFBundleVersion") == build,
                f"IPA build number does not match pubspec: expected {build}")
        require(firebase.get("BUNDLE_ID") == BUNDLE_ID, "Firebase bundle ID mismatch")
        require(firebase.get("GOOGLE_APP_ID"), "Missing Firebase app ID")
        require(prefix + info.get("CFBundleExecutable", "") in names,
                "Missing app executable")
        require(prefix + "Frameworks/Flutter.framework/Flutter" in names,
                "Missing Flutter engine")
        require(prefix + "Frameworks/App.framework/App" in names,
                "Missing compiled Dart application")
        manifest = info.get("UIApplicationSceneManifest", {})
        require(manifest.get("UIApplicationSupportsMultipleScenes") is False,
                "Single-scene configuration missing")
        scenes = manifest.get("UISceneConfigurations", {}).get(
            "UIWindowSceneSessionRoleApplication", [])
        require(any(scene.get("UISceneStoryboardFile") == "Main"
                    and scene.get("UISceneDelegateClassName") == "Runner.SceneDelegate"
                    for scene in scenes),
                "Missing Flutter scene delegate / storyboard in packaged app")
        sdk = info.get("DTSDKName", "")
        require(sdk.startswith("iphoneos27"), f"Unexpected iOS SDK: {sdk}")
        declared = os.getenv("BOYCE_IOS_USES_NON_EXEMPT_ENCRYPTION") or "false"
        require(declared in ("true", "false"), "Invalid export-compliance override")
        require(info.get("ITSAppUsesNonExemptEncryption") is (declared == "true"),
                "Export-compliance declaration not packaged as requested")
        print(f"Verified {Path(path).name}: version {info.get('CFBundleShortVersionString')}"
              f" ({info.get('CFBundleVersion')}), {sdk}, scene manifest and frameworks")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: verify_ios_ipa.py <one .ipa>")
    try:
        verify(sys.argv[1])
    except (ValueError, KeyError, OSError) as exc:
        sys.exit(f"IPA verification failed: {exc}")
