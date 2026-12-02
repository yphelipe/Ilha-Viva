# Planta da propriedade e level design | M15 (gate permanente, commit 4791740 incorporado)
Fonte de dados: `godot/design/layout_propriedade_m15.json` (versionado). Régua: 20,6 px/m, protagonista 36 px. Mapa piloto 1536 x 784 px (74,6 x 38 m).
**Princípio:** organizar o espaço antes de acrescentar conteúdo. Construções, canteiros e interiores NÃO mudam de lugar (saves, rotas dos moradores, células da simulação e interiores dependem delas); a correção é no entorno.
## Zonas funcionais (relações, não quadrículas)
| Zona | Retângulo (px) | Função | Vegetação / objetos |
|---|---|---|---|
| Quintal da casa | 660,200 – 930,460 | vida doméstica | gramado, lenha ao lado da casa, cisterna junto ao caminho da horta, lampiões |
| Pátio produtivo | 880,180 – 1180,440 | celeiro, depósito, galinheiro, carga | solo batido, capim ralo; caixote na porta do celeiro, ferramentas junto ao depósito, feno junto ao celeiro, poço |
| Horta | 800,470 – 1120,680 | cultivo cercado | nenhum enfeite; carrinho de mão no portão, balde e regador na entrada, espantalho entre os canteiros |
| Pomar | 1130,470 – 1330,620 | frutíferas em fileira, afastadas das trilhas | macieiras, capim ralo, flores nativas (clareira: árvores da mata removidas) |
| Pasto natural e clareira leste | 1180,220 – 1420,440 | pastagem, flores silvestres, fauna | capim alto, nogueira solitária, abrigo de pastagem (colisão por pegada), pedra grande (clareira) |
| Mata | resto do mapa | habitat denso, margem, trilhas de fauna | árvores, samambaias (só aqui), arbustos de baga e amoreiras, troncos caídos na borda |
## Destinos essenciais (teste de conectividade a partir da entrada)
Porta da casa, galinheiro, depósito, porta do celeiro, três canteiros, cisterna, pomar, pasto, abrigo de pastagem, poço e ponte. `layout_tests` varre uma grade de 6 px com os sólidos reais e as construções e exige acesso a todos, além de: zonas sem sobreposição indevida, canteiros na horta, construções em zona de serviço, respiro >= 200 px entre casa e celeiro, mata densa (>= 80 árvores) e nenhuma árvore dentro de clareira.
## Regras de vegetação por zona (`world_decor._zone_allows`)
Flores no pasto e no pomar (poucas no quintal), nunca na horta nem no pátio; arbustos só na mata (ou borda do pasto); samambaias só na mata; pedras na mata e na borda do pasto; capim ralo em tudo menos horta.
## Pendências registradas (nada afirmado como concluído)
- Sobreposição de 160 px2 entre o canto do galinheiro e o beiral da casa (arte original aprovada); tolerada e registrada no layout; afastar exige migração de save.
- Serviços de Tobias (oficina), Helena (comércio) e Clara (atendimento) pertencem ao povoado, não ao quintal: arte da oficina, do comércio, da casa vizinha e do estábulo existe na escala da régua, mas a região do povoado ainda não foi construída (planejada).
- Fragmentos de cerca remanescentes e segmentos soltos precisam de um passe de função (limite, proteção, manejo) numa migração de layout com migração de save.
- Revisão humana de beleza/harmonia e teste físico no S23 continuam pendentes.
