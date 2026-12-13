#!/usr/bin/env python3
"""Auditoria offline de APKs do Ilha Viva. Não instala nem executa o pacote.

Exemplo com o histórico disponível localmente:
    python tools/auditar_conteudo_mm38.py Ilha_Viva_MM36.apk --codigo 57d4dce \
        --anterior Ilha_Viva_MM35.apk
O padrão é Markdown em stdout. Use --json para consumo automatizado.
"""
import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import re
import subprocess
import sys
from zipfile import BadZipFile, ZipFile

if __package__:
    from . import progressao_mm45j as progresso
else:
    import progressao_mm45j as progresso

RAIZ = Path(__file__).resolve().parents[1]
REF = RAIZ / "referencias/stardew_valley/biblioteca_mm17/metricas_apks_completo.json"
ROTULOS = {
    "nativo": "Bibliotecas nativas, incluindo Godot",
    "dex": "Código Android (DEX)",
    "scripts": "Scripts do jogo",
    "arte": "Texturas e imagens do jogo",
    "audio": "Música, ambientes e efeitos",
    "dados": "Dados e roteiros em assets/data",
    "recibos": "Respostas da produção de arte",
    "metadados": "Manifestos de mídia e metadados de importação",
    "resto": "Demais entradas, incluindo recursos Android",
    "estrutura": "Cabeçalhos, diretório ZIP, assinatura em bloco e preenchimento",
}


def grupo(nome):
    if nome.startswith("lib/") and nome.endswith(".so"):
        return "nativo"
    if nome.endswith(".dex"):
        return "dex"
    if nome.startswith("assets/art/_respostas/"):
        return "recibos"
    if not nome.startswith("assets/"):
        return "resto"
    if nome.endswith((".gd", ".gdc", ".gde")):
        return "scripts"
    if nome.endswith((".ctex", ".png", ".webp", ".jpg", ".svg")):
        return "arte"
    if nome.endswith((".sample", ".oggvorbisstr", ".mp3str", ".wav", ".ogg", ".mp3")):
        return "audio"
    if nome.startswith("assets/data/"):
        return "dados"
    if nome.endswith((".import", ".remap")) or nome.startswith(("assets/art/", "assets/audio/")):
        return "metadados"
    return "resto"


def tamanho(z, total):
    """Partição dos bytes físicos. Não atribuir a expansão dos arquivos à instalação."""
    entradas, comprimido, bruto = Counter(), Counter(), Counter()
    for membro in z.infolist():
        g = grupo(membro.filename)
        entradas[g] += 1
        comprimido[g] += membro.compress_size
        bruto[g] += membro.file_size
    diferenca = total - sum(comprimido.values())
    if diferenca < 0:
        raise ValueError("As entradas ultrapassam o tamanho do arquivo")
    comprimido["estrutura"] = diferenca
    return {g: {"bytes": comprimido[g], "brutos": bruto[g] if g != "estrutura" else None,
                "entradas": entradas[g]} for g in ROTULOS}


def assinaturas(z):
    """Compara nomes e conteúdo binário, sem confundir recompressão com arte nova."""
    resumos = {"arte": hashlib.sha256(), "audio": hashlib.sha256()}
    for n in sorted(z.namelist()):
        g = grupo(n)
        if g in resumos:
            resumos[g].update(n.encode("utf-8") + b"\x00")
            resumos[g].update(hashlib.sha256(z.read(n)).digest())
    return {g: h.hexdigest() for g, h in resumos.items()}


CANCOES_MM46 = frozenset(f"ilha/canto_{lugar}.ogg" for lugar in
                        ("clareira", "enseada", "lago", "nascente", "pomar", "praca"))

SEROES_MM48 = frozenset(f"ilha/serao_{marco}.ogg" for marco in
                        ("roca", "aves", "pesca", "cozinha", "pomar", "vila", "viveiro", "mares"))


def audio(z):
    """Conta cada faixa declarada uma vez e verifica seu recurso físico no APK."""
    arquivos = set(z.namelist())
    sons = json.loads(z.read("assets/audio/MANIFEST.json"))["arquivos"]
    partitura = "assets/audio/ilha/partituras.json"
    cantos, seroes, outras = {}, {}, {}
    bytes_seroes = 0
    if partitura in arquivos:
        for id_, ficha in json.loads(z.read(partitura)).items():
            nome = f"ilha/{id_}.ogg"
            if nome in sons:
                raise ValueError(f"Faixa repetida no catálogo de áudio: {nome}")
            sons[nome] = {"categoria": "musica", "duracao_s": ficha["duracao"]}
            if nome in CANCOES_MM46:
                cantos[nome] = None
            elif nome in SEROES_MM48:
                seroes[nome] = None
    elif any(p.startswith("assets/audio/ilha/") and p.endswith((".ogg.import", ".ogg"))
             for p in arquivos):
        raise ValueError("Há músicas da ilha sem partituras.json")
    temas, recursos = {}, set()
    for nome, dados in sons.items():
        caminho = "assets/audio/" + nome
        if caminho + ".import" in arquivos:
            remap = z.read(caminho + ".import").decode()
            destino = re.search(r'(?m)^path="res://([^"]+)"', remap)
            if not destino:
                raise ValueError(f"Importação sem destino para {nome}")
            caminho = "assets/" + destino.group(1)
        if caminho not in arquivos or grupo(caminho) != "audio" or not z.getinfo(caminho).file_size:
            raise ValueError(f"Áudio ausente ou inválido no pacote: {nome}")
        if dados["categoria"] == "musica":
            duracao = float(dados["duracao_s"])
            if not math.isfinite(duracao) or duracao <= 0 or caminho in recursos:
                raise ValueError(f"Música duplicada ou duração inválida: {nome}")
            recursos.add(caminho)
            temas[nome] = duracao
            digest = hashlib.sha256(z.read(caminho)).hexdigest()
            if nome in cantos:
                cantos[nome] = digest
            elif nome in seroes:
                seroes[nome] = digest
                bytes_seroes += z.getinfo(caminho).compress_size
            else:
                outras[nome] = digest
    return {
        "manifesto_audio": dict(Counter(s["categoria"] for s in sons.values())),
        "cancoes_mm46_sha256": cantos,
        "seroes_mm48_sha256": seroes, "outras_musicas_sha256": outras,
        "seroes_mm48_bytes": bytes_seroes,
        "seroes_mm48_s": round(sum(temas[nome] for nome in seroes), 3),
        "temas_segundos": temas, "duracao_musica_s": round(sum(temas.values()), 3),
        "musica_bytes": sum(z.getinfo(p).compress_size for p in recursos),
        "musica_ogg_importada": sum(p.endswith(".oggvorbisstr") for p in recursos),
    }


def inventario(z):
    def ler(nome):
        return json.loads(z.read("assets/data/" + nome + ".json"))

    mapa = ler("farm_layout")
    w, h = mapa["w"], mapa["h"]
    rows = mapa["rows"]
    if len(rows) != h or any(len(linha) != w for linha in rows):
        raise ValueError("Dimensões divergentes da grade em farm_layout")
    celulas = Counter("".join(rows))
    expansao = set()
    for trecho in mapa["expansoes"]:
        x0, y0, x1, y1 = trecho["rect"]
        if not (0 <= x0 <= x1 < w and 0 <= y0 <= y1 < h):
            raise ValueError("Expansão fora do terreno")
        expansao.update((x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)
                        if rows[y][x] != "f")
    cenas = [json.loads(z.read(p)) for p in sorted(z.namelist())
             if p.startswith("assets/data/cenas/") and p.endswith(".json")]
    atores = ler("catalogo_animacoes")["atores"]
    animados = {k: sorted(a["clips"]) for k, a in atores.items() if a["familia"] == "characters"}
    agendas = Counter(a["morador"] for a in ler("agendas_npc")["variantes"])
    cartas = ler("correio")["cartas"]
    return {
        "largura": w, "altura": h, "celulas": w * h, "agua": celulas["w"],
        "horta_inicial": celulas["f"], "expansao": len(expansao),
        "destinos_layout": sorted(mapa["mundo"]["destinos"]),
        "interiores": sorted(["casa"] + list(mapa["salas"])),
        "cenas_json": {c["id"]: sum(p["t"] == "fala" for p in c["passos"]) for c in cenas},
        "personagens_animados": animados, "agendas_alternativas": dict(agendas),
        "moradores_com_animacao_e_agenda": sorted(set(animados) & set(agendas)),
        "retratos": {k: sorted(v) for k, v in ler("retratos")["atores"].items() if v},
        "cartas": len(cartas),
        "cartas_de_origem": sorted(c["id"] for c in cartas if c["id"].startswith("origem_")),
        "pedidos": sum(map(len, ler("pedidos_comunidade")["moradores"].values())),
        "profissoes": sum(map(len, ler("profissoes")["pericias"].values())),
        "texturas_ctex": sum(n.endswith(".ctex") for n in z.namelist()),
        **audio(z),
    }


def codigo(z, revisao, invent):
    """Complemento opcional, separado do que se pode medir só no APK."""
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=RAIZ)

    sha = git("rev-parse", "--verify", "--end-of-options", revisao + "^{commit}").decode().strip()
    for arq in ("farm_layout", "catalogo_animacoes", "correio", "agendas_npc"):
        caminho = "data/" + arq + ".json"
        if git("show", sha + ":godot/" + caminho) != z.read("assets/" + caminho):
            raise ValueError(f"O arquivo {caminho} diverge da revisão {sha}")

    def fonte(nome):
        return git("show", sha + ":godot/scripts/sim/" + nome + ".gd").decode()

    def constante(texto, nome):
        # Apenas literais JSON nas declarações conhecidas. Nunca executar GDScript.
        parte = texto.split("const " + nome + " := ", 1)
        if len(parte) != 2:
            raise ValueError("Declaração não reconhecida em " + nome)
        sem_comentarios = re.sub(r"(?m)\s+#.*$", "", parte[1])
        literal = re.sub(r",\s*([}\]])", r"\1", sem_comentarios)
        return json.JSONDecoder().raw_decode(literal)[0]

    defs, guia = fonte("defs"), fonte("guia_mundo")
    pontos = set(invent["destinos_layout"]) | set(constante(guia, "PARADAS"))
    return {
        "commit": sha,
        "culturas": sorted(c["nome"] for c in constante(defs, "CROPS").values()),
        "feiras": [f["nome"] for f in constante(defs, "FEIRAS")],
        "destinos_guia": sorted(pontos & set(constante(guia, "NOMES"))),
        "avatares": constante(fonte("avatares"), "RIGS"),
    }


def auditar(apk, revisao=None):
    with apk.open("rb") as f:
        digest = hashlib.sha256()
        for bloco in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(bloco)
        total = f.tell()
        with ZipFile(f) as z:
            if len(z.namelist()) != len(set(z.namelist())):
                raise ValueError("Entradas duplicadas no APK")
            corrompida = z.testzip()
            if corrompida is not None:
                raise BadZipFile("CRC inválido em " + corrompida)
            inv = inventario(z)
            if "assets/data/receitas_variantes.json" in z.namelist():
                inv["catalogos"] = progresso.catalogos(lambda k: json.loads(z.read("assets/data/" + k + ".json")))
            return {"arquivo": apk.name, "bytes": total, "sha256": digest.hexdigest(),
                    "meta_bytes": progresso.META, "faltam_bytes": max(0, progresso.META - total),
                    "grupos": tamanho(z, total), "inventario": inv, "midia_sha256": assinaturas(z),
                    "codigo": codigo(z, revisao, inv) if revisao else None}


def referencia():
    if not REF.is_file():
        return None
    dados = json.loads(REF.read_text(encoding="utf-8"))
    partes = dados["apks"]["splits"]
    return {"fonte": REF.relative_to(RAIZ).as_posix(), "versao": dados["versao"],
            "pacote_bytes": dados["apks"]["bytes"],
            "conteudo_bytes": next(p["bytes"] for p in partes if p["nome"] == "split_content.apk"),
            "musica_bruta_bytes": dados["audio"]["music_xwb_bytes"]}


def pt(n):
    return format(n, ",").replace(",", ".")


def mb(n):
    inteiro, resto = divmod(abs(n), 1_000_000)
    return f"{'-' if n < 0 else ''}{inteiro},{resto:06d} MB"


def avancar(atual, anterior):
    base = anterior or {"arquivo": "MM45 7d41f87 (referência fixa)", "bytes": 34_557_712}
    delta = atual["bytes"] - base["bytes"]
    marco = max(0, 40_000_000 - atual["bytes"])
    linha = (f"{base['arquivo']} → {atual['arquivo']} · {mb(base['bytes'])} → {mb(atual['bytes'])} "
             f"({'+' if delta > 0 else ''}{mb(delta)})")
    etapa = f"Faltam {mb(marco)} para 40 MB." if marco else "Marco de 40 MB atingido."
    return [linha, "", etapa + f" Restam {mb(max(0, progresso.META - atual['bytes']))} para 400 MB."]


def markdown(rel):
    a, b, ref = rel["atual"], rel["anterior"], rel["referencia"]
    inv, src = a["inventario"], a["codigo"]
    linhas = [
        "# Ilha Viva | Conteúdo entregue no Android", "",
        *avancar(a, b), "",
        f"{a['arquivo']} ocupa **{pt(a['bytes'])} bytes**. SHA-256 `{a['sha256']}`.", "",
        "| Componente | Bytes no APK | Bytes dos arquivos descompactados |" + (" Variação em bytes no APK |" if b else ""),
        "| --- | ---: | ---: |" + (" ---: |" if b else ""),
    ]
    for g, rotulo in ROTULOS.items():
        linha = a["grupos"][g]
        bruto = pt(linha["brutos"]) if linha["brutos"] is not None else "n/a"
        delta = " " + pt(linha["bytes"] - b["grupos"][g]["bytes"]) + " |" if b else ""
        linhas.append(f"| {rotulo} | {pt(linha['bytes'])} | {bruto} |" + delta)
    if b:
        linhas += ["", f"Comparação com {b['arquivo']} ({pt(b['bytes'])} bytes). "
                   f"Variação total de {pt(a['bytes'] - b['bytes'])} bytes. SHA-256 anterior `{b['sha256']}`."]
        iguais = [nome for g, nome in (("arte", "imagens"), ("audio", "sons"))
                  if a["midia_sha256"][g] == b["midia_sha256"][g]]
        if iguais:
            linhas += ["", "Os arquivos de " + " e ".join(iguais) +
                       " mantiveram nomes e conteúdo idênticos por SHA-256. "
                       "Alterações na montagem, na iluminação e nas regras podem vir dos scripts e dos dados."]
    linhas += ["", "Os bytes físicos incluem a estrutura do ZIP e fecham com o tamanho do APK. "
               "Os bytes descompactados medem os arquivos internos antes da compressão do ZIP. "
               "O tamanho instalado, o uso de memória e as horas de jogo exigem medições próprias.",
               "", "## O que os dados da versão mostram", "",
               f"- Exterior de {inv['largura']} × {inv['altura']} células, incluindo {pt(inv['agua'])} de água. "
               f"Há {inv['horta_inicial']} espaços de plantio iniciais e {inv['expansao']} previstos nas expansões.",
               f"- {len(inv['destinos_layout'])} destinos no arquivo de terreno e {len(inv['interiores'])} interiores definidos, incluindo obras.",
               f"- {len(inv['moradores_com_animacao_e_agenda'])} personagens têm animação e agenda alternativa "
               f"({', '.join({'lucia': 'Lúcia'}.get(n, n.title()) for n in inv['moradores_com_animacao_e_agenda'])}). "
               f"Há retratos configurados para {len(inv['retratos'])} personagens.",
               f"- {len(inv['cenas_json'])} roteiros em data/cenas com {sum(inv['cenas_json'].values())} falas. "
               "Outros diálogos e eventos ficam nos scripts.",
               f"- {inv['cartas']} cartas, {inv['pedidos']} pedidos comunitários e {inv['profissoes']} especializações.",
               f"- {pt(inv['texturas_ctex'])} texturas importadas, incluindo quadros de animação e variações.",
               f"- Os catálogos de áudio registram {sum(inv['manifesto_audio'].values())} arquivos. "
               f"As {len(inv['temas_segundos'])} faixas de música ocupam {pt(inv['musica_bytes'])} bytes no APK e somam "
               f"{str(inv['duracao_musica_s']).replace('.', ',')} segundos pela duração declarada, antes das repetições.",
               "", "As contagens descrevem os catálogos do jogo. O acesso a cada atividade depende da carreira e do progresso."]
    if inv.get("seroes_mm48_sha256"):
        linhas += ["", f"Serões da ilha reúne {len(inv['seroes_mm48_sha256'])} faixas. "
                   f"Elas ocupam {pt(inv['seroes_mm48_bytes'])} bytes no APK e têm "
                   f"{str(inv['seroes_mm48_s']).replace('.', ',')} segundos de música declarada."]
    if "catalogos" in inv:
        linhas += ["", "## Progresso do pacote Android", "",
                   f"Variação desde a MM44 de {pt(a['bytes'] - progresso.BYTES_MM44)} bytes. "
                   f"Meta de {pt(progresso.META)} bytes. Restam {pt(max(0, progresso.META - a['bytes']))} bytes.",
                   f"Técnicas alternativas no pacote atual {len(inv['catalogos']['tecnicas'])}."]
        if b and "catalogos" in b["inventario"]:
            erros = progresso.perdas(b["inventario"]["catalogos"], inv["catalogos"])
            linhas += erros or ["O pacote preserva os identificadores do catálogo anterior."]
    if src:
        linhas += ["", "## Dados complementares da revisão indicada", "",
                   f"O código de `{src['commit']}` define {len(src['avatares'])} avatares, "
                   f"{len(src['destinos_guia'])} destinos no guia e {len(src['feiras'])} feiras. "
                   f"São {len(src['culturas'])} culturas ({', '.join(src['culturas'])}).",
                   "", "Os arquivos de terreno, animações, correio e agendas coincidem com a revisão indicada. "
                   "O vínculo do código compilado com o commit depende do registro de geração do APK."]
    if ref:
        linhas += ["", "## Por que o tamanho sozinho não mede a variedade", "",
                   f"A medição arquivada de Stardew Valley {ref['versao']} registrou {pt(ref['pacote_bytes'])} bytes "
                   f"para o conjunto APKS e {pt(ref['conteudo_bytes'])} bytes para o APK de conteúdo. "
                   f"Só o banco de música contém {pt(ref['musica_bruta_bytes'])} bytes antes da compressão ZIP. "
                   "A diferença de formatos e níveis de compressão impede deduzir uma porcentagem de conteúdo a partir desses pesos.",
                   "", f"Fonte local de agregados `{ref['fonte']}`. A auditoria apenas lê essa medição anterior."]
    return "\n".join(linhas)


def verificar_entrega(atual, anterior=None):
    """A linha de base protege identidades mesmo se o histórico expirar."""
    inv = atual["inventario"]
    dados = inv.get("catalogos", {})
    progresso.verificar(dados)
    cantos = inv["cancoes_mm46_sha256"]
    faltas = sorted(CANCOES_MM46 - cantos.keys())
    if faltas:
        raise ValueError("Canções MM46 ausentes " + ", ".join(faltas))
    if None in cantos.values() or len(set(cantos.values())) != len(CANCOES_MM46):
        raise ValueError("Canções MM46 sem seis recursos de áudio distintos")
    seroes = inv.get("seroes_mm48_sha256", {})
    faltas = sorted(SEROES_MM48 - seroes.keys())
    if faltas:
        raise ValueError("Serões MM48 ausentes " + ", ".join(faltas))
    hashes = set(seroes.values())
    anteriores = set(cantos.values()) | set(inv["outras_musicas_sha256"].values())
    if None in hashes or len(hashes) != len(SEROES_MM48) or hashes & anteriores:
        raise ValueError("Serões MM48 sem oito recursos de áudio distintos e inéditos")
    if anterior:
        base = anterior["inventario"]
        erros = progresso.perdas(base.get("catalogos", {}), dados)
        faltas = sorted(set(base["temas_segundos"]) - set(inv["temas_segundos"]))
        if faltas:
            erros.append("Músicas ausentes " + ", ".join(faltas))
        if erros:
            raise ValueError("Regressão entre entregas. " + ". ".join(erros))


def variacao(atual, anterior):
    """Valor assinado, inclusive em caso de zero, sem arredondar para MiB."""
    total = atual["bytes"]
    delta = total - anterior["bytes"]
    sinal = "+" if delta >= 0 else ""
    return (f"{mb(anterior['bytes'])} → {mb(total)} ({sinal}{mb(delta)}) "
            f"delta_bytes={delta:+d} faltam40={max(0, 40_000_000 - total)} "
            f"faltam400={max(0, progresso.META - total)}")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk", type=Path)
    p.add_argument("--anterior", type=Path, help="APK anterior para comparar os pesos")
    p.add_argument("--codigo", help="Commit Git correspondente ao APK atual, se disponível")
    p.add_argument("--sem-recibos", action="store_true", help="Exigir APK atual sem respostas da produção de arte")
    p.add_argument("--json", action="store_true")
    p.add_argument("--aviso", action="store_true", help="Publicar comparação consecutiva no job Android")
    args = p.parse_args()
    try:
        rel = {"atual": auditar(args.apk, args.codigo),
               "anterior": auditar(args.anterior) if args.anterior else None,
               "referencia": referencia()}
        # A exportação Android do HEAD precisa conter os marcos já integrados.
        # Manter a leitura histórica de versões antigas disponível para comparação.
        if args.sem_recibos and args.codigo == "HEAD":
            verificar_entrega(rel["atual"], rel["anterior"])
        if args.sem_recibos and rel["atual"]["grupos"]["recibos"]["entradas"]:
            raise ValueError("O APK contém respostas da produção de arte")
    except (BadZipFile, OSError, ValueError, KeyError, subprocess.CalledProcessError) as erro:
        p.error(str(erro))
    if args.aviso:
        if rel["anterior"]:
            print("::notice title=APK consecutivo::" + variacao(rel["atual"], rel["anterior"]),
                  file=sys.stderr)
        else:
            print("::warning::Comparação consecutiva pendente. APK anterior indisponível.", file=sys.stderr)
    print(json.dumps(rel, ensure_ascii=False, indent=2) if args.json else markdown(rel))


if __name__ == "__main__":
    main()
