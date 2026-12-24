from pathlib import Path
from PIL import Image, ImageDraw

root = Path("assets/branding")
output = root / "preview.png"

canvas = Image.new("RGB", (1400, 1100), "#FAF9F2")
draw = ImageDraw.Draw(canvas)

icon = Image.open(root / "source/campuslost_icon_master.png").convert("RGB")
splash = Image.open(root / "exports/campuslost_splash.png").convert("RGB")

draw.text((100, 45), "CAMPUSLOST BRANDING PREVIEW", fill="#004D40")

icon.thumbnail((420, 420))
canvas.paste(icon, (120, 180))

splash.thumbnail((500, 850))
canvas.paste(splash, (720, 140))

draw.text((120, 630), "MASTER APP ICON", fill="#00695C")
draw.text((720, 1020), "SPLASH SCREEN", fill="#00695C")

canvas.save(output)
print(f"Preview created: {output}")