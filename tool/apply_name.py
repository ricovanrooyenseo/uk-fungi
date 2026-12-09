"""Sets the app's display name to Hollowcap in the platform folders.

Run once from the project root:  python tool/apply_name.py
Safe to run again. Only touches files that exist.
"""
import json
import re
from pathlib import Path

NAME = "Hollowcap"
root = Path(__file__).resolve().parent.parent


def edit(path, fn):
    p = root / path
    if not p.exists():
        return
    old = p.read_text(encoding="utf-8")
    new = fn(old)
    if new != old:
        p.write_text(new, encoding="utf-8")
        print("updated", path)


edit("web/index.html", lambda s: re.sub(r"<title>.*?</title>", f"<title>{NAME}</title>", s, flags=re.S)
     .replace('content="uk_fungi"', f'content="{NAME}"'))


def manifest(s):
    d = json.loads(s)
    d["name"] = NAME
    d["short_name"] = NAME
    return json.dumps(d, indent=2) + "\n"


edit("web/manifest.json", manifest)
edit("android/app/src/main/AndroidManifest.xml",
     lambda s: re.sub(r'android:label="[^"]*"', f'android:label="{NAME}"', s, count=1))


def plist(s):
    s = re.sub(r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*", rf"\g<1>{NAME}", s)
    return re.sub(r"(<key>CFBundleName</key>\s*<string>)[^<]*", rf"\g<1>{NAME}", s)


edit("ios/Runner/Info.plist", plist)
print("done")
