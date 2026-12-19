"""Compare aligned screenshots. Requires Pillow. Exit 1 if unchanged, 2 if invalid."""
import argparse
import json
from PIL import Image, ImageChops

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before")
    parser.add_argument("after")
    parser.add_argument("--box", type=int, nargs=4, required=True,
                        metavar=("LEFT", "TOP", "RIGHT", "BOTTOM"))
    args = parser.parse_args()
    x, y, r, b = args.box
    try:
        with Image.open(args.before) as a, Image.open(args.after) as z:
            if a.size != z.size or not (0 <= x < r <= a.width and 0 <= y < b <= a.height):
                parser.error("Different dimensions or invalid box")
            crops = [im.crop(args.box).convert("RGBA") for im in (a, z)]
    except (OSError, ValueError) as error:
        parser.error(str(error))
    if any(im.getchannel("A").getextrema()[0] < 255 for im in crops):
        parser.error("Use opaque screenshots")
    diff = ImageChops.difference(*(im.convert("RGB") for im in crops))
    bounds = diff.getbbox()
    if bounds:
        bounds = [v + offset for v, offset in zip(bounds, (x, y, x, y))]
    total = (r-x)*(b-y)
    count = sum(
        n for n, color in diff.getcolors(maxcolors=total) if color != (0, 0, 0))
    print(json.dumps(dict(box=args.box, pixels=total, changed=count, bounds=bounds)))
    return int(count == 0)

if __name__ == "__main__":
    raise SystemExit(main())
