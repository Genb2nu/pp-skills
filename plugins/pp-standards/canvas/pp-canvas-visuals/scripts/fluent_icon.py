#!/usr/bin/env python3
"""Download a Fluent UI System Icon and print it as an fxSVG member.

Usage:
    python fluent_icon.py "<icon name>" [--size 20] [--style regular] [--member Name]

Examples:
    python fluent_icon.py home
    python fluent_icon.py "data pie" --member Dashboard
    python fluent_icon.py "arrow left" --size 24
    python fluent_icon.py "document pdf"   # acronym folders ("Document PDF") are found too

The icon is converted to our format: single quotes, the placeholder fill
fill='#000000' on the root <svg>, no fills on inner elements, viewBox kept.
Recolour it where it is used with fnOverrideSVGColor.

Standard library only. Icons: https://github.com/microsoft/fluentui-system-icons (MIT).
"""
import argparse
import re
import socket
import sys
import urllib.error
import urllib.request

BASE = "https://raw.githubusercontent.com/microsoft/fluentui-system-icons/main/assets"
CATALOG = "https://github.com/microsoft/fluentui-system-icons/blob/main/icons_regular.md"


def words(name):
    return [w for w in re.split(r"[\s_\-]+", name.strip()) if w]


def folder_candidates(w):
    """Folder names to try, most likely first. Fluent folders are title case,
    but keep acronyms upper case ("Document PDF"), so title case alone can 404."""
    typed = [x[:1].upper() + x[1:] for x in w]
    title = [x[:1].upper() + x[1:].lower() for x in w]
    short_upper = [x.upper() if len(x) <= 3 else x for x in title]
    out = []
    for c in (typed, title, short_upper):
        name = " ".join(c)
        if name not in out:
            out.append(name)
    return out


def fetch(url):
    """Download url, retrying once on a timeout or network error (404s are not retried)."""
    for attempt in (1, 2):
        try:
            with urllib.request.urlopen(url, timeout=20) as r:
                return r.read().decode("utf-8")
        except urllib.error.HTTPError:
            raise
        except (urllib.error.URLError, socket.timeout, TimeoutError) as e:
            if attempt == 2:
                sys.exit(
                    f"Download failed twice ({e}):\n  {url}\n"
                    "Download the icon by hand instead (svg-icons.md, \"By hand\")."
                )


def convert(svg):
    svg = svg.strip()
    svg = re.sub(r"\s*\n\s*", "", svg)
    svg = re.sub(r"\s+width=\"[^\"]*\"|\s+height=\"[^\"]*\"", "", svg, count=2)
    root_end = svg.index(">") + 1
    root, body = svg[:root_end], svg[root_end:]
    if 'fill="' in root:
        root = re.sub(r'fill="[^"]*"', 'fill="#000000"', root, count=1)
    else:
        root = root[:-1] + ' fill="#000000">'
    body = re.sub(r'\s+fill="[^"]*"', "", body)
    out = (root + body).replace('"', "'")
    if "'" in out and '"' in out:
        raise ValueError("unexpected quotes in SVG")
    return out


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("name", help='icon name as in the catalog, e.g. "data pie"')
    p.add_argument("--size", type=int, default=20)
    p.add_argument("--style", default="regular", choices=["regular", "filled"])
    p.add_argument("--member", help="fxSVG member name (default: PascalCase of the icon name)")
    a = p.parse_args()

    w = words(a.name)
    if not w:
        p.error("icon name is empty")
    file = "ic_fluent_" + "_".join(x.lower() for x in w) + f"_{a.size}_{a.style}.svg"
    svg, tried = None, []
    for folder in folder_candidates(w):
        url = f"{BASE}/{folder.replace(' ', '%20')}/SVG/{file}"
        try:
            svg = fetch(url)
            break
        except urllib.error.HTTPError as e:
            if e.code != 404:
                raise
            tried.append(url)
    if svg is None:
        sys.exit(
            "Not found (404):\n  " + "\n  ".join(tried) + "\n"
            f"Check the exact name and available sizes in the catalog: {CATALOG}\n"
            f"or in assets/<Icon Name>/metadata.json."
        )
    member = a.member or "".join(x[:1].upper() + x[1:] for x in w)
    print(f'{member}: "data:image/svg+xml;utf8," & EncodeUrl("{convert(svg)}"),')


if __name__ == "__main__":
    main()
