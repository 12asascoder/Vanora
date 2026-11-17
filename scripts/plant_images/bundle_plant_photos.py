"""Bundle one real, freely licensed photograph per recommendable plant into the app's asset catalog.

Run once (needs internet); the app then shows the photos offline with no API calls:

    python3 scripts/plant_images/bundle_plant_photos.py

For every plant in purpose_plants.json + recommendation_seed.json (merged by common name, like the app):
the species' Wikipedia lead image is used, then the common-name article, then the genus. A photo is kept
only when it is a JPEG on Wikimedia Commons, its file name doesn't suggest a drawing, map or herbarium
sheet, and its licence is CC0 / CC BY / CC BY-SA / GFDL / public domain (same rules as
WikimediaPhotoClient.swift). Credits go to PlantPot/Resources/plant_photo_credits.json.
"""
import json
import re
import ssl
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "PlantPot" / "Resources"
ASSETS = ROOT / "PlantPot" / "Assets.xcassets" / "PlantPhotos"
CREDITS = RES / "plant_photo_credits.json"
UA = "PlantPot/1.0 (iOS app asset build script; contact via app store listing)"
WIDTH = 480
# python.org builds ship without CA certs; use the macOS system bundle when present (verification stays on).
_CAFILE = "/etc/ssl/cert.pem"
SSL = ssl.create_default_context(cafile=_CAFILE) if Path(_CAFILE).exists() else ssl.create_default_context()

NOT_PHOTOS = ["drawing", "illustration", "köhler", "kohler", "plate", "map", "diagram", "herbarium",
              "specimen", "sheet", "botanical_", "engraving", "painting", "distribution", "stamp", "logo",
              "icon", "svg", "watercolor", "watercolour", "art_", "_art", "clipart", "render", "3d"]


def normalized(text):
    return " ".join(text.lower().replace("-", " ").replace("_", " ").split())


def get_json(url):
    for attempt in range(4):
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        try:
            with urllib.request.urlopen(req, timeout=20, context=SSL) as resp:
                return json.load(resp)
        except urllib.error.HTTPError as err:
            if err.code == 404:
                return None
            if err.code in (429, 500, 502, 503, 504):
                time.sleep(2 ** attempt)
                continue
            return None
        except Exception:
            time.sleep(2 ** attempt)
    return None


def looks_like_photo(file_name):
    lower = file_name.lower()
    return lower.endswith((".jpg", ".jpeg")) and not any(word in lower for word in NOT_PHOTOS)


def is_free(license_name):
    lower = license_name.lower()
    restricted = re.search(r"(^|[^a-z])n[cd]([^a-z]|$)", lower)
    return any(lower.startswith(p) for p in ["cc0", "cc by", "cc-by", "public domain", "pd", "gfdl"]) and not restricted


def lead_file(title):
    slug = urllib.parse.quote(title.replace(" ", "_"), safe="")
    data = get_json(f"https://en.wikipedia.org/api/rest_v1/page/summary/{slug}")
    if not data or data.get("type") == "disambiguation":
        return None, None
    source = (data.get("originalimage") or {}).get("source", "")
    if "/wikipedia/commons/" not in source:
        return None, data.get("title", title)
    parts = urllib.parse.urlparse(source).path.split("/")
    # .../commons/thumb/a/ab/File.jpg/3840px-File.jpg  or  .../commons/a/ab/File.jpg
    name = parts[-2] if "thumb" in parts else parts[-1]
    return urllib.parse.unquote(name), data.get("title", title)


def commons_info(file_name):
    params = urllib.parse.urlencode({
        "action": "query", "format": "json", "formatversion": "2", "prop": "imageinfo",
        "iiprop": "url|mime|extmetadata", "iiurlwidth": str(WIDTH),
        "iiextmetadatafilter": "Artist|LicenseShortName|LicenseUrl", "titles": "File:" + file_name,
    })
    data = get_json("https://commons.wikimedia.org/w/api.php?" + params)
    pages = ((data or {}).get("query") or {}).get("pages") or []
    if not pages or pages[0].get("missing"):
        return None
    info = (pages[0].get("imageinfo") or [{}])[0]
    meta = info.get("extmetadata") or {}
    license_name = (meta.get("LicenseShortName") or {}).get("value", "")
    if info.get("mime") != "image/jpeg" or not is_free(license_name):
        return None
    author = re.sub(r"<[^>]+>", "", (meta.get("Artist") or {}).get("value", "")).strip()
    return {"thumb": info.get("thumburl") or info.get("url"), "license": license_name,
            "author": " ".join(author.split()) or "Unknown author", "file": file_name}


def gallery_files(title):
    slug = urllib.parse.quote(title.replace(" ", "_"), safe="")
    data = get_json(f"https://en.wikipedia.org/api/rest_v1/page/media-list/{slug}") or {}
    names = []
    for item in data.get("items") or []:
        name = (item.get("title") or "").removeprefix("File:").replace(" ", "_")
        if item.get("type") == "image" and looks_like_photo(name):
            names.append(name)
    return names


def species_key(botanical):
    words = re.sub(r"['‘’\"].*", "", botanical).replace(" x ", " × ").split()
    words = [w for w in words if w not in ("var.", "subsp.", "cv.", "f.")]
    return " ".join(words[:2]) if len(words) >= 2 else ""


def find_photo(common, botanical):
    species = species_key(botanical)
    titles = [t for t in [species, common, species.split(" ")[0] if species else ""] if t]
    for title in titles:
        file_name, resolved = lead_file(title)
        time.sleep(0.15)
        if not resolved:
            continue
        candidates = [file_name] if file_name and looks_like_photo(file_name) else []
        # Lead image missing or not a photo: try the other photos in the article, in page order.
        candidates += [f for f in gallery_files(resolved) if f not in candidates][:4]
        for candidate in candidates:
            info = commons_info(candidate)
            time.sleep(0.15)
            if info:
                info["article"] = resolved
                return info
    return None


def write_imageset(asset, jpeg):
    folder = ASSETS / f"{asset}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / f"{asset}.jpg").write_bytes(jpeg)
    (folder / "Contents.json").write_text(json.dumps({
        "images": [{"filename": f"{asset}.jpg", "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }, indent=2))


def main():
    purpose = json.loads((RES / "purpose_plants.json").read_text())
    seed = json.loads((RES / "recommendation_seed.json").read_text())["plants"]
    plants = {}
    for item in purpose:
        plants.setdefault(normalized(item["name"]), {"name": item["name"], "botanical": "", "ids": set()})["ids"].add(item["id"])
    for item in seed:
        entry = plants.setdefault(normalized(item["commonName"]), {"name": item["commonName"], "botanical": "", "ids": set()})
        entry["ids"].add(item["id"])
        if not entry["botanical"]:
            entry["botanical"] = item.get("botanicalName", "")

    ASSETS.mkdir(parents=True, exist_ok=True)
    (ASSETS / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2))
    old = json.loads(CREDITS.read_text()) if CREDITS.exists() else {"byName": {}, "photos": {}}
    by_name, photos = old["byName"], old["photos"]
    by_species = {}
    missing = []

    for index, (key, entry) in enumerate(sorted(plants.items()), 1):
        if key in by_name:
            continue
        species = species_key(entry["botanical"]) or key
        asset = "photo-" + re.sub(r"[^a-z0-9]+", "-", species.lower()).strip("-")
        if asset not in photos:
            info = by_species.get(species) or find_photo(entry["name"], entry["botanical"])
            if not info:
                missing.append(entry["name"])
                print(f"[{index}/{len(plants)}] no photo: {entry['name']}", flush=True)
                continue
            req = urllib.request.Request(info["thumb"], headers={"User-Agent": UA})
            try:
                with urllib.request.urlopen(req, timeout=30, context=SSL) as resp:
                    write_imageset(asset, resp.read())
            except Exception:
                missing.append(entry["name"])
                continue
            by_species[species] = info
            photos[asset] = {k: info[k] for k in ("file", "author", "license", "article")}
            print(f"[{index}/{len(plants)}] {entry['name']} -> {info['article']}", flush=True)
            time.sleep(0.2)
        by_name[key] = asset
        CREDITS.write_text(json.dumps({"byName": by_name, "photos": photos}, indent=1, ensure_ascii=False))

    print(f"done: {len(by_name)} plants, {len(photos)} photos, {len(missing)} without a photo")
    if missing:
        print("missing:", ", ".join(missing))


if __name__ == "__main__":
    sys.exit(main())
