# Origem dos 9 créditos de CONC_001

Em 15/12/2026 o ensaio local da fazenda consumiu **9 créditos**, de 455,6 a 446,6. A produção já contabilizou esse valor uma vez em [CONC_001](../pixellab_ledger.json). O arquivo aqui permite conferir os nove pedidos síncronos PixelLab PixFlux que explicam o lançamento. O custo adicional da recuperação é zero. Estes saldos são históricos.

A árvore do ensaio partiu de `1e88eb3f`. Ao comparar com `350d81b9`, os primeiros 849 registros dos dois históricos eram idênticos, até `H3_oficio_pesqueiro_seixos`. Os nove pedidos abaixo seguiram em sequência, sem lacunas de saldo. O último terminou com o mesmo saldo da conciliação de 19h43 UTC e do início de `H3_galinheiro_producao_a`. A soma já está no livro central. **Não acrescentar estes nove registros a ele nem repetir os pedidos.**

| Criação UTC | ID do recibo local | PNG do ensaio | Custo | Saldo após |
|---|---|---|---:|---:|
| 19:29:41 | [H3_oficio_rocal_cumeeira:sync](recibos/H3_oficio_rocal_cumeeira.json) | [cumeeira](png/oficio_rocal_cumeeira.png) | 1 | 454,6 |
| 19:30:00 | [H3_oficio_rocal_aveia:sync](recibos/H3_oficio_rocal_aveia.json) | [aveia](png/oficio_rocal_aveia.png) | 1 | 453,6 |
| 19:30:25 | [H3_oficio_rocal_peneira:sync](recibos/H3_oficio_rocal_peneira.json) | [peneira](png/oficio_rocal_peneira.png) | 1 | 452,6 |
| 19:31:12 | [H3_oficio_rocal_cuidado:sync](recibos/H3_oficio_rocal_cuidado.json) | [cuidado](png/oficio_rocal_cuidado.png) | 1 | 451,6 |
| 19:32:42 | [H3_oficio_rocal_granja:sync](recibos/H3_oficio_rocal_granja.json) | [granja](png/oficio_rocal_granja.png) | 1 | 450,6 |
| 19:33:04 | [H3_oficio_rocal_lavagem:sync](recibos/H3_oficio_rocal_lavagem.json) | [lavagem](png/oficio_rocal_lavagem.png) | 1 | 449,6 |
| 19:33:30 | [H3_oficio_rocal_colonos:sync](recibos/H3_oficio_rocal_colonos.json) | [colonos](png/oficio_rocal_colonos.png) | 1 | 448,6 |
| 19:33:53 | [H3_oficio_rocal_canteiros:sync](recibos/H3_oficio_rocal_canteiros.json) | [canteiros](png/oficio_rocal_canteiros.png) | 1 | 447,6 |
| 19:34:21 | [H3_oficio_rocal_poente:sync](recibos/H3_oficio_rocal_poente.json) | [poente](png/oficio_rocal_poente.png) | 1 | 446,6 |

Os recibos preservam os PNGs completos em base64. A pasta `png` preserva os arquivos locais sem a margem transparente. O [inventário](inventario.json) registra usos planejados, dimensões, lançamentos locais e hashes SHA-256 das requisições, respostas, originais e recortes. O sufixo `:sync` identifica a resposta síncrona no cliente do projeto.

As nove imagens ficam fora de `godot/`. Nenhuma foi integrada à M05 por esta conciliação. A cumeeira foi um ensaio sobre a fachada antiga, a aveia não serviu como palha de piso e a proposta `poente` ficou arquivada para comparação. O histórico de produção do galinheiro continua separado.

Para conferir offline com Python e Pillow, execute `python3 -B ledger/ensaio_rocal/verificar.py`. O verificador compara saldos, ordem temporal, custos, IDs e hashes, rejeita duplicação no livro central e confere cada pixel do recorte com o original do recibo.
