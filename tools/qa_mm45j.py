#!/usr/bin/env python3
"""Regressão integrada de fazenda, vila e cozinha em Linux. Importe o projeto Godot antes da primeira execução."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
TESTES = {
    "secador": r"SECADOR_MM48 testes=[1-9]\d* falhas=0",
    "seroes": r"SEROES_MM48 verificacoes=[1-9]\d* falhas=0",
    "pedidos_dados": "PEDIDOS_DADOS_OK",
    "feira_evento": "FEIRA_EVENTO_TESTES_OK",
    "feira": "FEIRA_TESTES_OK",
    "estacoes_mundo": "ESTACOES_MUNDO_OK",
    "ui": "UI_TESTES_OK",
    "culinaria_economia": "CULINARIA_ECONOMIA_OK",
    "circulacao_vila": "CIRCULACAO_VILA_OK",
    "lagoa_estoque": "lagoa_estoque: falhas=0",
    "topicos_vila": "TOPICOS_VILA_OK",
    "receitas_flexiveis": "RECEITAS_FLEXIVEIS_OK",
    "receitas_lotes": "RECEITAS_LOTES_OK",
    "estoques_lojas": "ESTOQUES_LOJAS_OK",
    "caderno": r"CADERNO checks=[1-9]\d* falhas=0",
    "calendario_vila": "CALENDARIO_VILA_OK",
    "cena_social": "CENA_SOCIAL_OK",
    "cooperativa_vila": "COOPERATIVA_VILA_OK",
    "piso_lago": "PISO_LAGO falhas=0",
    "mapa_ilha": "MAPA_ILHA_OK",
    "rotulos_mapa": "ROTULOS_MAPA_OK",
    "trilha_mm38": "TRILHA_MM38_OK",
    "cancoes_mm46": "CANCOES_MM46_OK",
    "correio": "CORREIO_OK",
    "previsao_safra": "PREVISAO_SAFRA_OK",
    "longrun": "LONGRUN_OK",
    "flow_touch": "FLUXO_CONTROLES_OK",
    "mm34": r"MM34 checks=[1-9]\d* falhas=0",
    "mm37": "MM37_TESTES falhas=0",
    "crias": "CRIAS_OK",
    "conservacao": "CONSERVACAO_OK",
    "sim": "SIM_TESTES_OK",
    "continuity": "CONTINUIDADE_OK",
    "rural_state": "MANEJO_TESTES_OK",
    "aves": "AVES_OK",
    "mm03": "MM03_TESTES_OK",
    "mutirao": "MUTIRAO_OK",
    "ferramentas_recurso": "FERRAMENTAS_RECURSO_OK",
}
FERRAMENTAS = {
    "toque_canteiro_mm46": "TOQUE_CANTEIRO_MM46_OK",
    "gesto_canteiro_mm46": "GESTO_MM46_OK",
    "rota_mm45j": r"ROTA_MM45J_OK lotes=3 margens=2 viagens=3 quadros=[1-9]\d*",
    "cartas_mm42": "CARTAS_MM42_OK",
    "falas_mm42": "FALAS_MM42_OK 15",
    "receitas_mm42": "RECEITAS_MM42_OK",
    "pomar_mm40": "POMAR_SAFRA_OK 6",
    "desvio_mm40c": "DESVIO_MM40C_OK",
    "toques_mm42": "TOQUES_MM42_OK cancelamentos=8 repeticoes=2",
    "rota_mm41": "ROTA_MM41_OK",
    "toque_mm41": "TOQUE_MM41_SIMULADO 4/4",
    "solo_mm41": "SOLO_MM41_OK",
    "toque_mm40c": "TOQUE_SIMULADO 8/8",
}


def casos():
    for avatar in ("feminino", "masculino"):
        yield ROOT / "tools/partida_mm40.gd", avatar, (
            f"OVOS_MM43_OK {avatar}",
            f"RETOMADA_MM42_OK {avatar} dia=68 agua=16",
            f"AMANHECER_MM42_OK {avatar} dia=69 ovos=2",
            r"FILME_OK quadros=[1-9]\d*",
        )
    for nome, selo in TESTES.items():
        yield ROOT / f"godot/scripts/tests/{nome}_tests.gd", "", (selo,)
    for nome, selo in FERRAMENTAS.items():
        selos = (selo, "TOQUES_MM43_OK", "MANEJO_MM44_OK") if nome == "toques_mm42" else (selo,)
        yield ROOT / f"tools/{nome}.gd", "", selos


def executar(caso):
    script, avatar, selos = caso
    nome = f"{script.stem} {avatar}".strip()
    cmd = [os.getenv("GODOT") or "godot", "--headless", "--path", ROOT / "godot", "-s", script]
    with tempfile.TemporaryDirectory(prefix="quintal-") as pasta:
        env = dict(os.environ, XDG_DATA_HOME=pasta, ROTA_AVATAR=avatar)
        for var in ("FILME", "AGUA_OUT", "ROTA_OUT", "MM24_OUT", "MM34_OUT", "FILME34"):
            env.pop(var, None)
        try:
            p = subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               text=True, errors="replace", timeout=130)
        except (OSError, subprocess.TimeoutExpired) as erro:
            return False, f"{nome}: {erro}"
    faltam = [s for s in selos if not re.search(f"^{s}$", p.stdout, re.MULTILINE)]
    if p.returncode or faltam or re.search(r'ERROR|falhas[" :=]+[1-9]', p.stdout, re.I):
        return False, f"{nome} rc={p.returncode} selos ausentes={faltam}\n{p.stdout[-2000:]}"
    return True, nome


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, choices=range(1, 5), default=4)
    args = parser.parse_args()
    inicio = time.monotonic()
    lote = list(casos())
    aprovados = 0
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for ok, mensagem in pool.map(executar, lote):
            aprovados += ok
            print("OK" if ok else "FALHA", mensagem, flush=True)
    print(f"{aprovados}/{len(lote)} em {time.monotonic() - inicio:.2f} s")
    return int(aprovados != len(lote))


if __name__ == "__main__":
    raise SystemExit(main())
