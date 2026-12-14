"""Um único pedido explícito. Prévia local por padrão. Nunca publica no jogo."""
import argparse
import json
import math
import os
from pathlib import Path

import pl
import pl_fluxo
import pl_metodo
from arte_fibras import guia
from pixellab_saldo import consultar

PALETA = ["tools/paletas/arquitetura_autoral_v1.png"]
DESTINO = "art_candidatos/oficios_exclusivos"
DADOS = Path(__file__).with_name("oficios_exclusivos.json")


def preparar(sala, item):
    lot = sala["lote"]
    nome, w, h, uso, descricao, seed = item
    rid = f"oficio_{sala['id']}_{nome}"
    plano = nome in ("ladrilho", "parede", "piso")
    if sala["id"]=="padaria" and nome=="piso":
        raise SystemExit("Diorama recusado, configuração bloqueada")
    formas = sala.get("guias", {}).get(nome)
    os.environ.pop("MANTER_FUNDO", None)
    if nome=="ladrilho":
        formas=[("#995544",[0,0,w-1,h-1])]
        for x in range(0,w,16):
            for y in range(0,h,16):
                formas.append(("#cb8662" if (x+y)%32 else "#c88160",[x+1,y+1,x+15,y+15]))
    return dict(rid=rid, w=w, h=h, fam="objeto", cat="arquitetura", lot=lot,
                desc=descricao, seed=seed, superficie=plano, mobiliario_vila=not plano,
                init_ref=guia(rid,(w,h),formas) if formas else None, init_strength=105,
                view="low top-down" if nome in ("piso","ladrilho") else "side",
                paleta=PALETA, destino=DESTINO,
                negativo="characters, furniture, sky, frame, border, cast shadows, horizon, text, perspective lines" if plano else pl_metodo.NEGATIVO_VILA+", letters, floating feet",
                shading="detailed shading",detail="highly detailed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sala")
    parser.add_argument("item")
    parser.add_argument("--executar", action="store_true")
    args = parser.parse_args()
    os.environ.pop("PL_GO",None)
    salas = json.loads(DADOS.read_text())
    sala = next(s for s in salas if s["id"]==args.sala)
    item = next(i for i in sala["pecas"] if i[0]==args.item)
    opts = preparar(sala,item)
    if not pl_fluxo.sprite(**opts).get("dry_run"):
        raise SystemExit("Prévia inválida")
    if not args.executar:
        return
    if sala["id"]!="padaria":
        raise SystemExit("Aguardar revisão da padaria em cena")
    if not os.getenv(pl.TOKEN_ENV):
        pl.TOKEN_ENV="PIXELLAB_HTTP_TOKEN"
    ledger=pl.load_ledger()
    entradas=[e for e in ledger["entries"] if "_oficio_" in e["id"]]
    if any(e['id'].endswith('_'+opts['rid']) for e in ledger["entries"]):
        raise SystemExit("Pedido existente")
    if any(e['status']!='settled' or e.get("actual")!=1 for e in entradas):
        raise SystemExit("Conciliar rodada")
    if len(entradas)>=len(sala["pecas"]) or pl_metodo.custo("pixflux")!=1 or not pl_metodo.custo_verificado("pixflux"):
        raise SystemExit("Limite conservador do piloto ou custo")
    codigo, texto = consultar()
    print(texto)
    if codigo or ledger.get("bloqueio_financeiro"):
        raise SystemExit("Saldo ou pendência")
    os.environ["PL_GO"]="1"
    resultado=pl_fluxo.sprite(**opts)
    os.environ.pop("PL_GO",None)
    e=pl.load_ledger()["entries"][-1]
    if (e["id"]!=opts["lot"]+"_"+opts["rid"] or e["status"]!="settled"
            or e.get("actual")!=1 or not math.isclose(e["balance_before"],ledger["balance_verified"],abs_tol=0.001)):
        raise SystemExit("Parar e reconciliar")
    print(e["job_id"],e["actual"],e["balance_after"],resultado.get("ids"))
    if not resultado["ok"]:
        raise SystemExit("Inspecionar resposta")


if __name__=="__main__":
    main()
