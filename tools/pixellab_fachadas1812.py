"""Um pedido por fachada. Padrão offline, sem débitos. Escopo restrito a esta revisão."""
import argparse
import base64
import hashlib
import io
import os
from pathlib import Path

from PIL import Image

import pixellab_ilha1712 as ilha
import pl
import pl_metodo as metodo
from pixellab_saldo import consultar

TETO = 17.6
DESTINO = Path('art_candidatos/fachadas1812')
PECAS = {
    'padaria': (120, 96, 181201, "Design a NEW asymmetrical Malagasy village bread bakery in classic farm RPG pixel art. "
        "Warm butter yellow plaster with walnut timber framing, broad RED TERRACOTTA pitched roof with neat overlapping "
        "rows of clay tiles, dark burgundy individual shadows and projecting wooden rafters. Masonry oven chimney far LEFT "
        "over a low rounded attached brick oven wing. Tall arched walnut entrance door at ground level centered THREE QUARTERS "
        "across from LEFT, 20 pixels wide 32 high. Deep inset shop window on LEFT half with golden loaves below a short "
        "teal linen awning. Detailed grey granite plinth. One complete isolated building filling canvas. Slightly elevated "
        "orthogonal RPG front view, level horizontal base and eaves. No side wall, yard or smoke."),
    'moinho': (96, 96, 181202, "A NEW tall, stout two-storey tropical highland grain milling workshop in classic farm RPG pixel art. "
        "Distinctive steep front-facing triangular gable over the main loft, dark weathered chestnut shingled roof with copper ridges, "
        "projecting beams. Exposed trusses and vertical golden oak planks around slatted loft vent, tiny open grain hoist hatch and pulley. "
        "Ground floor of warm pale rugged granite blocks shading to blue grey, narrow dark arched entrance with plank door "
        "at street level centered 58 percent across from LEFT, 20 pixels wide 32 high. On LEFT a low narrow covered flour chute. "
        "One complete isolated building filling canvas. Elevated orthogonal RPG front view, level base, no side wall. "
        "NO wheel, no water, no chimney, no scenery or yard."),
    'apiario': (96, 80, 181203, "Design a NEW tropical forest beekeeper's honey house, single storey in classic farm RPG pixel art. "
        "Broad low hipped moss JADE GREEN shingle roof with small sunlit lime ridges, deep emerald shadow, a short raised timber "
        "ridge ventilator. Open shaded veranda on LEFT with a wooden shelf of golden honey jars under a projecting awning. "
        "Amber carved plank siding with ivory accents, wooden posts, small hexagonal honeycomb window on RIGHT. "
        "One tall dark rectangular plank entrance door centered 58 percent across from LEFT, 20 pixels wide 32 high "
        "at ground level. Low stone plinth. Single isolated complete building filling canvas. Slightly elevated orthogonal "
        "RPG front view, level horizontal base and eaves, no side wall, no chimney, no stairs or ground."),
}


def preparar(nome):
    ilha.PIECES[nome] = PECAS[nome]
    cat, familia, corpo, origens = ilha.montar(nome)
    sid = f'{nome}_1812'
    ident = 'H4_' + sid
    destino = DESTINO / (sid + '.png')
    entradas = pl.load_ledger()['entries']
    comprometido = sum(float(e.get('actual') or 0) for e in entradas if e['id'].endswith('_1812'))
    limite = metodo.custo('proflash_create')
    if any(e['status'] in ('submitted', 'reserved') for e in entradas) or comprometido + limite > TETO:
        raise SystemExit('Pedido pendente ou teto da revisão atingido')
    if (pl.ROOT / destino).exists() or any(e['id'] == ident for e in entradas):
        raise SystemExit('ID ou arquivo já presente. Consultar recibo, sem reenviar.')
    rota = metodo.CUSTOS['proflash_create']['endpoint']

    def enviar(ativo):
        os.environ['PL_GO'] = '1' if ativo else '0'
        return pl.paid(ident, 'H4', cat, limite, rota, corpo, note=corpo['description'][:160],
                       familia=familia, origens=origens, custo_chave='proflash_create')

    if not enviar(False)[1].get('dry_run'):
        raise SystemExit('Pré-validação recusada')
    print(ident, 'validado sem débito', corpo['image_size'], 'teto por chamada', limite, flush=True)
    return enviar, destino, rota, corpo


def produzir(nome, executar):
    enviar, destino, rota, corpo = preparar(nome)
    if not executar:
        return
    codigo, msg = consultar()
    print(msg, flush=True)
    w, h = PECAS[nome][:2]
    st, cotacao = pl.call('GET', f'/pro-flash/cost?operation=create&width={w}&height={h}')
    if codigo or st != 200 or cotacao.get('total') != (6 if w > 96 else 5):
        raise SystemExit('Verificar saldo, fila e cotação')
    ok, res, e = enviar(True)
    if not ok:
        raise SystemExit('Reconciliar pelo ID, sem repetir')
    dados = base64.b64decode(pl.images_in(res, [])[0])
    (pl.ROOT / destino).parent.mkdir(exist_ok=True, parents=True)
    with (pl.ROOT / destino).open('xb') as arquivo:
        arquivo.write(dados)
    pl.register('fachadas1812/original/' + destino.stem, destino.as_posix(), e, 'PixelLab ' + rota, corpo['description'])
    print(e['id'], e['job_id'], e['actual'], e['balance_after'], hashlib.sha256(dados).hexdigest(),
          Image.open(io.BytesIO(dados)).convert('RGBA').getbbox(), flush=True)
    codigo, msg = consultar()
    print(msg)
    if codigo or e['actual'] != cotacao['total']:
        raise SystemExit('Divergência. Interromper os gastos desta rodada.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('peca', choices=PECAS)
    parser.add_argument('--executar', action='store_true')
    opt = parser.parse_args()
    pl.TOKEN_ENV = 'PIXELLAB_HTTP_TOKEN'
    produzir(opt.peca, opt.executar)
