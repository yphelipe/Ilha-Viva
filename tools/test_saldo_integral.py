"""Política do Ilha Viva. API simulada e ledger descartável."""
import copy
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

import pl
import relatorio_producao

real = pl.load_ledger()
assert real["politica_creditos"]["novos_debitos"] is False and pl.debitos_suspensos(real)
assert pl.saldo_integral(real) and real["reserve"] == 0
for id in ("H1", "H2", "H3", "H4"):
    assert relatorio_producao.resumo(real)["lotes"][id]["teto"] is None
# A autorização abaixo existe somente na cópia descartável da API simulada.
base = {"reserve":0, "balance_verified":1.0, "politica_creditos":dict(real["politica_creditos"], novos_debitos=True),
        "entries":[], "lots":{"H1":{"cap":0,"categories":{"arquitetura":0},"authorized":True,"aceite_yan":True}}}


def gerar(nome="original", corpo=None):
    return pl._paid_serial(nome,"H1","arquitetura",1,"/create-image-pixflux",
                           corpo or {"seed": 12345},"teste","pixflux")


# Mesmo com data posterior à renovação, conta abastecida e PL_GO ligado,
# não consultar o saldo, reservar, enviar, editar recibos nem criar lock.
futuro = pl.datetime.datetime(2027, 1, 6, tzinfo=pl.datetime.timezone.utc)
with tempfile.TemporaryDirectory() as tmp, patch.object(pl, "LEDGER", Path(tmp)/"ledger.json"), \
        patch.dict(os.environ, {"PL_GO":"1"}, clear=True), patch.object(pl.datetime, "datetime") as data, \
        patch.object(pl, "balance") as saldo, patch.object(pl.urllib.request, "urlopen") as rede:
    data.now.return_value = futuro
    pl.save_ledger(dict(real, balance_verified=1000.0))
    antes = pl.LEDGER.read_bytes()
    esperado = (False, {"trava": [pl.TRAVA_DEBITOS]}, None)
    with patch.object(pl, "save_ledger") as gravar, patch.object(pl.os, "open") as lock:
        assert pl.paid("piloto", "H4", "arquitetura", 1, "/create-image-pixflux", {}) == esperado
        assert gerar() == esperado
        gravar.assert_not_called()
        lock.assert_not_called()
    for metodo in ("POST", "post", "PUT", "DELETE", None):
        try:
            pl.call(metodo, "/create-image-pixflux", {})
        except PermissionError as erro:
            assert str(erro) == pl.TRAVA_DEBITOS
        else:
            raise AssertionError("Escrita direta não bloqueada")
    saldo.assert_not_called()
    rede.assert_not_called()
    assert pl.LEDGER.read_bytes() == antes
    assert pl.debitos_suspensos({})
    for valor in (None, 1, "true", False):
        assert pl.debitos_suspensos({"politica_creditos":{"novos_debitos":valor}})
print("DEBITOS_SUSPENSOS_OK")


with tempfile.TemporaryDirectory() as tmp, patch.object(pl,"ROOT",Path(tmp)), \
        patch.object(pl,"LEDGER",Path(tmp)/"ledger.json"), patch.object(pl.time,"sleep"), \
        patch.object(pl,"call",return_value=(200,{})) as api, patch.object(pl,"balance") as saldo:
    for caso in ("insuficiente","divergencia","pendente","duplicado","legado","encerrado","financeiro"):
        l=copy.deepcopy(base)
        if caso=="insuficiente": l["balance_verified"]=0.9
        if caso=="pendente": l["entries"]=[{"status":"submitted"}]
        if caso=="duplicado": l["entries"]=[{"lot":"H1","category":"arquitetura","id":"original","status":"settled"}]
        if caso=="legado": l["politica_creditos"]={"novos_debitos":True}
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
