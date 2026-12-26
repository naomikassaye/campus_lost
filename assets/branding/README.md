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

- `source/campuslost_icon.svg` - Editable vector artwork and single source of truth.
- `source/campuslost_icon_master.png` - Transparent 1024 x 1024 master icon generated from the SVG.

## Exported Assets

- `exports/campuslost_splash.png` - 1080 x 1920 splash artwork.
- `exports/android/` - Transparent legacy Android launcher icons.
- `exports/android/adaptive_foreground.png` - 432 x 432 adaptive icon foreground.
- `preview.png` - Branding preview showing the launcher icons, splash artwork and illustrative light/dark native splash appearances.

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
python -m pip install Pillow==12.1.0 resvg_py==0.6.0
python generate_branding.py
python tool/generate_android_branding.py
python create_preview.py
```

The editable SVG is rendered directly to PNG using resvg_py. All legacy launcher icons are resized proportionally from the master icon using Lanczos resampling and preserve transparent corners.

The splash artwork and branding preview use Windows Arial fonts:

- `C:/Windows/Fonts/arialbd.ttf`
- `C:/Windows/Fonts/arial.ttf`

On other operating systems, update these paths to available equivalent fonts.

These Python dependencies are required only for regenerating branding assets and are not application runtime dependencies.

The generation script verifies image dimensions, transparency, key artwork colors, adaptive foreground bounds and splash composition.

## Android Integration

Both Android flavours share the CampusLost branding while retaining their separate application IDs and display names.

### Launcher Icons

Android 8 (API 26) and newer use an adaptive launcher icon with separate foreground and pale mint background layers.

The adaptive foreground is derived from the same SVG artwork without its background tile, allowing Android to apply its own launcher mask.

Older Android versions retain all five density-specific PNG launcher exports.

The adaptive resources are located under `android/app/src/main/res/`:

- `mipmap-anydpi-v26/ic_launcher.xml`
- `drawable-xxxhdpi/campuslost_adaptive_foreground.png`
- `values/branding_launcher.xml`

### Native Splash Screen

The native splash screen uses a warm cream background in light mode and a dark teal background in dark mode.

Android versions before API 31 use a centered logo. API 31 and newer use the native SplashScreen API with a padded logo to accommodate Android's icon masking.

The full splash artwork remains a branding reference.

The integration preserves the existing application IDs, Firebase configuration and Gradle flavour settings.

## Validation

- All five legacy launcher densities were regenerated and visually inspected.
- Transparent corners and artwork proportions were verified.
- Both development and production debug APKs were built and installed.
- Adaptive launcher icons were visually verified on the Android API 37 emulator.
- Light and dark native splash screens were visually verified using the development flavour.

Older Android versions and final release APK branding remain pending verification.

## License and Ownership

Original CampusLost branding designed by Solyana Alemseged Zewdie.

Asset scaling corrections, SVG consistency, adaptive launcher resources and Android integration by Naomi Kassaye.

Created for the CampusLost academic project.
