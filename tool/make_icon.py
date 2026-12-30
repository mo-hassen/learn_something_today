"""Draws the WikiDaily app icon: an open book with the sun rising behind it.

The book is the article you read; the sun is the day it belongs to.

    python tool/make_icon.py
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create

writes the icon images into assets/icon/:

- icon.png        the whole icon, for iOS and Android before version 8;
- background.png  the sky, orange at the top and green at the bottom, the
                  Android adaptive-icon background;
- foreground.png  the sun and the book on a transparent background, the
                  adaptive-icon foreground. flutter_launcher_icons insets it
                  by 16 % on each side, so it stays inside the part that
                  every launcher mask (circle, squircle, square) shows.

and the two splash-screen images, splash.png and splash_android12.png;
`dart run flutter_native_splash:create` puts them into the app.

Needs Pillow (pip install pillow).
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
K = 3  # draw three times larger, then shrink, for smooth edges
B = SIZE * K
OUT = Path(__file__).resolve().parent.parent / "assets" / "icon"

SKY_TOP = "#FB923C"  # orange
SKY_BOTTOM = "#2E7D32"  # green
SUN_CENTRE = "#FFFBEB"
SUN_EDGE = "#FBBF24"
COVER = "#1B5E20"  # AppTheme.seed, the app's theme green
PAGE_EDGES = "#EDE9FE"
PAGE_LIGHT = "#FFFFFF"
PAGE_SHADE = "#E9E3FB"  # the page near the spine
TEXT_LINE = "#D8CCF7"


def rgba(hex_colour: str, alpha: int = 255) -> tuple[int, int, int, int]:
    h = hex_colour.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), alpha)


def solid(colour) -> Image.Image:
    return Image.new("RGBA", (B, B), colour)


def clear() -> Image.Image:
    return Image.new("RGBA", (B, B), (0, 0, 0, 0))


def gradient(top, bottom, horizontal=False) -> Image.Image:
    """From [top] to [bottom], or from left to right when [horizontal]."""
    ramp = Image.linear_gradient("L").resize((B, B))
    if horizontal:
        ramp = ramp.rotate(90)
    return Image.composite(solid(rgba(bottom)), solid(rgba(top)), ramp)


def radial(centre, edge, box) -> Image.Image:
    """A disc in [box] that goes from [centre] in the middle to [edge]."""
    x0, y0, x1, y1 = (int(v) for v in box)
    w, h = x1 - x0, y1 - y0
    ramp = Image.radial_gradient("L").resize((w, h))
    disc = Image.composite(
        Image.new("RGBA", (w, h), rgba(edge)),
        Image.new("RGBA", (w, h), rgba(centre)),
        ramp,
    )
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, w - 1, h - 1], fill=255)
    layer = clear()
    layer.paste(disc, (x0, y0), mask)
    return layer


def cut(fill: Image.Image, mask: Image.Image) -> Image.Image:
    layer = clear()
    layer.paste(fill, (0, 0), mask)
    return layer


def blurred(mask: Image.Image, colour, blur, opacity, dy=0) -> Image.Image:
    """A soft copy of [mask]: a shadow (dark) or a glow (light)."""
    layer = Image.new("RGBA", (B, B), colour[:3] + (0,))
    layer.putalpha(mask.point(lambda v: v * opacity // 255))
    if dy:
        layer = layer.transform(layer.size, Image.AFFINE, (1, 0, 0, 0, 1, -dy))
    return layer.filter(ImageFilter.GaussianBlur(blur))


def curve(p0, p1, p2, steps=80):
    """A quadratic Bézier curve from p0 to p2, pulled towards p1."""
    pts = []
    for i in range(steps + 1):
        t = i / steps
        a, b, c = (1 - t) ** 2, 2 * (1 - t) * t, t**2
        pts.append((a * p0[0] + b * p1[0] + c * p2[0],
                    a * p0[1] + b * p1[1] + c * p2[1]))
    return pts


def polygon(points) -> Image.Image:
    mask = Image.new("L", (B, B), 0)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    return mask


def page(cx, side, top, bottom, width, dip):
    """One page. Its top edge curves down into the spine at [cx], as the
    pages of a real open book do; [side] is -1 for left, 1 for right."""
    outer = cx + side * width
    top_edge = curve((outer, top), (cx + side * width * 0.35, top), (cx, top + dip))
    bottom_edge = curve((cx, bottom + dip * 0.5),
                        (cx + side * width * 0.4, bottom - dip * 0.2),
                        (outer, bottom - dip * 0.4))
    return top_edge + bottom_edge


def artwork(scale: float) -> Image.Image:
    """The sun and the book, centred, [scale] = share of the canvas used."""
    img = clear()
    u = B * scale / 100  # one unit = 1 % of the artwork's width
    cx = B / 2
    # Six units higher than the middle: on a phone the book looked low.
    oy = B / 2 - 56 * u  # top of the artwork's square

    def y(v):
        return oy + v * u

    # The sun, with a soft glow, half hidden by the book.
    sun = [cx - 27 * u, y(14), cx + 27 * u, y(68)]
    sun_mask = Image.new("L", (B, B), 0)
    ImageDraw.Draw(sun_mask).ellipse(sun, fill=255)
    # The glow stays well inside the canvas, so no edge of it shows.
    img.alpha_composite(blurred(sun_mask, rgba("#FDE68A"), 7 * u, 170))
    img.alpha_composite(radial(SUN_CENTRE, SUN_EDGE, sun))

    # Raised by 1.5 units: lower, the book looked as if it were sliding
    # down on the phone.
    top, bottom, width, dip = y(52.5), y(86.5), 46 * u, 6 * u

    # The cover, a little wider and lower than the pages.
    cover = Image.new("L", (B, B), 0)
    for side in (-1, 1):
        half = polygon(page(cx, side, top + 6 * u, bottom + 4 * u, width + 3 * u, dip))
        cover.paste(255, (0, 0), half)
    img.alpha_composite(blurred(cover, (40, 10, 70, 255), 5 * u, 150, dy=3 * u))
    img.alpha_composite(cut(solid(rgba(COVER)), cover))

    # The edges of the pages under the top page: two thin layers.
    for i, shift in enumerate((4 * u, 2 * u)):
        for side in (-1, 1):
            m = polygon(page(cx, side, top + shift, bottom + shift * 0.6,
                             width - (1 - i) * 0.5 * u, dip))
            img.alpha_composite(cut(solid(rgba(PAGE_EDGES if i else "#DDD6FE")), m))

    # The two top pages, lit from outside and shaded towards the spine.
    for side in (-1, 1):
        m = polygon(page(cx, side, top, bottom, width - 1.5 * u, dip))
        light = gradient(PAGE_SHADE, PAGE_LIGHT, horizontal=True)
        if side == 1:
            light = light.transpose(Image.FLIP_LEFT_RIGHT)
        img.alpha_composite(cut(light, m))

        # Three lines of text that follow the curve of the page.
        d = ImageDraw.Draw(img)
        for row in range(3):
            ly = top + (9 + row * 7) * u
            line = curve((cx + side * (width - 8 * u), ly),
                         (cx + side * width * 0.35, ly),
                         (cx + side * 7 * u, ly + dip * 0.8), steps=30)
            d.line(line, fill=rgba(TEXT_LINE), width=round(2.4 * u), joint="curve")

    # The spine.
    d = ImageDraw.Draw(img)
    d.line([(cx, top + dip), (cx, bottom + dip * 0.5)],
           fill=rgba("#A78BFA"), width=round(1.0 * u))
    return img


def save(img: Image.Image, name: str, rgb: bool = False) -> None:
    small = img.resize((SIZE, SIZE), Image.LANCZOS)
    (small.convert("RGB") if rgb else small).save(OUT / name)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sky = gradient(SKY_TOP, SKY_BOTTOM)

    # The full icon has no mask inset, so the artwork is drawn smaller.
    full = sky.copy()
    full.alpha_composite(artwork(0.72))
    save(full, "icon.png", rgb=True)

    save(sky, "background.png", rgb=True)
    save(artwork(0.86), "foreground.png")

    # The splash screen shows the sun and the book on the colour set under
    # flutter_native_splash in pubspec.yaml.
    # Before Android 12 and on iOS the image is shown as it is.
    save(artwork(0.86), "splash.png")
    # Android 12 and later cut the splash image to a circle two thirds of
    # its 1152 px width, so the artwork is drawn smaller and padded: 0.62
    # of 1024 px is 0.55 of 1152 px, the largest that keeps the corners of
    # the book inside the circle.
    small = artwork(0.62).resize((SIZE, SIZE), Image.LANCZOS)
    android12 = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
    android12.paste(small, (64, 64))
    android12.save(OUT / "splash_android12.png")
    print(f"Wrote the icon and splash images to {OUT}")


if __name__ == "__main__":
    main()
