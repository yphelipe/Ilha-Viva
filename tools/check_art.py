"""Auditoria de procedencia da arte (CI): todo PNG em godot/art/ precisa ter linha no MANIFEST com sha256 igual, origem registrada e custo; nenhuma linha orfa; nenhum arquivo fora do manifesto.
Tambem confere que o ledger fecha com o manifesto (ids de ledger existentes) e que a reserva vigente nao foi violada. Sai com codigo 1 em qualquer defeito. python tools/check_art.py"""
import hashlib, json, sys, pl
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
led = json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())
locais = json.loads((ROOT / "ledger/arte_local.json").read_text())["assets"]
erros = []
for chave in locais.keys() - man.keys():
    erros.append(f"{chave}: registro local sem manifesto")
ids = {e["id"] for e in led["entries"]}
liquidados = {}
for e in led["entries"]:
    if e["status"] == "settled":
        liquidados.setdefault((e["id"], e["job_id"]), []).append(e)
metodos = {"/create-image-pixflux", "/create-image-pixen", "/create-image-bitforge",
           "/create-tileset", "/create-character-v3", "/create-character-state",
           "/characters/animations", "/create-image-pro-flash", "/edit-image-pro-flash"}   # pro-flash: custo e origem PixelLab verificados na rodada H3 (15/12/2026)

arquivos = {str(p.relative_to(ROOT)) for p in (ROOT / "godot/art").rglob("*.png")}
# O ícone legado fica inventariado até existir um substituto aceito.
# O APK de teste não dá aprovação retroativa a essa pendência.
formatos = {".png", ".webp", ".jpg", ".jpeg", ".svg", ".tga", ".gif", ".bmp", ".avif", ".ico", ".dds"}
for p in (ROOT / "godot").rglob("*"):
    if p.suffix.lower() not in formatos or ".godot" in p.parts or not p.is_file():
        continue
    rel = p.relative_to(ROOT).as_posix()
    if rel == "godot/icon.svg" and hashlib.sha256(p.read_bytes()).hexdigest() == "0f2b43c9a6919f303ab0815b3dd98310dbf0c00fdae2470d54976570243bcc2f":
        print("PENDENCIA_VISUAL: icone SVG legado, substituir por PixelLab aprovado")
    elif rel not in arquivos:
        erros.append(f"{rel}: mídia visual fora do acervo PixelLab")
for k, a in man.items():
    p = ROOT / a["file"]
    if not p.exists():
        erros.append(f"{k}: arquivo ausente {a['file']}")
        continue
    if hashlib.sha256(p.read_bytes()).hexdigest() != a["sha256"]:
        erros.append(f"{k}: hash difere (arte alterada fora do pipeline)")
    if k in locais:
        registro = locais[k]
        receitas = {"sprites/r21_":"tools/desenho_2112.py", "sprites/r92_":"tools/desenho_atelies.py"}
        prefixo = next((p for p in receitas if k.startswith(p)), None)
        esperado = "Ilha Viva • desenho em pixels por coordenadas (Pillow)" if prefixo else "ImageGen + composição nativa Ilha Viva"
        if prefixo and (registro.get("originais") != [receitas[prefixo]] or
                        registro.get("geracao") != receitas[prefixo] + "::" + k.removeprefix(prefixo) or
                        registro.get("fonte_sha256") != hashlib.sha256((ROOT/receitas[prefixo]).read_bytes()).hexdigest()):
            erros.append(f"{k}: receita local ou hash da ferramenta inconsistente")
        if (a.get("source") != esperado or
                a.get("cost") != 0 or a.get("pixellab_job") or a.get("ledger_id") or
                not registro.get("geracao") or not registro.get("originais") or not registro.get("base") or
                a["file"] != f"godot/art/{k}.png" or
                any(registro.get(c) != a.get(c) for c in ("sha256", "w", "h"))):
            erros.append(f"{k}: origem local inconsistente")
        with p.open("rb") as img:
            header = img.read(24)
        if (header[:8] != b"\x89PNG\r\n\x1a\n" or
                int.from_bytes(header[16:20], "big") != a["w"] or
                int.from_bytes(header[20:24], "big") != a["h"]):
            erros.append(f"{k}: PNG ou dimensoes invalidas")
    elif not a.get("pixellab_job") or not a.get("ledger_id"):
        erros.append(f"{k}: sem job/ledger")
    elif a["ledger_id"] not in ids:
        erros.append(f"{k}: ledger_id inexistente {a['ledger_id']}")
    elif a["file"].startswith("godot/art/"):
        # Inclui os recortes de uma mesma folha. O custo é da folha original.
        pedidos = liquidados.get((a["ledger_id"], a["pixellab_job"]), [])
        if len(pedidos) != 1 or pedidos[0].get("endpoint") not in metodos:
            erros.append(f"{k}: sem pedido PixelLab liquidado correspondente")
        if a["file"] != f"godot/art/{k}.png":
            erros.append(f"{k}: caminho diverge da chave de runtime")
    if a.get("status") == "placeholder":
        erros.append(f"{k}: placeholder em producao")
# ---- DIRETRIZ CENTRAL (Stardew melhorado): toda arte aprovada exige comparacao registrada; pendencias aparecem em todo relatorio
pend = {"eliminatorio": [], "inferior": [], "nao_verificado": []}
for k, a in man.items():
    st = a.get("status")
    cmp_ = a.get("comparacao_stardew")
    if st == "aprovado_em_cena":
        if not cmp_ or cmp_.get("veredito") not in ("comparavel", "superior") or not cmp_.get("evidencia") or not cmp_.get("referencia"):
            erros.append(f"{k}: aprovado sem comparacao_stardew valida (veredito comparavel/superior + referencia + evidencia): diretriz central")
    elif st == "em_revisao_diretriz":
        if not cmp_ or cmp_.get("veredito") not in pend or not cmp_.get("plano"):
            erros.append(f"{k}: em_revisao_diretriz exige comparacao_stardew com veredito {list(pend)} e plano")
        else:
            pend[cmp_["veredito"]].append(k)
orf = arquivos - {a["file"] for a in man.values()}
for o in sorted(orf):
    erros.append(f"arquivo fora do manifesto (sem procedencia): {o}")
bal = led.get("balance_verified")
if bal is not None and bal < led["reserve"]:
    erros.append(f"reserva violada: saldo {bal} < {led['reserve']}")
for lot, d in led["lots"].items():
    gasto = sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0)) for e in led["entries"] if e["lot"] == lot)
    if not pl.saldo_integral(led) and gasto > d["cap"] + 1e-6:
        erros.append(f"lote {lot} acima do teto: {gasto} > {d['cap']}")
print(f"MANIFESTO {len(man)} ativos, {len(arquivos)} png, ledger {len(led['entries'])} entradas, saldo {bal}")
for e in erros:
    print("DEFEITO", e)
print("DIRETRIZ_STARDEW pendentes: eliminatorios=%d inferiores=%d nao_verificados=%d" % tuple(len(pend[x]) for x in ("eliminatorio", "inferior", "nao_verificado")))
_grupos = {}
for k in pend["eliminatorio"]:
    _g = "/".join(k.split("/")[:2]) if k.startswith("characters/") else k
    _grupos[_g] = _grupos.get(_g, 0) + 1
for g, n in _grupos.items():
    print(f"AVISO ELIMINATORIO (corrigir antes de avancar a arte): {g} ({n} ativos)")
print("ARTE_PROCEDENCIA_OK" if not erros else f"ARTE_PROCEDENCIA_FALHA {len(erros)}")
sys.exit(1 if erros else 0)
