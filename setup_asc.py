#!/usr/bin/env python3
"""Set up ASC metadata for NekoSatsu"""
import jwt, time, requests, json, os

key_id = "WDXGY9WX55"
issuer_id = "2be0734f-943a-4d61-9dc9-5d9045c46fec"
KEY_PATH = os.path.expanduser("~/Downloads/AuthKey_WDXGY9WX55.p8")
with open(KEY_PATH) as f:
    pk = f.read()

APP_ID = "6767512090"

def get_token():
    payload = {"iss": issuer_id, "iat": int(time.time()), "exp": int(time.time()) + 1200, "aud": "appstoreconnect-v1"}
    return jwt.encode(payload, pk, algorithm="ES256", headers={"kid": key_id, "typ": "JWT"})

def headers():
    return {"Authorization": "Bearer " + get_token(), "Content-Type": "application/json"}

def api(method, path, payload=None):
    url = f"https://api.appstoreconnect.apple.com/v1{path}"
    kw = {}
    if payload:
        kw["json"] = payload
    r = requests.request(method, url, headers=headers(), **kw)
    return r

# Step 1: Get or create version
print("=== Getting app store version ===")
r = api("GET", f"/apps/{APP_ID}/appStoreVersions")
versions = r.json().get("data", [])

if versions:
    version_id = versions[0]["id"]
    print(f"  Existing version: {version_id}")
else:
    print("  Creating version 1.0...")
    r = api("POST", "/appStoreVersions", {
        "data": {
            "type": "appStoreVersions",
            "attributes": {
                "platform": "IOS",
                "versionString": "1.0"
            },
            "relationships": {
                "app": {"data": {"type": "apps", "id": APP_ID}}
            }
        }
    })
    if r.status_code in (200, 201):
        version_id = r.json()["data"]["id"]
        print(f"  Created version: {version_id}")
    else:
        print(f"  Failed: {r.status_code} {r.text[:300]}")
        exit(1)

# Step 2: Get localizations
print("=== Getting localizations ===")
r = api("GET", f"/appStoreVersions/{version_id}/appStoreVersionLocalizations")
locs = {loc["attributes"]["locale"]: loc["id"] for loc in r.json().get("data", [])}
print(f"  Found: {list(locs.keys())}")

# JA metadata
ja_desc = """猫を起こさずに撮れる無音カメラ。

スパイモードで静かにシャッターを切れます。ナイトビジョン風のスタイリッシュなUIで、寝ている猫をそっと撮影。

主な機能:
- 完全無音シャッター
- スパイ風ナイトビジョンUI
- ピンチズーム対応
- フロント/リアカメラ切替
- 撮影した写真は自動保存

猫だけじゃなく、静かに撮りたいあらゆるシーンで使えます。"""

ja_keywords = "無音カメラ,猫,サイレント,シャッター音なし,カメラ,ペット,猫撮影,スパイ,ナイトビジョン,静音"

en_desc = """A silent camera designed for photographing sleeping cats.

Stealth mode lets you snap photos without any shutter sound. Features a stylish night-vision spy UI for quietly capturing your cat's peaceful moments.

Features:
- Completely silent shutter
- Spy-themed night vision UI
- Pinch to zoom
- Front/rear camera switch
- Auto-save to photo library

Perfect for cats and any situation where silence matters."""

en_keywords = "silent camera,cat,stealth,no shutter,camera,pet,cat photo,spy,night vision,quiet"

# Update JA
if "ja" in locs:
    print("=== Updating JA localization ===")
    r = api("PATCH", f"/appStoreVersionLocalizations/{locs['ja']}", {
        "data": {
            "type": "appStoreVersionLocalizations",
            "id": locs["ja"],
            "attributes": {
                "description": ja_desc,
                "keywords": ja_keywords,
                "marketingUrl": "https://snarfnet.github.io/NekoSatsu/",
                "supportUrl": "https://snarfnet.github.io/NekoSatsu/"
            }
        }
    })
    print(f"  JA: {r.status_code}")
    if r.status_code >= 400:
        print(f"  JA error: {r.text[:300]}")
else:
    print("=== Creating JA localization ===")
    r = api("POST", "/appStoreVersionLocalizations", {
        "data": {
            "type": "appStoreVersionLocalizations",
            "attributes": {
                "locale": "ja",
                "description": ja_desc,
                "keywords": ja_keywords,
                "marketingUrl": "https://snarfnet.github.io/NekoSatsu/",
                "supportUrl": "https://snarfnet.github.io/NekoSatsu/",
                "whatsNew": "初回リリース"
            },
            "relationships": {
                "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}
            }
        }
    })
    print(f"  JA create: {r.status_code}")

# Update EN
en_key = "en-US" if "en-US" in locs else "en-GB" if "en-GB" in locs else None
if en_key:
    print(f"=== Updating {en_key} localization ===")
    r = api("PATCH", f"/appStoreVersionLocalizations/{locs[en_key]}", {
        "data": {
            "type": "appStoreVersionLocalizations",
            "id": locs[en_key],
            "attributes": {
                "description": en_desc,
                "keywords": en_keywords,
                "marketingUrl": "https://snarfnet.github.io/NekoSatsu/",
                "supportUrl": "https://snarfnet.github.io/NekoSatsu/"
            }
        }
    })
    print(f"  {en_key}: {r.status_code}")
    if r.status_code >= 400:
        print(f"  {en_key} error: {r.text[:300]}")
else:
    print("=== Creating en-US localization ===")
    r = api("POST", "/appStoreVersionLocalizations", {
        "data": {
            "type": "appStoreVersionLocalizations",
            "attributes": {
                "locale": "en-US",
                "description": en_desc,
                "keywords": en_keywords,
                "marketingUrl": "https://snarfnet.github.io/NekoSatsu/",
                "supportUrl": "https://snarfnet.github.io/NekoSatsu/",
                "whatsNew": "Initial release"
            },
            "relationships": {
                "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}
            }
        }
    })
    print(f"  en-US create: {r.status_code}")

# Step 3: Update app info (category, etc.)
print("=== Getting app info ===")
r = api("GET", f"/apps/{APP_ID}/appInfos")
infos = r.json().get("data", [])
if infos:
    info_id = infos[0]["id"]
    print(f"  App info ID: {info_id}")

    # Set category to Photo & Video
    r = api("PATCH", f"/appInfos/{info_id}", {
        "data": {
            "type": "appInfos",
            "id": info_id,
            "relationships": {
                "primaryCategory": {
                    "data": {"type": "appCategories", "id": "PHOTO_AND_VIDEO"}
                }
            }
        }
    })
    print(f"  Category set: {r.status_code}")

# Step 4: App info localizations
if not infos:
    print("No app info found, skipping localizations")
    exit(0)
print("=== App info localizations ===")
r = api("GET", f"/appInfos/{info_id}/appInfoLocalizations")
for loc in r.json().get("data", []):
    locale = loc["attributes"]["locale"]
    loc_id = loc["id"]
    name = "NekoSatsu" if locale.startswith("en") else "ネコサツ"
    subtitle = "Silent Spy Cat Camera" if locale.startswith("en") else "猫を起こさない無音カメラ"
    privacy_url = "https://snarfnet.github.io/NekoSatsu/"
    r2 = api("PATCH", f"/appInfoLocalizations/{loc_id}", {
        "data": {
            "type": "appInfoLocalizations",
            "id": loc_id,
            "attributes": {
                "name": name,
                "subtitle": subtitle,
                "privacyPolicyUrl": privacy_url
            }
        }
    })
    print(f"  {locale} info: {r2.status_code}")

print("\nDone!")
