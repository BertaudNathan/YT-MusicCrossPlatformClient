# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow==12.*"]
# ///
"""Draw every app icon from logo.webp. Run: uv run app/tool/icon/generate.py"""

import re
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).parent
APP = HERE.parent.parent
WHITE = (255, 255, 255, 255)
CLEAR = (255, 255, 255, 0)
SIZE = 1024
ANDROID_SCALES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def read_logo() -> Image.Image:
    """The logo cropped to its disc; its background is already transparent."""
    source = Image.open(HERE / "logo.webp").convert("RGBA")
    return source.crop(source.getchannel("A").getbbox())


def draw(logo: Image.Image, share: float, plate: str) -> Image.Image:
    """The logo over `share` of the width, on a plate: none, disc, tile or full."""
    icon = Image.new("RGBA", (SIZE * 2, SIZE * 2), WHITE if plate == "full" else CLEAR)
    pen = ImageDraw.Draw(icon)
    side = round(SIZE * 2 * share)
    start = SIZE - side // 2
    if plate == "disc":
        # Un peu plus petit que le logo : aucun liseré blanc autour.
        pen.ellipse([start + 8, start + 8, start + side - 8, start + side - 8], WHITE)
    if plate == "tile":
        # Gabarit des icônes de macOS : 824 sur 1024, coins de 185.
        pen.rounded_rectangle([200, 200, 1848, 1848], 370, WHITE)
    scaled = logo.resize((side, side), Image.Resampling.LANCZOS)
    icon.alpha_composite(scaled, (start, start))
    return icon.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def save(icon: Image.Image, path: str, side: int, *, opaque: bool = False) -> None:
    target = APP / path
    target.parent.mkdir(parents=True, exist_ok=True)
    resized = icon.resize((side, side), Image.Resampling.LANCZOS)
    (resized.convert("RGB") if opaque else resized).save(target, optimize=True)


def save_android(disc: Image.Image, logo: Image.Image) -> None:
    # Android masque l'icône : seuls 66 des 108 dp sont toujours visibles.
    foreground = draw(logo, 64 / 108, "none")
    for name, scale in ANDROID_SCALES.items():
        folder = f"android/app/src/main/res/mipmap-{name}"
        save(disc, f"{folder}/ic_launcher.png", round(48 * scale))
        save(foreground, f"{folder}/ic_launcher_foreground.png", round(108 * scale))


def save_apple(logo: Image.Image) -> None:
    ios = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    full = draw(logo, 0.8, "full")
    for file in (APP / ios).glob("*.png"):
        side, scale = re.fullmatch(r"Icon-App-([\d.]+)x.*@(\d)x", file.stem).groups()
        save(full, f"{ios}/{file.name}", round(float(side) * int(scale)), opaque=True)
    macos = "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    tile = draw(logo, 0.64, "tile")
    for side in (16, 32, 64, 128, 256, 512, 1024):
        save(tile, f"{macos}/app_icon_{side}.png", side)


def save_web(disc: Image.Image, logo: Image.Image) -> None:
    # Zone sûre d'une icône « maskable » : 80 % de la largeur.
    maskable = draw(logo, 0.72, "full")
    save(disc, "web/favicon.png", 32)
    for side in (192, 512):
        save(disc, f"web/icons/Icon-{side}.png", side)
        save(maskable, f"web/icons/Icon-maskable-{side}.png", side, opaque=True)


def main() -> None:
    logo = read_logo()
    disc = draw(logo, 0.96, "disc")
    save_android(disc, logo)
    save_apple(logo)
    save_web(disc, logo)
    save(disc, "linux/runner/resources/app_icon.png", 256)
    sides = [(side, side) for side in (16, 24, 32, 48, 64, 128, 256)]
    disc.save(APP / "windows/runner/resources/app_icon.ico", sizes=sides)


if __name__ == "__main__":
    main()
