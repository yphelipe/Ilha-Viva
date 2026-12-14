"""FLUXO DE GERACAO -> VERIFICACAO -> PUBLICACAO (MM06, auditoria do Jarbas). Os CLIs (gen_anim/gen_sprite/gen_char) sao finos; a logica vive aqui para ser testada
com uma API SIMULADA (tools/test_fluxo_api.py), sem rede e sem creditos.

Regras (cada uma tem teste):
  1. NADA vai para a pasta ativa antes de TODOS os quadros passarem: tudo e gravado em .pl_tmp/staging/<id>, verificado, e so entao a pasta e movida (os.replace).
  2. Reprovou um quadro? o CONJUNTO inteiro vai para art_rejeitados/<destino>__<id>/ (nada se perde, nada entra no jogo) e a pasta ativa fica INTACTA.
  3. Nunca sobrescreve: se o destino ja tem arquivos, o novo conjunto vai para <destino>__<id> (a versao aprovada anterior e preservada).
  4. TODO quadro gerado entra no manifesto (candidato ou rejeitado), com job, ledger_id, custo, sha256 e as falhas; ids de rejeitados ficam em 'rejeitados/...' e nunca colidem com ativos.
  5. Animacao: verifica cada direcao logo apos gerar e PARA no primeiro reprovado (nao paga as direcoes restantes).
  6. Altura util, pe, canvas, contorno e paleta de CADA quadro contra a calibracao dos quadros aprovados da protagonista (inclui a caminhada)."""
import io, os, json, os, shutil, sys, zipfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import pl, pl_metodo as M
from PIL import Image


CANDIDATOS = "art_candidatos"                 # personagem incompleto (sem idle+caminhada) NAO entra em godot/art (nem no APK): mora aqui ate ser promovido


def dir_personagem(cid):
    """Pasta (relativa a raiz) do personagem: o jogo (godot/art/characters) ou a de candidatos. Levanta se nao existe."""
    for base in ("godot/art/characters", CANDIDATOS):
        if (pl.ROOT / base / cid / "character.json").exists():
            return f"{base}/{cid}"
    raise SystemExit(f"personagem '{cid}' nao encontrado em godot/art/characters nem em {CANDIDATOS}")


def reescrever_manifesto(assets, cid, como=None):
    """Pura: ids 'candidatos/<cid>/...' -> 'characters/<como or cid>/...' e file art_candidatos/<cid>/ -> godot/art/characters/<como or cid>/. Devolve (novo_dict, n)."""
    novo, n = {}, 0
    como = como or cid
    for k, a in assets.items():
        if k.startswith(f"candidatos/{cid}/"):
            k2 = f"characters/{como}/" + k[len(f"candidatos/{cid}/"):]
            a = dict(a, file=a["file"].replace(f"{CANDIDATOS}/{cid}/", f"godot/art/characters/{como}/", 1))
            n += 1
        else:
            k2 = k
        novo[k2] = a
    return novo, n


def _rel_art(rel):
    """Id de manifesto: caminho relativo a godot/art sem extensao; fora dali (art_rejeitados) vira 'rejeitados/...'."""
    rel = rel.replace("\\", "/")
    if rel.startswith("godot/art/"):
        rel = rel[len("godot/art/"):]
    elif rel.startswith("art_rejeitados/"):
        rel = "rejeitados/" + rel[len("art_rejeitados/"):]
    elif rel.startswith("art_candidatos/"):
        rel = "candidatos/" + rel[len("art_candidatos/"):]
    return rel.rsplit(".", 1)[0] if "." in rel.rsplit("/", 1)[-1] else rel


def _novo_dir(base_rel, lid):
    """art_rejeitados/<slug>__<id>[ _n ] que ainda nao existe."""
    slug = base_rel.strip("/").replace("/", "__")
    rel = f"art_rejeitados/{slug}__{lid}"
    n = 1
    while (pl.ROOT / rel).exists():
        n += 1
        rel = f"art_rejeitados/{slug}__{lid}_{n}"
    return rel


def publicar(arquivos, destino_rel, verifica, entradas, source, lid, nota="", modo="dir"):
    """arquivos {nome: bytes}; verifica({nome: bytes}) -> {nome: [falhas]} (qualquer lista nao vazia reprova o CONJUNTO);
    entradas {nome: entrada_do_ledger} (por quadro) ou uma unica entrada; modo 'dir' = move a pasta inteira (destino nao pode ter arquivos),
    'arquivos' = move cada arquivo para uma pasta compartilhada (destino_rel). Devolve {ok, destino, falhas, ids}."""
    stag = pl.ROOT / ".pl_tmp/staging" / lid
    if stag.exists():
        shutil.rmtree(stag)
    stag.mkdir(parents=True)
    for nome, dados in arquivos.items():
        (stag / nome).write_bytes(dados)
    falhas = verifica(arquivos)
    ruins = {k: v for k, v in falhas.items() if v}
    unica = not isinstance(entradas, dict) or ("id" in entradas and "lot" in entradas)      # uma entrada do ledger e um dict: nao confundir com {arquivo: entrada}
    por_arquivo = {n: entradas for n in arquivos} if unica else entradas
    pngs = [n for n in arquivos if n.endswith(".png")]
    if ruins:
        rej = _novo_dir(destino_rel, lid)
        (pl.ROOT / rej).parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(stag), str(pl.ROOT / rej))
        resumo = "; ".join(f"{k}: {' | '.join(v)}" for k, v in list(ruins.items())[:6])
        itens = [(_rel_art(f"{rej}/{n}"), f"{rej}/{n}", por_arquivo.get(n)) for n in pngs]
        notas = {_rel_art(f"{rej}/{n}"): f"REJEITADO pelo verificador ({len(ruins)} item(ns) com falha): " + ("; ".join(falhas.get(n, [])) or "conjunto reprovado: " + resumo)[:600] for n in pngs}
        pl.register_many(itens, None, source + " [REJEITADO]", nota, "rejeitado", notas)
        print(f"REPROVADO pelo verificador ({len(ruins)} item(ns)); conjunto inteiro em {rej} (pasta ativa intacta, nada publicado):")
        for k, v in list(ruins.items())[:8]:
            print("  ", k, v)
        return {"ok": False, "destino": rej, "falhas": ruins, "ids": [i[0] for i in itens]}
    if modo == "dir":
        dest = destino_rel
        d = pl.ROOT / dest
        if d.exists() and any(d.iterdir()):
            dest = f"{destino_rel}__{lid}"            # nunca sobrescreve
            print(f"AVISO: {destino_rel} ja tem arquivos; novo conjunto publicado em {dest} (o anterior fica preservado)")
        (pl.ROOT / dest).parent.mkdir(parents=True, exist_ok=True)
        if (pl.ROOT / dest).exists():
            (pl.ROOT / dest).rmdir()
        os.replace(stag, pl.ROOT / dest)
        finais = {n: f"{dest}/{n}" for n in arquivos}
    else:
        dest = destino_rel
        (pl.ROOT / dest).mkdir(parents=True, exist_ok=True)
        finais = {}
        for n in arquivos:
            alvo = n
            if (pl.ROOT / dest / n).exists():
                p = Path(n)
                alvo = f"{p.stem}__{lid}{p.suffix}"
                print(f"AVISO: {dest}/{n} ja existe; novo arquivo publicado como {alvo} (o anterior fica preservado)")
            os.replace(stag / n, pl.ROOT / dest / alvo)
            finais[n] = f"{dest}/{alvo}"
        shutil.rmtree(stag, ignore_errors=True)
    itens = [(_rel_art(finais[n]), finais[n], por_arquivo.get(n)) for n in pngs]
    pl.register_many(itens, None, source, nota, "candidato")
    return {"ok": True, "destino": dest, "falhas": {}, "ids": [i[0] for i in itens], "arquivos": finais}


# ----------------------------------------------------------------------------------------------------------------------------- animacao
ACOES = {
    "hoe": "tilling soil: raises a small garden hoe over the shoulder with both hands, swings it down in front of the feet to dig into the ground, then lifts it back to ready",
    "water": "watering plants: holds a small metal watering can with one hand out in front, tilts it down so water pours for a moment, then returns it upright",
    "harvest": "harvesting a plant: crouches slightly, reaches down in front with one hand to pull a vegetable, then stands and holds it up briefly",
    "chop": "chopping wood: raises a small hand axe over the shoulder with both hands, swings it down in front of the feet to strike a log, then lifts it back to ready",
    "mine": "breaking rock: raises a small pickaxe over the shoulder with both hands, swings it down in front of the feet to strike a stone, then lifts it back to ready",
    "scythe": "cutting grass: holds a small curved scythe with both hands out to one side, sweeps it across in front of the feet in a wide arc, then returns it to ready",
}


def _quadros_da_resposta(r):
    res = r.get("jobs", [r])[0] if isinstance(r, dict) and "jobs" in r else r
    frames = (res.get("last_response") or {}).get("images") or pl.images_in(res, [])
    import base64
    return [base64.b64decode(f["base64"] if isinstance(f, dict) else f) for f in frames]


def corpo_animacao(ch, cid, act, d, modo, template=None, acao_txt=None, enhance=False, descricao=None):
    """Corpo + origens + chave de custo. Caminhada = mode v3 com template_action='walking' (enum oficial, 8 quadros); texto livre so para as demais acoes."""
    body = {"character_id": ch, "mode": modo, "animation_name": act, "directions": [d], "keep_first_frame": False}
    origens = {}
    if modo == "template":
        fontes = M.paleta_fontes("personagem")
        body["template_animation_id"] = template
        body["color_image"] = M.b64(M.paleta_png(fontes, f".pl_tmp/paleta/anim_{cid}.png"))
        body["force_colors"] = True            # target_palette nao vale em template; color_image + force_colors prende as cores da familia
        body["outline"] = M.OUTLINE            # contorno so e aceito/usado no modo template
        origens["/color_image"] = fontes
        chave = "animar_template"
    else:
        body["target_palette"] = M.target_palette_acao(act)
        if act == "walk" and not acao_txt:
            body["template_action"] = "walking"
            body.pop("keep_first_frame", None)      # 422 real (MM08): keep_first_frame=false nao vale com template_action (a API anima a rotacao e escreve o proprio prompt)
        else:
            body["action_description"] = acao_txt or ACOES[act]
            body["frame_count"] = 8
        chave = {"v3": "animar_v3", "skeleton-v3": "animar_skeleton_v3", "pixminimax": "animar_pixminimax"}[modo]
    if enhance:
        body["enhance_prompt"] = True
        if chave == "animar_v3":
            chave = "animar_v3_enhance"            # observado 1.05/direcao com enhance_prompt
    if descricao:
        body["description"] = descricao
    return body, origens, chave


def normaliza_canvas(frames_png, canvas, pe_y):
    """MM14 | Recoloca (SO translacao inteira, nenhum pixel escalado, espelhado ou redesenhado) os quadros de UMA direcao no canvas calibrado da protagonista, com a mediana dos pes
    na linha mediana da banda de pe (pe_y = (min, max)). Preserva a oscilacao natural da marcha (o deslocamento e constante por direcao). Se a figura nao cabe, devolve os bytes originais
    (o verificador reprova pelo canvas, nunca se esconde um defeito)."""
    if not canvas or not frames_png:
        return frames_png
    ims = [Image.open(io.BytesIO(b)).convert("RGBA") for b in frames_png]
    if all(im.size == tuple(canvas) for im in ims):
        return frames_png
    caixas = [im.getbbox() for im in ims]
    if any(c is None for c in caixas):
        return frames_png
    base = sorted(c[3] for c in caixas)[len(caixas) // 2]
    alvo = (pe_y[0] + pe_y[1]) // 2 if isinstance(pe_y, (tuple, list)) else int(pe_y)
    saida = []
    for im, bb in zip(ims, caixas):
        cx = (bb[0] + bb[2]) // 2
        dx, dy = canvas[0] // 2 - cx, alvo - base
        # translacao constante em y (mediana) e centralizacao em x por quadro: x oscila pouco; sem recorte de pixels opacos
        if bb[0] + dx < 0 or bb[2] + dx > canvas[0] or bb[1] + dy < 0 or bb[3] + dy > canvas[1]:
            return frames_png
        out = Image.new("RGBA", tuple(canvas), (0, 0, 0, 0))
        out.alpha_composite(im, (dx, dy))
        b = io.BytesIO()
        out.save(b, "PNG")
        saida.append(b.getvalue())
    return saida


def animar(cid, act, dirs, lot="B", suf="", modo=None, template=None, acao_txt=None, enhance=False, descricao=None):
    """Gera UMA animacao (todas as direcoes pedidas) com publicacao tudo-ou-nada. Devolve {dry_run|ok, ...}. Para na 1a direcao reprovada (nao paga as outras)."""
    ch = json.loads((pl.ROOT / dir_personagem(cid) / "character.json").read_text())["character_id"]
    modo = modo or "v3"
    cal = M.calibracao(act)                       # altura/pe/canvas dos quadros aprovados da protagonista (inclui walk)
    hexes, cfg_pal = cal["paleta"], cal["paleta_cfg"]
    destino = f"{dir_personagem(cid)}/anim_{act}{suf}"
    lid = f"{lot}_anim_{cid}_{act}{suf}"
    quadros, entradas, feitas = {}, {}, []

    def verifica(arqs):
        pares = [(n, Image.open(io.BytesIO(b)).convert("RGBA")) for n, b in sorted(arqs.items()) if n.endswith(".png")]
        res = M.verificar_quadros(pares, act, hexes, cfg_pal)
        faltam = [d for d in dirs if d not in feitas]
        if faltam:
            res.setdefault("_conjunto", []).append(f"direcoes nao geradas/concluidas: {faltam} (conjunto incompleto nao entra no jogo)")
        return res

    for d in dirs:
        body, origens, chave = corpo_animacao(ch, cid, act, d, modo, template, acao_txt, enhance, descricao)
        ok, r, e = pl.paid(f"{lid}_{d}", lot, _cat_pers(lot, cid), M.custo(chave), "/characters/animations", body, note=f"{cid} {act} {d}", origens=origens, custo_chave=chave)
        if not ok:
            if (r or {}).get("dry_run"):
                print(d, "dry-run")
                continue
            print("falhou", d, "- parando (nao paga as direcoes seguintes)")
            break
        novos = _quadros_da_resposta(r)
        novos = normaliza_canvas(novos, cal["canvas"], cal["pe_y"])      # MM14: so TRANSLACAO para o canvas/pe calibrados (a API devolve 48x48 para alguns personagens)
        for i, b in enumerate(novos):
            quadros[f"{d}_{i:02}.png"] = b
            entradas[f"{d}_{i:02}.png"] = e
        feitas.append(d)
        # reprovou esta direcao? nao gasta mais creditos nas outras
        par = [(n, Image.open(io.BytesIO(b)).convert("RGBA")) for n, b in sorted(quadros.items()) if n.startswith(d + "_")]
        if any(v for v in M.verificar_quadros(par, act, hexes, cfg_pal).values()):
            print(f"direcao {d} reprovada pelo verificador: interrompendo as demais para nao gastar creditos")
            break
    if not quadros:
        return {"dry_run": True} if os.environ.get("PL_GO") != "1" else {"ok": False, "motivo": "nenhum quadro gerado"}
    res = publicar(quadros, destino, verifica, entradas, f"PixelLab /characters/animations {act}", lid, f"{cid} {act}")
    print(f"{len(quadros)} quadros;", "publicado em " + res["destino"] if res["ok"] else "NAO publicado")
    return res


# ----------------------------------------------------------------------------------------------------------------------------- construcao / objeto
def sprite(rid, w, h, fam, cat, desc, seed=None, lot="B", style_ref=None, init_ref=None, paleta=None, obliquo=True, style_strength=60, init_strength=300, motor="pixflux", destino="godot/art/sprites", view=None, outline=None, shading=None, detail=None, negativo=None, mobiliario_vila=False, superficie=False):
    """motor 'pixflux' (padrao; custo OBSERVADO 1.0; color_image = paleta forcada, init_image opcional) ou 'bitforge' (1.0 observado em D_galinheiro_f5, 96x104; style_image). Paleta = ativos APROVADOS ou paleta autoral
    liberada (experimental/validada); vazia => nao paga. style/init so de ativo APROVADO. Verificacao de paleta REAL. Resultado e SEMPRE candidato."""
    # Pixen nao tem estes campos no schema: nunca descartar uma restricao explicita silenciosamente.
    if motor == "pixen" and (negativo or shading):
        print("BLOQUEADO (nada foi pago): pixen nao aceita NEGATIVO nem SHADING; use pixflux ou bitforge para controlar estes parametros.")
        return {"ok": False, "bloqueado": "pixen_controle_nao_suportado"}
    frontal = M.frente_vila(fam, rid, mobiliario_vila)
    if frontal:
        if view not in (None, "side") or obliquo is not True or os.environ.get("MANTER_FUNDO") == "1":
            print("BLOQUEADO (nada foi pago): fachada ou mobiliario da vila exige VIEW=side, OBLIQUE=1 e fundo transparente.")
            return {"ok": False, "bloqueado": "projecao_vila"}
        view = "side"
        # O Pixen não recebe negative_description. Uma opção explícita de outro motor é preservada.
        if not negativo and motor != "pixen":
            negativo = M.NEGATIVO_VILA
    ep = "/create-image-" + motor
    contexto = M.contexto_geracao(f"{lot}_{rid}", lot, cat, ep, fam, mobiliario_vila=mobiliario_vila)
    fontes = paleta if paleta else M.paleta_fontes(fam)
    if not fontes:
        print(f"BLOQUEADO (nada foi pago): a familia '{fam}' nao tem ativo/paleta APROVADO em tools/ativos_referencia.json (ver nota_paletas); decisao do Yan necessaria")
        return {"ok": False, "bloqueado": "sem_paleta_aprovada", "familia": fam}
    for f in fontes:
        try:
            M.exigir_fonte_paleta(f, contexto)
        except ValueError as ex:
            print(f"BLOQUEADO (nada foi pago): fonte de paleta nao liberada: {ex}")
            return {"ok": False, "bloqueado": "paleta_nao_liberada", "motivo": str(ex)}
    for rotulo, arq in (("style_ref", style_ref), ("init_ref", init_ref)):
        campo = "/style_image" if rotulo == "style_ref" else "/init_image"
        ok_ref, motivo = M.origem_status(campo, arq, contexto) if arq else (True, "")
        if not ok_ref:
            print(f"BLOQUEADO (nada foi pago): {rotulo}: {motivo}")
            return {"ok": False, "bloqueado": "referencia_nao_aprovada", "motivo": motivo}
    if motor == "pixflux" and style_ref:
        print("BLOQUEADO (nada foi pago): pixflux nao aceita style_image; use INIT_REF (ativo aprovado) ou MOTOR=bitforge (custo nao verificado)")
        return {"ok": False, "bloqueado": "pixflux_sem_style_image"}
    if motor == "pixen" and (style_ref or init_ref):
        print("BLOQUEADO (nada foi pago): pixen nao aceita style_image nem init_image")
        return {"ok": False, "bloqueado": "pixen_sem_referencia"}
    origens = {}
    body = {"description": M.ESTILO[fam] + (M.FRENTE_VILA if frontal else "") + desc, "image_size": {"width": w, "height": h}, "no_background": True, "view": view or "low top-down", "outline": M.OUTLINE,
            "shading": M.SHADING, "detail": M.DETAIL, "isometric": False}
    if superficie:
        # Uma textura plana não pode herdar o prompt de objeto 3/4.
        if frontal or fam != "objeto" or motor != "pixflux":
            raise ValueError("Superfície opaca requer PixFlux sem mobiliário")
        body["description"] = "Seamless pixel art material texture, full bleed, selective outline, crisp 1px details. " + desc
        body["no_background"] = False
    if os.environ.get("MANTER_FUNDO") == "1":
        body["no_background"] = False         # MM15: cenario retangular opaco (casca de interior): o recorte de fundo apagou piso e laterais chapados (F_teo_casca_f1, 1 credito perdido)
    if outline: body["outline"] = outline     # acabamento da familia (MM08-B): construcoes seguem a casa_d = contorno preto unico + sombreado/detalhe altos
    if shading: body["shading"] = shading
    if detail: body["detail"] = detail
    if negativo: body["negative_description"] = negativo
    if frontal:
        body["direction"] = "south"           # fachada voltada ao jogador (elevacao frontal; a visao de canto/isometrica e eliminatoria)
    if fam in ("retrato", "icone"):
        body.pop("view")                      # busto frontal: a camera 3/4 de cima nao se aplica ao retrato
    if motor == "bitforge":
        body["oblique_projection"] = bool(obliquo)
    if seed is not None:
        body["seed"] = seed
    if frontal:
        erros = M.validar_frente_vila(ep, body)
        if erros:
            print("BLOQUEADO (nada foi pago): " + " | ".join(erros))
            return {"ok": False, "bloqueado": "projecao_vila", "erros": erros}
    if motor == "pixen":
        # MM17: pixen aceita quadrados de 16 a 28 px (multiplos de 4): unico caminho para fauna/vegetacao pequena (pixflux tem minimo 32x32 e o sujeito ocupa o canvas todo).
        # Sem color_image/init_image/shading/isometric (schema CreateImagePixenRequest); a paleta so entra na verificacao pos-geracao.
        for k in ("shading", "isometric", "negative_description", "oblique_projection"):
            body.pop(k, None)
        if w != h or w % 4 or not (16 <= w <= 512):
            print(f"BLOQUEADO (nada foi pago): pixen exige quadrado multiplo de 4 entre 16 e 512 (abaixo de 32 largura == altura); recebido {w}x{h}")
            return {"ok": False, "bloqueado": "pixen_tamanho"}
    else:
        body["color_image"] = M.b64(M.paleta_png(fontes, f".pl_tmp/paleta/{rid}.png", contexto=contexto))
        origens["/color_image"] = fontes
    if style_ref:
        body["style_image"] = M.b64(style_ref); body["style_strength"] = style_strength; origens["/style_image"] = style_ref
    if init_ref:
        body["init_image"] = M.b64(init_ref); body["init_image_strength"] = init_strength; origens["/init_image"] = init_ref
    ok, r, e = pl.paid(f"{lot}_{rid}", lot, cat, M.custo(motor), ep, body, note=desc[:120], familia=fam, origens=origens, custo_chave=motor)
    if not ok:
        return {"ok": False, "dry_run": bool((r or {}).get("dry_run")), "resposta": r}
    imgs = pl.images_in(r, [])
    if not imgs:
        print("sem imagem na resposta"); return {"ok": False, "motivo": "sem_imagem"}
    import base64
    im = Image.open(io.BytesIO(base64.b64decode(imgs[0]))).convert("RGBA")
    bb = im.getbbox()
    if bb:
        im = im.crop(bb)
    hexes = M.paleta_familia(fontes, 64, contexto=contexto)

    def verifica(arqs):
        return {n: M.verificar_saida(Image.open(io.BytesIO(b)).convert("RGBA"), fam, hexes, None, None, None, M.PALETA_GUIA) for n, b in arqs.items()}
    buf = io.BytesIO(); im.save(buf, "PNG")
    res = publicar({f"{rid}.png": buf.getvalue()}, destino, verifica, e, f"PixelLab {ep} (metodo MM06/MM08)", e["id"], desc[:120], modo="arquivos")
    if res["ok"]:
        print("salvo", list(res["arquivos"].values()), im.size, "| NAO aprovado: comparar lado a lado no jogo e com Stardew (perspectiva 3/4 ortogonal) antes de integrar")
    return res


# ----------------------------------------------------------------------------------------------------------------------------- personagem
def _character_id(o, base=None, acc=None):
    acc = [] if acc is None else acc
    if isinstance(o, dict):
        for k, v in o.items():
            if k == "character_id" and isinstance(v, str) and len(v) == 36 and v != base:
                acc.append(v)
            _character_id(v, base, acc)
    elif isinstance(o, list):
        for v in o:
            _character_id(v, base, acc)
    return acc


DIRS8 = ("south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west")


def so_estado(arqs, state_name):
    """create-character-state devolve o zip da LINHAGEM (giros e animacoes da base). Fica so o que e do estado novo: <state_name>_rotations_<dir>.png -> Idle_rotations_<dir>.png.
    Sem isso o conjunto bom era reprovado por quadros da base e o que nao e do personagem era publicado como dele (MM07, Teo D: 8 giros certos + 233 arquivos da protagonista)."""
    pref = f"{state_name}_rotations_"
    novos = {f"Idle_rotations_{n[len(pref):]}": b for n, b in arqs.items() if n.startswith(pref) and n.endswith(".png")}
    faltam = [d for d in DIRS8 if f"Idle_rotations_{d}.png" not in novos]
    if faltam:
        raise SystemExit(f"estado '{state_name}': giros ausentes no zip {faltam}; nada publicado")
    return novos


def _cat_pers(lot, cid):
    """Categoria de orcamento do personagem/animacao: 'teo' (lotes que a tem), 'personagem' ou, no lote F, 'personagens' (MM12: mesmo orcamento, nada e realocado)."""
    cats = (pl.load_ledger()["lots"].get(lot) or {}).get("categories", {})
    if cid.startswith("teo") and "teo" in cats:
        return "teo"
    if "personagem" in cats:
        return "personagem"
    if "personagens" in cats:
        return "personagens"
    return "teo" if cid.startswith("teo") else "personagem"


def personagem(modo, rid, args, lot="B"):
    """modo 'ref' (args: png_sul, descricao, [seed]), 'state' (base, edicao, [nome]) ou 'scratch' (descricao, [seed]). Baixa o zip, verifica CADA imagem e publica tudo-ou-nada."""
    cat = _cat_pers(lot, rid)
    base_cid = None
    origens = {}
    if modo == "ref":
        ref, desc = args[0], args[1]
        seed = int(args[2]) if len(args) > 2 else 7
        body = {"description": M.ESTILO["personagem"] + desc, "reference_image": M.b64(ref), "view": "low top-down", "template_id": "mannequin", "n_directions": 8, "seed": seed,
                "no_background": True}
        origens["/reference_image"] = ref
        ok, r, e = pl.paid(f"{lot}_char_{rid}", lot, cat, M.custo("personagem_ref32"), "/create-character-v3", body, note=desc[:120], origens=origens)
    elif modo == "state":
        base, edit = args[0], args[1]
        base_cid = json.loads((pl.ROOT / dir_personagem(base) / "character.json").read_text())["character_id"]
        body = {"character_id": base_cid, "edit_description": edit, "state_name": (args[2] if len(args) > 2 else rid)[:100], "no_background": True,
                "target_palette": M.target_palette()}   # a API recusa (422) target_palette.colors + use_color_palette_from_reference juntos (MM07)
        ok, r, e = pl.paid(f"{lot}_char_{rid}", lot, cat, M.custo("estado_personagem"), "/create-character-state", body, note=edit[:120], custo_chave="estado_personagem")
    elif modo == "scratch":
        desc = args[0]
        seed = int(args[1]) if len(args) > 1 else 7
        body = {"description": M.ESTILO["personagem"] + desc, "image_size": {"width": M.CANVAS_PERSONAGEM, "height": M.CANVAS_PERSONAGEM}, "view": "low top-down",
                "template_id": "mannequin", "outline": M.OUTLINE, "detail": M.DETAIL, "n_directions": 8, "seed": seed, "no_background": True}
        ok, r, e = pl.paid(f"{lot}_char_{rid}", lot, cat, M.custo("personagem_zero32"), "/create-character-v3", body, note=desc[:120])
    else:
        raise SystemExit("modo invalido")
    ids = _character_id(r, base_cid)
    cid = ids[0] if ids else None
    print("ok", ok, "character_id", cid)
    if not (ok and cid):
        return {"ok": False, "dry_run": bool((r or {}).get("dry_run"))}
    z = zipfile.ZipFile(io.BytesIO(pl.get_bytes(f"/characters/{cid}/zip")))
    arqs = {n.replace("/", "_"): z.read(n) for n in z.namelist() if n.endswith(".png")}
    if modo == "state":
        arqs = so_estado(arqs, (args[2] if len(args) > 2 else rid)[:100])   # o zip traz a linhagem da base (giros + 28 animacoes da protagonista): nao e do estado novo
    arqs["character.json"] = json.dumps({"character_id": cid, "ledger": e["id"], "metodo": modo}).encode()
    return _publicar_personagem(arqs, rid, lot, e, cid, modo)


def _publicar_personagem(arqs, rid, lot, e, cid, modo):
    ref_h = M.perfil(Image.open(pl.ROOT / "godot/art/characters/fazendeira_b/Idle_rotations_south.png"))["altura"]
    hexes = M.paleta_familia() if modo == "state" else None

    def verifica(a):
        out = {}
        for n, b in a.items():
            if n.endswith(".png"):
                out[n] = M.verificar_saida(Image.open(io.BytesIO(b)).convert("RGBA"), "personagem", hexes, ref_h, None, None, M.PALETA_FORCADA)
        return out
    res = publicar(arqs, f"{CANDIDATOS}/{rid}", verifica, e, f"PixelLab {modo} character_id={cid}", f"{lot}_char_{rid}", f"{modo}")
    if res["ok"]:
        (pl.ROOT / "ledger/verificacao").mkdir(parents=True, exist_ok=True)
        (pl.ROOT / "ledger/verificacao" / f"{rid}.json").write_text(json.dumps({n: [] for n in arqs if n.endswith(".png")}, indent=1))
        print("verificador OK;", sorted(arqs))
    return res


def republicar_estado(rej_rel, state_name, rid, lot, ledger_id):
    """Republica, SEM PAGAR, o que ja foi gerado: pega o conjunto reprovado so por sobras da base (art_rejeitados/<...>), filtra o estado novo (so_estado) e
    passa pelo MESMO verificador tudo-ou-nada. Os quadros ja pagos continuam registrados como 'rejeitado' (historico); os novos entram como 'candidato' se passarem."""
    pasta = pl.ROOT / rej_rel
    cid = json.loads((pasta / "character.json").read_text())["character_id"]
    arqs = {n: (pasta / n).read_bytes() for n in os.listdir(pasta) if n.endswith(".png")}
    arqs = so_estado(arqs, state_name)
    arqs["character.json"] = json.dumps({"character_id": cid, "ledger": ledger_id, "metodo": "state", "origem": rej_rel}).encode()
    e = next(x for x in pl.load_ledger()["entries"] if x["id"] == ledger_id)
    return _publicar_personagem(arqs, rid, lot, e, cid, "state")


def unir_animacao(cid, acao):
    """Une pastas anim_<acao>__<ledger> (direcoes geradas depois; a publicacao nunca sobrescreve) em anim_<acao> do personagem (jogo ou art_candidatos). Recusa colisao de nomes.
    Manifesto reescrito (id/file) com o arquivo ja no destino. Devolve {ok, movidos}."""
    rel = dir_personagem(cid)
    base, idp = pl.ROOT / rel, _rel_art(rel)
    alvo = base / f"anim_{acao}"
    extras = sorted(d for d in base.glob(f"anim_{acao}__*") if d.is_dir())
    if not alvo.exists() or not extras:
        return {"ok": False, "motivo": "nada a unir"}
    plano = []
    for d in extras:
        for f in sorted(d.glob("*.png")):
            if (alvo / f.name).exists() or any(f.name == q[1].name for q in plano):
                return {"ok": False, "motivo": f"colisao de nome {f.name}: nada foi movido"}
            plano.append((f, alvo / f.name, d))
    man_p = pl.MANIFEST
    m = json.loads(man_p.read_text())
    for f, dst, d in plano:
        velho = f"{idp}/{d.name}/{f.stem}"
        novo = f"{idp}/anim_{acao}/{f.stem}"
        if velho in m["assets"]:
            a = m["assets"].pop(velho)
            a["file"] = a["file"].replace(f"{rel}/{d.name}/", f"{rel}/anim_{acao}/", 1)
            m["assets"][novo] = a
    for f, dst, d in plano:
        os.replace(f, dst)
    for d in extras:
        for resto in d.glob("*"):
            if resto.is_file() and resto.suffix == ".import":
                resto.unlink()
        if not any(d.iterdir()):
            d.rmdir()
    man_p.write_text(json.dumps(m, indent=1, ensure_ascii=False) + "\n")
    return {"ok": True, "movidos": len(plano)}


def mover_ativo(origem_rel, destino_rel, status=None, nota=None):
    """Move UM arquivo de arte (relativo a raiz) atualizando o manifesto (id e file). Nunca sobrescreve. Ex.: candidato -> godot/art/sprites; ativo reprovado -> art_rejeitados."""
    o, d = pl.ROOT / origem_rel, pl.ROOT / destino_rel
    if not o.exists():
        return {"ok": False, "motivo": f"{origem_rel} nao existe"}
    if d.exists():
        return {"ok": False, "motivo": f"{destino_rel} ja existe (nada sobrescrito)"}
    man_p = pl.MANIFEST
    m = json.loads(man_p.read_text())
    k_o, k_d = _rel_art(origem_rel).removesuffix(".png"), _rel_art(destino_rel).removesuffix(".png")
    d.parent.mkdir(parents=True, exist_ok=True)
    os.replace(o, d)
    if k_o in m["assets"]:
        a = dict(m["assets"].pop(k_o), file=destino_rel)
        if status:
            a["status"] = status
        if nota:
            a["note"] = (a.get("note", "") + " | " + nota)[:900]
        m["assets"][k_d] = a
    man_p.write_text(json.dumps(m, indent=1, ensure_ascii=False) + "\n")
    return {"ok": True, "id": k_d}


def aposentar_personagem(cid, destino_rel, motivo):
    """Move godot/art/characters/<cid> para art_rejeitados/<destino_rel> (preservado, fora do jogo/APK) e marca o manifesto como rejeitado. Nunca apaga. Devolve {ok, movidos}."""
    orig, dest = pl.ROOT / "godot/art/characters" / cid, pl.ROOT / "art_rejeitados" / destino_rel
    if not orig.exists():
        return {"ok": False, "motivo": f"godot/art/characters/{cid} nao existe"}
    if dest.exists():
        return {"ok": False, "motivo": f"art_rejeitados/{destino_rel} ja existe (nada sobrescrito)"}
    man_p = pl.MANIFEST
    m = json.loads(man_p.read_text()); novo, n = {}, 0
    for k, a in m["assets"].items():
        if k.startswith(f"characters/{cid}/"):
            k = f"rejeitados/{destino_rel}/" + k[len(f"characters/{cid}/"):]
            a = dict(a, file=a["file"].replace(f"godot/art/characters/{cid}/", f"art_rejeitados/{destino_rel}/", 1), status="rejeitado",
                     note=(a.get("note", "") + " | APOSENTADO: " + motivo)[:900])
            n += 1
        novo[k] = a
    dest.parent.mkdir(parents=True, exist_ok=True)
    os.replace(orig, dest)
    for imp in dest.rglob("*.import"):
        imp.unlink()
    m["assets"] = novo
    man_p.write_text(json.dumps(m, indent=1, ensure_ascii=False) + "\n")
    return {"ok": True, "movidos": n}


def promover(cid, como=None):
    """Move art_candidatos/<cid> para godot/art/characters/<cid> SE idle(8 direcoes)+caminhada existem e os verificadores (check_art, check_escala, check_personagens) passam;
    senao desfaz tudo. O manifesto e reescrito atomicamente. Nao paga nada. Devolve {ok, motivo}."""
    import subprocess, sys
    orig, dest = pl.ROOT / CANDIDATOS / cid, pl.ROOT / "godot/art/characters" / (como or cid)
    if not orig.exists():
        return {"ok": False, "motivo": f"{CANDIDATOS}/{cid} nao existe"}
    if dest.exists():
        return {"ok": False, "motivo": f"godot/art/characters/{cid} ja existe (nada sobrescrito)"}
    if len(list(orig.glob("Idle_rotations_*.png"))) < 8 or not any(orig.glob("anim_walk*/*.png")):
        return {"ok": False, "motivo": "personagem incompleto: exige 8 giros parado e caminhada (nao entra no jogo nem no APK sem isso)"}
    man_p = pl.MANIFEST
    antes = man_p.read_text()
    m = json.loads(antes)
    m["assets"], n = reescrever_manifesto(m["assets"], cid, como)
    os.replace(orig, dest)
    man_p.write_text(json.dumps(m, indent=1, ensure_ascii=False) + "\n")
    falhas = []
    for c in ("check_art.py", "check_escala.py", "check_personagens.py"):
        r = subprocess.run([sys.executable, str(pl.ROOT / "tools" / c)], capture_output=True, text=True, cwd=pl.ROOT)
        if r.returncode != 0:
            falhas.append(c + ": " + " | ".join(x for x in r.stdout.splitlines() if x.startswith("DEFEITO"))[:300])
    if falhas:
        os.replace(dest, orig)
        man_p.write_text(antes)
        return {"ok": False, "motivo": "reprovado pelos verificadores; desfeito: " + "; ".join(falhas)}
    return {"ok": True, "movidos": n}
