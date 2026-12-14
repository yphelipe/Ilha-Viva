"""MCP de produção Ilha Viva. SDK oficial v1, stdio, sem servidor público.
Apenas leitura, diagnóstico e execução de testes/capturas autorizados por lista fixa.
Não gera arte, não chama PixelLab, não escreve saves reais, não faz commits.
"""
import hashlib
import pl
import io
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import unicodedata
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw
from mcp.server.fastmcp import FastMCP, Image as MCPImage

ROOT = Path(__file__).resolve().parents[1]
LIB = ROOT / "referencias/stardew_valley/biblioteca_mm17"
ART = ROOT / "godot/art"
MAX_PNG = 16 * 1024 * 1024
MAX_PIXELS = 2400000
Image.MAX_IMAGE_PIXELS = MAX_PIXELS
mcp = FastMCP("Ilha Viva Production", instructions=(
    "Diagnóstico local do Ilha Viva. Use consultas curtas; nenhum resultado é aprovação artística. "
    "Nunca envie imagens comerciais ao PixelLab. Não gasta créditos, não substitui CI nem playtest S23."
))

GATES = {
    "arte": "check_art.py",
    "escala": "check_escala.py",
    "personagens": "check_personagens.py",
    "mapa": "check_mapa_estrutura.py",
    "implantacao": "check_implantacao.py",
    "plantas": "check_plantas_funcionais.py",
    "interiores": "check_interiores_modulares.py",
    "culturas": "check_culturas_ativas.py",
}
GODOT_TESTS = {
    "qualidade": "qualidade_tests.gd",
    "conservacao": "conservacao_tests.gd",
    "sala_modular": "sala_modular_tests.gd",
    "obras": "obras_prop_tests.gd",
    "cena_social": "cena_social_tests.gd",
    "ferramentas": "ferramentas_melhoria_tests.gd",
    "lagoa": "lagoa_estoque_tests.gd",
    "batata_doce": "batata_doce_tests.gd",
    "interface": "ui_tests.gd",
}


def ler_json(p: Path) -> Any:
    return json.loads(p.read_text(encoding="utf-8"))


def texto_normal(v: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFKD", v.casefold()) if not unicodedata.combining(c))


def caminho_seguro(base: Path, rel: str) -> Path:
    """Recusa absolutos, travessia e links simbólicos que saiam da área autorizada."""
    p = Path(rel)
    if p.is_absolute() or ".." in p.parts:
        raise ValueError("caminho fora do escopo")
    alvo = (base / p).resolve()
    if not alvo.is_relative_to(base.resolve()) or not alvo.is_file():
        raise ValueError("arquivo não existe no escopo permitido")
    return alvo


def png(p: Path) -> Image.Image:
    if p.suffix.lower() != ".png" or p.stat().st_size > MAX_PNG:
        raise ValueError("PNG esperado, limite de 16 MiB")
    with Image.open(p) as im:
        if im.format != "PNG" or im.width * im.height > MAX_PIXELS:
            raise ValueError("imagem inválida ou acima do limite de pixels")
        return im.convert("RGBA")


def asset(ativo: str):
    # Só IDs exatos registrados no manifesto; nunca caminho livre.
    if len(ativo) > 180:
        raise ValueError("ID muito longo")
    man = ler_json(ART / "MANIFEST.json")["assets"]
    a = man.get(ativo)
    if not a:
        raise ValueError("ID de arte não consta no manifesto")
    p = Path(a["file"])
    try:
        rel = p.relative_to("godot/art")
    except ValueError:
        raise ValueError("arquivo do manifesto fora de godot/art") from None
    arq = caminho_seguro(ART, str(rel))
    return a, arq


def ambiente(tmp: Path | None = None) -> dict[str, str]:
    # Não propagar chaves de PixelLab, GitHub, Claude ou outros serviços.
    env = {k: os.environ[k] for k in ("PATH", "HOME", "LANG", "LC_ALL", "DISPLAY", "XAUTHORITY", "LD_LIBRARY_PATH", "SYSTEMROOT") if k in os.environ}
    env.update(PYTHONUTF8="1", PYTHONUNBUFFERED="1", GODOT_SILENCE_ROOT_WARNING="1")
    if tmp is not None:
        for key, name in (("XDG_DATA_HOME", "data"), ("XDG_CONFIG_HOME", "config"), ("XDG_CACHE_HOME", "cache")):
            pasta = tmp / name
            pasta.mkdir(exist_ok=True)
            env[key] = str(pasta)
        env["HOME"] = str(tmp)
    return env


def executar(args: list[str], limite: int, tmp: Path | None = None) -> dict:
    """Somente chamadas de ferramentas internas. Sem shell ou comando vindo do agente."""
    with tempfile.TemporaryFile() as log:
        kw = {"start_new_session": True} if os.name == "posix" else {}
        proc = subprocess.Popen(args, cwd=ROOT, env=ambiente(tmp), stdout=log, stderr=subprocess.STDOUT, **kw)
        expirou = False
        try:
            rc = proc.wait(timeout=limite)
        except subprocess.TimeoutExpired:
            expirou = True
            if os.name == "posix":
                try:
                    os.killpg(proc.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
            else:
                proc.kill()
            rc = proc.wait()
        log.seek(0, os.SEEK_END)
        tam = log.tell()
        log.seek(max(0, tam - 28000))
        cauda = log.read().decode("utf-8", "replace")
    ruins = [l for l in cauda.splitlines() if re.search(r"FALHA|DEFEITO|SCRIPT ERROR|Parse Error|ERROR:", l, re.I)]
    return {"ok": rc == 0 and not expirou and not any(re.search(r"SCRIPT ERROR|Parse Error|ERROR:", l) for l in ruins),
            "rc": rc, "timeout": expirou, "saida_truncada": tam > 28000,
            "alertas": [l[:240] for l in ruins[-10:]], "cauda": cauda[-2000:]}


def godot_exe() -> str:
    opcoes = [os.environ.get("GODOT", ""), shutil.which("godot") or "", shutil.which("godot4") or ""]
    for p in opcoes:
        if p and Path(p).is_file() and os.access(p, os.X_OK):
            return str(Path(p).resolve())
    raise ValueError("Godot não localizado. Defina GODOT com o caminho do executável e importe o projeto. Não é um teste aprovado.")


@mcp.tool()
def resumo_projeto() -> dict:
    """Snapshot local de mapa, manifesto e orçamento registrado. Não é saldo em tempo real."""
    lay = ler_json(ROOT / "godot/data/farm_layout.json")
    man = ler_json(ART / "MANIFEST.json")["assets"]
    led = ler_json(ROOT / "ledger/pixellab_ledger.json")
    lotes = {}
    for nome, regra in led["lots"].items():
        if not nome.startswith("H") or not regra.get("authorized") or regra.get("encerrado"):
            continue
        gasto = sum(float(e["actual"] if e.get("actual") is not None else e.get("estimate", 0))
                    for e in led["entries"] if e["lot"] == nome)
        lotes[nome] = {"usado": round(gasto, 2), "restante": None if pl.saldo_integral(led) else round(regra["cap"] - gasto, 2)}
    estados = {}
    for a in man.values():
        k = a.get("status", "sem_status")
        estados[k] = estados.get(k, 0) + 1
    return {"mapa": {"w": lay.get("w"), "h": lay.get("h"), "objetos": len(lay.get("objetos", lay.get("objects", []))),
                     "salas_extras": sorted(lay.get("salas", {}))},
            "manifesto": estados, "saldo_registrado": led.get("balance_verified"),
            "saldo_data": led.get("balance_verified_at"), "reserva": led["reserve"], "lotes": lotes,
            "pendentes": [e["id"] for e in led["entries"] if e.get("status") in ("reserved", "submitted")][:12],
            "nota": "Snapshot local; CI e aprovação de Yan são separadas. Não autoriza chamadas pagas."}


@mcp.tool()
def buscar_referencias(tema: str, limite: int = 6) -> dict:
    """Busca por tema/ID nas fichas e galerias Stardew versionadas, sem rede (máx. 12 resultados)."""
    if not 1 <= len(tema.strip()) <= 150:
        raise ValueError("tema deve ter de 1 a 150 caracteres")
    if not (LIB / "catalogo.json").exists():
        return {"disponivel": False, "nota": "Integrar a biblioteca MM17 primeiro."}
    d = ler_json(LIB / "catalogo.json")
    q = texto_normal(tema.strip())
    termos = re.findall(r"\w+", q)
    hits = []
    for r in d.get("fontes", []) + d.get("galerias", []) + d.get("midias", []):
        campos = " ".join(str(r.get(k, "")) for k in ("id", "titulo", "categoria", "estudar", "tipo"))
        corpus = texto_normal(campos)
        score = 5 * (q in corpus) + sum(t in corpus for t in termos)
        if texto_normal(r.get("id", "")) == q:
            score += 100
        if score:
            hits.append((score, r))
    hits.sort(key=lambda x: (-x[0], x[1]["id"]))
    out = [{k: r[k] for k in ("id", "titulo", "url", "estudar", "status", "categoria") if k in r}
           for _, r in hits[:max(1, min(limite, 12))]]
    return {"resultados": out, "total_encontrado": len(hits), "nota": "Índice de estudo. Abra e confirme a fonte; nunca usar seus pixels como entrada de geração."}


@mcp.tool()
def medir_sprite(ativo: str) -> dict:
    """Mede PNG registrado: caixa útil, transparência, cores, régua, hash e estado artístico."""
    a, p = asset(ativo)
    im = png(p)
    bb = im.getchannel("A").getbbox()
    w, h = (bb[2] - bb[0], bb[3] - bb[1]) if bb else (0, 0)
    cores = {px[:3] for px in im.getdata() if px[3] > 25}
    reg = ler_json(ROOT / "godot/data/regua_escala.json")
    cls = reg.get("ativos", {}).get(ativo)
    faixa = reg.get("classes", {}).get(cls, {})
    escala = None
    if faixa.get("w") and faixa.get("h"):
        escala = faixa["w"][0] <= w <= faixa["w"][1] and faixa["h"][0] <= h <= faixa["h"][1]
    return {"ativo": ativo, "canvas": [im.width, im.height], "util": [w, h], "bbox": list(bb) if bb else None,
            "cores_opacas": len(cores), "classe": cls, "faixa": {k: faixa[k] for k in ("w", "h") if k in faixa},
            "escala_ok": escala, "hash_ok": hashlib.sha256(p.read_bytes()).hexdigest() == a.get("sha256"),
            "status": a.get("status"), "motivo": a.get("motivo"), "ledger_id": a.get("ledger_id"),
            "nota": "Medida técnica, não aprovação estética. Ação, oclusão e âncora real exigem cena."}


@mcp.tool()
def comparar_sprites(ativos: list[str], zoom: int = 2) -> MCPImage:
    """Prancha de 2 a 4 PNGs do manifesto, todos no mesmo zoom inteiro, sem editar os originais."""
    if not 2 <= len(ativos) <= 4 or not 1 <= zoom <= 4:
        raise ValueError("use 2 a 4 IDs e zoom inteiro de 1 a 4")
    imagens = [(k, png(asset(k)[1])) for k in ativos]
    colunas = [max(160, im.width * zoom + 16) for _, im in imagens]
    largura, altura = sum(colunas), max(im.height for _, im in imagens) * zoom + 52
    if largura > 1800 or altura > 1200:
        raise ValueError("prancha muito grande; reduza zoom ou número de ativos")
    tela = Image.new("RGB", (largura, altura), (62, 73, 64))
    draw = ImageDraw.Draw(tela)
    x = 0
    for (k, im), col in zip(imagens, colunas):
        vis = im.resize((im.width * zoom, im.height * zoom), Image.Resampling.NEAREST)
        tela.paste(vis, (x + (col - vis.width) // 2, altura - 34 - vis.height), vis)
        draw.line((x + 4, altura - 32, x + col - 4, altura - 32), fill=(192, 197, 175))
        rotulo = k.split("/")[-1][:max(12, (col - 10) // 6)]
        draw.text((x + 5, altura - 28), rotulo, fill="white")
        draw.text((x + 5, altura - 14), f"{im.width}x{im.height} | {zoom}x", fill="white")
        x += col
    buf = io.BytesIO()
    tela.save(buf, format="PNG")
    return MCPImage(data=buf.getvalue(), format="png")


@mcp.tool()
def ver_evidencia(caminho: str) -> MCPImage:
    """Abre PNG de evidência dentro de Obsidian/evidencias ou qa_out, sem acesso a outros arquivos."""
    permitidos = ("Obsidian/evidencias", "qa_out")
    p = Path(caminho)
    for pref in permitidos:
        try:
            rel = p.relative_to(pref)
        except ValueError:
            continue
        im = png(caminho_seguro(ROOT / pref, str(rel)))
        buf = io.BytesIO()
        im.save(buf, format="PNG")
        return MCPImage(data=buf.getvalue(), format="png")
    raise ValueError("caminho deve começar por Obsidian/evidencias/ ou qa_out/")


@mcp.tool()
def auditar(gate: str) -> dict:
    """Executa uma checagem offline existente. Opções: arte, escala, personagens, mapa, implantacao, plantas, interiores, culturas. Sem shell."""
    if gate not in GATES:
        raise ValueError("gate desconhecido: " + ", ".join(GATES))
    script = ROOT / "tools" / GATES[gate]
    if not script.is_file():
        return {"ok": False, "disponivel": False, "nota": "Gate ainda não integrado ao checkout."}
    r = executar([sys.executable, str(script)], 75)
    return {"gate": gate, **r, "nota": "Não aprova arte nem substitui CI. Culturas usa o modo estrito, sem baseline temporária."}


@mcp.tool()
def testar_godot(teste: str) -> dict:
    """Roda um teste Godot existente e isolado: sala_modular, obras, cena_social, ferramentas, lagoa, batata_doce, interface, qualidade, conservacao."""
    if teste not in GODOT_TESTS:
        raise ValueError("teste fora da lista")
    nome = GODOT_TESTS[teste]
    if not (ROOT / "godot/scripts/tests" / nome).is_file():
        return {"ok": False, "disponivel": False, "nota": "Script ausente no checkout."}
    exe = godot_exe()
    with tempfile.TemporaryDirectory(prefix="ilha_mcp_test_") as d:
        r = executar([exe, "--headless", "--path", str(ROOT / "godot"),
                     "-s", "res://scripts/tests/" + nome], 100, Path(d))
    return {"teste": teste, **r, "nota": "Teste pontual, não é toda CI nem teste Android."}


@mcp.tool()
def capturar_cena(x: int, y: int, zoom: int = 2, hora: int = 10) -> MCPImage:
    """Renderiza cena real no Godot via QA existente. Posicionamento de diagnóstico (não caminhada), sol, sem save real."""
    lay = ler_json(ROOT / "godot/data/farm_layout.json")
    if not 0 <= x < int(lay["w"]) or not 0 <= y < int(lay["h"]):
        raise ValueError("coordenada fora do mapa")
    if not 1 <= zoom <= 3 or not 6 <= hora <= 23:
        raise ValueError("zoom 1 a 3; hora 6 a 23")
    exe = godot_exe()
    with tempfile.TemporaryDirectory(prefix="ilha_mcp_capture_") as d:
        temp = Path(d)
        out = temp / "qa"
        out.mkdir()
        cmd = [exe, "--path", str(ROOT / "godot"), "--resolution", "1170x540",
               "--rendering-driver", "opengl3", "--audio-driver", "Dummy",
               "--", f"--qa-captura=mcp:{x}:{y}:{zoom}:{hora}", f"--qa-out={out}"]
        if not os.environ.get("DISPLAY") and sys.platform.startswith("linux"):
            xvfb = shutil.which("xvfb-run")
            if not xvfb:
                raise ValueError("xvfb-run ausente. Instale Xvfb/Mesa ou use um display; não é captura validada.")
            cmd = [xvfb, "-a", "-s", "-screen 0 1170x540x24"] + cmd
        r = executar(cmd, 95, temp)
        p = out / "mcp.png"
        if not r["ok"] or "CAPTURA_FIM" not in r["cauda"] or not p.is_file():
            raise ValueError("Captura não concluída: " + str(r)[:1300])
        im = png(p)
        buf = io.BytesIO()
        im.save(buf, format="PNG")
        return MCPImage(data=buf.getvalue(), format="png")


if __name__ == "__main__":
    mcp.run(transport="stdio")
