"""Um único pedido explícito. Prévia local por padrão. Nunca publica no jogo."""
import argparse
import hashlib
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
    lot = sala.get("lotes", {}).get(item[0], sala["lote"])
    nome, w, h, uso, descricao, seed = item
    rid = f"oficio_{sala['id']}_{nome}"
    plano = nome in ("ardosia","gres","arenito","lambril","piso_ceramico","conves","lajota", "terracota", "ladrilho", "parede", "piso")
    if sala["id"]=="padaria" and nome=="piso":
        raise SystemExit("Diorama recusado, configuração bloqueada")
    formas = sala.get("guias", {}).get(nome)
    os.environ.pop("MANTER_FUNDO", None)
    if nome=="lajota":
        formas=[("#a36049",[0,0,w-1,h-1])]
        for j in range(4):
            for x in range(-14 if j%2 else 0,w,28):
                formas.append(("#c08357" if (x+j)%3 else "#bd8059",[x+1,j*16+1,x+27,j*16+15]))
    if nome=="ladrilho":
        formas=[("#995544",[0,0,w-1,h-1])]
        for x in range(0,w,16):
            for y in range(0,h,16):
                formas.append(("#cb8662" if (x+y)%32 else "#c88160",[x+1,y+1,x+15,y+15]))
    categoria=sala.get("categorias",{}).get(nome,"arquitetura")
    frontal=categoria=="arquitetura" and not plano
    return dict(rid=rid, w=w, h=h, fam="objeto", cat=categoria, lot=lot,
                desc=descricao, seed=seed, superficie=plano, mobiliario_vila=frontal,
                init_ref=guia(rid,(w,h),formas) if formas else None, init_strength={"lajota":134,"abobada":39,"expositor":41,"terracota":68}.get(nome,sala.get("forca",{}).get(nome,105)),
                view="low top-down" if nome in ("ardosia","gres","arenito","piso_ceramico","conves","piso","ladrilho","terracota","lajota") else "side",
                paleta=PALETA if categoria=="arquitetura" else None, destino=DESTINO,
                negativo="characters, furniture, sky, frame, border, cast shadows, horizon, text, perspective lines" if plano else (pl_metodo.NEGATIVO_VILA+", letters, floating feet" if frontal else "labels, text, frames, lettering, solid background, clouds, sky"),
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
        for avatar in ("feminino","masculino"):
            teste=pl.ROOT / "Obsidian/padaria_moinho/correcao" / avatar / "rota.txt"
            if not teste.exists() or f"BROA_OK {avatar}" not in teste.read_text():
                raise SystemExit("Falta a rota da padaria com os dois protagonistas")
    if not os.getenv(pl.TOKEN_ENV):
        pl.TOKEN_ENV="PIXELLAB_HTTP_TOKEN"
    ledger=pl.load_ledger()
    entradas=[e for e in ledger["entries"] if "_oficio_" in e["id"]]
    if any(e['id'].endswith('_'+opts['rid']) for e in ledger["entries"]):
        raise SystemExit("Pedido existente")
    def conciliada(e):
        if e['status']=="settled" and e.get("actual")==1:
            return True
        # Falhas HTTP confirmadas pelo GET de saldo. Mantém o ID gasto
        # bloqueado mesmo sem débito e não dá exceção a outras falhas.
        falhas_sem_imagem = {
            "H3_oficio_rota_saibro":"38ef152dd1d2d915f6633c3950d2c14f8e56e4f6b64ed6eaa9585872ca8c8ea4",
            "H3_oficio_rota_parque":"fe9f02692d6c0163d6f9552d3ddc0c82a25eff4195142400344d9c2dd146ecce",
        }
        sem_imagem = (e["id"] in falhas_sem_imagem
                      and e.get("job_id")==e["id"]+":http502"
                      and e.get("request_sha256")==falhas_sem_imagem[e["id"]]
                      and "You were not charged." in e.get("error",""))
        piso = (e.get("job_id")=="H3_oficio_pesqueiro_piso:http500" and e.get("request_sha256")=="fbfd02d43338acc4d38dc0829e3da5a40caed324aa83f96ff3d4a3f19aca470e" and e.get("error")=='{"raw": "Internal Server Error"}')
        return ((e.get("job_id")=="H3_oficio_remendos_piso:http500" or sem_imagem or piso)
                and e["status"]=="failed" and e.get("actual")==0
                and e["balance_before"]==e["balance_after"])
    if not all(conciliada(e) for e in entradas):
        raise SystemExit("Conciliar rodada")
    if sum(e["id"].startswith(opts["lot"]+"_oficio_"+args.sala+"_") for e in entradas)>=len(sala["pecas"]) or pl_metodo.custo("pixflux")!=1 or not pl_metodo.custo_verificado("pixflux"):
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
    ativos=json.loads(pl.MANIFEST.read_text())["assets"]
    [original]=[v for v in ativos.values() if v.get("ledger_id")==e["id"]]
    digest=hashlib.sha256((pl.ROOT/original["file"]).read_bytes()).hexdigest()
    if digest!=original["sha256"] or original["pixellab_job"]!=e["job_id"]:
        raise SystemExit("Divergência de procedência")
    print(e["job_id"], e["actual"], e["balance_after"], original["w"], original["h"], digest)
    if not resultado["ok"]:
        raise SystemExit("Inspecionar resposta")


if __name__=="__main__":
    main()
