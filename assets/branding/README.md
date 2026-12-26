# CampusLost Branding Assets

## Brand Identity

**Name:** CampusLost
**Tagline:** Find it. Return it.

The visual identity uses a location pin containing a backpack to represent finding and returning lost belongings on campus.

## Brand Colors

| Color | Hex | Usage |
|---|---|---|
| Primary Teal | #00695C | Main brand color |
| Dark Teal | #004D40 | Dark accents |
| Mint | #80CBC4 | Supporting accents |
| Pale Mint | #E0F2EF | Background |
| Warm Cream | #FAF9F2 | Neutral background |
| White | #FFFFFF | Icon and text contrast |

## Source Files

- `source/campuslost_icon.svg` - Editable vector icon.
- `source/campuslost_icon_master.png` - 1024 x 1024 master icon.

## Exported Assets

- `exports/campuslost_splash.png` - 1080 x 1920 splash artwork.
- `exports/android/` - Android launcher icon density exports.

| Density | Dimensions |
|---|---|
| mdpi | 48 x 48 |
| hdpi | 72 x 72 |
| xhdpi | 96 x 96 |
| xxhdpi | 144 x 144 |
| xxxhdpi | 192 x 192 |

## Regenerating Assets

Run from the repository root using Python 3.11:

```bash
python -m pip install Pillow==12.1.0
python generate_branding.py
python create_preview.py
```

The splash artwork uses Arial fonts located at:

- `C:/Windows/Fonts/arialbd.ttf`
- `C:/Windows/Fonts/arial.ttf`

On other operating systems, update these font paths to available
equivalent fonts before generating the splash artwork.

The 1024 x 1024 master icon is generated once. All Android launcher
icons and the splash logo are resized proportionally from that master
using Lanczos resampling.

The generation script verifies launcher dimensions, key artwork colors,
and the splash logo. The branding preview includes all five launcher
densities for visual inspection.

## Android Integration

Run from the repository root:

```bash
python generate_branding.py
python create_preview.py
python tool/generate_android_branding.py
```

Both Android flavours share the CampusLost launcher artwork and native
splash branding while retaining their separate application IDs and names.

The native splash screen uses a warm cream background in light mode
and a dark teal background in dark mode. Android versions before API 31
use a centered logo. API 31 and newer use the native SplashScreen API
with a padded logo to accommodate Android's icon masking.

The full splash artwork remains a branding reference.

The integration preserves the existing application IDs, Firebase
configuration and Gradle flavour settings.

## License and Ownership

Original CampusLost branding designed by Solyana Alemseged Zewdie.

Asset scaling corrections and Android resource integration by
Naomi Kassaye.

Created for the CampusLost academic project.