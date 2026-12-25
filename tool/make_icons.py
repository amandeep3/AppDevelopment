"""Draws the Khel Toli icon and writes every size Android, iOS and web need.

Run from the project root: python tool/make_icons.py  (needs Pillow)
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

BACK = (18, 62, 148, 255)
SIDES = (255, 210, 31, 255)
MIDDLE = (224, 38, 58, 255)
SIZE = 1024


def person(draw, x, top, scale, colour, outline):
    """A round head over a half-round body, standing on y = 1.0."""
    def box(a, b, c, d, grow):
        return [(a - grow) * SIZE, (b - grow) * SIZE, (c + grow) * SIZE, (d + grow) * SIZE]
    head, body = 0.095 * scale, 0.155 * scale
    for fill, grow in ((outline, 0.018), (colour, 0)):
        draw.ellipse(box(x - head, top, x + head, top + 2 * head, grow), fill=fill)
        y = top + 2 * head + 0.03 * scale
        draw.rounded_rectangle(box(x - body, y, x + body, y + 0.24 * scale, grow),
                               radius=body * SIZE * 0.85, fill=fill)


def figures(zoom):
    """The three players on transparency, scaled about the centre."""
    art = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(art)
    person(draw, 0.27, 0.30, 0.95, SIDES, BACK)
    person(draw, 0.73, 0.30, 0.95, SIDES, BACK)
    person(draw, 0.50, 0.27, 1.15, MIDDLE, BACK)
    side = round(SIZE * zoom)
    out = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    out.alpha_composite(art.resize((side, side), Image.LANCZOS), ((SIZE - side) // 2,) * 2)
    return out


def full(zoom=1.0, rounded=False):
    icon = Image.new('RGBA', (SIZE, SIZE), BACK)
    icon.alpha_composite(figures(zoom))
    if rounded:
        mask = Image.new('L', (SIZE, SIZE), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, SIZE, SIZE], radius=200, fill=255)
        icon.putalpha(mask)
    return icon


def save(image, path, px, opaque=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    image = image.resize((px, px), Image.LANCZOS)
    (image.convert('RGB') if opaque else image).save(path)


def main(root):
    res = root / 'android/app/src/main/res'
    for name, scale in (('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)):
        save(full(rounded=True), res / f'mipmap-{name}/ic_launcher.png', round(48 * scale))
        # Launchers crop adaptive icons, so the art stays in the middle.
        save(figures(0.68), res / f'mipmap-{name}/ic_launcher_foreground.png', round(108 * scale))

    ios = root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for item in json.loads((ios / 'Contents.json').read_text())['images']:
        px = round(float(item['size'].split('x')[0]) * int(item['scale'][0]))
        save(full(), ios / item['filename'], px, opaque=True)

    for px in (192, 512):
        save(full(rounded=True), root / f'web/icons/Icon-{px}.png', px)
        save(full(0.8), root / f'web/icons/Icon-maskable-{px}.png', px, opaque=True)
    save(full(rounded=True), root / 'web/favicon.png', 32)
    save(full(), root / 'store/icon-512.png', 512, opaque=True)


if __name__ == '__main__':
    main(Path(sys.argv[1] if len(sys.argv) > 1 else '.'))
