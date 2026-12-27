from io import BytesIO
from pathlib import Path
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFont
import resvg_py

ROOT = Path(__file__).resolve().parent / "assets" / "branding"
SOURCE = ROOT / "source"
EXPORTS = ROOT / "exports"
ANDROID = EXPORTS / "android"

for folder in [SOURCE, EXPORTS, ANDROID]:
    folder.mkdir(parents=True, exist_ok=True)

TEAL = "#00695C"
DARK = "#004D40"
MINT = "#80CBC4"
PALE = "#E0F2EF"
CREAM = "#FAF9F2"

RESAMPLE = Image.Resampling.LANCZOS
SVG = SOURCE / "campuslost_icon.svg"

SIZES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}


def render_svg(svg_text):
    png = resvg_py.svg_to_bytes(
        svg_string=svg_text,
        width=4096,
        height=4096,
    )

    with Image.open(BytesIO(png)) as image:
        return image.convert("RGBA")


def verify_icon(image, size):
    assert image.size == (size, size)
    assert image.mode == "RGBA"

    for corner in [
        (0, 0),
        (size - 1, 0),
        (0, size - 1),
        (size - 1, size - 1),
    ]:
        assert image.getpixel(corner)[3] == 0

    colors = set(image.get_flattened_data())

    assert (0, 105, 92, 255) in colors
    assert (255, 255, 255, 255) in colors


# Render the master directly from the editable SVG.
svg_text = SVG.read_text(encoding="utf-8-sig")

master = render_svg(svg_text).resize(
    (1024, 1024),
    RESAMPLE,
)

verify_icon(master, 1024)
master.save(SOURCE / "campuslost_icon_master.png")

print("Verified transparent 1024 x 1024 master icon.")


# Legacy Android launcher icons.
for folder, size in SIZES.items():
    target = ANDROID / folder
    target.mkdir(parents=True, exist_ok=True)

    icon = master.resize((size, size), RESAMPLE)
    verify_icon(icon, size)

    icon.save(target / "ic_launcher.png")

    print(f"Verified transparent launcher: {folder}")


# Adaptive icon foreground.
# Remove only the background tile from the same SVG.
ET.register_namespace("", "http://www.w3.org/2000/svg")

svg_root = ET.fromstring(svg_text)

for child in list(svg_root):
    if child.get("id") == "tile":
        svg_root.remove(child)
        break
else:
    raise ValueError("Background tile not found in SVG.")

mark_svg = ET.tostring(svg_root, encoding="unicode")

mark = render_svg(mark_svg)
bounds = mark.getbbox()

assert bounds is not None

mark = mark.crop(bounds)
mark.thumbnail((224, 224), RESAMPLE)

# 108 dp at xxxhdpi = 432 pixels.
foreground = Image.new(
    "RGBA", (432, 432), (0, 0, 0, 0)
)

foreground.paste(
    mark,
    (
        (432 - mark.width) // 2,
        (432 - mark.height) // 2,
    ),
)

foreground.save(
    ANDROID / "adaptive_foreground.png"
)

bounds = foreground.getbbox()

assert bounds is not None
assert bounds[0] >= 84
assert bounds[1] >= 84
assert bounds[2] <= 348
assert bounds[3] <= 348

print("Verified adaptive foreground safe zone.")


# Full splash artwork.
W, H = 1080, 1920

splash = Image.new("RGB", (W, H), CREAM)
draw = ImageDraw.Draw(splash)

draw.ellipse((700, -150, 1250, 400), fill=PALE)
draw.ellipse((-250, 1500, 400, 2100), fill=PALE)

logo = master.resize((520, 520), RESAMPLE)

splash.paste(logo, (280, 350), logo)

font = ImageFont.truetype(
    "C:/Windows/Fonts/arialbd.ttf", 100
)

title = "CampusLost"
bbox = draw.textbbox((0, 0), title, font=font)

draw.text(
    ((W - (bbox[2] - bbox[0])) / 2, 1000),
    title,
    font=font,
    fill=DARK,
)

tag_font = ImageFont.truetype(
    "C:/Windows/Fonts/arial.ttf", 48
)

tagline = "Find it. Return it."
bbox = draw.textbbox((0, 0), tagline, font=tag_font)

draw.text(
    ((W - (bbox[2] - bbox[0])) / 2, 1140),
    tagline,
    font=tag_font,
    fill=TEAL,
)

draw.rounded_rectangle(
    (390, 1250, 690, 1264),
    radius=7,
    fill=MINT,
)

splash.save(EXPORTS / "campuslost_splash.png")


# Verify splash composition.
expected_logo = Image.new("RGB", (520, 520), CREAM)
expected_logo.paste(logo, (0, 0), logo)

assert splash.size == (1080, 1920)

assert (
    splash.crop((280, 350, 800, 870)).tobytes()
    == expected_logo.tobytes()
)

print("Verified splash artwork.")
print("All CampusLost branding assets generated successfully.")