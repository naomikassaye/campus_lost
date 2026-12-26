from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent / "assets" / "branding"

CREAM = "#FAF9F2"
DARK = "#004D40"
TEAL = "#00695C"
PALE = "#E0F2EF"

canvas = Image.new("RGB", (1600, 1100), CREAM)
draw = ImageDraw.Draw(canvas)

heading = ImageFont.truetype(
    "C:/Windows/Fonts/arialbd.ttf", 32
)

label = ImageFont.truetype(
    "C:/Windows/Fonts/arial.ttf", 20
)

small = ImageFont.truetype(
    "C:/Windows/Fonts/arial.ttf", 16
)

master = Image.open(
    ROOT / "source/campuslost_icon_master.png"
).convert("RGBA")

draw.text(
    (60, 35),
    "CAMPUSLOST BRANDING PREVIEW",
    font=heading,
    fill=DARK,
)


# Master icon on a contrasting background.
draw.rounded_rectangle(
    (60, 120, 400, 460),
    radius=20,
    fill=DARK,
)

icon = master.resize(
    (300, 300), Image.Resampling.LANCZOS
)

canvas.paste(icon, (80, 140), icon)

draw.text(
    (60, 480),
    "Transparent master icon",
    font=label,
    fill=DARK,
)


# Simulated circular adaptive launcher mask.
foreground = Image.open(
    ROOT / "exports/android/adaptive_foreground.png"
).convert("RGBA")

adaptive = Image.new("RGBA", (432, 432), PALE)
adaptive.alpha_composite(foreground)

adaptive = adaptive.crop((72, 72, 360, 360))

mask = Image.new("L", (288, 288), 0)
ImageDraw.Draw(mask).ellipse(
    (0, 0, 287, 287), fill=255
)

canvas.paste(adaptive, (450, 145), mask)

draw.text(
    (450, 480),
    "Adaptive icon preview",
    font=label,
    fill=DARK,
)


# Light and dark native splash previews.
for x, background, name in [
    (790, CREAM, "Light splash"),
    (1050, DARK, "Dark splash"),
]:
    draw.rounded_rectangle(
        (x, 120, x + 220, 590),
        radius=15,
        fill=background,
        outline=TEAL,
        width=2,
    )

    logo = master.resize(
        (100, 100), Image.Resampling.LANCZOS
    )

    canvas.paste(
        logo, (x + 60, 305), logo
    )

    draw.text(
        (x, 610),
        name,
        font=label,
        fill=DARK,
    )


# Legacy launcher densities at their original sizes.
draw.text(
    (60, 565),
    "Legacy launcher densities",
    font=heading,
    fill=DARK,
)

draw.rounded_rectangle(
    (60, 630, 750, 910),
    radius=20,
    fill=DARK,
)

sizes = [
    ("mdpi", 48),
    ("hdpi", 72),
    ("xhdpi", 96),
    ("xxhdpi", 144),
    ("xxxhdpi", 192),
]

x = 80

for density, size in sizes:
    image = Image.open(
        ROOT / f"exports/android/mipmap-{density}/ic_launcher.png"
    ).convert("RGBA")

    canvas.paste(image, (x, 850 - size), image)

    draw.text(
        (x, 865),
        density,
        font=small,
        fill=CREAM,
    )

    draw.text(
        (x, 930),
        f"{size} x {size}",
        font=small,
        fill=DARK,
    )

    x += size + 18


# Full splash artwork reference.
splash = Image.open(
    ROOT / "exports/campuslost_splash.png"
).convert("RGB")

splash.thumbnail((220, 470))

canvas.paste(splash, (1320, 120))

draw.text(
    (1320, 610),
    "Splash artwork",
    font=label,
    fill=DARK,
)

draw.text(
    (60, 1030),
    "Adaptive and native splash previews are illustrative.",
    font=small,
    fill=DARK,
)

canvas.save(ROOT / "preview.png")

print("Branding preview generated.")