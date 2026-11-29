#!/usr/bin/env python3
"""Local tests for the manual single-mod release packager (not a GitHub workflow)."""
import hashlib
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from package_release import build  # noqa: E402


class OneModReleaseTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.previous = Path.cwd()
        os.chdir(self.tmp.name)
        subprocess.check_call(["git", "init", "-q"])
        self.make_file(".github/mod-descriptions.json", json.dumps({
            "UndiscoverMe": {"name": "UndiscoverMe", "summary": "Core mod."},
            "UndiscoverMe_Teleporter": {
                "name": "UndiscoverMe Teleporter", "summary": "Addon.", "requires": ["UndiscoverMe"]
            },
        }))
        self.make_file("UndiscoverMe/r6/scripts/UndiscoverMe/core.reds", "core")
        self.make_file("UndiscoverMe_Teleporter/r6/scripts/UDMT/addon.reds", "addon")
        self.make_file("UndiscoverMe_Teleporter/bin/x64/plugins/cet/init.lua", "lua")
        self.make_file("UndiscoverMe_Teleporter/bin/x64/plugins/cet/db.json", "private save")
        self.make_file("UndiscoverMe_Teleporter/readme.md", "not installed")
        subprocess.check_call(["git", "add", "-A"])
        self.make_file("UndiscoverMe_Teleporter/r6/scripts/UDMT/untracked.reds", "not shipped")

    def make_file(self, name, content):
        path = Path(name)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def tearDown(self):
        os.chdir(self.previous)
        self.tmp.cleanup()

    def test_one_mod_only_and_player_db_excluded(self):
        zip_file = build("UndiscoverMe_Teleporter", "v0.1.0-dev.1", Path("dist"))
        with ZipFile(zip_file) as archive:
            self.assertEqual(archive.namelist(), [
                "bin/x64/plugins/cet/init.lua", "r6/scripts/UDMT/addon.reds"
            ])
            self.assertEqual(archive.read("r6/scripts/UDMT/addon.reds"), b"addon")
        self.assertEqual(Path("dist/RELEASE_TAG.txt").read_text().strip(), "undiscoverme-teleporter-v0.1.0-dev.1")
        self.assertIn("Requires:** UndiscoverMe", Path("dist/RELEASE_NOTES.md").read_text())
        checksums = Path("dist/SHA256SUMS.txt").read_text().strip().split()
        self.assertEqual(checksums[0], hashlib.sha256(zip_file.read_bytes()).hexdigest())
        self.assertEqual(checksums[1], zip_file.name)
        self.assertEqual(list(Path("dist").glob("*.zip")), [zip_file])

    def test_core_only(self):
        path = build("UndiscoverMe", "v1.0.0", Path("dist"))
        with ZipFile(path) as archive:
            self.assertEqual(archive.namelist(), ["r6/scripts/UndiscoverMe/core.reds"])
        self.assertEqual(Path("dist/RELEASE_TAG.txt").read_text().strip(), "undiscoverme-v1.0.0")

    def test_version_without_v_prefix_normalizes_to_same_release(self):
        bare = build("UndiscoverMe", "1.0.0", Path("bare"))
        prefixed = build("UndiscoverMe", "v1.0.0", Path("prefixed"))
        self.assertEqual(bare.name, "UndiscoverMe-v1.0.0.zip")
        self.assertEqual(prefixed.name, bare.name)
        self.assertEqual(bare.read_bytes(), prefixed.read_bytes())
        self.assertEqual(Path("bare/RELEASE_TAG.txt").read_text().strip(), "undiscoverme-v1.0.0")
        self.assertEqual(Path("bare/RELEASE_NOTES.md").read_text(), Path("prefixed/RELEASE_NOTES.md").read_text())

    def test_version_without_v_prefix_accepts_prerelease(self):
        path = build("UndiscoverMe", "1.0.1-dev.1", Path("prerelease"))
        self.assertEqual(path.name, "UndiscoverMe-v1.0.1-dev.1.zip")
        self.assertEqual(Path("prerelease/RELEASE_TAG.txt").read_text().strip(), "undiscoverme-v1.0.1-dev.1")

    def test_translation_source_archive_not_game_install(self):
        meta = json.loads(Path(".github/mod-descriptions.json").read_text("utf-8"))
        meta["UndiscoverMe_Translation_Sources"] = {
            "name": "Translation Sources",
            "summary": "For translators.",
            "package_type": "sources",
        }
        self.make_file(".github/mod-descriptions.json", json.dumps(meta))
        self.make_file("UndiscoverMe_Translation_Sources/en.json", '{"schema":1}')
        self.make_file("UndiscoverMe_Translation_Sources/README.md", "instructions")
        subprocess.check_call(["git", "add", "-A"])
        path = build("UndiscoverMe_Translation_Sources", "v0.1.0", Path("source-dist"))
        with ZipFile(path) as archive:
            self.assertEqual(archive.namelist(), ["README.md", "en.json"])
        notes = Path("source-dist/RELEASE_NOTES.md").read_text("utf-8")
        self.assertIn("Do NOT extract into the game directory", notes)

    def test_optional_nexus_id_is_saved_in_release_notes(self):
        with_id = build("UndiscoverMe", "1.0.0", Path("with-id"), nexus_id="39614")
        without_id = build("UndiscoverMe", "1.0.0", Path("without-id"))
        self.assertEqual(with_id.read_bytes(), without_id.read_bytes())
        self.assertIn("**Nexus Mods:** https://www.nexusmods.com/cyberpunk2077/mods/39614\n", Path("with-id/RELEASE_NOTES.md").read_text())
        self.assertNotIn("**Nexus Mods:**", Path("without-id/RELEASE_NOTES.md").read_text())

    def test_invalid_nexus_id_rejected_before_packaging(self):
        for value in ("0", "-1", "1.5", "abc", "1;echo hacked", "9999999999999999"):
            with self.subTest(value=value):
                with self.assertRaises(ValueError):
                    build("UndiscoverMe", "1.0.0", Path("dist"), nexus_id=value)
        self.assertFalse(Path("dist").exists())

    def test_required_audio_missing_empty_or_invalid_blocks_release(self):
        meta = json.loads(Path(".github/mod-descriptions.json").read_text("utf-8"))
        audio = "r6/audioware/Theme/theme.ogg"
        script = "r6/scripts/Theme/main.reds"
        meta["Theme"] = {"name": "Theme", "summary": "Music mod.", "required_files": [script, audio]}
        self.make_file(".github/mod-descriptions.json", json.dumps(meta))
        self.make_file("Theme/" + script, "script")
        subprocess.check_call(["git", "add", "-A"])
        with self.assertRaisesRegex(ValueError, "missing or untracked"):
            build("Theme", "1.0.0", Path("dist"))
        self.make_file("Theme/" + audio, "OggSfixture")
        with self.assertRaisesRegex(ValueError, "missing or untracked"):
            build("Theme", "1.0.0", Path("dist"))
        self.make_file("Theme/" + audio, "")
        subprocess.check_call(["git", "add", "-A"])
        with self.assertRaisesRegex(ValueError, "empty"):
            build("Theme", "1.0.0", Path("dist"))
        self.make_file("Theme/" + audio, "not audio")
        with self.assertRaisesRegex(ValueError, "Invalid OGG"):
            build("Theme", "1.0.0", Path("dist"))
        self.assertFalse(Path("dist").exists())
        self.make_file("Theme/" + audio, "OggSfixture")
        path = build("Theme", "1.0.0", Path("dist"))
        with ZipFile(path) as archive:
            self.assertIsNone(archive.testzip())
            self.assertEqual(archive.read(audio), b"OggSfixture")
            self.assertEqual(set(archive.namelist()), {audio, script})

    def test_reject_unknown_mod_or_invalid_version(self):
        for mod, version in [("OtherMod", "v0.1.0"), ("UndiscoverMe", "v0.1.0;echo hacked"), ("UndiscoverMe", "../v0.1.0")]:
            with self.subTest(mod=mod, version=version):
                with self.assertRaises(ValueError):
                    build(mod, version, Path("dist"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
