#!/usr/bin/env python3
import jwt, time, requests, os

key_id = "WDXGY9WX55"
issuer_id = "2be0734f-943a-4d61-9dc9-5d9045c46fec"
KEY_PATH = os.path.expanduser("~/Downloads/AuthKey_WDXGY9WX55.p8")
with open(KEY_PATH) as f:
    pk = f.read()

def get_token():
    payload = {"iss": issuer_id, "iat": int(time.time()), "exp": int(time.time()) + 1200, "aud": "appstoreconnect-v1"}
    return jwt.encode(payload, pk, algorithm="ES256", headers={"kid": key_id, "typ": "JWT"})

def headers():
    return {"Authorization": "Bearer " + get_token(), "Content-Type": "application/json"}

# Register bundle ID
r = requests.post(
    "https://api.appstoreconnect.apple.com/v1/bundleIds",
    headers=headers(),
    json={
        "data": {
            "type": "bundleIds",
            "attributes": {
                "identifier": "com.tokyonasu.NekoSatsu",
                "name": "NekoSatsu",
                "platform": "IOS"
            }
        }
    }
)
print("Status:", r.status_code)
if r.status_code in (200, 201):
    data = r.json()["data"]
    print("Bundle ID registered!")
    print("  ID:", data["id"])
    print("  Identifier:", data["attributes"]["identifier"])
else:
    print("Error:", r.text[:500])
