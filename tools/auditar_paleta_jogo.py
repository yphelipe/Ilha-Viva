#!/usr/bin/env python3
"""Revisao retroativa de paleta (diretriz de Yan, 16/12/2026): confere cada CONJUNTO de arte ja existente no jogo
contra a paleta medida nas referencias (Obsidian/paleta_stardew_medida.json), por material.

Metodo (triagem, nao aprovacao):
  - cada material da paleta vira uma rampa sombra -> base -> luz (segmentos em OKLab) mais pontos de acento;
  - para cada pixel opaco do conjunto mede-se a distancia OKLab ate a rampa/acentos dos materiais esperados para aquele conjunto;
  - compara croma medio do conjunto com o croma medio das bases dos materiais esperados;
  - conta as classes de cor (verde, marrom/laranja, bege, azul/turquesa, vermelho/coral, cinza) - a mesma tabela usada no balanco de cena.
Veredito: CONFORME / REVISAR / DIVERGENTE e uma direcao textual (mais saturado, mais frio...). Divergente nao quer dizer errado: quer dizer
que a arte deve ser vista em cena contra a referencia e, se confirmado, refeita por PixelLab. Nada e alterado por filtro.
Saida: Obsidian/AUDITORIA_PALETA_JOGO.md, Obsidian/auditoria_paleta_jogo.json e pranchas por conjunto em Obsidian/producao/paleta_stardew/conjuntos/.
Os conjuntos definidos por CODIGO (luz do dia, clima, HUD) sao listados a parte com os valores que o codigo usa.
"""
import json
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "godot" / "art"
PALETA = json.loads((ROOT / "Obsidian" / "paleta_stardew_medida.json").read_text())["paleta"]
SAIDA_PRANCHAS = ROOT / "Obsidian" / "producao" / "paleta_stardew" / "conjuntos"

# --------------------------------------------------------------------------- cor
def srgb_para_oklab(rgb):
    c = rgb.astype(np.float64) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    l = np.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = np.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = np.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return np.stack([0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
                     1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
                     0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s], axis=-1)


def hex_rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.uint8)


def classes(rgb):
    """Mesmas classes do balanco de cena (HSV)."""
    x = rgb.astype(np.float64) / 255.0
    mx, mn = x.max(-1), x.min(-1)
    d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-9), 0)
    v = mx
    h = np.zeros_like(mx)
    r, g, b = x[..., 0], x[..., 1], x[..., 2]
    m = d > 1e-9
    h = np.where(m & (mx == r), ((g - b) / np.maximum(d, 1e-9)) % 6, h)
    h = np.where(m & (mx == g), (b - r) / np.maximum(d, 1e-9) + 2, h)
    h = np.where(m & (mx == b), (r - g) / np.maximum(d, 1e-9) + 4, h)
    h = h * 60
    nome = np.full(mx.shape, "outros", dtype=object)
    nome[s < 0.18] = "cinza"
    col = s >= 0.18
    nome[col & ((h < 18) | (h >= 340))] = "vermelho_coral"
    nome[col & (h >= 18) & (h < 50)] = "marrom_laranja"
    nome[col & (h >= 50) & (h < 70)] = "amarelo"
    nome[col & (h >= 70) & (h < 165)] = "verde"
    nome[col & (h >= 165) & (h < 255)] = "azul_turquesa"
    nome[col & (h >= 255) & (h < 340)] = "roxo_rosa"
    bege = (s >= 0.18) & (s < 0.42) & (v > 0.62) & (h >= 18) & (h < 70)
    nome[bege] = "bege"
    return nome


# --------------------------------------------------------------------------- paleta por material
def grupos(prefixos):
    return [g for g in PALETA if any(g["material"].startswith(p) for p in prefixos)]


def rampa(g):
    pts = [srgb_para_oklab(hex_rgb(g[k])) for k in ("sombra", "base", "luz")]
    return pts, [srgb_para_oklab(hex_rgb(a)) for a in g["acentos"]]


def dist_segmento(P, A, B):
    AB = B - A
    t = np.clip(((P - A) @ AB) / max(float(AB @ AB), 1e-9), 0, 1)
    return np.linalg.norm(P - (A + t[:, None] * AB), axis=1)


def dist_ao_conjunto(P, mats):
    melhor = np.full(len(P), 9.0)
    for g in grupos(mats):
        (s, b, l), acentos = rampa(g)
        melhor = np.minimum(melhor, np.minimum(dist_segmento(P, s, b), dist_segmento(P, b, l)))
        for a in acentos:
            melhor = np.minimum(melhor, np.linalg.norm(P - a, axis=1))
    return melhor


def croma_ref(mats):
    gs = grupos(mats)
    if not gs:
        return None
    vals = []
    for g in gs:
        for k in ("sombra", "base", "luz"):
            lab = srgb_para_oklab(hex_rgb(g[k]))
            vals.append(float(np.hypot(lab[1], lab[2])))
    return float(np.mean(vals))


# --------------------------------------------------------------------------- conjuntos
VEG = r"(arvore|bananeira|sementeira|arbusto|acacia|aloe|bambu|banana|baoba|buganvilia|cafeeiro|capim|coqueiro|flamboyant|flor_|frangipani|girassol|graminea|hibisco|jacaranda|junco|mangueira|moita|ninfeia|palmeira|pandano|pervinca|pinheiro|ravenala|samambaia|taboa|tamarindo|tulipa|pomar1|toco|galhada|lenha|broto)"
# 16/12/2026 (revisao visual do lote 21): so ARQUITETURA entra em fachadas_construcoes. Personagem (bento_oficina), poco, cubas, bancadas,
# mostruarios, tecidos e lencos eram amostrados como "fachada" e puxavam o croma; agora ficam em personagens/objetos/aderecos.
FACHADA = r"(casa_|fachada_|mercearia_f|oficina_f|galinheiro|celeiro_f|estufa_f|ruina_|kanto_|bako_|palhoca|galpao|saleta|alpendre|abrigo|cobertura|trancaria|ventilado|veneziana_enseada|portico|beiral|tendal|ponte_enseada)"
ADERECO = r"(cuba_|bancadas?_|mostruario|urdidura|tecido_tinturaria|lenco|faixa_enseada|cessia_enseada)"

CONJUNTOS = {
    # nome: (regex sobre caminho relativo a godot/art, materiais esperados na paleta, descricao)
    "terreno_solo_grama": (r"^terrain/(grama|grass|solo|servico|praca|coral)", ["grama", "solo_terra", "solo_arado", "barranco_musgo", "barranco"], "tiles de terreno, solo, grama, praca"),
    "agua": (r"^terrain/lagoa", ["agua"], "agua da lagoa"),
    "vegetacao": (r"^sprites/" + VEG, ["folhagem", "grama"], "arvores, arbustos, flores, juncos"),
    "culturas": (r"^sprites/cultura_", ["folhagem", "solo_arado", "solo_terra", "grama"], "estagios das culturas"),
    "fachadas_construcoes": (r"^sprites/" + FACHADA, ["telha", "parede_madeira", "madeira", "pedra", "piso_madeira"], "fachadas e construcoes exteriores"),
    "aderecos_oficio": (r"^sprites/" + ADERECO, ["madeira", "movel_madeira", "tecido_tapete"], "aderecos e mostruarios de oficio (cubas, bancadas, tecidos)"),
    "interiores_salas": (r"^sprites/(interior_|teo_int_|assoalho|kit_[a-z]+_piso|kit_[a-z]+_rosto)", ["piso_madeira", "parede_papel", "parede_tijolo", "piso_ceramico", "tecido_tapete", "movel_madeira"], "salas de interior e kits de piso/parede"),
    "mobiliario": (r"^sprites/(mov_|lojista_balcao)", ["movel_madeira", "madeira", "tecido_tapete", "tecido_sofa"], "moveis"),
    "pecas_de_ambiente": (r"^sprites/(kit_|oficio_)", ["madeira", "movel_madeira", "pedra", "tecido_tapete", "parede_madeira"], "portas, soleiras, adereços de oficio"),
    "objetos_exteriores": (r"^sprites/(poco_|cerca|banco_|barco|caixa_|pedra_|placa|rack|remessa|reservatorio|composteira|varal|remendo|boias|carta|vigia|moirao|cofo|fibra|malha|mesa_feira|molho|bomba|calibrador|estandarte|respiga|servico_)", ["madeira", "pedra", "lenha"], "cercas, bancos, objetos de rua e servico"),
    "animais": (r"^(animals/|sprites/(galinha|pato|lemure))", [], "animais"),
    "personagens": (r"^(characters/|teo_a/|sprites/(bento|lucia|teo)_oficina|sprites/(bento|lucia)_[a-z]*(frente|costas|perfil|idle))", [], "personagens animados"),
    "retratos": (r"^sprites/retrato_", [], "retratos de dialogo"),
    "icones_itens": (r"^(sprites/icone32_|ui/)", [], "icones de itens e UI"),
}

ESTADO = {
    "terreno_solo_grama": ("triado: compativel", "Verificar em cena por estacao e por regiao; coral/praia (`coral_mm60`) e o mais distante."),
    "agua": ("triado: revisar", "Lagoa mais clara/cinza que as aguas medidas (turquesa `#0cb2cc`/azul `#1863ac`); comparar em cena, bordas e reflexo; refazer por PixelLab se confirmado."),
    "vegetacao": ("triado: divergente (croma 0,5x)", "Folhagem menos saturada que a medida (`#298127`/`#63b426`); incluir `arvore_a` recem-integrada. Refazer por habitat/estacao via PixelLab com HEX no prompt, sem filtro."),
    "culturas": ("triado: divergente (croma 0,5x)", "Culturas devem ter verdes vivos e frutos em acento; refazer estagios mais frios/fracos (nabo, tomate)."),
    "fachadas_construcoes": ("triado: divergente (croma 0,45x apos separar personagem, poco e aderecos em 16/12/2026; antes 0,44x: a contaminacao nao explicava a divergencia)", "As tres fachadas p21 ja entram no conjunto; as piores continuam casa_d, fachada_casad_p2, galinheiro e as fachadas p21 (parede creme nao tem material equivalente na paleta medida). Telhados/paredes precisam de cor em grande superficie (verde-folha, ardosia-azulada, terracota) alem de madeira; planejado nas tres fachadas da vila e depois galinheiro/casa/celeiro/estufa."),
    "aderecos_oficio": ("sem triagem anterior", "Separado de fachadas em 16/12/2026: bancadas, cubas, mostruarios e tecidos de oficio; ver croma abaixo."),
    "interiores_salas": ("triado: revisar (croma 0,63x)", "Pisos/paredes mais dessaturados que as salas medidas; carregar cor da fachada para dentro; recompor mercearia, oficina, Teo."),
    "mobiliario": ("triado: compativel", "Conferir moveis de oficio individualmente em sala."),
    "pecas_de_ambiente": ("triado: revisar", "Pecas de oficio/kit de interior: piores arquivos listados abaixo."),
    "objetos_exteriores": ("triado: compativel", "Conferir objetos de feira/servico em cena."),
    "animais": ("sem medicao por material", "Referencia de animais nao amostrada (folha de sprites). Croma abaixo da media geral: revisar pelagem/penas em cena."),
    "personagens": ("sem medicao por material", "Pele/cabelo/roupas sem referencia medida; croma 0,57x da media geral. Comparar cor de roupa e contraste com a paisagem; so alterar com aprovacao de Yan (identidade aprovada)."),
    "retratos": ("sem medicao por material", "Idem personagens."),
    "icones_itens": ("sem medicao por material", "Icones de itens e UI; croma 0,63x da media; comparar com itens de referencia."),
}

EXCLUIR = re.compile(r"(candidatos|rejeitados|_respostas|\.import$|MANIFEST)")


def classificar(rel):
    for nome, (rx, mats, _d) in CONJUNTOS.items():
        if re.search(rx, rel):
            return nome
    return None


def coletar():
    por = {n: [] for n in CONJUNTOS}
    nao = []
    for p in sorted(ART.rglob("*.png")):
        rel = p.relative_to(ART).as_posix()
        if EXCLUIR.search(rel):
            continue
        n = classificar(rel)
        (por[n] if n else nao).append(p)
    return por, nao


def pixels(p, limite=6000):
    try:
        im = Image.open(p).convert("RGBA")
    except Exception:
        return None
    a = np.asarray(im).reshape(-1, 4)
    a = a[a[:, 3] >= 200][:, :3]
    if len(a) > limite:
        a = a[np.random.default_rng(7).choice(len(a), limite, replace=False)]
    return a


def prancha(nome, arquivos):
    SAIDA_PRANCHAS.mkdir(parents=True, exist_ok=True)
    esc = 2
    cel = 96
    escolhidos = arquivos[:: max(1, len(arquivos) // 24)][:24]
    cols = 6
    linhas = (len(escolhidos) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cel, linhas * cel), (36, 36, 44, 255))
    for i, p in enumerate(escolhidos):
        try:
            im = Image.open(p).convert("RGBA")
        except Exception:
            continue
        im.thumbnail((cel - 8, cel - 8), Image.NEAREST)
        sheet.alpha_composite(im, ((i % cols) * cel + 4, (i // cols) * cel + 4))
    sheet.convert("RGB").save(SAIDA_PRANCHAS / f"{nome}.png")


def auditar():
    por, nao = coletar()
    resultado = []
    for nome, arquivos in por.items():
        rx, mats, desc = CONJUNTOS[nome]
        if not arquivos:
            resultado.append(dict(conjunto=nome, descricao=desc, arquivos=0, veredito="SEM ARQUIVOS"))
            continue
        amostra = arquivos[:: max(1, len(arquivos) // 60)][:60]
        todos, por_arq = [], []
        for p in amostra:
            px = pixels(p)
            if px is None or len(px) == 0:
                continue
            todos.append(px)
            por_arq.append((p, px))
        P_rgb = np.concatenate(todos)
        P = srgb_para_oklab(P_rgb)
        croma = float(np.mean(np.hypot(P[:, 1], P[:, 2])))
        luz = float(np.mean(P[:, 0]))
        cl = classes(P_rgb)
        part = {k: round(float(np.mean(cl == k)) * 100, 1) for k in ["verde", "marrom_laranja", "bege", "azul_turquesa", "vermelho_coral", "amarelo", "roxo_rosa", "cinza"]}
        item = dict(conjunto=nome, descricao=desc, arquivos=len(arquivos), amostrados=len(amostra), pixels=int(len(P)),
                    croma_medio=round(croma, 3), luminosidade_media=round(luz, 3), classes_pct=part)
        if mats and grupos(mats):
            d = dist_ao_conjunto(P, mats)
            ref = croma_ref(mats)
            item.update(materiais=mats, croma_referencia=round(ref, 3), razao_croma=round(croma / ref, 2),
                        dist_media=round(float(d.mean()), 3), dentro_tol_pct=round(float((d <= 0.06).mean()) * 100, 1))
            pior = sorted(((float(np.mean(dist_ao_conjunto(srgb_para_oklab(px), mats))), p.relative_to(ART).as_posix()) for p, px in por_arq), reverse=True)[:5]
            item["piores"] = [dict(arquivo=a, dist=round(v, 3)) for v, a in pior]
            r = item["razao_croma"]
            dentro = item["dentro_tol_pct"]
            if dentro >= 55 and 0.8 <= r <= 1.3:
                v = "CONFORME"
            elif dentro < 25 or r < 0.6 or r > 1.6:
                v = "DIVERGENTE"
            else:
                v = "REVISAR"
            dica = []
            if r < 0.8: dica.append("mais dessaturado que a referencia")
            if r > 1.3: dica.append("mais saturado que a referencia")
            item["direcao"] = "; ".join(dica) or "croma compativel"
        else:
            item["veredito_nota"] = "sem material de referencia medido para este conjunto (personagens, retratos, animais, icones): so balanco de classes e croma geral"
            # referencia geral: croma medio de todas as bases medidas (cenas de Stardew sem HUD)
            ref_geral = croma_ref(["agua", "folhagem", "grama", "solo", "telha", "madeira", "piso", "parede", "tecido", "movel", "pedra"])
            item["croma_referencia"] = round(ref_geral, 3)
            item["razao_croma"] = round(croma / ref_geral, 2)
            v = "SEM_MEDICAO_POR_MATERIAL"
            item["direcao"] = "croma abaixo da media geral das cenas de referencia" if item["razao_croma"] < 0.8 else ("croma acima" if item["razao_croma"] > 1.3 else "croma compativel")
        item["veredito"] = v
        resultado.append(item)
        prancha(nome, arquivos)
    return resultado, nao


def codigo_cores():
    """Cores literais por pasta de scripts (UI x mundo) + dados de luz (ambiente_luz.json)."""
    achados = {}
    for p in (ROOT / "godot" / "scripts").rglob("*.gd"):
        n = len(re.findall(r"Color\(", p.read_text(errors="ignore")))
        if n:
            achados[p.parent.name] = achados.get(p.parent.name, 0) + n
    luz = json.loads((ROOT / "godot" / "data" / "ambiente_luz.json").read_text())
    return achados, luz


def md(res, nao):
    L = ["# Auditoria retroativa de paleta por conjunto | 16/12/2026", "",
         "Diretriz de Yan: a paleta medida (`PALETA_STARDEW_MEDIDA.md`) vale para o jogo inteiro, inclusive o que ja foi feito ou aprovado. Esta e a **triagem** automatica por conjunto (`python3 tools/auditar_paleta_jogo.py`); ela nao aprova nem reprova arte: aponta onde olhar em cena contra a referencia.",
         "", "Metodo: distancia OKLab de cada pixel opaco ate a rampa sombra-base-luz (e acentos) dos materiais esperados; razao de croma conjunto/referencia; classes de cor. Tolerancia 0,06 OKLab. Pranchas dos conjuntos em `producao/paleta_stardew/conjuntos/`.", "",
         "| Conjunto | Arquivos | Veredito | Dentro da rampa | Razao de croma | Direcao | Verde | Marrom/laranja | Bege | Azul/turquesa | Verm./coral |", "|---|---|---|---|---|---|---|---|---|---|---|"]
    for r in res:
        if r["arquivos"] == 0:
            L.append(f"| {r['conjunto']} | 0 | SEM ARQUIVOS | | | | | | | | |")
            continue
        c = r["classes_pct"]
        L.append(f"| {r['conjunto']} | {r['arquivos']} | **{r['veredito']}** | {r.get('dentro_tol_pct','-')} % | {r['razao_croma']} | {r['direcao']} | {c['verde']} | {c['marrom_laranja']} | {c['bege']} | {c['azul_turquesa']} | {c['vermelho_coral']} |")
    L += ["", "## Estado por conjunto, evidencia e pendencias (registro cumulativo)", "", "| Conjunto | Estado | Evidencia visual | Pendencia / acao |", "|---|---|---|---|"]
    for n, (est, pen) in ESTADO.items():
        L.append(f"| {n} | {est} | `producao/paleta_stardew/conjuntos/{n}.png` | {pen} |")
    L += ["", "## Piores arquivos por conjunto (candidatos a refazer em PixelLab)", ""]
    for r in res:
        if r.get("piores"):
            L.append(f"- **{r['conjunto']}**: " + ", ".join(f"`{p['arquivo']}` ({p['dist']})" for p in r["piores"]))
    L += ["", "## Arte nao classificada (precisa de regra ou e lixo)", ""]
    L.append(f"{len(nao)} PNG(s): " + ", ".join(f"`{p.relative_to(ART).as_posix()}`" for p in nao[:40]) + (" ..." if len(nao) > 40 else ""))
    achados, luz = codigo_cores()
    L += ["", "## Conjuntos definidos por codigo (luz, clima, HUD)", "",
          "Cores literais (`Color(`) por pasta de scripts: " + ", ".join(f"`{a}` {b}" for a, b in sorted(achados.items(), key=lambda x: -x[1])) + ".", "",
          "Luz por dados (`godot/data/ambiente_luz.json`, um CanvasModulate por cena): exterior dia = (1,1,1) das 07:30 as 17:00; noite = (0.42,0.48,0.78) azul-violeta; crepusculo (0.95,0.72,0.6). Clima multiplica: nublado (0.88,0.90,0.97), chuva (0.72,0.79,0.92), neve (0.90,0.94,1). Interiores de dia entre (0.98-1.0, 0.96-1.0, 0.90-0.98), isto e, quase neutros e levemente quentes.", "",
          "Situacao: **pendente de medicao em cena**. A comparacao correta e cena inteira por hora/estacao contra as cenas de referencia da mesma luz (noite 11,21,73,26; inverno 55; por estacao). Nenhum valor foi alterado por esta triagem.", "",
          "## Honestidade do metodo", "",
          "- Rampa de 3 pontos por material e coarse; um sprite pode estar \"fora\" por ter sombra mais escura ou acento legitimo. Por isso o veredito manda para revisao em cena, nao para refacao automatica.",
          "- Materiais nao medidos nas referencias (peixe, penas, pele, cabelo, vidro, metal azulado) aparecem como SEM_MEDICAO_POR_MATERIAL e so tem croma geral.",
          "- Estacoes: a paleta tem primavera/verao/outono/inverno desiguais; conjuntos sazonais precisam ser comparados por estacao na revisao visual.", ""]
    return "\n".join(L) + "\n"


def main():
    res, nao = auditar()
    (ROOT / "Obsidian" / "auditoria_paleta_jogo.json").write_text(json.dumps(res, ensure_ascii=False, indent=1))
    (ROOT / "Obsidian" / "AUDITORIA_PALETA_JOGO.md").write_text(md(res, nao))
    for r in res:
        print(r["conjunto"], r["arquivos"], r.get("veredito"), r.get("dentro_tol_pct"), r.get("razao_croma"))
    print("AUDITORIA_PALETA", len(res), "conjuntos;", len(nao), "nao classificados")


if __name__ == "__main__":
    main()
