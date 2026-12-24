"""Synthetic IPA fixtures; no signing, network or production credentials."""
import plistlib
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile

from verify_ios_ipa import BUNDLE_ID, verify


class IpaVersionTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.pubspec = self.root / "pubspec.yaml"
        self.pubspec.write_text("name: sample\nversion: 2.7.2+42\n")
        self.ipa = self.root / "sample.ipa"

    def tearDown(self):
        self.temp.cleanup()

    def fixture(self, version="2.7.2", build="42"):
        prefix = "Payload/Runner.app/"
        info = {
            "CFBundleIdentifier": BUNDLE_ID,
            "CFBundleShortVersionString": version,
            "CFBundleVersion": build,
            "CFBundleExecutable": "Runner",
            "UIApplicationSceneManifest": {
                "UIApplicationSupportsMultipleScenes": False,
                "UISceneConfigurations": {
                    "UIWindowSceneSessionRoleApplication": [{
                        "UISceneStoryboardFile": "Main",
                        "UISceneDelegateClassName": "Runner.SceneDelegate",
                    }],
                },
            },
            "DTSDKName": "iphoneos27.2",
            "ITSAppUsesNonExemptEncryption": False,
        }
        with ZipFile(self.ipa, "w") as zip:
            zip.writestr(prefix + "Info.plist", plistlib.dumps(info))
            zip.writestr(prefix + "GoogleService-Info.plist",
                         plistlib.dumps({"BUNDLE_ID": BUNDLE_ID, "GOOGLE_APP_ID": "test-fixture"}))
            for path in ("Runner", "Frameworks/Flutter.framework/Flutter", "Frameworks/App.framework/App"):
                zip.writestr(prefix + path, "fixture")

    @patch.dict("os.environ", {"BOYCE_IOS_USES_NON_EXEMPT_ENCRYPTION": "false"})
    def test_valid_version(self):
        self.fixture()
        verify(self.ipa, self.pubspec)

    def test_old_marketing_version_rejected(self):
        self.fixture(version="2.7.1")
        with self.assertRaisesRegex(ValueError, "marketing version"):
            verify(self.ipa, self.pubspec)

    def test_wrong_build_rejected(self):
        self.fixture(build="41")
        with self.assertRaisesRegex(ValueError, "build number"):
            verify(self.ipa, self.pubspec)


if __name__ == "__main__":
    unittest.main()
