import contextlib
import io
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import install

try:
    from PIL import Image
except ImportError:
    Image = None


class Packaging(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        out = contextlib.redirect_stdout(io.StringIO())
        out.__enter__()
        self.addCleanup(out.__exit__, None, None, None)

    def test_installed_resources_and_idempotence(self):
        install.install(self.base, "both", True)
        self.assertEqual(list(self.base.iterdir()), [])
        install.install(self.base, "both", False)
        files = list(self.base.glob("*/skills/roblox-*/SKILL.md"))
        self.assertEqual(len(files), 8)
        for entry in files:
            folder = entry.parent
            self.assertIn("name: "+folder.name+"\n", entry.read_text(encoding="utf-8"))
            self.assertTrue((folder / "shared/scripts/compare.py").is_file())
            self.assertTrue((folder / "agents/openai.yaml").is_file())
            for doc in folder.rglob("*.md"):
                for link in re.findall(r"\]\(([^)]+)\)", doc.read_text(encoding="utf-8")):
                    if link.startswith("https://"):
                        continue
                    dest = (doc.parent / link).resolve()
                    self.assertTrue(dest.is_relative_to(folder.resolve()) and dest.is_file(), link)
        before = [p.stat().st_mtime_ns for p in files]
        install.install(self.base, "both", False)
        self.assertEqual(before, [p.stat().st_mtime_ns for p in files])

    def test_conflict_preserves_user_files_and_blocks_partial_install(self):
        install.install(self.base, "claude", False)
        entry = self.base / ".claude/skills/roblox-vfx-cutscenes/SKILL.md"
        entry.write_text("custom", encoding="utf-8")
        with self.assertRaises(ValueError):
            install.install(self.base, "both", False)
        self.assertEqual(entry.read_text(encoding="utf-8"), "custom")
        self.assertFalse((self.base / ".agents").exists())


@unittest.skipUnless(Image and shutil.which("ffmpeg"), "Pillow and FFmpeg required for media tests")
class Media(unittest.TestCase):
    def test_comparison(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = Path(tmp)
            for i, color in enumerate(["black", "white", "red"]):
                im = Image.new("RGB", (100, 60), "black")
                im.paste(color, (0, 0, 50, 60))
                im.save(d / f"{i}.png")
            subprocess.run(["ffmpeg", "-loglevel", "error", "-framerate", "10", "-i",
                            str(d / "%d.png"), "-c:v", "png", str(d / "test.mkv")], check=True)
            script = ROOT / "skills/_shared/scripts/compare.py"
            args = [sys.executable, str(script), "test.mkv", "test.mkv",
                    "--ref-crop", "0,0,0.5,1", "--take-crop", "0,0,0.5,1",
                    "--beat", "hit=0,0.1", "--beat", "end=0.2,0.2", "--interval", "0.1", "--out", "pass"]
            subprocess.run(args, cwd=d, capture_output=True, check=True)
            hit, end = json.loads((d / "pass/metrics.json").read_text(encoding="utf-8"))["beats"]
            self.assertEqual(hit["reference"]["dark"], 100)
            self.assertIsNone(hit["reference"]["saturation"])
            self.assertEqual(hit["take"]["white"], 100)
            self.assertEqual(hit["take"]["change"], 100)
            self.assertEqual(hit["offset_ms"], 100)
            self.assertEqual(end["take"]["saturation"], 100)
            self.assertEqual(set(end["delta_pp"].values()), {0})
            with Image.open(d / "pass/comparison.png") as sheet:
                sheet.verify()
            mixed = list(args)
            mixed[2] = "0.png"
            mixed[-1] = "mixed"
            subprocess.run(mixed, cwd=d, capture_output=True, check=True)
            beat = json.loads((d / "mixed/metrics.json").read_text(encoding="utf-8"))["beats"][0]
            self.assertIsNone(beat["reference"]["change"])
            self.assertIsNone(beat["offset_ms"])
            self.assertEqual(beat["take"]["change"], 100)
            self.assertEqual(beat["delta_pp"]["luma"], 100)
            self.assertNotEqual(subprocess.run(args, cwd=d, capture_output=True).returncode, 0)
            args[args.index("hit=0,0.1")] = "bad=5,0"
            args[-1] = "invalid"
            self.assertNotEqual(subprocess.run(args, cwd=d, capture_output=True).returncode, 0)
            self.assertFalse((d / "invalid/metrics.json").exists())
