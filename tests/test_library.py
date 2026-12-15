"""Offline tests for the library and the two asset-owning skills."""
from pathlib import Path
import subprocess
import sys
import tempfile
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
        self.assertEqual([k for k, _ in library.select(rows, "meshes/whirl")], ["101", "303"])
        self.assertEqual(list(library.select(rows, "Meshes/Unknown")), [])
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

    def test_live_scout_tracks_changes_without_rebuilding(self):
        fire = self.write("Textures/Fire", b"1\n2")
        smoke = self.write("Textures/Smoke", b"1\n3")
        library.build(self.root, self.catalog, clean=True)
        fire.write_bytes(b"1\n4\n4")
        before = {p: p.read_bytes() for p in (fire, smoke, self.catalog)}
        rows, _, _ = library.live_index(self.root, self.catalog)
        self.assertEqual(set(rows), {"1", "3", "4"})
        self.assertIn("Textures/Smoke", rows["1"])
        self.assertEqual(before, {p: p.read_bytes() for p in before})

    def test_direct_alias_wins_and_skip_applies_to_every_family(self):
        entries = {"1": ["Textures/Smoke", "Textures/Fire"], "2": ["Flipbooks/Fire"],
                   "3": ["Meshes/Whirl"], "4": ["Textures/Smoke"]}
        rows, left, missing = library.scout(entries, ["fire", "Mist"], ["Smoke", "Whirl"])
        self.assertEqual(missing, ["Mist"])
        self.assertEqual(left, 0)
        self.assertCountEqual(rows, [("direct", "Textures/Fire", "1"), ("direct", "Flipbooks/Fire", "2"),
                                     ("alternative", "Meshes/Whirl", "3"), ("alternative", "Textures/Smoke", "4")])
        retry, _, _ = library.scout(entries, ["Smoke"], ["all"], skip=["rbxassetid://001", "3"])
        self.assertCountEqual([key for _, _, key in retry], ["2", "4"])
        self.assertEqual(library.scout(entries, ["Meshes/Whirl"], skip=["3"]), ([], 0, []))
        with self.assertRaises(ValueError):
            library.scout(entries, ["Smoke"], page=0)

    def test_every_catalog_id_is_reachable_exactly_once(self):
        entries = library.read_catalog(library.DEFAULT)
        found = []
        for page in range(1, len(entries)+2):
            args = dict(goal="quiet orbit", page=page, per_tag=4)
            batch = library.scout(entries, ["Swirl"], ["all"], **args)
            self.assertEqual(batch, library.scout(entries, ["Swirl"], ["all"], **args))
            rows, remaining, missing = batch
            self.assertFalse(missing)
            found.extend(key for _, _, key in rows)
            self.assertEqual(len(found) + remaining, len(entries))
            if not remaining:
                break
        self.assertCountEqual(found, list(entries))

    def test_scout_cli_live_and_packaged(self):
        self.write("Flipbooks/Cloud", b"123")
        self.write("Meshes/Coil", b"456")
        cli = [sys.executable, "-B", str(ROOT / "skills/_vfx/scripts/library.py")]
        live = [*cli, "--library", str(self.root)]
        output = subprocess.check_output([*live, "scout", "Cloud", "--also", "Coil"], text=True)
        self.assertIn("direct\tFlipbooks/Cloud\trbxassetid://123", output)
        self.assertIn("alternative\tMeshes/Coil\trbxassetid://456", output)
        self.assertIn("no preview", output)
        self.assertFalse(self.catalog.exists())
        empty = subprocess.check_output([*live, "scout", "all", "--page", "2"], text=True)
        self.assertIn("Exhausted", empty)
        fallback = subprocess.check_output([*cli, "scout", "all", "--per-tag", "1"], text=True)
        for family in ("Flipbooks", "Meshes", "Textures"):
            self.assertIn(f"direct\t{family}/", fallback)

    @unittest.skipUnless(find_spec("PIL"), "Pillow required for review sheets")
    def test_local_sheet_handles_missing_previews_and_refuses_overwrite(self):
        from PIL import Image
        png = self.root / "png"
        png.mkdir()
        Image.new("RGBA", (8, 8), "red").save(png / "1.png")
        (png / "2.png").write_bytes(b"invalid")
        rows = [("direct", "Flipbooks/Fog", str(i)) for i in (1, 2, 3)]
        path = self.root / "sheet.png"
        library.sheet(rows, self.root, path)
        with Image.open(path) as board:
            self.assertEqual(board.getpixel((98, 89)), (255, 0, 0))
        with self.assertRaises(FileExistsError):
            library.sheet(rows, self.root, path)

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
                self.assertIn(Path("vfx/layers.md"), refs)
                self.assertIn(Path("vfx/hybrids.md"), refs)
                self.assertIn(Path("vfx/assets/AnimeImpact.luau"), refs)
                template = "FireVortex" if name.endswith("abilities") else "Orbit"
                self.assertIn(Path(f"assets/{template}.luau"), content)
            else:
                self.assertFalse(refs)
                self.assertNotIn(Path("shared/catalog.csv"), content)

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
