"""
test_endpoints.py
Run this to verify all 3 endpoints work before the hackathon.

Usage:
    python test_endpoints.py
    python test_endpoints.py --url https://your-ngrok-url.ngrok.io
"""

import sys
import json
import urllib.request
import urllib.parse
import urllib.error

BASE_URL = "http://localhost:8000"

# Allow passing a custom URL
for i, arg in enumerate(sys.argv):
    if arg == "--url" and i + 1 < len(sys.argv):
        BASE_URL = sys.argv[i + 1].rstrip("/")

PASS = "✅"
FAIL = "❌"
WARN = "⚠️ "


def get(path):
    url = f"{BASE_URL}{path}"
    try:
        with urllib.request.urlopen(url, timeout=10) as r:
            return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        return e.code, {}
    except Exception as e:
        return 0, {"error": str(e)}


def post_json(path, data):
    url = f"{BASE_URL}{path}"
    body = json.dumps(data).encode()
    req = urllib.request.Request(
        url, data=body,
        headers={"Content-Type": "application/json"},
        method="POST"
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        return e.code, {}
    except Exception as e:
        return 0, {"error": str(e)}


def print_result(name, ok, detail=""):
    icon = PASS if ok else FAIL
    print(f"  {icon}  {name}")
    if detail:
        print(f"       {detail}")


def main():
    print(f"\n🌱  CashewAI Endpoint Tests")
    print(f"    Target: {BASE_URL}")
    print("=" * 45)
    all_passed = True

    # ── 1. Health ──────────────────────────────────────────────
    print("\n[1] Health check")
    status, body = get("/health")
    ok = status == 200 and body.get("status") == "ok"
    gemini_ok = body.get("gemini_configured", False)
    fallback = body.get("fallback_mode", True)
    print_result("Server is running", ok, f"HTTP {status}")
    if ok:
        if gemini_ok:
            print(f"  {PASS}  Gemini API key configured")
        else:
            print(f"  {WARN} Gemini not configured — fallback mode active")
        mode = "FALLBACK" if fallback else "LIVE"
        print(f"       Mode: {mode}")
    if not ok:
        all_passed = False
        print(f"\n  Server not reachable. Make sure you ran: python run.py")
        return

    # ── 2. Root ────────────────────────────────────────────────
    print("\n[2] Root endpoint")
    status, body = get("/")
    ok = status == 200 and "endpoints" in body
    print_result("GET / returns endpoint list", ok)
    if not ok:
        all_passed = False

    # ── 3. Pest Alert ──────────────────────────────────────────
    print("\n[3] Pest alert — GET /pest-alert?region=Ponda")
    status, body = get("/pest-alert?region=Ponda")
    ok = status == 200 and "overall_risk" in body
    risk = body.get("overall_risk", "N/A")
    humidity = body.get("weather", {}).get("humidity", "N/A")
    temp = body.get("weather", {}).get("temperature", "N/A")
    active = len(body.get("active_risks", []))
    mode = body.get("mode", "unknown")
    print_result(
        f"Risk level returned: {risk}",
        ok,
        f"Humidity {humidity}%, Temp {temp}°C | {active} active risks | mode={mode}"
    )
    if ok and active > 0:
        top = body["active_risks"][0]
        print(f"       Top threat: {top['pest']} ({top['risk_level']})")
    if not ok:
        all_passed = False

    # ── 4. Chat ────────────────────────────────────────────────
    print("\n[4] AI Chat — POST /chat (English)")
    status, body = post_json("/chat", {
        "message": "When should I harvest cashews in Goa?",
        "language": "english"
    })
    ok = status == 200 and "response" in body
    response_preview = body.get("response", "")[:80] + "..." if body.get("response") else "N/A"
    mode = body.get("mode", "unknown")
    print_result("Chat responded", ok, f'"{response_preview}" | mode={mode}')
    if not ok:
        all_passed = False

    # ── 5. Chat in Konkani ─────────────────────────────────────
    print("\n[5] AI Chat — POST /chat (Konkani)")
    status, body = post_json("/chat", {
        "message": "Maka mhaka cashew plantacher kitem problem asa?",
        "language": "konkani"
    })
    ok = status == 200 and "response" in body
    response_preview = body.get("response", "")[:80] + "..." if body.get("response") else "N/A"
    print_result("Konkani chat responded", ok, f'"{response_preview}"')
    if not ok:
        all_passed = False

    # ── 6. Diagnose without image (should 422) ─────────────────
    print("\n[6] Diagnose — POST /diagnose (no image — expect 422)")
    status, body = post_json("/diagnose", {})
    ok = status == 422  # Unprocessable entity — correct behaviour
    print_result("Returns 422 when no image sent", ok, f"HTTP {status}")
    if not ok:
        all_passed = False

    # ── Summary ────────────────────────────────────────────────
    print("\n" + "=" * 45)
    if all_passed:
        print(f"  {PASS}  All tests passed! Backend is ready.")
        print(f"\n  Share ngrok URL with Prathiksha for Flutter integration.")
        print(f"  Check ngrok_url.txt or http://localhost:4040\n")
    else:
        print(f"  {FAIL}  Some tests failed. Check output above.\n")


if __name__ == "__main__":
    main()
