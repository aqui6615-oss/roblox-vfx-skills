"""Offline tests for the library and the two asset-owning skills."""
from pathlib import Path
import subprocess
import sys
import tempfile
import json
import unittest
from importlib.util import find_spec

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "skills/_vfx/scripts"))
import install
import library
from image_receipt import receipt


class Library(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.catalog = self.root / "catalog.csv"

    def write(self, tag, data):
        path = self.root / tag / "IDs.txt"
        path.parent.mkdir(parents=True)
        path.write_bytes(data)
        return path

    def test_global_dedup_aliases_and_refresh(self):
        a = self.write("Meshes/Shock", b"rbxassetid://101\r\n202\r\n101")
        b = self.write("Meshes/Whirl", b"101\r\n303")
        c = self.write("Meshes/Tornadoes", b"# Tornados\r\n404")
        d = self.write("Textures/Ground", b"\xef\xbb\xbf505\n505\n")
        self.assertEqual(library.build(self.root, self.catalog), (8, 5, 3))
        self.assertEqual(b.read_bytes(), b"101\r\n303")
        before = self.catalog.read_bytes()
        library.build(self.root, self.catalog, clean=True)
        self.assertEqual(a.read_bytes(), b"rbxassetid://101\r\n202")
        self.assertEqual(b.read_bytes(), b"303")
        self.assertEqual(c.read_bytes(), b"# Tornados\r\n404")
        self.assertEqual(d.read_bytes(), b"\xef\xbb\xbf505\n")
        self.assertEqual(library.build(self.root, self.catalog, clean=True), (5, 5, 0))
        self.assertEqual(self.catalog.read_bytes(), before)
        rows = library.read_catalog(self.catalog)
        self.assertEqual(rows["101"], ["Meshes/Shock", "Meshes/Whirl"])
        self.assertEqual(rows["303"], ["Meshes/Whirl"])
        b.parent.rename(self.root / "Meshes/Spiral")
        library.build(self.root, self.catalog)
        self.assertEqual(library.read_catalog(self.catalog)["101"], ["Meshes/Shock"])

    def test_invalid_line_blocks_source_changes(self):
        a = self.write("Meshes/Shock", b"123\n123")
        self.write("Textures/Beams", b"bad 404")
        with self.assertRaises(ValueError):
            library.build(self.root, self.catalog, clean=True)
        self.assertEqual(a.read_bytes(), b"123\n123")
        self.assertFalse(self.catalog.exists())

    def test_live_inventory_tracks_changes_without_rebuilding(self):
        fire = self.write("Textures/Fire", b"1\n2")
        smoke = self.write("Textures/Smoke", b"1\n3")
        library.build(self.root, self.catalog, clean=True)
        fire.write_bytes(b"1\n4\n4")
        before = {p: p.read_bytes() for p in (fire, smoke, self.catalog)}
        rows, _, _ = library.live_index(self.root, self.catalog)
        self.assertEqual(set(rows), {"1", "3", "4"})
        self.assertIn("Textures/Smoke", rows["1"])
        self.assertEqual(before, {p: p.read_bytes() for p in before})

    def test_cli_lists_and_lookup(self):
        self.write("Images/A", b"123")
        self.write("Meshes/B", b"456")
        cli = [sys.executable, "-B", str(ROOT / "skills/_vfx/scripts/library.py"), "--library", str(self.root)]
        self.assertIn("2 unique IDs", subprocess.check_output([*cli, "list"], text=True))
        self.assertIn("Images/A", subprocess.check_output([*cli, "lookup", "123"], text=True))
        out = self.root / "review"
        self.assertNotEqual(subprocess.run([*cli, "gallery", "--out", str(out)], capture_output=True).returncode, 0)
        self.assertFalse(out.exists())
        self.assertFalse(self.catalog.exists())

    @unittest.skipUnless(find_spec("PIL"), "Pillow required")
    def test_gallery_coverage_and_order_independent_of_metadata(self):
        from PIL import Image
        png = self.root / "png"
        png.mkdir()
        entries = {str(n): ["Z/last" if n%2 else "A/first"] for n in range(1, 42)}
        for i in range(1, 40):
            Image.new("RGBA", (4, 4), (255, 0, 0, 255)).save(png/f"{i}.png")
        (png/"40.png").write_bytes(b"bad")
        out = self.root/"sheets"
        items = library.gallery(entries, self.root, out)
        self.assertEqual(items, json.loads((out/"review.json").read_text()))
        self.assertEqual([int(i["id"]) for i in items], list(range(1,42)))
        self.assertEqual(sum(i["readable"] for i in items), 39)
        self.assertEqual(len(set(i["board"] for i in items)), 2)
        self.assertEqual(items[36]["tile"], 1)
        with Image.open(out/items[0]["board"]) as im:
            self.assertEqual(im.getpixel((100, 100)), (255, 0, 0))
        other = {k: ["different"] for k in reversed(entries)}
        self.assertEqual(items, library.gallery(other, self.root, self.root/"second"))
        with self.assertRaises(FileExistsError):
            library.gallery(entries, self.root, out)
        choices = library.gallery(entries, self.root, self.root/"picked", ["9","01","9"])
        self.assertEqual([c["id"] for c in choices], ["1","9"])
        with self.assertRaises(ValueError):
            library.gallery(entries, self.root, self.root/"none", ["40","41"])
        self.assertFalse((self.root/"none").exists())

    def test_restored_lists_rebuild_original_catalog(self):
        target = self.root / "lists"
        command = [sys.executable, "-B", str(ROOT / "tools/restore_library_ids.py"), "--out", str(target)]
        subprocess.run(command, check=True, capture_output=True)
        library.build(target, self.catalog, clean=True)
        self.assertEqual(self.catalog.read_text(encoding="utf-8"), library.DEFAULT.read_text(encoding="utf-8"))
        before = {p: p.read_bytes() for p in target.rglob("IDs.txt")}
        self.assertTrue(before)
        self.assertNotEqual(subprocess.run(command, capture_output=True).returncode, 0)
        self.assertEqual(before, {p: p.read_bytes() for p in target.rglob("IDs.txt")})
        total, unique, changed = library.build(target, self.catalog)
        self.assertEqual((total, changed), (unique, 0))
        self.assertEqual(library.read_catalog(self.catalog), library.read_catalog(library.DEFAULT))

    def test_catalog_routing(self):
        rows = library.read_catalog(library.DEFAULT)
        self.assertTrue(rows)
        for key, tags in rows.items():
            self.assertEqual(key, library.normalize(key))
            self.assertEqual(len(tags), len(set(tags)))
        for name in install.NAMES:
            content = install.package(name)
            refs = {p for p in content if p.parts[0] == "vfx"}
            if name in ("roblox-vfx-abilities", "roblox-vfx-auras"):
                self.assertEqual(content[Path("vfx/catalog.csv")], library.DEFAULT.read_bytes())
                self.assertIn(Path("vfx/scripts/image_receipt.py"), refs)
                self.assertIn(Path("vfx/assets/CheckAsset.luau"), refs)
                self.assertIn(Path("vfx/selection.md"), refs)
                self.assertEqual({f.name for f in refs if f.suffix == ".luau"}, {"CheckAsset.luau"})
            else:
                self.assertFalse(refs)
                self.assertNotIn(Path("shared/catalog.csv"), content)
            self.assertEqual({p.stem for p in content if p.suffix == ".luau" and p not in refs},
                             {"Scope", "Clock", "Curves", "Pool", "LOD", "Rig", "Framing",
                              "EclipseInspect", "EditableProject"})

    def test_receipt_is_scoped_to_creator_and_bytes(self):
        image = self.root / "new-art.png"
        image.write_bytes(b"test content")
        args = self.root / "private", "group-42", image
        self.assertEqual(receipt(*args)["state"], "unknown")
        self.assertFalse(args[0].exists())
        with self.assertRaises(ValueError):
            receipt(*args, reserve="third-party")
        with self.assertRaises(ValueError):
            receipt(*args, verified="123")
        self.assertEqual(receipt(*args, reserve="ai")["state"], "reserved")
        with self.assertRaises(FileExistsError):
            receipt(*args, reserve="ai")
        self.assertEqual(receipt(*args, operation="operations/abc-42")["state"], "pending")
        self.assertEqual(receipt(*args, verified="123")["uri"], "rbxassetid://123")
        with self.assertRaises(FileExistsError):
            receipt(*args, verified="987")
        self.assertEqual(receipt(args[0], "user-42", image)["state"], "unknown")
        copy = self.root / "renamed.png"
        copy.write_bytes(image.read_bytes())
        self.assertEqual(receipt(args[0], args[1], copy)["state"], "ready")
        image.write_bytes(b"new content")
        self.assertEqual(receipt(*args)["state"], "unknown")
