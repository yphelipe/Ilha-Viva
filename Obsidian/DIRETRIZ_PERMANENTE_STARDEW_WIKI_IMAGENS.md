# Diretriz permanente | Stardew Valley Wiki (imagens) + 83 referências

**Decisão de Yan, válida desde a M04 e para todas as missões seguintes.** Registrada em 16/12/2026 em `AGENTS.md`, `CLAUDE.md`, no diário de bordo e neste documento.

## A regra

1. A **Stardew Valley Wiki, índice de imagens** <https://stardewvalleywiki.com/Category:Images> passa a valer junto das **83 referências** (`Obsidian/MM40B_83_REFERENCIAS.md`, `Obsidian/REGUA_VISUAL_83.md`). As duas fontes orientam; nenhuma é fonte de arte.
2. Usar o índice e os artigos por tema para **identificar lacunas do nosso roteiro** e orientar **criações originais** em: construções, interiores, relevo, água, vegetação, estações, cultivos, animais, pesca, personagens, animações, itens, interface, economia e progressão.
3. **Em cada missão**, consultar a referência pertinente e registrar no diário e no relatório, nesta ordem:
   - o **link realmente consultado** (a página aberta, não a categoria genérica);
   - o **princípio observado**;
   - a **solução própria da ilha**;
   - **como validou** (teste, captura, medição).
4. **Madagascar e arte própria.** Preservar a identidade da ilha fictícia (ver `AGENTS.md`, continuidade de produção) e a arte **100% PixelLab**. **Nenhum recurso da Wiki é importado**: nem imagem, nem recorte, nem paleta por pixel, nem envio ao gerador (continuam valendo as `PASTAS_PROIBIDAS`). A Wiki é lida como texto e como taxonomia.
5. **Se faltar acesso** (página fora do ar, bloqueio de rede, imagem não legível), registrar a limitação no diário e no relatório; não afirmar comparação que não foi feita.
6. Não substitui o Teste do Jogador (IV-21), o pente-fino nem a regra de que Yan aprova a arte e Jarbas audita.

### Modelo do registro por missão

```
Referência: <URL consultada> (data)
Princípio observado: ...
Solução própria da ilha: ...
Validação: <teste / captura / medição> (simulação ≠ aparelho físico)
Limitação de acesso: <nenhuma | qual>
```

## Fontes consultadas em 16/12/2026

Leitura **somente de texto** das listagens (nenhuma imagem baixada ou importada). A Wiki indica última edição das três páginas em 13/05/2022.

| Página | Resultado | O que se leu |
|---|---|---|
| <https://stardewvalleywiki.com/Category:Images> | HTTP 200 | 54 subcategorias temáticas (tabela abaixo) e 7 arquivos soltos de teste. A própria página diz que só deve conter subcategorias, para agrupar as imagens. |
| <https://stardewvalleywiki.com/Category:Building_images> | HTTP 200 | "Subcategorias e páginas relacionadas aos prédios da fazenda". 4 subcategorias (`Farm_building_images`, `Interior_images`, `Movie_Theater_images`, `Spa_images`) e 140 arquivos: um recurso por prédio, com nome próprio; variantes por idioma só mudam o sufixo. Interiores são uma categoria separada. |
| <https://stardewvalleywiki.com/Category:Pelican_Town_images> | HTTP 200 | 101 arquivos, lista plana, sem subcategorias: Pierre (loja), clínica, saloon, ferreiro, museu, casas numeradas, prefeitura etc. Cada edifício é uma peça individual; a praça e o centro comunitário não aparecem nessa lista. |

### Limitações registradas

- **Só as listagens**: os nomes dos arquivos e a taxonomia foram lidos. As **imagens individuais não foram abertas**; por isso **não há afirmação de comparação pixel a pixel, de proporção nem de apoio ao chão contra as imagens da Wiki**. A régua de escala, as proporções e a base no chão foram verificadas contra o nosso próprio acervo (casa_d, `regua_escala.json`, 83 referências locais) e em cena.
- Os **artigos por tema** (cultivos, pesca, animais etc.) ainda **não foram abertos**; serão consultados e citados missão a missão, como manda a regra.
- A Wiki não tem subcategoria de "Seasons" nem de "Characters" no índice: estações aparecem em `Festival_images`, `Weather_images`, `Crop_images`, `Tree_images`; personagens em `NPC_images`.

## Índice (54 subcategorias) → temas do Ilha Viva → missões

Estado do roteiro (`Obsidian/00_MISSOES.md`, M04 a M32). "Lacuna" = não localizada por busca textual no GDD, nas missões e em `godot/scripts`; **a confirmar na missão antes de construir**, para não duplicar trabalho existente.

| Tema do Ilha Viva | Categorias da Wiki | Missão(ões) | Situação / lacuna prioritária |
|---|---|---|---|
| Construções | `Building_images`, `Farm_building_images`, `Pelican_Town_images`, `Location_images` | M02, M05 | Prédios da vila com fachada PixelLab própria; **base no chão** (Teo e Bento revistos na M04, abaixo). Falta conferir o mesmo critério (base, proporção, acesso) nas demais fachadas (padaria, sobrado, ruína). |
| Interiores | `Interior_images`, `Furniture_images`, `Wallpaper_images`, `Flooring_images` | M05, M12 | Interiores separados já existem. **Lacuna:** revestimento de parede e piso como escolha do jogador (papel de parede/piso) não localizado. |
| Relevo, água, vegetação | `Location_images`, `Tree_images`, `Foraging_images`, `Rock_images`, `Resource_images` | M06 | Em curso (MM16-4). **Lacuna:** coleta sazonal por habitat e rochas por região, conferir na M06/M15. |
| Estações, clima, luz | `Weather_images`, `Festival_images`, `Crop_images`, `Tree_images` | M07, M24 | Clima e luz existem. **Lacuna:** variação visual das árvores e do solo por estação e festival de estação (M24) a confirmar. |
| Cultivos e solo | `Crop_images`, `Hay_images`, `Ingredient_images`, `Rarecrow_images` | M09 | Cultivos e solo existem. **Lacunas:** espantalho/proteção da lavoura contra aves e feno/silagem não localizados. |
| Animais | `Animal_images`, `Animal_product_images`, `Hay_images` | M10, M11 | Compra, criação e diversidade planejadas. **Lacuna:** feno e forragem como estoque (apenas 1 arquivo de código cita) a confirmar. Sem combate; manejo não violento. |
| Pesca | `Fishing_images`, `Craftable_item_images` | M15 | Pesca existe (lagoa, nassa). **Lacuna:** armadilha de pesca como item fabricado e diário de pesca a confirmar. |
| Coleta e exploração | `Foraging_images`, `Artifact_images`, `Fossil_images`, `Mineral_images`, `Meteorite_images` | M15 | **Lacuna:** achados, artefatos e doação ao acervo do povoado quase ausentes (1 citação no GDD). Versão própria, sem mineração violenta. |
| Personagens | `NPC_images`, `Clothing_images` | M17, M22 | Elenco e rotinas em M17; vestuário/personalização já existe. |
| Animações | `Animations` | M14, M19 | Ferramentas e cenas em andamento. Conferir ciclos de ação por ferramenta e estado. |
| Itens e fabricação | `Craftable_item_images`, `Artisan_good_images`, `Recipe_images`, `Special_item_images` | M12, M14 | Receitas e beneficiamento existem. **Lacuna:** catálogo de itens fabricáveis e bens artesanais por ofício a revisar contra a taxonomia. |
| Interface | `Menu_images`, `Mobile_images`, `Letter_images`, `Quest_images`, `Skill_images`, `Buff_images` | M08, M26 | **Mobile** é categoria própria na Wiki: usar como pergunta de revisão para o toque. **Lacunas:** habilidades com nível visível e efeitos temporários (buff) a confirmar (1 citação de código). |
| Economia e progressão | `Skill_images`, `Quest_item_images`, `Achievement_images`, `Special_item_images` | M16, M20, M21 | **Lacuna:** conquistas e missões de quadro existem de forma parcial; revisar na M16/M20. |
| Eventos e minijogos | `Festival_images`, `Mini-games_images` | M24 | **Lacuna:** festivais e minijogos do calendário, a construir na M24 com versão própria. |
| Fora de escopo | `Monster_images`, `Monster_loot_images`, `Weapon_images`, `Multiplayer_images`, `Modding_images`, `Yoba_images`, `Non-English_images` | n/a | Sem combate do jogador, offline, sem multijogador: não orientam o roteiro. |

## Aplicação já feita | revisão do Teo e do Bento (M04, adendo 2)

Referências consultadas: <https://stardewvalleywiki.com/Category:Building_images> e <https://stardewvalleywiki.com/Category:Pelican_Town_images>.

- **Princípio observado:** na Wiki cada edifício do povoado e da fazenda é uma **peça individual, nomeada, com interior em categoria própria**; o povoado é um conjunto de prédios de uso distinto (loja, clínica, saloon, ferreiro, casas). Isso é coerente com a nossa regra de **cada construção única** e de interior separado. Limitação: sem abrir as imagens, **não foi observada a base no chão nem a proporção** diretamente na Wiki.
- **Solução própria da ilha:**
  - **Casa do Teo** (lagoa, telhado azul, porta turquesa): as palafitas, o vão sob a casa, a plataforma e a escada elevada estavam **na própria arte** (`fachada_casa_teo_p21.png`, linhas 78 a 94 e corrimão sobre a parede esquerda) e numa **camada separada** (estrado e saia de terra em `quadra_vila.gd`). Derivada assentada `fachada_casa_teo_p21_chao.png` (108×76) por recorte da base e remoção do corrimão repetindo pixels da própria parede (`tools/assentar_casa_teo.py`, sem pixel novo, origem PixelLab, custo 0, "candidato", aceite de Yan pendente). Telhado, fachada, porta e janelas idênticos ao aprovado. Estrado e saia de terra do Teo removidos; terreiro de serviço reduzido ao capacho diante da soleira; sombra de contato curta (ry 4 → 2,5); cesto e vaso pousados no chão; rede de arrasto reposicionada; luz das janelas ajustada ao novo tamanho. Pegada: fileira superior removida, exceto a célula da chaminé (6 px do último pixel; mantém o envelope 7×7 da planta piloto contínua).
  - **Oficina do Bento** (telhado vermelho, portas azuis): a pilha de toras sobre a frente esquerda, junto à bancada, era a camada solta `reserva` (sem colisão). Virou o objeto condicional `v21_reserva_lenha` na **lateral oeste livre do lote**, coluna 62 da linha 17, colado ao flanco, sem empilhar sobre outras toras, sem cobrir a fachada e sem pisar nos corredores das colunas 61 e 63. Existe só enquanto a ampliação do galinheiro não foi entregue (mesma regra de antes): **visual e colisão somem juntos, sem parede fantasma**. A bancada (`tornos`) fica livre; a função da reserva foi mantida.
- **Como validou:**
  - Captura real da vila, **mesmo enquadramento antes e depois**, meio-dia (12:00) e noite (21:00), **ambos os protagonistas**, **com a interface móvel visível** (joystick, botões A/B, barra de ferramentas, HUD): as bases das duas construções ficam acima da barra, sem cobertura. `Obsidian/producao/lote21/m04/visual_teo_oficina/{antes,depois,pranchas}/`.
  - Base no chão: soleira do Teo no nível do caminho; porta e gatilho na linha-base; pés do jogador comprovados por `auditar_apoio_m04.gd`.
  - Bloqueios invisíveis: `tools/auditar_bloqueios_m04.gd` (Teo, uma célula a 6 px; folga máxima 16 px).
  - Testes: layout, composição da vila (4267), circulação da vila (210, incluindo as colunas 61 e 63), portais (156), portas com moradores (543), liberação da saída (447), peças do lote 20 (393), colisões, fluxo de controles, soleiras e MM12-ID. Tudo em **simulação**, não em aparelho físico.
  - Limitações: sem acesso às imagens da Wiki para comparar base e proporção; aceite artístico de Yan pendente.

## Como a regra entra no trabalho

- `AGENTS.md` e `CLAUDE.md` (lidos na retomada) apontam para este documento.
- O mapa de lacunas acima **não cria missões novas**: cada lacuna fica anotada na missão existente (coluna "Missão(ões)") e é confirmada por busca no código no início dela, para não duplicar.
- Atualizar a tabela de situação quando uma missão fechar uma lacuna.
