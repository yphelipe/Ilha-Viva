"""Auditoria estrita das artes referenciadas pelas culturas ativas.
Não altera o jogo, não gera arte e não confunde presença no MANIFEST com qualidade.
Uso: python tools/check_culturas_ativas.py [--relatorio|--test|--baseline-temporaria (legado, sem baseline ativo)]
Sem flags: retorna 1 ao encontrar qualquer arte ausente/rejeitada/placeholder.
--relatorio: imprime a mesma dívida, sem bloquear uma execução de diagnóstico.
--baseline-temporaria: aceita apenas dívida já registrada por chave/hash, sem novos defeitos.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def carregar_culturas(texto):
    # A tabela Defs.CROPS é uma estrutura de dados literal, compatível com JSON
    # após remover os comentários de fim de linha e a vírgula final.
    match = re.search(r"(?m)^const CROPS\s*:=\s*\{\s*\n(.*?)^\}", texto, re.S | re.M)
    if not match:
        raise ValueError("Defs.CROPS nao encontrado")
    linhas = []
    for linha in match.group(1).splitlines():
        # Os comentários atuais começam fora das strings; '#...' em strings
        # exigiria atualizar este parser. Em caso de erro, falhar fechado.
        linhas.append(linha.split("#", 1)[0])
    bloco = re.sub(r",\s*([}\]])", r"\1", "{\n" + "\n".join(linhas) + "\n}")
    tabela = json.loads(bloco)
    if not isinstance(tabela, dict) or not tabela:
        raise ValueError("tabela de culturas vazia ou invalida")
    return tabela


def auditar(culturas, assets):
    erros, pendencias, total = [], [], 0
    for cid, crop in culturas.items():
        frames = crop.get("arte")
        if not isinstance(frames, list) or len(frames) != 4 or any(not (type(n) is int and n >= 0) and not (type(n) is str and re.fullmatch(r"[a-z_]+_\d+", n)) for n in frames):
            erros.append(f"{cid}: mapa de estagios invalido")
            continue
        # int = quadro proprio (cultura_<cid>_<n>); str = quadro de outra cultura ("nabo_0", broto generico), auditado como ativo da mesma forma.
        for i in sorted(set(frames), key=str):
            k = f"sprites/cultura_{cid}_{i}" if type(i) is int else f"sprites/cultura_{i}"
            a = assets.get(k)
            total += 1
            if not a or not a.get("file") or not a.get("sha256") or not a.get("ledger_id"):
                erros.append(f"{k}: arte ativa ausente ou sem procedencia")
            elif a.get("status") in ("rejeitado", "placeholder"):
                erros.append(f"{k}: arte ativa {a['status']} ({a.get('motivo', 'sem motivo registrado')})")
            elif a.get("status") not in ("candidato", "aprovado_em_cena", "em_revisao_diretriz"):
                erros.append(f"{k}: status de arte desconhecido ({a.get('status')})")
            elif a.get("status") != "aprovado_em_cena":
                pendencias.append(f"{k}: {a['status']} (nao implica aceite visual)")
    return erros, pendencias, total


def auditar_horta(culturas, assets, locais, raiz=ROOT):
    """Conferir os mesmos quatro arquivos por espécie que Defs.arte_estagio usa."""
    erros, pendencias, vistos = [], [], set()
    rejeitados = {a.get("sha256") for a in assets.values() if a.get("status") in ("rejeitado", "placeholder")}
    for cid, cultura in culturas.items():
        fases = cultura.get("arte")
        if fases != [0, 1, 2, 3] or any(type(n) is not int for n in fases):
            erros.append(f"{cid}: sequencia de quatro fases proprias invalida")
            continue
        for i in fases:
            chave = f"sprites/r21_horta_{cid}_{i}"
            registro = locais.get(chave, {})
            meta = assets.get(chave, {})
            arquivo = f"godot/art/{chave}.png"
            caminho = raiz / arquivo
            digest = hashlib.sha256(caminho.read_bytes()).hexdigest() if caminho.is_file() else ""
            if not digest or digest in rejeitados or digest in vistos:
                erros.append(f"{chave}: PNG ausente, recusado ou repetido")
            elif (meta.get("file") != arquivo or meta.get("cost") != 0 or meta.get("ledger_id")
                  or registro.get("geracao") != f"tools/desenho_2112.py::horta_{cid}_{i}"
                  or meta.get("sha256") != digest or registro.get("sha256") != digest):
                erros.append(f"{chave}: divergencia de origem ou hash")
            elif meta.get("status") not in ("pendente_em_cena", "aprovado_em_cena", "em_revisao_diretriz"):
                erros.append(f"{chave}: status invalido {meta.get('status')}")
            elif meta["status"] != "aprovado_em_cena":
                pendencias.append(f"{chave}: {meta['status']} (nao implica aceite visual)")
            vistos.add(digest)
    return erros, pendencias, len(vistos)


def testar_horta():
    cid = "nabo"
    culturas = {cid: {"arte": [0, 1, 2, 3]}}
    assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    locais = json.loads((ROOT / "ledger/arte_local.json").read_text())["assets"]
    chave = "sprites/r21_horta_nabo_0"
    assert not auditar_horta(culturas, assets, locais)[0]
    assert auditar_horta(culturas, assets, {})[0]
    for mudanca in ({"sha256": "0"}, {"file": "outra.png"}, {"cost": 1}, {"status": "rejeitado"}):
        alterado = {**assets, chave: {**assets[chave], **mudanca}}
        assert auditar_horta(culturas, alterado, locais)[0]
    recusado = {**assets, "historico": dict(status="rejeitado", sha256=assets[chave]["sha256"])}
    assert auditar_horta(culturas, recusado, locais)[0]
    assert auditar_horta({cid: {"arte": [0, 0, 2, 3]}}, assets, locais)[0]


def comparar_baseline(erros, assets, baseline, culturas, prefixo="sprites/cultura_"):
    """Nao deixa crescer a divida e detecta simples troca de status dos mesmos bytes."""
    novos, existentes = [], []
    ativos = {f"{prefixo}{cid}_{i}" for cid, crop in culturas.items()
              for i in crop.get("arte", []) if type(i) is int}
    for erro in erros:
        k = erro.split(":", 1)[0]
        a = assets.get(k, {})
        if k in baseline and a.get("sha256") == baseline[k] and a.get("status") == "rejeitado":
            existentes.append(erro)
        else:
            novos.append(erro)
    for k in ativos & baseline.keys():
        a = assets.get(k, {})
        if a.get("sha256") == baseline[k] and a.get("status") != "rejeitado":
            novos.append(f"{k}: bytes rejeitados reclassificados sem substituicao; revisar a serie")
    return novos, existentes


def selftest():
    crops = carregar_culturas('const CROPS := {\n "nabo": {"arte": [0,2,2,3]}, # comentario\n}\n')
    asset = {"status": "candidato", "file": "a.png", "sha256": "a", "ledger_id": "id"}
    man = {f"sprites/cultura_nabo_{i}": dict(asset) for i in (0,2,3)}
    ok = auditar(crops, man)
    man["sprites/cultura_nabo_2"]["status"] = "rejeitado"
    ruim = auditar(crops, man)
    del man["sprites/cultura_nabo_0"]
    ausente = auditar(crops, man)
    invalido = auditar({"nabo": {"arte": [0,1]}}, man)
    # quadro de outra cultura (broto generico): auditado pela chave real, nao pela cultura que o usa
    mist = auditar({"batata": {"arte": ["nabo_0", "nabo_0", 5, 6]}}, {f"sprites/cultura_{n}": dict(asset) for n in ("nabo_0", "batata_5", "batata_6")})
    assert not mist[0] and mist[2] == 3
    man2 = {"sprites/cultura_batata_5": dict(asset), "sprites/cultura_batata_6": dict(asset)}
    assert any("cultura_nabo_0" in e for e in auditar({"batata": {"arte": ["nabo_0", "nabo_0", 5, 6]}}, man2)[0])
    baseline = {"sprites/cultura_nabo_2": "a"}
    novos, existentes = comparar_baseline(ausente[0], man, baseline, crops)
    assert len(novos) == 1 and len(existentes) == 1
    man["sprites/cultura_nabo_2"]["sha256"] = "b"
    assert len(comparar_baseline(ausente[0], man, baseline, crops)[0]) == 2
    man["sprites/cultura_nabo_2"].update(sha256="a", status="candidato")
    assert any("reclassificados" in e for e in comparar_baseline(auditar(crops, man)[0], man, baseline, crops)[0])
    return (not ok[0] and ok[2] == 3 and len(ok[1]) == 3 and len(ruim[0]) == 1
            and "rejeitado" in ruim[0][0] and len(ausente[0]) == 2 and bool(invalido[0]))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--test", action="store_true")
    p.add_argument("--relatorio", action="store_true")
    p.add_argument("--baseline-temporaria", action="store_true")
    args = p.parse_args()
    if args.test:
        testar_horta()
        ok = selftest()
        print("CULTURAS_GATE_TESTE_OK" if ok else "CULTURAS_GATE_TESTE_FALHA")
        return 0 if ok else 1
    d = carregar_culturas((ROOT / "godot/scripts/sim/defs.gd").read_text(encoding="utf-8"))
    a = json.loads((ROOT / "godot/art/MANIFEST.json").read_text(encoding="utf-8"))["assets"]
    locais = json.loads((ROOT / "ledger/arte_local.json").read_text(encoding="utf-8"))["assets"]
    erros, pendencias, total = auditar_horta(d, a, locais)
    print(f"CULTURAS_ATIVAS {len(d)} culturas, {total} sprites de estagio, {len(erros)} defeitos, {len(pendencias)} pendencias visuais")
    for e in erros:
        print("DEFEITO", e)
    for e in pendencias:
        print("PENDENCIA", e)
    if args.baseline_temporaria:
        base = json.loads((ROOT / "godot/data/divida_arte_culturas.json").read_text(encoding="utf-8"))
        if base.get("schema") != 1 or not isinstance(base.get("ativos"), dict):
            raise ValueError("baseline de divida invalida")
        novos, existentes = comparar_baseline(erros, a, base["ativos"], d, "sprites/r21_horta_")
        for e in novos:
            print("REGRESSAO", e)
        print(f"DIVIDA_TEMPORARIA {len(existentes)} existentes; {len(novos)} novas regressões")
        return 1 if novos else 0
    return 0 if args.relatorio or not erros else 1


if __name__ == "__main__":
    raise SystemExit(main())
