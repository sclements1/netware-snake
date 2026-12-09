"""Fail-closed release state transitions without credentials or network access."""

import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from types import SimpleNamespace

spec = importlib.util.spec_from_file_location(
    "release_macos", Path(__file__).resolve().parents[1] / "tools/release_macos.py"
)
release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(release)


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.folder = Path(self.directory.name)
        (self.folder / "test.dmg").write_bytes(b"original")
        self.state = dict(
            artifact="test.dmg",
            sha256=release.digest(self.folder / "test.dmg"),
            development=False,
            phase="bundles",
        )
        release.save(self.folder, self.state)

    def test_modified_artifact_rejected(self):
        (self.folder / "test.dmg").write_bytes(b"changed")
        with self.assertRaisesRegex(RuntimeError, "Artifact changed"):
            release.load(self.folder)

    def test_dirty_signed_preparation_stops_before_build_or_staging(self):
        with patch.object(
            release.platform, "system", return_value="Darwin"
        ), patch.object(release.platform, "machine", return_value="arm64"), patch.dict(
            "os.environ", SIGN_IDENTITY="fixture", TEAM_ID="fixture"
        ), patch.object(
            release, "ROOT", self.folder
        ), patch.object(
            release, "run", return_value=SimpleNamespace(stdout=" M source.m\n")
        ) as run:
            with self.assertRaisesRegex(RuntimeError, "clean checkout"):
                release.prepare(False)
            self.assertEqual(run.call_count, 1)
            self.assertFalse((self.folder / "build").exists())

    def test_development_cannot_submit(self):
        self.state["development"] = True
        release.save(self.folder, self.state)
        with patch("sys.argv", ["release", "submit", str(self.folder)]), patch.object(
            release, "run"
        ) as run:
            with self.assertRaisesRegex(RuntimeError, "cannot be submitted"):
                release.main()
            run.assert_not_called()

    def test_pending_acceptance_stops_before_log(self):
        self.state["submission_id"] = "test-id"
        with patch.object(release, "credentials", return_value="fixture"), patch.object(
            release,
            "run",
            return_value=SimpleNamespace(stdout=json.dumps({"status": "In Progress"})),
        ) as run:
            with self.assertRaisesRegex(RuntimeError, "In Progress"):
                release.accepted(self.folder, self.state)
            self.assertEqual(run.call_count, 1)

    def test_duplicate_submission_rejected(self):
        self.state["submission_id"] = "test-id"
        release.save(self.folder, self.state)
        with patch("sys.argv", ["release", "submit", str(self.folder)]), patch.object(
            release, "run"
        ) as run:
            with self.assertRaisesRegex(RuntimeError, "Already submitted"):
                release.main()
            run.assert_not_called()

    def test_changed_payload_stops_before_apple(self):
        (self.folder / "payload").mkdir()
        (self.folder / "payload/fixture").write_text("signed data")
        self.state["payload_hashes"] = release.payload_hashes(self.folder)
        release.save(self.folder, self.state)
        (self.folder / "payload/fixture").write_text("different")
        with patch("sys.argv", ["release", "package", str(self.folder)]), patch.object(
            release, "run"
        ) as run:
            with self.assertRaisesRegex(RuntimeError, "payload changed"):
                release.main()
            run.assert_not_called()

    def test_disk_image_creation_preserves_host_compatibility(self):
        hosts = (("13.7.8", "hdiutil"), ("14.0", "diskutil"), ("27.2.1", "diskutil"))
        for version, tool in hosts:
            with self.subTest(version=version), tempfile.TemporaryDirectory() as tmp:
                folder = Path(tmp)
                payload = folder / "staged payload"
                payload.mkdir()
                state = dict(
                    version="test", build="1", development=False,
                    identity="fixture", team="fixture",
                )
                image = folder / "NetWareSnake-test-build1-arm64.dmg"

                def execute(*args, **kwargs):
                    if "create" in args:
                        self.assertEqual(args[0], tool)
                        self.assertIn(payload, args)
                        self.assertIn("NetWare Snake", args)
                        image.write_bytes(b"test image")

                with patch.object(release.platform, "mac_ver", return_value=(version, (), "")), patch.object(
                    release, "run", side_effect=execute
                ) as run, patch.object(release, "sign") as sign:
                    release.disk_image(folder, state, payload)
                run.assert_any_call("hdiutil", "verify", image)
                sign.assert_called_once_with(image, "fixture", "fixture")
                self.assertEqual(state["artifact"], image.name)
                self.assertEqual(state["sha256"], release.digest(image))
                self.assertEqual(
                    Path(str(image) + ".sha256").read_text(),
                    f"{state['sha256']}  {image.name}\n",
                )

    def test_failed_disk_image_creation_does_not_record_artifact(self):
        state = dict(version="test", build="1", development=True)
        with patch.object(release.platform, "mac_ver", return_value=("14.0", (), "")), patch.object(
            release, "run", side_effect=OSError("image creation failed")
        ), patch.object(release, "sign") as sign:
            with self.assertRaisesRegex(OSError, "image creation failed"):
                release.disk_image(self.folder, state)
        sign.assert_not_called()
        self.assertNotIn("artifact", state)
        self.assertFalse(list(self.folder.glob("*.sha256")))
