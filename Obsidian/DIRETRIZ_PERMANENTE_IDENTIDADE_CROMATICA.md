# Diretriz permanente | Identidade cromática e variedade visual sem excesso

**Cor em todo o Ilha Viva, por decisão de Yan.** Antes de criar ou revisar, escolher exemplos da categoria no ZIP de 83 referências e comparar com a cena jogável. Seguir a matriz em `Obsidian/GDD_FAZENDA.md` e a diretriz cromática. Usar a paleta comum da ilha em combinações próprias de ambiente, estação e horário. Variar valores e tons de pisos, paredes, fachadas, móveis, solo, trilhas, água, vegetação por habitat, cultivos, animais, personagens, roupas, retratos, objetos, efeitos, menus e HUD. Equilibrar luz quente e sombras frias. Reservar acentos para interações, garantir a leitura de corpo e texto no celular e evitar saturação global. Registrar comparações 1× e 2× na mesma câmera, hora e clima, e lacunas de arte. Vale para áreas atuais e futuras, exclusivamente PixelLab rastreável.

12/12/2026. Pedido de Yan: mais cores e coisas únicas, sem ficar parecido demais e sem virar carnaval. Complementa as diretrizes de arquitetura e elenco. A cor é ferramenta de identidade, não substituto de desenho. Não aplicar percentuais de cor como quota rígida; legibilidade, material, escala e intenção da cena são os critérios.

## Auditoria real do SHA 9c242cb

Inspecionadas as imagens do Godot MM32: pomar.png, clareira.png, familia2.png e elenco_south.png. O pomar e a clareira têm espécies e funções distintas, porém fundo verde intenso, terra marrom e placas muito semelhantes. O menu família mantém fundo bege e botões marrons. No elenco os dois protagonistas ainda compartilham uma silhueta próxima; Ria e Soa seguem como candidatas. Não se conclui que todos os objetos sejam idênticos nem que o jogo precise de saturação maior.

Causa no código: world_view.gd escolhe as mesmas três amostras próximas de grama em todo o mapa e usa grass_dirt para o caminho e terra nua. Os acabamentos praca e servico cobrem somente áreas específicas da vila. A iluminação estacao.gd desloca o matiz e eleva saturação da grama em 15% e da folhagem em 24% na primavera, além dos outros efeitos. A modulação sazonal global não equivale a um contrato de bioma. Inspecionadas as seis texturas originais de grama, terra e acabamentos; não foram recoloridas, exportadas ou alteradas.

Contagem direta do farm_layout.json: 10 regiões, grade 128x56 (7168 células). Objetos abaixo excluem entradas condicionais, agrupados pela célula de âncora. A contagem não significa que todos estejam visíveis ao mesmo tempo.

| Região | Células de grama | Células de caminho | Objetos não condicionais | Tipos distintos |
|---|---:|---:|---:|---:|
| Fazenda | 656 | 153 | 141 | 31 |
| Vila | 594 | 171 | 82 | 32 |
| Nascente | 253 | 4 | 54 | 17 |
| Mata dos Baobás | 481 | 119 | 127 | 22 |
| Riacho | 255 | 7 | 66 | 12 |
| Acampamento | 198 | 75 | 33 | 15 |
| Pasto | 539 | 131 | 66 | 14 |
| Costa | 421 | 20 | 55 | 13 |
| Vale do Sul | 405 | 80 | 53 | 14 |
| Rancho | 184 | 38 | 22 | 14 |

Existem 13 placas no mapa não condicional, todas da mesma família de objeto. A Mata e o Vale do Sul têm quatro cada. Não trocar a placa por decorativo sem preservar interação, pé, colisão e rotas. Contagens de tipos não medem silhuetas, qualidade ou proporção cromática.

## Aplicação candidata nesta rodada

Novo godot/data/identidade_regioes.json: dez perfis declarativos, base e acentos propostos, materiais e marcos regionais. Hexes são referências de direção, não cores a impor em todo pixel. LuzRegional gera um campo de iluminação por célula, com média separável de sete tiles e interpolação linear. A iluminação é limitada a um pequeno ajuste de matiz, redução de saturação e variação de valor. Não é uma nova textura de arte; nenhum PNG original muda. Os três materiais sazonais de WorldView tornam-se instâncias por mundo. O efeito atinge os verdes do cenário exterior, reduzido a 30% no outono e desativado no inverno, para preservar gelo, neve e solo sazonal. A interface, objetos sem esse material, construções, NPCs e culturas não mudam. Não aplicar filtro geral sobre o jogo. Nenhuma alteração de colisão, geografia, economia ou save.

A candidata usa intensidade 1 para permitir avaliar o resultado. definir_luz_regional(0) restaura o tratamento anterior para comparação. É uma primeira melhoria de luz, não a solução definitiva de arte. Teste em CI: limites, suavidade, determinismo, ausência de mutação do save e cenas fixas antes/depois (fazenda, vila, mata, vale, costa, outono, inverno). Não declarar o resultado visual aprovado sem inspecionar as capturas. O arquivo de referência comercial não foi reaberto nesta rodada; o diagnóstico usa os arquivos e capturas atuais do próprio projeto.

## Próxima produção PixelLab

- Terreno: produzir famílias de terra, grama, serapilheira, chão pedregoso e areia que expressem o lugar e tenham transições orgânicas. Não multiplicar a mesma grama por recoloração. Definir o papel de cada família; validar Wang, tamanho 16 px, margens, escala, procedência e leitura no zoom real.
- Vegetação: selecionar espécies e silhuetas coerentes com cada habitat; separar copa e chão, controlar contrastes, clareiras e pontos de interesse. Baobá com tronco característico, não árvore genérica.
- Mobiliário e objetos: placas, cercas, bancos, barris, potes e cestos por material/função, com reuso neutro justificado; pelo menos um marco visual próprio por região. Não gerar objetos distintos só por trocar cor. Agrupar elementos de apoio de modo natural e não encher todo espaço livre.
- Arquitetura: casa em madeira clara, oficina em madeira envelhecida/ferro, mercearia com cal e toldo, cozinha terracota e cerâmica, viveiro madeira e vidro/tecido de sombra, rancho em madeira salgada. Famílias de pisos e paredes por cômodo; preservar aprovação e interiores separados.
- Interface: revisar fundos e hierarquia, sem substituir todos por uma cor diferente. Base neutra, acento semântico para agricultura, calendário, social, produção e inventário; estados ativo/selecionado/erro distinguíveis também por forma e texto. Não recolorir texto a ponto de perder contraste. Arte dos controles e ícones pelo PixelLab.
- Personagens: silhuetas, rosto, roupa e gesto próprios, cores secundárias e acentos contidos, sem transformar todas as roupas em uniforme. Aplicar a diretriz de identidade existente.

Antes de lotes pagos: conferir saldo, tetos e autorizações; aprovar amostra no Godot, em conjunto, no zoom real. Produzir variação por material e função antes de gastar em muitas variantes. Preservar art_candidatos, reserva 300 e trava dos interiores. Avaliar conjunto de regiões lado a lado sem nomes; cada uma deve comunicar o local pela forma, vegetação, materiais, objetos e iluminação, não só por cor. Uma CI verde não aprova estética.

## Continuidade

Esta branch parte de 9c242cb e não inclui receitas flexíveis/beneficiamento de Jarbas, que aguardam consolidação com o desconto de Vola no trabalho do Codex. Não sobrescrever arquivos concorrentes. Zero créditos e nenhuma promoção de artes nesta entrega. A CI da candidata, análise visual e teste físico Android permanecem necessários.


## Retomada MM32-J3a | 12/12/2026

CI 49022466601 de e439995 falhou na etapa QA em cena real, ao carregar regioes_visuais_tests.gd: Godot 4.6.3 não infere o tipo de q quando o deslocamento vem de um Array sem tipo. Correção: declarar q como Vector2i e converter explicitamente off. Não foram relaxadas as verificações de limites, transições, save ou comparações visuais. A nova CI deve ser conferida antes de integrar. Zero créditos PixelLab; nenhuma arte promovida.


## Paleta medida e revisão retroativa | 16/12/2026 (decisão de Yan, permanente)

1. A paleta foi **medida** nas 83 referências (pixels de cenário sem HUD/texto/bordas; sombra P5–25, base P40–60, luz P80–97 em OKLab por material/estação/luz; acentos preservados) e vive em `PALETA_STARDEW_MEDIDA.md` (HEX, imagens de origem, lacunas, ruídos conhecidos), `paleta_stardew_medida.json` e `producao/paleta_stardew/prancha_paleta.png`. Lacunas são declaradas, nada foi inventado.
2. Uso: orientar PixelLab pelos HEX por material, estação e luz; nunca enviar pixels de terceiros ao gerador; nenhum filtro global por código; validar a primeira aplicação no zoom do jogo contra a referência e com antes/depois em luz comparável.
3. **Aplica-se ao jogo inteiro**, inclusive ao já feito ou aprovado: mapas, regiões, estações, terreno, água, vegetação, culturas, fachadas, interiores, móveis, personagens, retratos, animais, itens, ferramentas, animações, efeitos, luz, clima, menus, HUD, ícones, diálogos e cenas de história. Compatível fica; divergente é corrigido por PixelLab (orçamento autorizado, sem compras) preservando contraste, leitura e identidade.
4. Inventário retroativo por conjunto (estado, evidência, pendência) em `AUDITORIA_PALETA_JOGO.md`, gerado por `tools/auditar_paleta_jogo.py`; a revisão global não termina com só a vila concluída.
5. Complemento de arquitetura/organização espacial (lotes, entradas alinhadas ao interior, recuos, quintal com função do morador, cercas com propósito, portões ligados a trilhas, transições de terreno/vegetação por ambiente) é critério permanente na revisão de cada lote; começou pelos lotes de Lúcia, Bento e Teo e a cobertura das outras regiões está no mesmo inventário.
