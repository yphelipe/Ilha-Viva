"""Extract PNG facts for the M06 manifest checker; no artwork is modified."""
import argparse, hashlib, io, json
from pathlib import Path
from PIL import Image


def extract(root, manifest):
    root = Path(root).resolve(strict=True)
    facts = {}
    for asset in manifest['assets']:
        for frame in asset['frames']:
            name = frame['file']
            path = Path(name)
            if path.is_absolute() or '..' in path.parts or path.suffix.lower() != '.png':
                raise ValueError(f'Unsafe PNG path: {name}')
            resolved = (root / path).resolve(strict=True)
            if not resolved.is_relative_to(root) or not resolved.is_file():
                raise ValueError(f'PNG outside root: {name}')
            raw = resolved.read_bytes()
            with Image.open(io.BytesIO(raw)) as im:
                if im.format != 'PNG' or getattr(im, 'n_frames', 1) != 1:
                    raise ValueError(f'Expected static PNG: {name}')
                if max(im.size) > 4096:
                    raise ValueError(f'PNG too large: {name}')
                has_alpha = 'A' in im.getbands() or 'transparency' in im.info
                alpha = im.convert('RGBA').getchannel('A')
                low, high = alpha.getextrema()
                bbox = alpha.getbbox()
                w, h = im.size
                facts[name] = dict(width=w, height=h, alpha=has_alpha,
                    transparent=low == 0, visible=high > 0, bbox=bbox,
                    edge=bool(bbox and (bbox[0] == 0 or bbox[1] == 0 or bbox[2] == w or bbox[3] == h)),
                    sha256=hashlib.sha256(raw).hexdigest())
    return facts


if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('root', type=Path)
    p.add_argument('manifest', type=Path)
    p.add_argument('output', type=Path)
    a = p.parse_args()
    if a.output.resolve() == a.manifest.resolve() or a.output.suffix.lower() != '.json':
        p.error('Output must be a separate JSON file')
    a.output.write_text(json.dumps(extract(a.root, json.loads(a.manifest.read_text(encoding='utf-8'))), indent=2), encoding='utf-8')
