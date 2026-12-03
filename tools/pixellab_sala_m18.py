"""M18 lote qualidade 800 (lot5): sala completa via POST /create-room sob o guard (reserva -> enviada -> conciliada por saldo).
  python3 tools/pixellab_sala_m18.py <id> "<tema>" [view] [pieces]
Custo anunciado: 20 gerações (+10 com pieces), cobrado só quando a sala fica pronta. Saída: godot/art_pixellab/m18/salas/<id>/ (JSON + PNGs)."""
import sys, json, time, datetime, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
def main(eid, tema, view="top-down", pieces=False, doors=None, style_room=None):
    est = 30.0 if pieces else 20.0
    ledger = P.load_ledger(); gens, _, _ = P.balance()
    ledger["balance_verified"] = gens
    ledger["balance_verified_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    req = {"id": eid, "phase": "lot5", "category": "furniture_objects", "estimate": est, "status": "reserved"}
    g = P.guard(ledger, req)
    if not g.get("ok"):
        P.save_ledger(ledger); print("GUARD BLOCK", g.get("errors"), g.get("blocks")); return None
    entry = dict(req, endpoint="/create-room", note="M18 lote qualidade: sala " + tema[:60], balance_before=gens, created=ledger["balance_verified_at"])
    ledger["entries"].append(entry); P.save_ledger(ledger)
    body = {"theme": tema, "view": view, "doors": doors or [{"side": "s", "col": 3, "row": 5}], "pieces": pieces, "name": eid}
    if style_room: body["style_room_id"] = style_room
    st, resp = P.call("POST", "/create-room", body)
    if st >= 300:
        after, _, _ = P.balance()
        entry.update({"status": "failed", "job_id": eid + ":http%d" % st, "actual": round(max(gens - after, 0), 3), "balance_after": after, "error": json.dumps(resp)[:400]})
        P.save_ledger(ledger); print("HTTP", st, json.dumps(resp)[:500]); return None
    rid = resp.get("room_id") or (resp.get("data") or {}).get("room_id")
    entry.update({"status": "submitted", "job_id": rid or eid + ":sync", "response_keys": list(resp.keys())}); P.save_ledger(ledger)
    print("room_id", rid, list(resp.keys()), flush=True)
    t0 = time.time(); last = {}
    while time.time() - t0 < 1500:
        time.sleep(15)
        st, last = P.call("GET", f"/rooms/{rid}")
        s = str(last.get("status", "")).lower()
        if st == 200 and s in ("completed", "failed", "error"): break
    time.sleep(8)
    after, _, _ = P.balance()
    ok = str(last.get("status", "")).lower() == "completed"
    entry.update({"status": "settled" if ok else "failed", "actual": round(max(gens - after, 0), 3), "balance_after": after})
    P.save_ledger(ledger)
    print(f"[{eid}] {entry['status']} cost={entry['actual']} balance {gens} -> {after}")
    out = P.ART / "m18" / "salas" / eid; out.mkdir(parents=True, exist_ok=True)
    (out / "sala.json").write_text(json.dumps(last, indent=1, ensure_ascii=False)[:200000])
    print("keys", list(last.keys()))
    return last
if __name__ == "__main__":
    a = sys.argv
    main(a[1], a[2], a[3] if len(a) > 3 else "top-down", (len(a) > 4 and a[4] == "pieces"))
