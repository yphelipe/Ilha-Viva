"""PixelLab REST client with budget control for Ilha Viva M06 (CP-40/CP-45).

Auth: the sandbox proxy injects the credential for api.pixellab.ai; no token is read, stored
or printed here. Every PAID call goes through `paid()`:
  1. real balance read (GET /v2/balance) -> ledger.balance_verified
  2. official guard tools/pixellab_budget_m06.mjs (auditBudget) with the request reserved
  3. entry reserved -> job submitted (job_id) -> polled -> settled with ACTUAL cost = balance delta
  4. originals downloaded (RGBA PNG) with SHA-256 into godot/art_pixellab/<id>/ and logged
Free calls (get/list/rename/estimate<=0.1) do not use `paid()`.
The ledger is godot/design/pixellab_ledger.json and is committed (no URLs, no secrets).
"""
import base64, datetime, hashlib, json, subprocess, sys, tempfile, time
import urllib.request, urllib.error
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEDGER = ROOT / "godot/design/pixellab_ledger.json"
ART = ROOT / "godot/art_pixellab"
BASE = "https://api.pixellab.ai/v2"
PERIOD = "2026-12 ciclo Tier 1 Pixel Apprentice"


def call(method, path, body=None, timeout=120):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method,
                                 headers={"Authorization": "Bearer proxy", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
            return r.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read()
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:500].decode(errors="replace")}


def balance():
    st, b = call("GET", "/balance")
    assert st == 200, (st, b)
    sub = b.get("subscription", {})
    return float(sub.get("generations", 0.0)), float(sub.get("total", 0.0)), b


def load_ledger():
    if LEDGER.exists():
        return json.loads(LEDGER.read_text())
    return {"schema": 1, "period": PERIOD, "balance_verified": None, "balance_verified_at": None,
            "pilot_approved": False, "entries": []}


def save_ledger(l):
    LEDGER.write_text(json.dumps(l, indent=1, ensure_ascii=False))


def guard(ledger, request):
    with tempfile.TemporaryDirectory() as d:
        lp, rp = Path(d) / "l.json", Path(d) / "r.json"
        lp.write_text(json.dumps(ledger))
        rp.write_text(json.dumps(request))
        p = subprocess.run(["node", str(ROOT / "tools/pixellab_budget_m06.mjs"), str(lp), str(rp)], capture_output=True, text=True)
        try:
            return json.loads(p.stdout)
        except Exception:
            return {"ok": False, "errors": [p.stderr[:300]], "blocks": []}


def b64(path):
    return {"type": "base64", "base64": base64.b64encode(Path(path).read_bytes()).decode(), "format": "png"}


def download(url, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(url, timeout=120) as r:
        raw = r.read()
    dest.write_bytes(raw)
    return hashlib.sha256(raw).hexdigest()


def wait_job(job_id, timeout=900, every=8):
    t0 = time.time()
    last = None
    while time.time() - t0 < timeout:
        st, j = call("GET", f"/background-jobs/{job_id}")
        last = j
        status = (j.get("status") or "").lower()
        if st == 200 and status in ("completed", "complete", "done", "succeeded", "failed", "error", "cancelled"):
            return j
        time.sleep(every)
    return last


def paid(entry_id, category, phase, estimate, path, body, note="", poll=True):
    """Runs one paid call under the budget guard. Returns (ok, response, entry)."""
    ledger = load_ledger()
    gens, total, _ = balance()
    ledger["balance_verified"] = gens
    ledger["balance_verified_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    request = {"id": entry_id, "phase": phase, "category": category, "estimate": estimate, "status": "reserved"}
    g = guard(ledger, request)
    if not g.get("ok"):
        save_ledger(ledger)
        print("GUARD BLOCK", entry_id, g.get("errors"), g.get("blocks"))
        return False, {"guard": g}, None
    entry = {"id": entry_id, "phase": phase, "category": category, "estimate": estimate, "status": "reserved",
             "endpoint": path, "note": note, "balance_before": gens, "created": ledger["balance_verified_at"]}
    ledger["entries"].append(entry)
    save_ledger(ledger)
    st, resp = call("POST", path, body)
    jobs = resp.get("background_job_ids") or []
    job = resp.get("background_job_id") or (resp.get("data") or {}).get("background_job_id") or resp.get("job_id") or ("+".join(jobs) if jobs else None)
    if st >= 300:
        after, _, _ = balance()
        entry.update({"status": "failed", "job_id": entry_id + ":http%d" % st, "actual": round(max(gens - after, 0), 3),
                      "balance_after": after, "error": json.dumps(resp)[:400]})
        save_ledger(ledger)
        print("HTTP", st, json.dumps(resp)[:500])
        return False, resp, entry
    entry.update({"status": "submitted", "job_id": job or entry_id + ":sync", "response_keys": list(resp.keys())})
    save_ledger(ledger)
    result = resp
    if poll and jobs:
        results = [wait_job(j) for j in jobs]
        result = {"status": "completed" if all((r or {}).get("status") == "completed" for r in results) else "failed", "jobs": results,
                  "animation_group_id": resp.get("animation_group_id")}
    elif poll and job:
        result = wait_job(job)
    import time as _t
    _t.sleep(8)   # o saldo atualiza com atraso depois do job (cobrança tardia observada no M07)
    after, _, _ = balance()
    final = (result or {}).get("status", "completed")
    ok = str(final).lower() in ("completed", "complete", "done", "succeeded")
    entry.update({"status": "settled" if ok else "failed", "actual": round(max(gens - after, 0), 3), "balance_after": after})
    save_ledger(ledger)
    print(f"[{entry_id}] {entry['status']} cost={entry['actual']} balance {gens} -> {after}")
    return ok, result if poll else resp, entry


if __name__ == "__main__":
    g, t, raw = balance()
    print(json.dumps({"generations": g, "total": t, "plan": raw.get("subscription", {}).get("plan")}))


def save_frames(job_results, directions, dest):
    """job_results: completed job dicts in the order of `directions`. Writes <dir>_<NN>.png, returns manifest."""
    dest = Path(dest)
    dest.mkdir(parents=True, exist_ok=True)
    man = {}
    for d, r in zip(directions, job_results):
        frames = (r.get("last_response") or {}).get("images") or []
        out = []
        for i, f in enumerate(frames):
            raw = base64.b64decode(f["base64"])
            p = dest / f"{d}_{i:02}.png"
            p.write_bytes(raw)
            out.append({"file": p.name, "sha256": hashlib.sha256(raw).hexdigest(), "width": f.get("width")})
        man[d] = out
    (dest / "manifest.json").write_text(json.dumps(man, indent=1))
    return man
