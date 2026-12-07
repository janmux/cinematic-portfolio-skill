#!/usr/bin/env python3
"""Pack a portfolio folder into ONE self-contained HTML file.

Every `assets/<file>` reference in index.html becomes a base64 data: URI, so the
result works when opened from disk or uploaded on its own. Fonts from Google stay
external. Usage:  python3 inline_assets.py <site-folder> <output.html>
"""
import base64, re, sys
from pathlib import Path

MIME = {'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'svg': 'image/svg+xml',
        'webp': 'image/webp', 'gif': 'image/gif', 'mp4': 'video/mp4', 'webm': 'video/webm'}

def main(folder, out):
    root = Path(folder)
    html = (root / 'index.html').read_text()
    missing = []
    def uri(m):
        rel = m.group(0); f = root / rel
        if not f.exists():
            missing.append(rel); return rel
        ext = f.suffix.lstrip('.').lower()
        return f"data:{MIME.get(ext, 'application/octet-stream')};base64," + base64.b64encode(f.read_bytes()).decode()
    packed = re.sub(r'assets/[A-Za-z0-9._\-/]+', uri, html)
    Path(out).write_text(packed)
    print(f"wrote {out}: {len(packed)/1e6:.1f} MB")
    if missing:
        print('missing (left as links):', ', '.join(sorted(set(missing))))

if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
