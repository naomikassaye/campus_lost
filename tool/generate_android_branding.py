from pathlib import Path
from shutil import copyfile

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
BRANDING = ROOT / "assets" / "branding"
RES = ROOT / "android" / "app" / "src" / "main" / "res"

SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

RESAMPLE = Image.Resampling.LANCZOS

for density, size in SIZES.items():
    folder = f"mipmap-{density}"
    source = BRANDING / "exports" / "android" / folder / "ic_launcher.png"
    target = RES / folder / "ic_launcher.png"

    with Image.open(source) as image:
        assert image.size == (size, size)
        assert image.mode == "RGBA"
        assert image.getpixel((0, 0))[3] == 0

    target.parent.mkdir(parents=True, exist_ok=True)
    copyfile(source, target)

    print(f"Installed transparent launcher: {density}")

with Image.open(
    BRANDING / "source" / "campuslost_icon_master.png"
) as image:
    master = image.convert("RGBA")

assert master.size == (1024, 1024)
assert master.getpixel((0, 0))[3] == 0

native = RES / "drawable-xxxhdpi"
native.mkdir(parents=True, exist_ok=True)

logo = master.resize((512, 512), RESAMPLE)
logo.save(native / "campuslost_splash_logo.png")

splash = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
splash.paste(logo, (320, 320))
splash.save(native / "campuslost_splash_icon.png")

foreground = BRANDING / "exports" / "android" / "adaptive_foreground.png"

with Image.open(foreground) as image:
    assert image.size == (432, 432)
    assert image.mode == "RGBA"

copyfile(
    foreground,
    native / "campuslost_adaptive_foreground.png",
)

adaptive = RES / "mipmap-anydpi-v26"
adaptive.mkdir(parents=True, exist_ok=True)

(adaptive / "ic_launcher.xml").write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/campuslost_launcher_background" />
    <foreground android:drawable="@drawable/campuslost_adaptive_foreground" />
</adaptive-icon>
""",
    encoding="utf-8",
)

(RES / "values" / "branding_launcher.xml").write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="campuslost_launcher_background">#E0F2EF</color>
</resources>
""",
    encoding="utf-8",
)

print("Installed Android 8+ adaptive launcher icon.")
print("Native Android branding resources generated.")
