"""Cliente PixelLab do NOVO RPG (base limpa, 08/12/2026). Auth: o proxy da sessao injeta a credencial (nada e lido/guardado aqui).
Toda chamada paga passa por paid(): saldo real -> trava (reserva 300 + teto do lote) -> reserva no ledger -> chamada -> custo REAL = delta de saldo.
Ledger unico (so este arquivo escreve): ledger/pixellab_ledger.json. Manifesto de procedencia: godot/art/MANIFEST.json (job, fonte, dimensoes, sha256, custo, status).
Resposta crua e gravada ANTES de decodificar (licao do projeto anterior: a imagem pode vir no topo da resposta, como dict base64)."""
import base64, datetime, hashlib, json, os, struct, sys, time, urllib.request, urllib.error, zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
LEDGER = ROOT / "ledger/pixellab_ledger.json"
MANIFEST = ROOT / "godot/art/MANIFEST.json"
BASE = "https://api.pixellab.ai/v2"
RESERVA = 300.0


def call(method, path, body=None, timeout=180):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method, headers={"Authorization": "Bearer proxy", "Content-Type": "application/json"})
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
    return float(b.get("subscription", {}).get("generations", 0.0))


def load_ledger():
    return json.loads(LEDGER.read_text())


def save_ledger(l):
    LEDGER.write_text(json.dumps(l, indent=1, ensure_ascii=False) + "\n")


def lot_spent(l, lot):
    return sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0)) for e in l["entries"] if e["lot"] == lot and e["status"] in ("reserved", "submitted", "settled", "failed"))


def images_in(o, acc):
    """Coleta PNGs base64 (dict {'base64':..} ou string iVBOR...) em qualquer ponto da resposta."""
    if isinstance(o, dict):
        if isinstance(o.get("base64"), str) and o["base64"][:8] == "iVBORw0K":
            acc.append(o["base64"])
        else:
            for v in o.values():
                images_in(v, acc)
    elif isinstance(o, list):
        for v in o:
            images_in(v, acc)
    elif isinstance(o, str) and len(o) > 200 and o[:8] == "iVBORw0K":
        acc.append(o)
    return acc


def png_size(b):
    return struct.unpack(">II", b[16:24])


def get_bytes(path, timeout=120):
    """GET autenticado de bytes (ex.: /characters/<id>/zip). Unico ponto de download: os testes o substituem por uma API simulada."""
    req = urllib.request.Request(BASE + path, headers={"Authorization": "Bearer proxy"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def paid(entry_id, lot, category, estimate, path, body, note="", familia="personagem", origens=None, custo_chave=None):
    """Uma chamada paga sob trava. Devolve (ok, resposta, entrada). Chamadas sincronas (pixen) e com job (tileset/personagem) sao tratadas.
    MM06: (1) o corpo e VALIDADO (schema oficial + regras de familia, pl_metodo.validar) antes de qualquer outra coisa: erro = nada e pago;
    (2) DRY-RUN POR PADRAO: sem PL_GO=1 so mostra o corpo validado e o custo estimado (nenhuma chamada, nenhum gasto)."""
    import pl_metodo
    erros_metodo = pl_metodo.validar(path, body, familia, origens)
    if erros_metodo:
        print("METODO REPROVADO (nada foi pago):"); [print("  -", x) for x in erros_metodo]
        return False, {"metodo": erros_metodo}, None
    if custo_chave:
        c = pl_metodo.CUSTOS[custo_chave]
        if c["fonte"] == "nao_verificado" and os.environ.get("PL_GO") == "1" and os.environ.get("PL_CUSTO_NAO_VERIFICADO") != "1":
            print(f"CUSTO NAO VERIFICADO ({custo_chave}: {c['base']}): nada foi pago. Autorize UMA chamada de calibracao (PL_CUSTO_NAO_VERIFICADO=1) e confira o delta de saldo no ledger.")
            return False, {"custo_nao_verificado": custo_chave}, None
    if os.environ.get("PL_GO") != "1":
        resumo = {k: (v if not isinstance(v, (dict, list)) or len(json.dumps(v)) < 200 else "<%d bytes>" % len(json.dumps(v))) for k, v in body.items()}
        fonte = f" fonte_custo={pl_metodo.CUSTOS[custo_chave]['fonte']}" if custo_chave else ""
        print(f"DRY-RUN [{entry_id}] {path} estimativa={estimate}{fonte} (defina PL_GO=1 SO apos autorizacao explicita do Yan)\n  corpo validado:", json.dumps(resumo, ensure_ascii=False)[:900])
        return False, {"dry_run": True}, None
    l = load_ledger()
    bal = balance()
    l["balance_verified"], l["balance_verified_at"] = bal, datetime.datetime.now(datetime.timezone.utc).isoformat()
    cap = l["lots"][lot]["cap"]
    cat_cap = l["lots"][lot]["categories"].get(category)
    spent = lot_spent(l, lot)
    cat_spent = sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0)) for e in l["entries"] if e["lot"] == lot and e["category"] == category)
    erros = []
    if any(e["id"] == entry_id and not (e.get("status") == "failed" and float(e.get("actual") or 0) == 0.0) for e in l["entries"]):   # repetir so apos falha de validacao NAO cobrada (diagnosticada)
        erros.append("id duplicado (nada de gerar de novo sem diagnostico: use outro id deliberado)")
    if bal - estimate < l["reserve"]:
        erros.append(f"violaria a reserva intocavel de {l['reserve']}: saldo {bal}, estimativa {estimate}")
    if spent + estimate > cap:
        erros.append(f"estouraria o teto do lote {lot}: gasto {spent} + {estimate} > {cap}")
    if cat_cap is not None and cat_spent + estimate > cat_cap:
        erros.append(f"estouraria o teto da categoria {category}: {cat_spent} + {estimate} > {cat_cap}")
    if not l["lots"][lot].get("authorized") or not l["lots"][lot].get("aceite_yan"):
        erros.append(f"lote {lot} sem aceite explicito do Yan (registrar aceite_yan=true no ledger SO apos autorizacao dele)")
    if erros:
        save_ledger(l)
        print("TRAVA:", "; ".join(erros))
        return False, {"trava": erros}, None
    e = {"id": entry_id, "lot": lot, "category": category, "estimate": estimate, "status": "reserved", "endpoint": path, "note": note, "balance_before": bal,
         "created": l["balance_verified_at"]}
    l["entries"].append(e)
    save_ledger(l)
    st, resp = call("POST", path, body)
    raw_dir = ROOT / "godot/art/_respostas"
    raw_dir.mkdir(parents=True, exist_ok=True)
    (raw_dir / f"{entry_id}.json").write_text(json.dumps(resp)[:6_000_000])
    jobs = resp.get("background_job_ids") or []
    job = resp.get("background_job_id") or (resp.get("data") or {}).get("background_job_id") or resp.get("job_id") or ("+".join(jobs) if jobs else None)
    if st >= 300:
        e.update({"status": "failed", "job_id": f"{entry_id}:http{st}", "actual": round(max(bal - balance(), 0), 3), "error": json.dumps(resp)[:300]})
        save_ledger(l)
        print("HTTP", st, json.dumps(resp)[:400])
        return False, resp, e
    e.update({"status": "submitted", "job_id": job or f"{entry_id}:sync"})
    save_ledger(l)
    result = resp
    if jobs or (job and not images_in(resp, [])):
        for j in (jobs or [job]):
            for _ in range(120):
                s2, r2 = call("GET", f"/background-jobs/{j}")
                if s2 == 200 and str(r2.get("status")).lower() in ("completed", "failed"):
                    result = r2
                    break
                time.sleep(6)
        (raw_dir / f"{entry_id}.json").write_text(json.dumps(result)[:6_000_000])
    time.sleep(8)  # o saldo atualiza com atraso
    after = balance()
    ok = str((result or {}).get("status", "completed")).lower() in ("completed", "complete", "done", "succeeded")
    e.update({"status": "settled" if ok else "failed", "actual": round(max(bal - after, 0), 3), "balance_after": after})
    l = load_ledger()
    for i, x in enumerate(l["entries"]):
        if x["id"] == entry_id and x.get("created") == e["created"]:   # so a propria entrada (retentativa apos falha nao duplica)
            l["entries"][i] = e
    l["balance_verified"] = after
    save_ledger(l)
    print(f"[{entry_id}] {e['status']} custo={e['actual']} saldo {bal} -> {after}")
    return ok, result, e


def register(asset_id, path, entry, source, note="", status="candidato"):
    """Manifesto de procedencia: nada entra no jogo sem linha aqui (job, fonte, dimensoes, sha256, custo, status)."""
    register_many([(asset_id, path)], entry, source, note, status)


def register_many(itens, entry, source, note="", status="candidato", notas=None):
    """Registra VARIOS ativos numa so leitura/escrita do manifesto (itens = [(asset_id, caminho_relativo)]). notas = {asset_id: texto} (ex.: falhas do verificador).
    Todo quadro gerado e registrado, aprovado ('candidato') ou nao ('rejeitado'): a procedencia e o custo nao se perdem."""
    m = json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {"schema": 1, "assets": {}}
    for it in itens:
        asset_id, path = it[0], it[1]
        entry_i = it[2] if len(it) > 2 else entry
        p = ROOT / path
        b = p.read_bytes()
        w, h = png_size(b) if p.suffix == ".png" else (None, None)
        m["assets"][asset_id] = {"file": path, "w": w, "h": h, "sha256": hashlib.sha256(b).hexdigest(), "pixellab_job": entry_i.get("job_id") if entry_i else None,
                                  "ledger_id": entry_i.get("id") if entry_i else None, "cost": entry_i.get("actual") if entry_i else None, "source": source,
                                  "status": status, "note": (notas or {}).get(asset_id, note)}
    MANIFEST.write_text(json.dumps(m, indent=1, ensure_ascii=False) + "\n")
