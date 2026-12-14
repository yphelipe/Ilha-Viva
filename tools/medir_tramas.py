"""Recorte conservador dos módulos exercitados. Não soma artes já existentes."""
from pathlib import Path
import sys
from zipfile import ZipFile

from auditar_conteudo_mm38 import grupo
from meta_expansao_mm50 import medir

MODULOS = ("sim/florada", "world/florada_view")


def relatorio(atual, base):
    dados = medir(atual)
    with ZipFile(atual) as apk:
        audio = repetido = testes = 0
        copias = {nome for nome, _ in dados["copias"]}
        for item in apk.infolist():
            nome = item.filename
            if grupo(nome) == "audio":
                audio += item.compress_size
            elif any(p in nome.split("/") for p in ("tests", "testes", "pilotos", "referencias", "tools")):
                testes += item.compress_size
            elif nome in copias:
                repetido += item.compress_size
    print(f"::notice title=Exclusões::ZIP áudio={audio} testes={testes} cópias de conteúdo={repetido}")
    if not base.is_file():
        return
    anteriores = medir(base, base=True)["unicos"]
    parcelas = {}
    for chave, (nome, _, zipado, padrao) in dados["unicos"].items():
        if chave in anteriores:
            continue
        for modulo in MODULOS:
            if nome in (f"assets/scripts/{modulo}.gd", f"assets/scripts/{modulo}.gdc"):
                parcelas[modulo] = min(zipado, padrao)
    print(f"::notice title=Módulos novos::Recorte sem arte repetida {parcelas} soma={sum(parcelas.values())}")


if __name__ == "__main__":
    relatorio(Path(sys.argv[1]), Path(sys.argv[2]))

    if len(sys.argv) == 4:
        from meta_expansao_mm50 import comparar
        import json
        a, b = medir(Path(sys.argv[3])), medir(Path(sys.argv[1]))
        if a["sha256"] != "de9b8c31b2eab8b94780b6ef13b4507bd38a46d60a8d00e3a3d8c5d460cbf1ac":
            raise ValueError("Hash inesperado da referência #26")
        delta = comparar(a,b)
        # comparar usa a meta da MM48, aqui só interessa a variação.
        recorte = {k: delta[k] for k in ("delta_apk", "delta_util", "por_tipo")}
        print("::notice title=Variação sobre 26::" + json.dumps(recorte))
