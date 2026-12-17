"""Compara os APKs assinados com a base de jogo c97ece33, sem extrair arquivos."""
from hashlib import sha256
from pathlib import Path
from sys import argv
from zipfile import ZipFile
from medir_apk_mm45 import medir

# Código exercitado pelas rotas M05–M07. Excluir remaps, importações,
# engine, áudio, scripts de teste e quaisquer cópias de conteúdo idêntico.
JOGO = (
    "main", "sim/broa", "sim/farm_sim", "sim/moradores", "sim/trajeto_toque",
    "ui/hud", "ui/menu_jogo", "world/aviario_view", "world/fornada_view",
    "world/luz_varanda", "world/quadra_vila", "world/servico_quintal",
    "world/terreiro_view", "world/world_view", "world/margem_lagoa", "world/mangue_view",
)


def ativos(apk, scripts=JOGO):
    unicos = {}
    with ZipFile(apk) as z:
        for script in scripts:
            base = "assets/scripts/" + script
            nome, = [base + ext for ext in (".gd", ".gdc", ".gde") if base + ext in z.NameToInfo]
            chave = sha256(z.read(nome)).digest()
            unicos[chave] = min(unicos.get(chave, 2**63), z.getinfo(nome).compress_size)
    return sum(unicos.values())


def comparar(base, atual, m08=False, m09=False):
    a, b = medir(base), medir(atual)
    for d in (a, b):
        if d["abis"] != ["arm64-v8a"] or d["permissao_internet"] or d["indevidos"]:
            raise ValueError("Perfil de APK inesperado")
    if m08 and a['sha256'] != 'a0ba90e137f1724507a39750a2181d562c6d84022427dfbc0a392acdcd730117':
        raise ValueError("Base M08 diferente de 423c171e")
    if m09 and (a['bytes'], a['sha256']) != (
            41_748_039, "8ec385932bad051320c00954a7aa6233024351d16418b2343630626c90d810c1"):
        raise ValueError("Base M09 diferente do APK validado d45bd058")
    origem = "d45bd058" if m09 else "423c171e" if m08 else "#40"
    print(f"::notice title=Base {origem}::bytes={a['bytes']} sha256={a['sha256']}")
    print(f"::notice title=Variação #42::fisico={b['bytes']-a['bytes']:+d} "
          f"teto_sem_audio={b['teto_jogo_bytes']-a['teto_jogo_bytes']:+d} "
          f"audio_identico={a['midia_sha256']['audio']==b['midia_sha256']['audio']} "
          f"arte_identica={a['midia_sha256']['arte']==b['midia_sha256']['arte']}")
    scripts = ("main", "ui/hud", "ui/menu_jogo", "ui/mapa_ilha", "ui/touch", "ui/despensa") if m08 else JOGO
    novos = scripts + ("ui/minimapa",) if m08 else scripts
    if m09:
        scripts = ("main", "ui/touch", "ui/hud", "ui/estufa_ui", "sim/farm_sim",
                   "world/solo_canteiro", "world/world_view")
        novos = scripts
    antes, depois = ativos(base, scripts), ativos(atual, novos)
    if m09:
        delta = b['bytes']-a['bytes']
        print(f"::notice title=Variação M09::{a['bytes']} -> {b['bytes']} bytes "
              f"({delta/1e6:+.6f} MB, {100*delta/a['bytes']:+.4f}%) scripts={depois-antes:+d}")
    print(f"::notice title=Scripts exercitados::n={len(novos)} antes={antes} "
          f"depois={depois} delta={depois-antes:+d}")


if __name__ == "__main__":
    comparar(Path(argv[1]), Path(argv[2]), "--m08" in argv[3:], "--m09" in argv[3:])
