"""Ilha 1712, pedidos individuais. Sem --executar só valida, sem rede ou geração."""
import argparse
import base64
import hashlib
import io
import os
from pathlib import Path

from PIL import Image

import pl
import pl_metodo as metodo
from pixellab_saldo import consultar

CASA = 'godot/art/sprites/casa_d.png'
HASH = '23f62bef9149feab3b053170e0604a9eb7bb93e7b6ab1c313caa85963ef36074'
DESTINO = 'art_candidatos/ilha1712'
PIECES = {
    "mercearia": (120,96,171201, "A NEW village produce shop. Match the reference farmhouse pixel art technique, crisp single pixel dark outlines, "
        "upper left golden light, cool shadows, tiny warm timber highlights. Frontal elevated view. Straight level horizontal eaves and foundation. "
        "Weathered sea-green overlapping clay shingles, broad hipped roof with a narrow peaked dormer to the left, deep rafters. "
        "Warm ivory stucco panels framed by thick honey timber, low grey stone footing. Tall carved entrance door at ground level centered 70 percent across from left. "
        "Over the wide LEFT shop window an ochre and linen striped canvas awning shading colorful crates of island fruit and a bronze weighing scale. "
        "Small hanging wooden scales sign. One complete standalone building. No side wall, no text, no yard or people."),
    "venda_verde": (124,96,171202, "Design a NEW asymmetrical tropical village market hall in classic farm RPG pixel art. "
        "Broad rich JADE GREEN glazed tiled roof with deep emerald shadows, saturated leafy green #408A43 in overlapping stepped rows with sunlit lime ridges. "
        "Tall steep triangular cross-gable crowning the RIGHT entrance with a tiny round attic vent, lower lean-to over the left extension. NO chimney. "
        "Sunlit creamy plaster, honey wood framing, low granite foundation. Tall dark carved door at ground level centered at THREE QUARTERS of facade width. "
        "Left two thirds have a striped ochre and cream canvas awning over a full fruit shop display window with a weighing scale. "
        "Fill canvas. Orthogonal elevated front view. Straight level eaves, no side wall. Same crisp dark pixel outlines, fine details, "
        "shading from top left as style reference. Single complete building without ground, text, smoke or people."),
    "arco_praca": (80,56,171203,"A short broad horizontal village footbridge spanning LEFT to RIGHT over a stream. "
        "Elevated frontal RPG view, see the flat WALKABLE cobblestone deck at top covering two thirds of canvas, flush level ends. "
        "Thin low edging. One visible arch of warm granite voussoirs on front face beneath paving. Moss between blocks and a single tuft of grass. "
        "No rail, river, water, land or scenery. Single isolated bridge, fill width."),
    "poco_praca": (32,40,171204,"One low village well, frontal view from slightly above. Circular grey stone rim around dark hollow. "
        "Two uprights and a spindle with brown rope. Small pitched red terracotta tile canopy with lit rows over dark beams. No bucket or ground."),
    "portal_lagoa": (56,48,171205,"One freestanding farm entrance arch seen frontally from slightly above. Two sturdy upright timber posts with chipped tops "
        "at far left and right. A single overhead beam with two green vines trailing down the sides. "
        "Keep ENTIRE central passage empty and transparent BELOW the top beam. No fence, door, floor or terrain."),
    "calha_nascente": (48,24,171206,"A single long open horizontal wooden water flume pouring a thin sheet of fresh turquoise water out the RIGHT end. "
        "Left support stone and one small green fern. Pale wooden slats. Elevated front RPG view. Isolated, no wheel, house, ground or background."),
    "baoba_duplo": (80,96,171207,"One enormous Madagascar baobab tree. Very swollen pale cinnamon ivory trunk splitting into TWO stout rising pillars, "
        "dramatic buttress roots around base. Flat asymmetrical wide crown in several layered green tufts above crooked outstretched branches. "
        "Rugged bark, small warm highlights. Isolated full tree from slightly above. No terrain, building or fruit."),
    "escarpa": (96,56,171208,"Single horizontal wall of warm grey fractured granite on a tropical mountain. Elevated frontal view. Wide cap of uneven mossy stone, "
        "off-center vertical fractures in the rock face, two grasses growing out of cracks. Complete cliff, fill width. No cave, house, sky or landscape."),
    "gruta": (64,48,171209,"A steep fractured warm grey granite cliff face, a low shadowy grotto recess in the central lower edge behind mossy fallen rocks. "
        "Small mountain fern on left ledge. Elevated front view. Fill width. No buildings, ground or equipment."),
    "cachoeira": (64,80,171210,"One vertical waterfall between mossy granite crags. Front view from slightly above. Pale turquoise mountain spring pouring down two "
        "offset shelves of dark warm grey rock in ribbons of white foam. Froth along the bottom edge. Single isolated asset. No landscape, house, pond or ground."),
    "cerca_vale": (48,24,171211,"One low rustic timber pasture fence. Long straight horizontal double rails, three irregular wooden posts and a small tuft of "
        "golden grass at the left foot. Front elevated view, level feet, full width. No buildings, animals or ground."),
    "raiz_mangue": (32,24,171212,"One cluster of arching red mangrove prop roots spreading into a fan of thin pointed rust-brown aerial roots, "
        "with gaps of air between roots, dark wet bark at tips. Isolated. No canopy, foliage, ground or water."),
    "passadico": (32,40,171213,"One single square boardwalk platform from above with uneven gently bowed horizontal weathered teak slats. "
        "Walkable deck over full width and upper 80 percent, two short support stilts along bottom 20 percent. Frontal orthogonal RPG view. No background, rails, water or ground."),
    "farol": (48,80,171214,"Single tapered ivory stone coastal lighthouse. Tall conical tower with narrow windows, a weathered plank door at bottom center, "
        "a single red belt high up, round balcony with dark rail and golden lantern room under small red domed roof. Slightly elevated frontal view. "
        "Visible warm sunlit stonework. No scenery, sea, ground, rocks or attached cottage."),
    "frente_pier": (48,64,171215,"One pier end seen from above. Perfect square deck of straight horizontal weathered honey planks from top edge through 75 percent of height, "
        "full width. Front edge has two barnacle encrusted vertical pilings extending down to bottom edge. A few cork floats on front face. "
        "Orthogonal elevated front RPG view. No rails, water, shore, background or boat."),
    "ponte_alta": (80,36,171216,"One broad little horizontal bridge spanning LEFT to RIGHT over a mountain spring. Directly above with a slight southern tilt. "
        "Deck of straight weathered honey timber planks runs across entire width. Thin rope at upper edge, short support posts and dark shadow below lower edge. "
        "Low stone abutments at the two ends. No landscape, sides, river, grass or buildings."),
    "torre_parede": (128,48,171217,"Flat frontal horizontal strip of lighthouse INTERIOR wall. Limewashed warm cream masonry over cool granite skirting, "
        "thick wooden crown beam, framed by two dark posts. Two small brass round portholes of blue glass facing the sea in the wall far apart. "
        "Straight horizontal plinth. Fill the entire rectangle edge to edge. Wall only. No roof, floor, room, furniture or scenery."),
    "torre_piso": (64,64,171218,"Seamless edge to edge flat texture of a maritime lighthouse FLOOR ONLY. Directly overhead view. Weathered quiet storm-blue and "
        "muted teal planks. Thin staggered horizontal joints with light grain, low contrast. Uniform diffuse lighting. "
        "Every pixel covered, no border, no object, no furniture, no building, no sky or ground."),
    "torre_lente": (48,40,171219,"Single antique lighthouse Fresnel lens. Large luminous amber glass cylinder of golden horizontal refractive rings in curved brass "
        "frame. Two slim dark uprights mounted on one sturdy round bronze pedestal. Front view slightly above. Isolated scientific instrument, no tower or building."),
    "torre_cartas": (36,28,171220,"One small front-facing navigator's desk. Open parchment nautical chart with one brass compass and a turquoise corner on the "
        "clearly visible tabletop. Dark walnut straight front edge and two stout legs, level feet. Elevated RPG front view. No ground, building, chairs or people."),
}


def montar(nome):
    w, h, seed, desc = PIECES[nome]
    if seed > 171202:
        desc += " Use the style reference only for pixel scale, crisp single pixel dark outline, upper-left light and cool shadows. No text or characters."
    corpo = dict(description=desc, image_size=dict(width=w, height=h), seed=seed, no_background=nome!="torre_piso")
    origens = {}
    if nome in PIECES:
        fonte = (pl.ROOT / CASA).read_bytes()
        if hashlib.sha256(fonte).hexdigest() != HASH:
            raise ValueError("Casa de referência divergente")
        casa = Image.open(io.BytesIO(fonte)).convert("RGBA")
        caixa = casa.crop(casa.getbbox())
        # O Pro Flash exige uma amostra nativa que caiba no destino.
        # Janela, beiral, telhas e sombra da ala esquerda da casa.
        cw, ch = min(w, caixa.width), min(h, caixa.height)
        topo = min(caixa.height - ch, 46 - ch // 2)
        caixa = caixa.crop((0, topo, cw, topo + ch))
        assert caixa.size[0] <= w and caixa.size[1] <= h
        dado = io.BytesIO()
        caixa.save(dado, format='PNG')
        corpo.update(style_image=dict(image=dict(type="base64", format="png", base64=base64.b64encode(dado.getvalue()).decode()),
                                     size=dict(width=caixa.width, height=caixa.height),
                                     usage_description="Finish, pixel scale, outlines, material highlights and shadows"),
                     style_options=dict(color_palette=True, outline=True, detail=True, shading=True))
        origens['/style_image/image'] = [CASA]
    if nome == "torre_piso":
        return "arquitetura","piso",corpo,origens
    if nome in {'raiz_mangue','escarpa','cachoeira','gruta','baoba_duplo'}:
        return 'vegetacao_terreno','vegetacao',corpo,origens
    if nome in {"calha_nascente","cerca_vale","torre_lente","torre_cartas"}:
        return 'objetos_ui','objeto',corpo,origens
    return 'arquitetura', 'construcao', corpo, origens


def produzir(nome, executar):
    cat, familia, corpo, origens = montar(nome)
    sid = f"{nome}_1712"
    ident = f"H4_{sid}"
    dest = Path(DESTINO, sid + '.png')
    entradas = pl.load_ledger()['entries']
    if (pl.ROOT / dest).exists() or any(x['id'] == ident for x in entradas):
        raise SystemExit("Original já solicitado. Consulte o manifesto e o ledger.")
    motor = 'proflash_create'
    rota = metodo.CUSTOS[motor]['endpoint']
    def enviar(ativo):
        os.environ["PL_GO"] = "1" if ativo else "0"
        return pl.paid(ident, "H4", cat, metodo.custo(motor), rota, corpo, note=corpo["description"][:160],
                       familia=familia, origens=origens, custo_chave=motor)
    if not enviar(False)[1].get("dry_run"):
        raise SystemExit("Pré-validação recusada")
    if not executar:
        return
    cod, msg = consultar()
    print(msg, flush=True)
    w, h = PIECES[nome][:2]
    st, cotacao = pl.call("GET", f"/pro-flash/cost?operation=create&width={w}&height={h}")
    if cod or st != 200 or cotacao.get('total') not in (5, 6):
        raise SystemExit("Conferir saldo, pendências e cotação")
    ok, res, e = enviar(True)
    if not ok:
        raise SystemExit("Reconciliar, sem repetir")
    dados = base64.b64decode(pl.images_in(res, [])[0])
    (pl.ROOT / dest).parent.mkdir(exist_ok=True, parents=True)
    with (pl.ROOT / dest).open('xb') as f:
        f.write(dados)
    pl.register('ilha1712/original/' + sid, dest.as_posix(), e, "PixelLab " + rota, corpo['description'])
    print(ident, e['job_id'], e['actual'], e['balance_after'], hashlib.sha256(dados).hexdigest(),
          Image.open(io.BytesIO(dados)).convert('RGBA').getbbox(), flush=True)
    if e['actual'] != cotacao['total'] or consultar()[0]:
        raise SystemExit("Conferir a liquidação antes de qualquer novo pedido")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('peca', choices=PIECES)
    parser.add_argument('--executar', action='store_true')
    opt = parser.parse_args()
    pl.TOKEN_ENV = 'PIXELLAB_HTTP_TOKEN'
    produzir(opt.peca, opt.executar)
