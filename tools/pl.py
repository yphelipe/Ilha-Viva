"""Cliente PixelLab do NOVO RPG (base limpa, 08/12/2026). Auth: PIXELLAB_HTTP_TOKEN1 via ambiente seguro.
Toda chamada paga passa por paid(): saldo real -> verificação de cobertura e duplicatas -> reserva no ledger -> chamada -> custo REAL = delta de saldo.
Ledger unico (so este arquivo escreve): ledger/pixellab_ledger.json. Manifesto de procedencia: godot/art/MANIFEST.json (job, fonte, dimensoes, sha256, custo, status).
Resposta crua e gravada ANTES de decodificar (licao do projeto anterior: a imagem pode vir no topo da resposta, como dict base64)."""
import base64, datetime, hashlib, json, math, os, struct, sys, tempfile, time, urllib.request, urllib.error, zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
LEDGER = ROOT / "ledger/pixellab_ledger.json"
MANIFEST = ROOT / "godot/art/MANIFEST.json"
BASE = "https://api.pixellab.ai/v2"
RESERVA = 0.0
TRAVA_DEBITOS = "Débitos PixelLab suspensos até nova autorização expressa de Yan."
TOKEN_ENV = "PIXELLAB_HTTP_TOKEN1"


# Codex Cloud: configurar PIXELLAB_HTTP_TOKEN1 como segredo HTTP para
# api.pixellab.ai. O proxy da plataforma substitui o marcador no HTTPS.
def _request(path, data=None, method=None, json_body=False):
    if not path.startswith("/") or path.startswith("//"):
        raise ValueError("Endpoint PixelLab deve ser relativo a /v2")
    # Uma chamada HTTP direta também passa pela trava. urllib assume POST se houver dados.
    if (method or ("POST" if data is not None else "GET")).upper() != "GET" and debitos_suspensos(load_ledger()):
        raise PermissionError(TRAVA_DEBITOS)
    token = os.environ.get(TOKEN_ENV)
    if not token or not token.isascii() or not token.isprintable() or " " in token:
        raise ValueError(f"{TOKEN_ENV} vazio ou invalido; revisar segredo HTTP")
    headers = {"Content-Type": "application/json"} if json_body else {}
    req = urllib.request.Request(BASE + path, data=data, method=method, headers=headers)
    # Nao encaminhar Authorization a um host de redirect/CDN.
    req.add_unredirected_header("Authorization", "Bearer " + token)
    return req


def call(method, path, body=None, timeout=180):
    data = json.dumps(body).encode() if body is not None else None
    req = _request(path, data=data, method=method, json_body=True)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
            return r.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        if e.code in (401, 403):
            return e.code, {"error": "Autenticacao PixelLab recusada; verificar segredo e conta, sem retry pago"}
        raw = e.read()
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:500].decode(errors="replace")}


def balance():
    st, b = call("GET", "/balance")
    if st != 200:
        raise RuntimeError(f"PixelLab HTTP {st}")
    subscription = b.get("subscription") if isinstance(b, dict) else None
    value = subscription.get("generations") if isinstance(subscription, dict) else None
    if type(value) not in (int, float) or not math.isfinite(value) or value < 0:
        raise ValueError("Saldo PixelLab inesperado")
    return float(value)


def debitos_suspensos(ledger):
    """Só uma liberação explícita habilita novos débitos. Sem prazo nem gatilho de saldo."""
    politica = ledger.get("politica_creditos", {})
    return not isinstance(politica, dict) or politica.get("novos_debitos") is not True


def saldo_integral(ledger):
    """Regime histórico das cotas para auditoria. A permissão de gasto é independente."""
    regra = ledger.get("politica_creditos", {})
    return (regra.get("modo") == "saldo_disponivel" and regra.get("autorizacao") == "Yan"
            and ledger.get("reserve") == 0)


def load_ledger():
    return json.loads(LEDGER.read_text())


def save_ledger(l):
    # O arquivo anterior permanece válido mesmo se a gravação falhar.
    LEDGER.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=LEDGER.name + ".", dir=LEDGER.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(json.dumps(l, indent=1, ensure_ascii=False) + "\n")
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, LEDGER)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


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
    req = _request(path, method="GET")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def paid(entry_id, lot, category, estimate, path, body, note="", familia="personagem", origens=None, custo_chave=None):
    """Uma chamada paga sob trava. Devolve (ok, resposta, entrada). Chamadas sincronas (pixen) e com job (tileset/personagem) sao tratadas.
    MM06: (1) o corpo e VALIDADO (schema oficial + regras de familia, pl_metodo.validar) antes de qualquer outra coisa: erro = nada e pago;
    (2) DRY-RUN POR PADRAO: sem PL_GO=1 so mostra o corpo validado e o custo estimado (nenhuma chamada, nenhum gasto)."""
    if os.environ.get("PL_GO") == "1" and debitos_suspensos(load_ledger()):
        return False, {"trava": [TRAVA_DEBITOS]}, None
    import pl_metodo
    contexto = pl_metodo.contexto_geracao(entry_id, lot, category, path, familia)
    erros_metodo = pl_metodo.validar(path, body, familia, origens, contexto=contexto)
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
        print(f"DRY-RUN [{entry_id}] {path} estimativa={estimate}{fonte} (validação local sem envio)\n  corpo validado:", json.dumps(resumo, ensure_ascii=False)[:900])
        return False, {"dry_run": True}, None
    # Exclusão entre processos: não medir o delta de saldo de duas chamadas ao mesmo tempo.
    lock = LEDGER.with_name(LEDGER.name + ".paid.lock")
    try:
        fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    except FileExistsError:
        return False, {"trava": ["outra chamada paga em andamento; se interrompida, reconciliar antes de remover o lock"]}, None
    try:
        with os.fdopen(fd, "w") as f:
            f.write(str(os.getpid()))
        return _paid_serial(entry_id, lot, category, estimate, path, body, note, custo_chave)
    finally:
        lock.unlink(missing_ok=True)


def _paid_serial(entry_id, lot, category, estimate, path, body, note, custo_chave):
    import pl_metodo
    l = load_ledger()
    if debitos_suspensos(l):
        return False, {"trava": [TRAVA_DEBITOS]}, None
    regras = l["lots"].get(lot)
    erros = []
    if not regras or not regras.get("authorized") or not regras.get("aceite_yan") or regras.get("encerrado"):
        print("TRAVA: lote inexistente, encerrado ou sem aceite explícito")
        return False, {"trava": ["lote inexistente, encerrado ou sem aceite explícito"]}, None
    if l.get("bloqueio_financeiro"):
        print("TRAVA: incidente financeiro não reconciliado")
        return False, {"trava": ["incidente financeiro não reconciliado"]}, None
    if any(e.get("status") in ("reserved", "submitted") for e in l["entries"]):
        print("TRAVA: chamada pendente: reconciliar job e saldo antes de nova cobrança")
        return False, {"trava": ["chamada pendente: reconciliar job e saldo antes de nova cobrança"]}, None
    if category not in regras.get("categories", {}):
        print("TRAVA: categoria sem orçamento explícito:", category)
        return False, {"trava": ["categoria sem orçamento explícito: " + category]}, None
    integral = saldo_integral(l)
    cap = float(regras["cap"])
    cat_cap = float(regras["categories"][category])
    nominal = float(estimate)
    if not math.isfinite(nominal) or nominal <= 0:
        return False, {"trava": ["estimativa inválida"]}, None
    # Não confiar em uma estimativa menor que o custo já observado.
    ch = custo_chave
    if path == "/create-character-state":
        ch = "estado_personagem"
    elif path == "/create-image-bitforge":
        ch = "bitforge"
    reserva_chamada = max(nominal, float(pl_metodo.CUSTOS[ch]["valor"])) if ch else nominal
    desconhecido = bool(ch and not pl_metodo.custo_verificado(ch))
    if desconhecido:
        cal = regras.get("calibracoes", {}).get(ch, {})
        limite = cal.get("reserva_maxima")
        if (not cal.get("autorizada") or cal.get("categoria") != category
                or not isinstance(limite, (int, float)) or isinstance(limite, bool)
                or not math.isfinite(limite) or limite < reserva_chamada
                or os.environ.get("PL_CUSTO_NAO_VERIFICADO") != "1"):
            return False, {"trava": ["custo desconhecido: exige autorização explícita de UMA calibração com reserva máxima no ledger"]}, None
        if any(e.get("lot") == lot and e.get("custo_chave") == ch for e in l["entries"]):
            return False, {"trava": ["calibração única já utilizada; revisar custo e autorização"]}, None
        reserva_chamada = float(limite)
    estimate = reserva_chamada
    digest = hashlib.sha256(json.dumps([path,body], sort_keys=True, separators=(",",":")).encode()).hexdigest()
    if any(x.get("request_sha256") == digest for x in l["entries"]):
        return False, {"trava": ["mesmo corpo já enviado"]}, None
    bal = balance()
    if integral and not math.isclose(bal, l["balance_verified"], abs_tol=1e-6, rel_tol=0):
        return False, {"trava": ["saldo diverge do ledger, reconciliar"]}, None
    l["balance_verified"], l["balance_verified_at"] = bal, datetime.datetime.now(datetime.timezone.utc).isoformat()
    spent = lot_spent(l, lot)
    cat_spent = sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0)) for e in l["entries"] if e["lot"] == lot and e["category"] == category)

    if any(e["id"] == entry_id and not (e.get("status") == "failed" and float(e.get("actual") or 0) == 0.0) for e in l["entries"]):   # repetir so apos falha de validacao NAO cobrada (diagnosticada)
        erros.append("id duplicado (nada de gerar de novo sem diagnostico: use outro id deliberado)")
    if not math.isfinite(bal) or bal - estimate < max(0, l["reserve"]):
        erros.append(f"saldo insuficiente, reserva de {l['reserve']}: saldo {bal}, estimativa {estimate}")
    if not integral and spent + estimate > cap:
        erros.append(f"estouraria o teto do lote {lot}: gasto {spent} + {estimate} > {cap}")
    if not integral and cat_cap is not None and cat_spent + estimate > cat_cap:
        erros.append(f"estouraria o teto da categoria {category}: {cat_spent} + {estimate} > {cat_cap}")
    if not l["lots"][lot].get("authorized") or not l["lots"][lot].get("aceite_yan"):
        erros.append(f"lote {lot} sem aceite explicito do Yan (registrar aceite_yan=true no ledger SO apos autorizacao dele)")
    if erros:
        save_ledger(l)
        print("TRAVA:", "; ".join(erros))
        return False, {"trava": erros}, None
    e = {"id": entry_id, "lot": lot, "category": category, "estimate": estimate, "estimate_nominal": nominal,
         "custo_chave": ch, "status": "reserved", "endpoint": path, "note": note, "balance_before": bal,
         "request_sha256": digest, "created": l["balance_verified_at"]}
    l["entries"].append(e)
    save_ledger(l)
    st, resp = call("POST", path, body)
    raw_dir = ROOT / "godot/art/_respostas"
    raw_dir.mkdir(parents=True, exist_ok=True)
    (raw_dir / f"{entry_id}.json").write_text(json.dumps(resp)[:6_000_000])
    jobs = resp.get("background_job_ids") or []
    job = resp.get("background_job_id") or (resp.get("data") or {}).get("background_job_id") or resp.get("job_id") or ("+".join(jobs) if jobs else None)
    if st >= 300:
        e.update({"status": "failed", "job_id": f"{entry_id}:http{st}", "error": json.dumps(resp)[:300]})
        _liquidar(l, e, balance(), False)
        print("HTTP", st, json.dumps(resp)[:400])
        return False, resp, e
    e.update({"status": "submitted", "job_id": job or f"{entry_id}:sync"})
    save_ledger(l)
    result = resp
    if jobs or (job and not images_in(resp, [])):
        for j in (jobs or [job]):
            terminal = False
            for _ in range(120):
                s2, r2 = call("GET", f"/background-jobs/{j}")
                if s2 == 200 and str(r2.get("status")).lower() in ("completed", "failed"):
                    result = r2
                    terminal = True
                    break
                time.sleep(6)
            if not terminal:
                # Não transformar timeout em sucesso nem perder a reserva.
                e["pendencia"] = "job sem estado terminal; reconciliar antes de novas chamadas"
                e["jobs"] = jobs or [job]
                save_ledger(l)
                return False, {"pendente": True, "job_id": j}, e
        (raw_dir / f"{entry_id}.json").write_text(json.dumps(result)[:6_000_000])
    time.sleep(8)  # o saldo atualiza com atraso
    after = balance()
    ok = str((result or {}).get("status", "completed")).lower() in ("completed", "complete", "done", "succeeded")
    _liquidar(l, e, after, ok)
    print(f"[{entry_id}] {e['status']} custo={e['actual']} saldo {bal} -> {after}")
    return ok, result, e


def _liquidar(l, e, after, ok):
    # Uma API externa pode cobrar acima do reservado. Não há como prometer um
    # limite remoto absoluto sem uma cotação/teto do fornecedor. Se ocorrer,
    # registrar o delta real, bloquear todos os lotes e exigir reconciliação.
    e.update({"status": "settled" if ok else "failed",
              "actual": round(max(float(e["balance_before"]) - after, 0), 3),
              "balance_after": after})
    for i, x in enumerate(l["entries"]):
        if x["id"] == e["id"] and x.get("created") == e["created"]:
            l["entries"][i] = e
    l["balance_verified"] = after
    l["balance_verified_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    regras = l["lots"][e["lot"]]
    categoria = e["category"]
    gasto_cat = sum(float(x.get("actual") if x.get("actual") is not None else x.get("estimate", 0))
                    for x in l["entries"] if x["lot"] == e["lot"] and x["category"] == categoria)
    motivos = []
    if e["actual"] > e["estimate"] + 1e-6:
        motivos.append("cobrança acima da reserva da chamada")
    if not saldo_integral(l) and lot_spent(l, e["lot"]) > regras["cap"] + 1e-6:
        motivos.append("teto do lote ultrapassado")
    if not saldo_integral(l) and gasto_cat > regras["categories"][categoria] + 1e-6:
        motivos.append("teto da categoria ultrapassado")
    if after > e["balance_before"] or (ok and e["actual"] == 0):
        motivos.append("saldo sem débito confirmado ou com mudança externa")
    if after < max(0, l["reserve"]):
        motivos.append("reserva protegida violada")
    if motivos:
        regras["encerrado"] = True
        l["bloqueio_financeiro"] = {"entry_id": e["id"], "lot": e["lot"], "motivos": motivos,
                                    "actual": e["actual"], "reservado": e["estimate"],
                                    "data": l["balance_verified_at"]}
        print("BLOQUEIO FINANCEIRO:", "; ".join(motivos), "- nenhuma chamada nova até reconciliação.")
    save_ledger(l)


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
