"""Compare key art, stills or video at matched instants. FFmpeg is only needed for video."""
import argparse
import io
import json
import math
from pathlib import Path
import shutil
import subprocess
from PIL import Image, ImageChops, ImageDraw, ImageStat


def rect(value):
    try:
        x, y, w, h = map(float, value.split(","))
        if x >= 0 and y >= 0 and w > 0 and h > 0 and x+w <= 1 and y+h <= 1:
            return x, y, w, h
    except ValueError:
        pass
    raise argparse.ArgumentTypeError("Invalid crop. Use x,y,width,height as fractions in [0,1]")


def cue(value):
    try:
        name, times = value.split("=", 1)
        ref, take = map(float, times.split(","))
        if name.strip() and all(math.isfinite(t) and t >= 0 for t in (ref, take)):
            return name.strip(), ref, take
    except ValueError:
        pass
    raise argparse.ArgumentTypeError("Use name=refSeconds,takeSeconds")


def video_frame(ffmpeg, path, t):
    output = subprocess.run(
        [ffmpeg, "-nostdin", "-v", "error", "-ss", f"{t:.6f}", "-i", str(path.resolve()),
         "-map", "0:v:0", "-frames:v", "1", "-f", "image2pipe", "-vcodec", "png", "-"],
        capture_output=True, timeout=45)
    if output.returncode or not output.stdout:
        detail = output.stderr.decode(errors="replace")[:350]
        raise ValueError(f"No frame in {path.name} at {t:.3f} s. Check duration and codec. {detail}")
    return Image.open(io.BytesIO(output.stdout))


def still(path):
    return path.suffix.lower() in {".png", ".jpeg", ".jpg", ".webp", ".bmp"}


def frame(ffmpeg, path, t, crop):
    with (Image.open(path) if still(path) else video_frame(ffmpeg, path, t)) as src:
        if getattr(src, "is_animated", False):
            raise ValueError("Use still key art or decode the animation as a video")
        x, y, w, h = crop
        bounds = (round(x*src.width), round(y*src.height),
                  round((x+w)*src.width), round((y+h)*src.height))
        rgb = src.crop(bounds).convert("RGB")
        if min(rgb.size) < 2:
            raise ValueError("Crop is too small")
        rgb.thumbnail((480, 360), Image.Resampling.LANCZOS)
        return rgb


def measure(im, prev=None):
    n = im.width * im.height
    y = im.convert("L", (.2126, .7152, .0722, 0))
    r, g, b = im.split()
    floor = ImageChops.darker(ImageChops.darker(r, g), b)
    _, s, v = im.convert("HSV").split()
    mask = v.point(lambda x: 255 if x >= 51 else 0)
    saturation = ImageStat.Stat(s, mask).mean[0] / 2.55 if mask.getbbox() else None
    motion = None
    if prev is not None:
        if prev.size != im.size:
            raise ValueError("Frame dimensions changed during sampling")
        diff = ImageChops.difference(y, prev.convert("L", (.2126, .7152, .0722, 0)))
        motion = ImageStat.Stat(diff).mean[0] / 2.55
    metrics = dict(luma=ImageStat.Stat(y).mean[0]/2.55, dark=sum(y.histogram()[:52])*100/n,
                   white=sum(floor.histogram()[245:])*100/n,
                   saturation=saturation, change=motion)
    return {k: round(v, 3) if v is not None else None for k, v in metrics.items()}


def compare(args, exe):
    files = [args.reference, args.take]
    crops = [args.ref_crop, args.take_crop]
    data = {"files": [p.name for p in files], "crops": crops,
            "interval_s": args.interval, "beats": []}
    sheet = Image.new("RGB", (1024, 472 * len(args.beat)), "#10131a")
    draw = ImageDraw.Draw(sheet)
    for row, (label, t1, t2) in enumerate(args.beat):
        y = 472 * row
        item = {"beat": label, "offset_ms": None if any(map(still, files)) else round((t2-t1)*1000, 3)}
        name = label.encode("latin1", "replace").decode("latin1")[:48]
        draw.text((16, y+10), f"{row+1:02}  {name}", fill="#81e7d6")
        for j, (key, t) in enumerate([("reference", t1), ("take", t2)]):
            im = frame(exe, files[j], t, crops[j])
            prev = None
            if not still(files[j]) and t >= args.interval:
                prev = frame(exe, files[j], t-args.interval, crops[j])
            m = measure(im, prev)
            item[key] = {"t_s": None if still(files[j]) else t, **m}
            x = 512*j + 16
            stamp = "still" if still(files[j]) else f"{t:.3f} s"
            draw.text((x, y+33), f"{key.upper()}   {stamp}", fill="white")
            sheet.paste(im, (x+(480-im.width)//2, y+54+(360-im.height)//2))
            stats = "   ".join(k+" "+(f"{v:.1f}%" if v is not None else "--")
                               for k, v in m.items())
            draw.text((x, y+427), stats, fill="#d1d6df")
        item["delta_pp"] = {k: round(item["take"][k] - item["reference"][k], 3)
                            if None not in (item["take"][k], item["reference"][k]) else None
                            for k in m}
        data["beats"].append(item)
    args.out.mkdir(parents=True, exist_ok=True)
    sheet.save(args.out / "comparison.png")
    (args.out / "metrics.json").write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("reference", type=Path)
    p.add_argument("take", type=Path)
    p.add_argument("--beat", action="append", type=cue, metavar="name=ref,take")
    p.add_argument("--ref-crop", type=rect, default="0,0,1,1")
    p.add_argument("--take-crop", type=rect, default="0,0,1,1")
    p.add_argument("--interval", type=float, default=0.08, help="Seconds back for motion sampling")
    p.add_argument("--out", type=Path, required=True)
    p.add_argument("--ffmpeg", default="ffmpeg")
    a = p.parse_args()
    ff = shutil.which(a.ffmpeg)
    if not ff and a.ffmpeg == "ffmpeg":
        ff = shutil.which(str(Path.home()/".watch-skill"/"bin"/"ffmpeg.exe"))
    if still(a.reference) and still(a.take):
        a.beat = a.beat or [("comparison", 0, 0)]
    elif not ff:
        p.error("Specify the executable path with --ffmpeg")
    if not a.beat:
        p.error("Specify --beat name=refSeconds,takeSeconds for video")
    if not all(path.is_file() for path in (a.reference, a.take)):
        p.error("Two local media files are required")
    if not 0 < a.interval < math.inf or len(a.beat) > 24:
        p.error("Use a positive interval and up to 24 beats per sheet")
    if any((a.out / name).exists() for name in ("comparison.png", "metrics.json")):
        p.error("Use a fresh output folder to preserve the previous take")
    try:
        compare(a, ff)
    except (ValueError, OSError, subprocess.TimeoutExpired) as e:
        p.error(str(e))
    print(a.out / "comparison.png")
    print(a.out / "metrics.json")


if __name__ == "__main__":
    main()
