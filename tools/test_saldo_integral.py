"""Política do Ilha Viva. API simulada e ledger descartável."""
import copy
import tempfile
from pathlib import Path
from unittest.mock import patch

import pl
import relatorio_producao

real = pl.load_ledger()
assert pl.saldo_integral(real) and real["reserve"] == 0
for id in ("H1", "H2", "H3", "H4"):
    assert relatorio_producao.resumo(real)["lotes"][id]["teto"] is None
base = {"reserve":0, "balance_verified":1.0, "politica_creditos":real["politica_creditos"],
        "entries":[], "lots":{"H1":{"cap":0,"categories":{"arquitetura":0},"authorized":True,"aceite_yan":True}}}


def gerar(nome="original", corpo=None):
    return pl._paid_serial(nome,"H1","arquitetura",1,"/create-image-pixflux",
                           corpo or {"seed": 12345},"teste","pixflux")


with tempfile.TemporaryDirectory() as tmp, patch.object(pl,"ROOT",Path(tmp)), \
        patch.object(pl,"LEDGER",Path(tmp)/"ledger.json"), patch.object(pl.time,"sleep"), \
        patch.object(pl,"call",return_value=(200,{})) as api, patch.object(pl,"balance") as saldo:
    for caso in ("insuficiente","divergencia","pendente","duplicado","legado","encerrado","financeiro"):
        l=copy.deepcopy(base)
        if caso=="insuficiente": l["balance_verified"]=0.9
        if caso=="pendente": l["entries"]=[{"status":"submitted"}]
        if caso=="duplicado": l["entries"]=[{"lot":"H1","category":"arquitetura","id":"original","status":"settled"}]
        if caso=="legado": del l["politica_creditos"]
        if caso=="encerrado": l["lots"]["H1"]["encerrado"]=True
        if caso=="financeiro": l["bloqueio_financeiro"]=True
        pl.save_ledger(l)
        saldo.return_value=1.2 if caso=="divergencia" else l["balance_verified"]
        assert not gerar()[0] and not api.called,caso
    pl.save_ledger(base)
    saldo.side_effect=[1.0,0.0]
    assert gerar()[0] and api.call_count==1
    gravado=pl.load_ledger()
    assert gravado["balance_verified"]==0 and not gravado.get("bloqueio_financeiro")
    assert not gerar("outro_id")[0] and api.call_count==1
    pl.save_ledger(dict(base,balance_verified=2))
    saldo.side_effect=[2,0]
    gerar("divergencia")
    assert pl.load_ledger()["bloqueio_financeiro"]
print("SALDO_INTEGRAL_OK")
