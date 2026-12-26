from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("assets/branding")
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
WHITE = "#FFFFFF"


def create_master_icon():
    size = 1024
    scale = 4
    s = size * scale
    image = Image.new("RGB", (s, s), CREAM)
    draw = ImageDraw.Draw(image)

    # Rounded mint background
    draw.rounded_rectangle(
        (8*scale, 8*scale, s-8*scale, s-8*scale),
        radius=int(size*0.22*scale),
        fill=PALE
    )

    # Teal location pin
    cx = s // 2
    draw.ellipse(
        (cx-210*scale//1, 100*scale,
         cx+210*scale//1, 520*scale),
        fill=TEAL
    )

    draw.polygon(
        [(cx-170*scale, 390*scale),
         (cx+170*scale, 390*scale),
         (cx, 850*scale)],
        fill=TEAL
    )

    # White backpack
    draw.rounded_rectangle(
        (cx-115*scale, 285*scale,
         cx+115*scale, 570*scale),
        radius=45*scale,
        fill=WHITE
    )

    # Backpack handle
    draw.arc(
        (cx-65*scale, 245*scale,
         cx+65*scale, 355*scale),
        180, 360,
        fill=WHITE,
        width=22*scale
    )

    # Front pocket
    draw.rounded_rectangle(
        (cx-75*scale, 420*scale,
         cx+75*scale, 520*scale),
        radius=18*scale,
        outline=TEAL,
        width=12*scale
    )

    draw.line(
        (cx-45*scale, 468*scale,
         cx+45*scale, 468*scale),
        fill=TEAL,
        width=10*scale
    )

    return image.resize(
        (size, size),
        Image.Resampling.LANCZOS
    )


# Master icon
master = create_master_icon()
master.save(SOURCE / "campuslost_icon_master.png")

# Android launcher icons
sizes = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

for folder, size in sizes.items():
    target = ANDROID / folder
    target.mkdir(parents=True, exist_ok=True)
    master.resize(
        (size, size),
        Image.Resampling.LANCZOS
    ).save(target / "ic_launcher.png")


# Splash screen
W, H = 1080, 1920
splash = Image.new("RGB", (W, H), CREAM)
draw = ImageDraw.Draw(splash)

draw.ellipse((700, -150, 1250, 400), fill=PALE)
draw.ellipse((-250, 1500, 400, 2100), fill=PALE)

logo = master.resize(
    (520, 520),
    Image.Resampling.LANCZOS
)
splash.paste(logo, (280, 350))

font_path = "C:/Windows/Fonts/arialbd.ttf"
font = ImageFont.truetype(font_path, 100)

title = "CampusLost"
bbox = draw.textbbox((0, 0), title, font=font)
draw.text(
    ((W-(bbox[2]-bbox[0]))/2, 1000),
    title,
    font=font,
    fill=DARK
)

tag_font = ImageFont.truetype(
    "C:/Windows/Fonts/arial.ttf", 48
)

tagline = "Find it. Return it."
bbox = draw.textbbox((0, 0), tagline, font=tag_font)

draw.text(
    ((W-(bbox[2]-bbox[0]))/2, 1140),
    tagline,
    font=tag_font,
    fill=TEAL
)

draw.rounded_rectangle(
    (390, 1250, 690, 1264),
    radius=7,
    fill=MINT
)

splash.save(EXPORTS / "campuslost_splash.png")


# Verify images
for path in [SOURCE / "campuslost_icon_master.png",
             EXPORTS / "campuslost_splash.png"]:

    check = Image.open(path).convert("RGB")
    colors = len(check.getcolors(check.width * check.height) or [])

    assert colors > 1, f"Blank image detected: {path}"

    print(f"Verified: {path} | {check.size} | {colors} colors")

for folder, size in sizes.items():
    path = ANDROID / folder / "ic_launcher.png"

    with Image.open(path) as image:
        assert image.size == (size, size), (
            f"Incorrect dimensions: {path}"
        )

        colors = set(image.convert("RGB").get_flattened_data())

        assert (0, 105, 92) in colors, (
            f"Missing teal location pin: {path}"
        )

        assert (255, 255, 255) in colors, (
            f"Missing white backpack: {path}"
        )

        print(f"Verified launcher: {folder} | {image.size}")

with Image.open(EXPORTS / "campuslost_splash.png") as image:
    assert image.size == (1080, 1920)
    assert image.crop((280, 350, 800, 870)).tobytes() == logo.tobytes()
    print("Verified splash logo dimensions and content")


print("\nCampusLost branding assets generated and verified!")