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


def ativos(apk):
    unicos = {}
    with ZipFile(apk) as z:
        for script in JOGO:
            base = "assets/scripts/" + script
            nome, = [base + ext for ext in (".gd", ".gdc", ".gde") if base + ext in z.NameToInfo]
            chave = sha256(z.read(nome)).digest()
            unicos[chave] = min(unicos.get(chave, 2**63), z.getinfo(nome).compress_size)
    return sum(unicos.values())


def comparar(base, atual):
    a, b = medir(base), medir(atual)
    for d in (a, b):
        if d["abis"] != ["arm64-v8a"] or d["permissao_internet"] or d["indevidos"]:
            raise ValueError("Perfil de APK inesperado")
    print(f"::notice title=Base #40::bytes={a['bytes']} sha256={a['sha256']}")
    print(f"::notice title=Variação #42::fisico={b['bytes']-a['bytes']:+d} "
          f"teto_sem_audio={b['teto_jogo_bytes']-a['teto_jogo_bytes']:+d} "
          f"audio_identico={a['midia_sha256']['audio']==b['midia_sha256']['audio']} "
          f"arte_identica={a['midia_sha256']['arte']==b['midia_sha256']['arte']}")
    antes, depois = ativos(base), ativos(atual)
    print(f"::notice title=Scripts exercitados::n={len(JOGO)} antes={antes} "
          f"depois={depois} delta={depois-antes:+d}")


if __name__ == "__main__":
    comparar(Path(argv[1]), Path(argv[2]))
