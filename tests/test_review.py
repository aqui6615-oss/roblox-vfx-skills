"""Offline fixtures carry only evidence metadata. No ability design or runtime assets."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from importlib.util import find_spec
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT/"skills/_shared/scripts"))
import install
import review


class Upgrade(unittest.TestCase):
    def test_staged_refresh_with_user_conflict(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            dest = base/".agents/skills"/install.NAMES[0]
            dest.mkdir(parents=True)
            candidate = dest/"old.md"
            candidate.write_bytes(b"old\r\n")
            with self.assertRaises(ValueError):
                install.install(base, "codex", False, upgrade=True)
            self.assertEqual(candidate.read_bytes(), b"old\r\n")
            expected = install.fingerprint({Path("old.md"): b"old\n"})
            with patch.dict(install.LEGACY, {dest.name: expected}):
                install.install(base, "codex", True, upgrade=True)
                self.assertTrue(candidate.is_file())
                install.install(base, "codex", False, upgrade=True)
            self.assertFalse(candidate.exists())
            self.assertEqual(dict(install.files(dest)), install.package(dest.name))

    def test_unknown_local_content_blocks_upgrade(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            install.install(base, "codex", False)
            extra = base/".agents/skills"/install.NAMES[-1]/"custom.txt"
            extra.write_text("local")
            with self.assertRaises(ValueError):
                install.install(base, "both", False, upgrade=True)
            self.assertEqual(extra.read_text(), "local")
            self.assertFalse((base/".claude").exists())


@unittest.skipUnless(find_spec("PIL"), "Pillow required")
class Evidence(unittest.TestCase):
    def setUp(self):
        from PIL import Image
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.take = self.root/"test"
        self.take.mkdir()
        (self.take/"input.txt").write_text("evidence")
        (self.take/"test.luau").write_text("-- test only")
        for i in range(2):
            Image.new("RGB", (16,16), (255*i,255*i,255*i)).save(self.take/f"{i}.png")
        self.steps = [
            {k: k for k in "name fantasy theme emotion silhouette core body edge signature structure".split()},
            dict(art="0.png", sheetUnavailable="test only"),
            dict(layers="input.txt"),
            dict(timeline="input.txt", anticipation=.6, impact=.2, fps=60, impactFrames=2),
            dict(choices="input.txt", visualReview="checked", boards="covered"),
            dict(code="test.luau", clock="checked"),
            dict(capture="1.png", comparison="input.txt", differences="test", corrections="test", matched=True),
            dict(performance="input.txt", mobileEvidence="input.txt", mobileDevice="test",
                 clockTest="test", budgetCheck="test", historyReview="test", mobilePassed=True,
                 clockPassed=True, unique=True, finalMatch=True, distinct=["one", "two", "three"]),
        ]
        self.steps[0].update(editable=False, hasImpact=True, tracks=["abilities"])
        for i, r in enumerate(self.steps, 1):
            r["step"] = i

    def check(self, n=8):
        (self.take/"production.json").write_text(json.dumps({"steps":self.steps}))
        return review.inspect_record(self.take, n)

    def test_evidence_order_and_impact_bounds(self):
        self.assertEqual(self.check(), "name")
        self.steps[2]["step"] = 7
        with self.assertRaises(ValueError):
            self.check()
        self.steps[2]["step"] = 3
        for key, bad in [("anticipation", .59), ("anticipation", .81), ("impactFrames", 0),
                         ("impactFrames", 4), ("fps", 8), ("impact", float("nan"))]:
            with self.subTest(key=key, value=bad):
                with patch.dict(self.steps[3], {key:bad}), self.assertRaises(ValueError):
                    self.check(4)

    def test_repetition_even_with_different_name(self):
        other = self.root/"previous"
        other.mkdir()
        data = dict(self.steps[0], name="previous", signature="other", structure=" STRÚCTURE!")
        (other/"production.json").write_text(json.dumps({"steps":[data]}))
        with self.assertRaisesRegex(ValueError, "Repeated structure"):
            self.check(1)
        data.update(structure="unique", signature="SIGnature")
        (other/"production.json").write_text(json.dumps({"steps":[data]}))
        with self.assertRaisesRegex(ValueError, "Repeated signature"):
            self.check()

    def test_missing_art_mobile_and_plugin(self):
        with patch.dict(self.steps[0], {"hasImpact": False}), self.assertRaises(ValueError):
            self.check(1)
        with patch.dict(self.steps[4], {"boards": ""}), self.assertRaises(ValueError):
            self.check(5)
        with patch.dict(self.steps[1], {"art": "missing.png"}), self.assertRaises(FileNotFoundError):
            self.check(2)
        with patch.dict(self.steps[6], {"capture":"0.png"}), self.assertRaises(ValueError):
            self.check(7)
        with patch.dict(self.steps[7], {"mobilePassed":False}), self.assertRaises(ValueError):
            self.check()
        self.steps[0]["editable"] = True
        with self.assertRaises(KeyError):
            self.check()
        self.steps[-1].update(pluginVersion="test",pluginReopened=True,pluginEvidence="input.txt")
        self.assertEqual(self.check(), "name")

    def test_key_art_vs_still_without_ffmpeg(self):
        compare = ROOT / "skills/_shared/scripts/compare.py"
        subprocess.run([sys.executable, "-B", str(compare), "0.png", "1.png", "--out", "compare",
                        "--ffmpeg", "absent"], cwd=self.take, check=True, capture_output=True)
        beat = json.loads((self.take/"compare/metrics.json").read_text())["beats"][0]
        self.assertEqual(beat["delta_pp"]["luma"], 100)
        self.assertIsNone(beat["offset_ms"])
        self.assertIsNone(beat["take"]["change"])
