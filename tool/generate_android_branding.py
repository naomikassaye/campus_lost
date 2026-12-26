from pathlib import Path
from shutil import copyfile
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
BRANDING = ROOT / "assets" / "branding"
RES = ROOT / "android" / "app" / "src" / "main" / "res"

sizes = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

for density, size in sizes.items():
    folder = f"mipmap-{density}"
    source = BRANDING / "exports" / "android" / folder / "ic_launcher.png"
    target = RES / folder / "ic_launcher.png"

    with Image.open(source) as image:
        assert image.size == (size, size)

    target.parent.mkdir(parents=True, exist_ok=True)
    copyfile(source, target)
    print(f"Installed {density} launcher: {size} x {size}")

with Image.open(BRANDING / "source" / "campuslost_icon_master.png") as image:
    master = image.convert("RGBA")

assert master.size == (1024, 1024)
# Remove the opaque cream corners from the native splash logo.
# Preserve the original rounded mint background and artwork.
scale = 4

mask = Image.new("L", (1024 * scale, 1024 * scale), 0)
draw = ImageDraw.Draw(mask)

draw.rounded_rectangle(
    (8 * scale, 8 * scale, 1016 * scale, 1016 * scale),
    radius=int(1024 * 0.22 * scale),
    fill=255,
)

master.putalpha(
    mask.resize(master.size, Image.Resampling.LANCZOS)
)

native = RES / "drawable-xxxhdpi"
native.mkdir(parents=True, exist_ok=True)

logo = master.resize((512, 512), Image.Resampling.LANCZOS)
logo.save(native / "campuslost_splash_logo.png")

splash = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
splash.paste(logo, (320, 320))
splash.save(native / "campuslost_splash_icon.png")

print("Native Android branding resources generated.")
