"""MM58 | Executor seguro da fila PixelLab.

Modo normal: validacao e dry-run por item, sem cobranca.
--executar: exige token no ambiente autenticado, consulta saldo remoto e
chama a infraestrutura PixelLab existente. Somente UM item por invocacao.
Nao altera diretivas artisticas nem promove automaticamente o ativo.
"""
import argparse
import pl
import hashlib
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILA = ROOT / "tools/mm58_pixellab_fila.json"
LEDGER = ROOT / "ledger/pixellab_ledger.json"
STATUS = {"piloto", "apos_piloto"}
FAMILIAS = {"objeto", "retrato"}
MODELOS = {"pixflux", "bitforge"}
CUSTO_ESTIMADO = {"pixflux": 1.0, "bitforge": 1.0}


def dados():
    return json.loads(FILA.read_text(encoding="utf-8")), json.loads(LEDGER.read_text(encoding="utf-8"))


def gasto(ledger, lote, categoria=None):
    return sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0))
               for e in ledger["entries"] if e.get("lot") == lote and
               (categoria is None or e.get("category") == categoria))


PILOTOS = ("placa_ponta_mm58", "pandano_ponta_mm58", "retrato_lucia_sorriso_mm58")


def piloto_aprovado(item, ledger, assets):
    rid = item["id"]
    registro = assets.get("sprites/" + rid, {})
    arquivo = "godot/art/sprites/" + rid + ".png"
    caminho = ROOT / arquivo
    lid = item["lot"] + "_" + rid
    return (registro.get("status") == "aprovado_em_cena"
            and registro.get("file") == arquivo and registro.get("ledger_id") == lid
            and any(e["id"] == lid and e["status"] == "settled" for e in ledger["entries"])
            and caminho.is_file() and registro.get("sha256") == hashlib.sha256(caminho.read_bytes()).hexdigest())


def amostra_externa(item, ledger, assets):
    """Um recibo íntegro encerra o pedido. Não dá aceite à arte."""
    rid = item["id"]
    lid = item["lot"] + "_" + rid
    registros = [e for e in ledger["entries"] if e["id"] == lid]
    if len(registros) != 1:
        return False
    e = registros[0]
    if (e["status"] != "settled" or e.get("category") != item["category"]
            or e.get("lot") != item["lot"] or not e.get("job_id")
            or e.get("actual") != CUSTO_ESTIMADO[item["motor"]]):
        return False
    for pasta, estado in [("candidatos", "candidato"), ("rejeitados", "rejeitado")]:
        chave = f"{pasta}/mm58/{rid}"
        a = assets.get(chave, {})
        arquivo = f"art_{chave}.png"
        path = ROOT / arquivo
        if (a.get("file") == arquivo and a.get("ledger_id") == lid and
                a.get("pixellab_job") == e["job_id"] and a.get("status") == estado and
                path.is_file() and a.get("sha256") == hashlib.sha256(path.read_bytes()).hexdigest()):
            return True
    return False


# Autorização específica de 13/12. Um único teste externo por subfamília.
ENSAIOS = PILOTOS[1:] + ("banco_mirante_mm58", "rocha_mare_mm58",
                         "rede_boias_ponta_mm58", "taboa_ponta_mm58")


def validar(fila, ledger, alvo_pago=None, independente=False):
    erros = []
    if fila.get("schema") != 1 or fila.get("minimum_reserve") != 300:
        erros.append("schema ou reserva incorretos")
    if not pl.saldo_integral(ledger) and ledger.get("reserve", 0) < 300:
        erros.append("reserva remota do ledger menor que 300")
    if ledger.get("bloqueio_financeiro"):
        erros.append("incidente financeiro no ledger")
    pendentes = [e.get("id") for e in ledger.get("entries", []) if e.get("status") in ("reserved", "submitted")]
    if pendentes:
        erros.append("jobs ou lancamentos pendentes; reconciliar antes de gerar")
    if not isinstance(fila.get("items"), list) or len(fila["items"]) < 3:
        erros.append("fila incompleta")
        return erros
    if tuple(i.get("id") for i in fila["items"] if i.get("status") == "piloto") != PILOTOS:
        erros.append("ordem ou identidade dos pilotos alterada")
    assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text(encoding="utf-8"))["assets"]
    aprovados = set()
    conciliados = set()
    vistos = set()
    compromissos = defaultdict(float)
    historicos = {e.get("id") for e in ledger.get("entries", [])}
    for item in fila["items"]:
        rid = item.get("id", "")
        modelo = item.get("motor")
        familia = item.get("family")
        lot = item.get("lot")
        categoria = item.get("category")
        if not isinstance(rid, str) or not re.fullmatch(r"[a-z][a-z0-9_]{7,79}_mm58", rid) or rid in vistos:
            erros.append("id invalido ou duplicado: " + str(rid))
            continue
        vistos.add(rid)
        if item.get("status") not in STATUS or modelo not in MODELOS or familia not in FAMILIAS:
            erros.append(rid + ": metodo/status/familia invalido")
            continue
        tamanho = item.get("size", [])
        if not isinstance(tamanho, list) or len(tamanho) != 2 or any(type(n) is not int or n < 16 or n > 200 or n % 2 for n in tamanho) or tamanho[0] * tamanho[1] < 1024:
            erros.append(rid + ": tamanho nao suportado")
        if not isinstance(item.get("front"), bool) or item.get("view") not in ["side", "low top-down", "high top-down"]:
            erros.append(rid + ": geometria/visao invalida")
        if item.get("front") and item["view"] != "side":
            erros.append(rid + ": objeto frontal exige vista side")
        if len(str(item.get("description", ""))) < 150 or len(str(item.get("usage", ""))) < 50:
            erros.append(rid + ": descricao/uso insuficiente")
        if rid in PILOTOS and piloto_aprovado(item, ledger, assets):
            aprovados.add(rid)
            continue  # custo liquidado ja entra em gasto()
        if (ROOT / "godot/art/sprites" / (rid + ".png")).exists():
            erros.append(rid + ": PNG ja existe; nao sobrescrever")
        if amostra_externa(item, ledger, assets):
            conciliados.add(rid)
            if alvo_pago == rid:
                erros.append(rid + ": amostra ja cobrada, nao repetir")
            continue
        if any((ROOT / f"art_{pasta}/mm58/{rid}.png").exists() for pasta in ("candidatos", "rejeitados")):
            erros.append(rid + ": amostra sem conciliacao")
        if (str(lot) + "_" + rid) in historicos:
            erros.append(rid + ": ID ja existe no ledger; nao repetir cobranca")
        regras = ledger["lots"].get(lot)
        if not regras or not regras.get("authorized") or not regras.get("aceite_yan") or regras.get("encerrado"):
            erros.append(rid + ": lote sem autorizacao vigente")
            continue
        if categoria not in regras["categories"]:
            erros.append(rid + ": categoria sem teto no lote")
            continue
        compromissos[(lot, categoria)] += CUSTO_ESTIMADO[modelo]
        if item.get("style_ref") or (rid == PILOTOS[2] and not item.get("palette_ref")):
            erros.append(rid + ": usar somente a paleta autorizada de Lucia no retrato")
        ref = item.get("palette_ref")
        if ref is not None and not (rid.startswith("retrato_lucia_") and familia == "retrato" and
                                    modelo == "bitforge" and ref == "godot/art/characters/lucia/Idle_rotations_south.png"):
            erros.append(rid + ": referencia nao liberada para este uso")
    if independente:
        ordem = PILOTOS[:1] + ENSAIOS
        if alvo_pago not in ENSAIOS or tuple(i["id"] for i in fila["items"]) != ordem:
            erros.append("Ensaio fora da lista autorizada")
        elif any(r not in conciliados | aprovados for r in ordem[:ordem.index(alvo_pago)]):
            erros.append("Ensaio anterior sem recibo conciliado")
        if alvo_pago in aprovados or alvo_pago in conciliados:
            erros.append("Amostra ja produzida")
    elif alvo_pago and alvo_pago not in PILOTOS:
        erros.append("Aguardando revisao de amostra: " + alvo_pago)
    elif alvo_pago in PILOTOS:
        if alvo_pago in aprovados:
            erros.append("Piloto ja aprovado: " + alvo_pago)
        for anterior in PILOTOS[:PILOTOS.index(alvo_pago)]:
            if anterior not in aprovados:
                erros.append("Piloto anterior sem aprovacao em cena: " + anterior)
    for (lot, categoria), custo in compromissos.items():
        regras = ledger["lots"][lot]
        if not pl.saldo_integral(ledger) and gasto(ledger, lot, categoria) + custo > float(regras["categories"][categoria]) + 1.0e-6:
            erros.append(lot + "/" + categoria + ": fila excede categoria")
    for lot in {k[0] for k in compromissos}:
        if not pl.saldo_integral(ledger) and gasto(ledger, lot) + sum(c for (l, _), c in compromissos.items() if l == lot) > float(ledger["lots"][lot]["cap"]) + 1.0e-6:
            erros.append(lot + ": fila excede teto global")
    if ledger.get("balance_verified", 0) - sum(compromissos.values()) < ledger["reserve"]:
        erros.append("a fila excede a ultima estimativa disponivel de saldo (nao e consulta live)")
    return erros


def executar(item, pagar, independente=False):
    rid = item["id"]
    if pagar:
        fila, ledger = dados()
        erros = validar(fila, ledger, rid, independente)
        if erros or item not in fila["items"]:
            raise RuntimeError("Pedido fora da fila liberada: " + str(erros))
        sys.path.insert(0, str(ROOT / "tools"))
        from pixellab_saldo import consultar
        status, mensagem = consultar()  # somente GET, sem consumo de creditos
        print(mensagem)
        if status != 0:
            raise RuntimeError("Preflight PixelLab falhou. Nao gerar.")
    env = os.environ.copy()
    env["PL_GO"] = "1" if pagar else "0"
    env["LOT"] = item["lot"]
    env["MOTOR"] = item["motor"]
    env["VIEW"] = item["view"]
    env["OBLIQUE"] = "1"
    env["MOBILIARIO_VILA"] = "1" if item["front"] else "0"
    env["DESTINO"] = "art_candidatos/mm58"
    env.pop("STYLE_REF", None)
    env.pop("INIT_REF", None)
    for var in ("NEGATIVO", "MANTER_FUNDO", "INIT_STRENGTH"):
        env.pop(var, None)
    if rid == PILOTOS[0]:
        # Faixa útil 22 × 27 no canvas pedido. Apenas volumes, sem arte de origem.
        guia = "tools/guias/placa_ponta_mm58.png"
        if (item["size"] != [48, 64] or not item["front"] or
                hashlib.sha256((ROOT / guia).read_bytes()).hexdigest() !=
                "6d589f845458ffbf76b40f58bdd8d059e1d0c13a07650ebf962095ac0b4b96a6"):
            raise ValueError("Guia ou geometria da placa inesperados")
        env["INIT_REF"] = guia
        env["INIT_STRENGTH"] = "85"
    elif rid in ENSAIOS[2:]:
        from guias_costa_mm58 import guia as volume
        from PIL import Image
        guia = f"tools/guias/{rid}.png"
        esperado = volume(rid)
        with Image.open(ROOT / guia) as img:
            if (list(img.size) != item["size"] or img.size != esperado.size or
                    img.mode != "RGBA" or img.tobytes() != esperado.tobytes()):
                raise ValueError("Volume de entrada inválido")
        env["INIT_REF"] = guia
        env["INIT_STRENGTH"] = "95"
    env.pop("PL_CUSTO_NAO_VERIFICADO", None)
    env.pop("PALETA", None)
    if item.get("palette_ref"):
        env["PALETA"] = item["palette_ref"]
    if item["family"] == "retrato":
        env["SHADING"] = "detailed shading"
        env["DETAIL"] = "highly detailed"
    else:
        env["OUTLINE"] = "selective outline"
        env["SHADING"] = "detailed shading"
        env["DETAIL"] = "highly detailed"
    width, height = item["size"]
    cmd = [sys.executable, "tools/gen_sprite.py", rid, str(width), str(height),
           item["family"], item["category"], item["description"]]
    print(("EXECUCAO AUTENTICADA" if pagar else "DRY-RUN") +
          " | um unico item: " + rid + " | " + item["lot"] + "/" + item["category"])
    return subprocess.run(cmd, cwd=str(ROOT), env=env, check=False).returncode


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--validar", action="store_true")
    parser.add_argument("--listar", action="store_true")
    parser.add_argument("--id", help="ID exato do piloto liberado")
    parser.add_argument("--executar", action="store_true", help="Consulta saldo real e permite UMA chamada paga no ambiente conectado")
    parser.add_argument("--ensaio-independente", action="store_true",
                        help="Somente MM58, uma peça externa após conciliar a anterior. Não dá aceite.")
    args = parser.parse_args()
    if args.executar and (args.validar or args.listar or not args.id):
        parser.error("--executar exige --id e não pode ser combinado com listar/validar")
    fila, ledger = dados()
    erros = validar(fila, ledger, args.id if args.executar else None, args.ensaio_independente and args.executar)
    if erros:
        for e in erros:
            print("BLOQUEADO: " + e)
        return 2
    if args.listar or args.validar or not args.id:
        for item in fila["items"]:
            print("%s | %s | %s/%s | %s" % (item["status"], item["id"], item["lot"], item["category"], item["motor"]))
        print("MM58_FILA_OK itens=%d pilotos=%d saldo_registrado=%.1f reserva=%.1f" %
              (len(fila["items"]), sum(i["status"] == "piloto" for i in fila["items"]), ledger["balance_verified"], ledger["reserve"]))
        if not args.id:
            return 0
    try:
        return executar(next(i for i in fila["items"] if i["id"] == args.id), args.executar, args.ensaio_independente)
    except StopIteration:
        print("ID nao registrado na fila")
        return 2
    except (RuntimeError, OSError, ValueError) as e:
        print("BLOQUEADO:", e)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
