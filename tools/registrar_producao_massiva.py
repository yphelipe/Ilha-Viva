"""MM17 | Registra H1-H4 no ledger ATUAL sem sobrescrever entradas ou lotes.
Sem POST nem geração. Dry-run offline por padrão. --aplicar consulta GET de
saldo sob o mesmo lock de pl.paid e só publica o orçamento se couber.
"""
import argparse
import copy
import datetime
import json
import math
import os
from pathlib import Path
import pl

PLAN = pl.ROOT / "ledger/plano_mm17_lote_h.json"
STATUS_COM_CUSTO = {"reserved", "submitted", "settled", "failed"}

def custo(e):
    v = float(e["actual"] if e.get("actual") is not None else e.get("estimate", 0))
    if not math.isfinite(v) or v < 0:
        raise ValueError("custo de ledger inválido")
    return v

def restante(l, id):
    r = l["lots"][id]
    if not r.get("authorized") or not r.get("aceite_yan") or r.get("encerrado"):
        return 0.0
    es = [e for e in l["entries"] if e["lot"] == id and e["status"] in STATUS_COM_CUSTO]
    total = max(0.0, float(r["cap"]) - sum(custo(e) for e in es))
    cats = sum(max(0.0, float(t) - sum(custo(e) for e in es if e["category"] == k)) for k,t in r["categories"].items())
    return min(total, cats)

def regras(onda, plano):
    return {
        "cap": onda["cap"], "authorized": True, "aceite_yan": True,
        "categories": copy.deepcopy(onda["categories"]),
        "scope": "MM17 " + onda["nome"] + ": " + onda["scope"],
        "nota_aceite": plano["decisao"] + " Somente custos observados, gates vigentes, sem realocacao automatica. Teto nao obriga consumo. Piloto de cada familia antes de variantes; registrar provas e conciliar saldo.",
        "plano_mm17": "ledger/plano_mm17_lote_h.json",
    }

def preparar(l, plano, saldo):
    if not isinstance(saldo, (int,float)) or isinstance(saldo,bool) or not math.isfinite(saldo):
        raise ValueError("saldo não verificado")
    if float(l["reserve"]) < float(plano["reserva_minima"]) or float(plano["reserva_minima"]) < 300:
        raise ValueError("reserva abaixo do mínimo; não alterar")
    if l.get("bloqueio_financeiro"):
        raise ValueError("reconciliar bloqueio financeiro")
    if any(e["status"] in ("reserved","submitted") for e in l["entries"]):
        raise ValueError("reconciliar chamada pendente antes de registrar orçamento")
    out = copy.deepcopy(l)
    ondas = plano["ondas"]
    if [o["id"] for o in ondas] != ["H1","H2","H3","H4"]:
        raise ValueError("identidades das ondas inválidas")
    if sum(o["cap"] for o in ondas) != plano["teto_novo"] or plano["teto_novo"] != 680:
        raise ValueError("teto H não corresponde à autorização")
    for o in ondas:
        if type(o["cap"]) is not int or o["cap"] <= 0 or not o["categories"] or any(type(v) is not int or v < 0 for v in o["categories"].values()) or sum(o["categories"].values()) != o["cap"]:
            raise ValueError("categorias não fecham: "+o["id"])
        r = regras(o,plano)
        velho = out["lots"].get(o["id"])
        if velho is None:
            out["lots"][o["id"]] = r
        elif (velho.get("cap") != r["cap"] or velho.get("categories") != r["categories"] or not velho.get("authorized") or not velho.get("aceite_yan") or velho.get("plano_mm17") != r["plano_mm17"]):
            raise ValueError("lote existente incompatível: "+o["id"])
    cat_totais = {}
    for o in ondas:
        for k,v in o["categories"].items():
            cat_totais[k] = cat_totais.get(k,0)+v
    if cat_totais != plano["totais_por_categoria"]:
        raise ValueError("total por categoria não fecha")
    exposicao = sum(restante(out,id) for id in out["lots"])
    margem = saldo - float(out["reserve"]) - exposicao
    if margem < -1e-6:
        raise ValueError(f"saldo insuficiente para todos os compromissos aceitos: déficit {-margem:.2f}; não modificar ledger")
    return out,exposicao,margem

def teste(plano):
    l={"reserve":300,"lots":{"G":{"cap":40,"categories":{"personagens":40},"authorized":True,"aceite_yan":True}},"entries":[{"lot":"G","category":"personagens","status":"settled","actual":2}]}
    original=copy.deepcopy(l)
    r,e,m=preparar(l,plano,1071.4)
    assert l==original and r["entries"]==original["entries"] and r["lots"]["G"]==original["lots"]["G"]
    assert abs(e-718)<1e-6 and abs(m-53.4)<1e-6
    r2,e2,m2=preparar(r,plano,1071.4)
    assert r==r2 and (e,m)==(e2,m2)
    # Após uma compra real, a exposição residual diminui pelo mesmo valor.
    r2["entries"].append({"lot":"H1","category":"personagens","status":"settled","actual":2})
    _,e3,m3=preparar(r2,plano,1069.4)
    assert abs(e3-716)<1e-6 and abs(m3-m)<1e-6
    ruins=[]
    for saldo in [900,float("nan"),float("inf")]: ruins.append((copy.deepcopy(l),copy.deepcopy(plano),saldo))
    x=copy.deepcopy(l); x["reserve"]=299; ruins.append((x,plano,1071.4))
    x=copy.deepcopy(l); x["bloqueio_financeiro"]={"motivo":"teste"}; ruins.append((x,plano,1071.4))
    x=copy.deepcopy(l); x["entries"].append({"lot":"G","category":"personagens","status":"submitted","estimate":1}); ruins.append((x,plano,1071.4))
    x=copy.deepcopy(r); x["lots"]["H1"]["cap"]+=1; ruins.append((x,plano,1071.4))
    p=copy.deepcopy(plano); p["ondas"][0]["categories"]["fauna"]+=1; ruins.append((l,p,1071.4))
    for x,p,s in ruins:
        antes=copy.deepcopy(x)
        try: preparar(x,p,s)
        except ValueError: assert x==antes
        else: raise AssertionError("aceitou caso inválido")
    print("PRODUCAO_MASSIVA_TESTES_OK: preservacao, idempotencia, 8 recusas e consumo residual")

def main():
    ap=argparse.ArgumentParser()
    g=ap.add_mutually_exclusive_group()
    g.add_argument("--aplicar",action="store_true")
    g.add_argument("--test",action="store_true")
    args=ap.parse_args()
    plano=json.loads(PLAN.read_text())
    if args.test:
        teste(plano); return
    if pl.saldo_integral(pl.load_ledger()):
        print("Plano MM17 histórico. Vigora o saldo disponível. Nada gravado.")
        return
    if not args.aplicar:
        l=pl.load_ledger()
        _,exposicao,margem=preparar(l,plano,float(l["balance_verified"]))
        print(f"DRY RUN (saldo registrado, não atual): H=680; exposição total={exposicao:.2f}; margem sobre reserva={margem:.2f}; nada gravado.")
        return
    lock=pl.LEDGER.with_name(pl.LEDGER.name+".paid.lock")
    try: fd=os.open(lock,os.O_CREAT|os.O_EXCL|os.O_WRONLY,0o600)
    except FileExistsError: raise SystemExit("TRAVA: produção paga em curso; não remover o lock alheio")
    try:
        with os.fdopen(fd,"w") as f: f.write(str(os.getpid()))
        l=pl.load_ledger()
        # Preflight offline antes do GET, sem tocar no ledger.
        preparar(l,plano,float(l["balance_verified"]))
        saldo=pl.balance()
        novo,e,m=preparar(l,plano,saldo)
        novo["balance_verified"]=saldo
        novo["balance_verified_at"]=datetime.datetime.now(datetime.timezone.utc).isoformat()
        pl.save_ledger(novo)
        print(f"H1-H4 registrados: saldo GET={saldo:.2f}; exposição restante={e:.2f}; margem={m:.2f}; nenhuma geração paga.")
    finally:
        lock.unlink(missing_ok=True)

if __name__=="__main__":
    main()
