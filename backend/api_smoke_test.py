import os
import time
import json
import random
import string
import requests


def _rand_email():
    suffix = "".join(random.choice(string.ascii_lowercase + string.digits) for _ in range(8))
    return f"test_{suffix}@example.com"


def _req(method, url, **kwargs):
    res = requests.request(method, url, timeout=15, **kwargs)
    try:
        body = res.json()
    except Exception:
        body = res.text
    return res.status_code, body


def main():
    base_url = os.getenv("BASE_URL", "http://127.0.0.1:5000").rstrip("/")

    print(f"BASE_URL={base_url}")

    status, body = _req("GET", f"{base_url}/health")
    print("GET /health", status, body)

    email = _rand_email()
    password = "password123"
    name = "Test User"

    status, body = _req(
        "POST",
        f"{base_url}/api/auth/register",
        json={"name": name, "email": email, "password": password},
    )
    print("POST /api/auth/register", status, body)

    status, body = _req(
        "POST",
        f"{base_url}/api/auth/login",
        json={"email": email, "password": password},
    )
    print("POST /api/auth/login", status, "ok" if isinstance(body, dict) else body)
    if status != 200 or not isinstance(body, dict) or "access_token" not in body:
        raise SystemExit("Login failed, cannot continue")

    token = body["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    status, body = _req("GET", f"{base_url}/api/questions")
    print("GET /api/questions", status, f"count={len(body)}" if isinstance(body, list) else body)

    cases = [
        ("healthy_0_yes", [0] * 20),
        ("borderline_5_yes", [1] * 5 + [0] * 15),
        ("distress_6_yes", [1] * 6 + [0] * 14),
        ("alternating_10_yes", [1 if i % 2 == 0 else 0 for i in range(20)]),
        ("severe_20_yes", [1] * 20),
    ]

    for name, answers in cases:
        status, body = _req(
            "POST",
            f"{base_url}/api/diagnosis",
            headers=headers,
            json={"answers": answers},
        )
        msg = body.get("message") if isinstance(body, dict) else body
        meta = body.get("meta") if isinstance(body, dict) else None
        gejala = body.get("gejala") if isinstance(body, dict) else None
        print("POST /api/diagnosis", name, status, msg, meta)
        if isinstance(gejala, dict):
            positives = [k for k, v in gejala.items() if v]
            print("  positives:", positives)
        time.sleep(0.2)

    status, body = _req("GET", f"{base_url}/api/history", headers=headers)
    if isinstance(body, list):
        print("GET /api/history", status, f"count={len(body)}")
        if body:
            print("  latest:", json.dumps(body[0], ensure_ascii=False))
    else:
        print("GET /api/history", status, body)

    status, body = _req("GET", f"{base_url}/api/education")
    print("GET /api/education", status, f"count={len(body)}" if isinstance(body, list) else body)

    for symptom in ["somatik", "cemas", "depresi", "kognitif", "penurunan_energi"]:
        status, body = _req("GET", f"{base_url}/api/intervention/{symptom}")
        print(f"GET /api/intervention/{symptom}", status, body if status != 200 else "ok")


if __name__ == "__main__":
    main()

