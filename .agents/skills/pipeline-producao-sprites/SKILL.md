---
name: pipeline-producao-sprites
description: Auditar, recuperar, produzir, validar e integrar lotes de sprites no Ilha Viva em Godot sem desperdiçar créditos ou substituir arte aprovada.
---
# Pipeline de produção artística Godot

## Gatilho
Usar quando houver uma frente de arte, animação, tiles, interiores, fauna, NPCs ou correção visual. Consultar ARTE, QA_SPRITES, ROTEIRO_MESTRE_GODOT, pixel-art-rural e animacao-biomecanica conforme necessidade. Não carregar todo o histórico.

## Procedimento
1. Inventariar por função do jogo e espécie/entidade, não por quantidade de PNGs. Distinguir aprovado, integrado, candidato, ausente, bloqueado e fonte não sincronizada. Conferir caminhos, hashes, dimensões, alfa e duplicatas. No M03 foram importados 135 PNGs, 127 texturas do protagonista e 67 quadros de 7 espécies; não somar categorias sobrepostas como assets únicos. O acervo histórico maior do Gemini consta em relatórios; recuperar somente arquivos realmente acessíveis, sem presumir que os ZIPs locais estão no GitHub.
2. Definir lote útil e critérios de aceite: mapa/caminhos/interiores/objetos; protagonista/ferramentas; fauna; agricultura/estágios; NPCs. Trabalhar em frentes independentes, com prioridade para gargalos jogáveis. Preservar protagonistas aprovados e fontes originais; uma folha por personagem/espécie, poses coerentes, transparência real, direção de luz e top-down oblíquo. Usar referência anatômica e escala relativa.
3. Escolher ferramenta por função: reaproveitamento primeiro; Pillow e pixel-art-mcp local para inspeção/recorte, ferramentas de desenho ou Gemini quando realmente acessíveis, rigging/poses manuais para ciclos. Claude pode produzir código e arte procedural útil, mas não presumir capacidade de gerar imagem por serviço externo. Verificar licenças, permissões e custo. Não contratar PixelLab ou gastar créditos sem autorização; avaliar piloto apenas se houver gargalo demonstrado, comparar qualidade/tempo/custo por sprite aceito.
4. Gerar poucos candidatos úteis por lote, preferir pranchas menores e alta resolução útil, sem fundo decorativo, letras, grades ou objetos fundidos ao corpo. Não ampliar artificialmente. Se só alguns quadros falharem, corrigir apenas esses. Registrar prompt, fonte, ferramenta, versão, licença, resultado e falha em manifesto curto.
5. Normalizar em células transparentes de tamanho constante e pivô coerente por ação; preservar RGBA sem alterar originais. Em Godot, usar textura nearest, cache, nós persistentes, SpriteFrames/AnimationPlayer ou módulo equivalente, ordenação Y pelo apoio. Movimento baseado em distância efetiva e histerese de direção; descanso estável, não alternar poses anatômicas incompatíveis. Não disfarçar piscada removendo movimento.
6. QA automático: alfa não vazio, retângulos válidos, pivô, dimensões, atlas, identidade, quadros faltantes e regressão. QA visual: capturas em viewport real, sequências de movimento e comparação em tamanho de jogo; inspeção de contato, cadência, oclusão, silhouette, iluminação, perspectiva. Captura estática e contador de quadros não provam ausência de flicker.
7. Integrar lote candidato em área/teste isolado sem quebrar save ou gameplay; registrar aprovação humana antes de substituir arte aprovada. Publicar screenshots e build validado; atualizar manifesto, QA_SPRITES, GDD/roteiro/Obsidian só com mudanças relevantes, não duplicar grandes relatórios.

## Aprendizado verificado
- CP-06: MCP Davidkim9 e Pillow detectaram 2442 pixels semitransparentes em quadro do protagonista. Não converter indiscriminadamente para paleta indexada.
- Campo 19/20: porta, colisão e planta devem compartilhar geometria; fachada oblíqua requer profundidade por coluna, não só centro do prédio.
- M02: 67 quadros de fauna em células estáveis, 10 animais móveis, 1870 desenhos sem faltantes no smoke. Não prova aprovação artística nem correção física no Android.
- M03: CI renderizou oito PNGs reais via Xvfb, exportou APK ARM64 assinado. Referência: Actions 46563471519, commit 06f76e59cfb76450aa6a3dd5a28c272e3a5486da. Teste físico pendente.

## Saída e economia
Inventário incremental, lote funcional, manifesto, evidência e próximos faltantes. Atualizar skill existente quando um procedimento novo for repetível e validado; nova skill apenas se o assunto for realmente distinto. Evitar reconsultar páginas, regenerar pranchas inteiras ou refazer builds completos a cada recorte. Medir custo/tempo se houver dados reais; não inventar economia de tokens.


## Padrão obrigatório de desenho, detalhe e contorno
Diretriz explícita do jogador: pixel art bem desenhada, reconhecível, rica em detalhes úteis e com contornos limpos. Usar as melhores artes já aprovadas como referência de linguagem visual; não migrar para pintura realista, vetor ou chibi genérico. Realismo de anatomia, proporção, materiais, volume e movimento dentro da pixel art top-down oblíqua do Ilha Viva.
- Distinguir degraus intencionais do pixel de serrilhado irregular, ruído e recorte contaminado. Construir curvas e diagonais com agrupamentos de pixels consistentes, sem dentes isolados, halos brancos/magenta, franjas ou pixels soltos indevidos. Não eliminar detalhes legítimos do alfa, especialmente asas e vegetação.
- Priorizar resolução nativa útil suficiente para representar a espécie/objeto; gerar menos poses por prancha quando a densidade reduzir qualidade. Preservar escala relativa em mundo e escolher densidade de pixels em conjunto com a câmera. Não confundir ampliação de arquivo com detalhe real nem aumentar o tamanho físico do animal para obter nitidez. Evitar blur, suavização global e redução destrutiva; nearest-neighbor para apresentação pixel art, com teste de zoom/câmera e tamanho real. Antialias seletivo por pixels desenhados ou alfa apenas quando coerente com a arte aprovada; não aplicar filtro automático indiscriminado.
- Identidade visual: espécie, anatomia, olhos, focinho, patas, cauda, penas/pelagem, material de objetos, textura e forma devem ser reconhecíveis em jogo, sem microdetalhes que virem ruído. Construções legíveis, móveis identificáveis e plantações distinguíveis por estágio. Paleta, luz, sombra de contato, volume e perspectiva consistentes entre lotes. Não sacrificar legibilidade por excesso de cores ou contorno preto grosso.
- Gate artístico por lote: comparar original, recorte ampliado com nearest, escala nativa, escala real em Godot e cena móvel com elementos aprovados. Animar sequências para conferir silhueta, pivô e estabilidade temporal. Rejeitar identidade ambígua, membro deformado, halo, borda quebrada, blur, detalhes irreconhecíveis ou mudança de proporção entre quadros; corrigir apenas quadros defeituosos. QA automático verifica dimensões/alfa/recortes, mas reconhecimento e acabamento exigem inspeção visual. Não declarar arte aprovada sem revisão humana.
- Capturar antes/depois em Godot, manter fonte em resolução original e manifesto de candidatos. Nenhum DPI, resolução universal ou número de cores fixado sem piloto visual: decidir por categoria de sprite e validar no Android.


## Aprendizado CP-37 (Godot M05)
- Sem gerador externo gratuito, usar pipeline procedural reproduzível (`tools/animal_rig.py`, `tools/world_art.py`) e registrar manifesto; PixelLab (1 geração) e Higgsfield (0,55 crédito) ficaram sem uso.
- O manifesto do rig guarda pés por quadro para testes automáticos de deslizamento.


## Lições comprovadas no M06 (PixelLab, 2026-12-01)
- **Receita de animal que funcionou (raposa, vaca):** `create-character-v3` sem esqueleto (48–64 px, 8 direções) dá a arte-base profissional; depois `create-character-with-4-directions` com o esqueleto mais próximo (gato para raposa, cavalo para vaca) passando as vistas leste/sul da base em `directions`; animações por template (leste) e vistas frontal/dorsal por `pixminimax` (texto, 1 geração/direção). Custo medido: 6–10 gerações por animal. Gerar direto pelo esqueleto com paleta forçada produziu "cão acinzentado".
- **Oeste = espelho do leste** (grátis); vistas ruins (template norte = animal ereto/sentado) viram geração por texto, nunca perfil lateral.
- **Escala não se resolve regerando:** definir alvo em px na referência única (`godot/design/escala_referencia_m06.json`) e reduzir no pós-processo (`tools/pixellab_post.py`: redução por caixa pré-multiplicada, ajuste à paleta própria, troca de matiz azul/violeta fora do modelo). 32 px nativo piora a pose; gerar maior e reduzir.
- **Humanoide estreito:** usar `proportions` custom da API (cabeça 1,25 / ombros 1,45 / quadril 1,3), não esticar sprite.
- **Marcha:** medir D no quadro escalado é ruidoso (±50%); calibrar D replicando o rastreador do teste (`tools/calibra_passada.py`) e limitar cadência (6 ciclos/s). Vistas frontal/dorsal não têm rastreador de pés: deslizamento só reportado.
- **Recolorização:** máscara de material por quadro (classe de cor + posição + filtro de vizinhança) preserva o sombreamento; pixels isolados viram manchas sem o filtro.
- **API:** `GET /characters/{id}/zip` entrega as rotações (o host de armazenamento é bloqueado pelo proxy); `/map-objects` com `init_image` forte copia a arte aprovada.
- **Armadilha de padrão:** conferir sempre o conjunto de arte padrão do projeto (`ilhaviva/animal_art`); estava em `rig` (procedural rejeitado).

## Lições comprovadas no M06 rodada 3 (PixelLab)
- **Humanos:** `create-character-v3` do zero com `template_id: mannequin`, vista `high top-down`, 48 px e prompt de legibilidade (cabeça grande, ombros/mãos/botas visíveis, cores chapadas, contorno forte) dá personagem com identidade; custa 2 gerações e já fica animável por template depois. O manequim 4-direções direto (vista baixa) saiu frontal e rígido.
- **Tamanho:** reduzir 48→38 px por caixa + paleta mantém rosto e mãos legíveis; custo de v3 é 1 + ceil(s²·8/65536): até ~90 px custa o mesmo.
- **Máscaras de material:** atribuir material por COR (votação de posição em todas as vistas), forçar pés/topo da cabeça, e filtro de vizinhança; por pixel/posição gera manchas ao recolorir. Verificar sempre com recoloração de teste.
- **Mobília:** `/map-objects` 1 geração por peça funciona bem sem `init_image`; escala uniforme 0,8 e footprint em metros pelos eixos reais do piso; espelhar a cama alinha o eixo longo à parede oposta.
- **Interior:** validar com colisores reais (busca em grade + `test_move`), nunca só visualmente; ordenar profundidade pela ponta mais próxima do footprint.
- **Guarda de orçamento:** a estimativa reservada conta contra o teto; usar a estimativa igual ao custo conhecido.

## Lições comprovadas no M06 rodada 4 (PixelLab)
- **Animar humano aprovado:** com o personagem criado por `create-character-v3` + `template_id: mannequin`, os templates (`walking-8-frames`, `running-8-frames`, `picking-up`) mantêm o quadro de 48 px e a figura do tamanho da base (sem ampliar), 1 geração por direção; oeste espelha o leste. Custo por corpo: caminhada 3 + corrida 3 + pegar 1 = 7.
- **Sonda gratuita de templates:** `POST /characters/animations` com `character_id` falso devolve 422 para id inválido e 404 para id válido, mas a lista é por esqueleto: validar também com o personagem real (o erro 422 do personagem real lista os ids do esqueleto). `sleep-cycle` e `swimming` só existem para quadrúpedes.
- **Marcha e cadência:** o ciclo medido pelo contato dos pés só fica natural se a velocidade do jogo for compatível; calibrar com o rastreador do teste (`tools/calibra_heroi.py`) limitando a cadência; declarar o deslizamento residual em vez de esconder.
- **Máquina de estados do jogador:** fase contínua (em ciclos) em vez de índice acumulado; histerese de corrida (0,10 s); parada só após 0,09 s sem deslocamento; não reiniciar a fase na troca de direção; a ação sem clipe nunca troca de estilo.
- **Menus por `match`:** adicionar a aba na lista não basta; sem o caso no `match` a tela fica vazia sem erro. Sempre capturar a tela nova.

## Lições comprovadas no M07 (PixelLab, 2026-12-01)
- **Variantes de personagem por edição** (`/edit-image-pixen`, 1 geração por vista, oeste espelha leste): chapéu e penteado saem como camada por **diferença com a base** (chapéu) ou **substituição de cabeça** (penteado); evidência: 528 quadros de chapéu e 176 de cabelo testados. Peça a vista de costas explicitamente ("visto por trás, rosto não visível"): a vista norte do degradê saiu de frente na 1ª tentativa (1 geração perdida).
- **Texturas** (`/create-image-pixen`) respondem de forma **síncrona**: grave a resposta crua **antes** de decodificar (uma geração foi cobrada e perdida por falha do leitor). Aplique por **máscara de material** preservando a razão de luminância; reduza o contraste de tecidos ruidosos (jeans 0,4).
- **Sombra do template** vira rosa/azul depois de recolorir: remova pixels cinza/azulados dessaturados nas últimas linhas do quadro.
- **Passada**: cronometrar pelo contato do pé (`cum` por quadro) elimina deslizamento sem regenerar; critério absoluto ≤ 3 px.
- **Pipeline**: tudo que gera `godot/data` precisa estar encadeado em `tools/animal_sets.py` (o CI só roda ele); verifique reconstruindo `godot/data` do zero antes de confiar no CI.
- **Orçamento**: antes de gastar, concilie ledger × `GET /v2/balance`; atingido o teto, proponha o próximo lote com custo por ativo (`PROPOSTA_PROXIMO_LOTE_M07.md`) em vez de continuar gerando.

## Lições comprovadas no M08 (lote 2, 51 gerações)
- **Ferramentas**: `/characters/animations` com `mode:"v3"`, `action_description` e `frame_count:8` sobre o personagem aprovado (1 geração/direção a 48 px; saem 9 quadros, o 1º é a pose em pé). Valide **uma direção** primeiro. Cabo/lâmina/lata caem nos materiais da roupa por cor: separe por (a) cores exclusivas da ferramenta na paleta, (b) abertura morfológica 3×3 em calça/botas/cabelo, (c) faixa do tronco do quadro 0 (regador), (d) verdes (capim). Âncora de pé = base do 1º quadro.
- **Terreno**: `create-tileset` standard 16 px custa 1 geração; os terrenos "lower/upper" da API não dizem qual é qual na imagem: descubra pelo verde médio de `llll`/`uuuu`. Componha offline pelos 4 cantos a partir das máscaras do chão original; 32 px dá manchas em caminhos finos. Neve e **pasto** por tileset não serviram (liso / bordas pretas): use gradação de inverno e outra técnica para pasto.
- **Sprites de vegetação** (`create-image-pixen`, sem fundo): árvores saem ótimas; arbusto/pedra pedem vista `low top-down` + contorno preto e descrição concreta ("granite boulder", "dense bush made of leaf clumps"); flores vêm sobre bloco de terra (recorte). Lado menor < 32 exige imagem quadrada (senão HTTP 422, custo 0). Variantes por estação, **sem geração**: gire o matiz só das folhas.
- **Estados de construção**: `edit-image-pixen` do exterior original (mesma tela, múltiplo de 4) com descrição detalhada ("same barn abandoned and condemned: …; keep the same shape, camera angle, size and pixel art style") preservou forma e pegada nas 8 edições. Prédios de várias fatias (casa, celeiro) exigem montar a imagem composta antes (`tools/construcoes_compostos.py`).
- **Saldo**: a API atualiza o saldo com atraso depois do job; espere ~8 s antes de conciliar (já em `pixellab_client.paid`) e confira no fim.

## Lições comprovadas no M09.2
- Animação v3 por texto: **pesca** funcionou (arremesso e vara à frente, 1 geração/direção); **deitar/dormir falhou** (o personagem só acena): para "deitado" gire o quadro de repouso já recolorido do jogador (sem crédito). Valide uma direção antes das demais.
- Prop isolado de cerca/portão: `create-image-pixen` 48×40, vista `low top-down` e contorno preto sem "ground" saiu bom em 1 geração.
- A guarda por fase (`lot2`, `lot3`) separa autorizações; relatório financeiro deve somar por fase (o antigo somava tudo no piloto).
- Fauna pequena (M09.2): `create-character-v3` com `view:"side"` e `template_id:"custom"` dá perfil limpo em 2 gerações; `"low top-down"` pode sair de costas. Peça "strict side profile facing right" se a espécie sair de frente. Animação `mode:"v3"` por texto (1 geração/direção); anime a direção que saiu em perfil bom e espelhe a outra (`mirror_east` / `mirror_west` em `pixellab_post.py`). Ajuste a escala pelo tamanho relativo (coelho 0,7; esquilo 0,65; cardeal 0,7; galo 1,0) e rode `gait_tests` **depois** de `animal_sets.py` **e** do import do Godot (sem import o teste trava). `D_override` próximo do `D_measured` x2 costuma fechar a tolerância; se nenhum fechar, registre `waive_slip` com a medida.
- Corpos de moradores (M09.2): `create-character-v3` + `template_id:"mannequin"`, 48 px, `view:"high top-down"` e descrição com ofício, roupa e chapéu desenhados dá corpos distintos em 2 gerações; `walking-8-frames` em leste/sul/norte (3 gerações). O chapéu e o cabelo já vêm desenhados: não aplique recolor nem camada de chapéu (`npc.gd` usa `moradores_corpos.json`).
- **Escala (permanente)**: nunca use fator manual. Todo animal novo declara `"alvo":"<espécie>"` em `pixellab_sets.json` (comprimento da régua `escala_referencia_m06.json`); props usam a mesma régua; rode `escala_tests.gd` depois de `animal_sets.py` e import. Erro recorrente: escalar à mão e conferir só "a olho". Downscale por cor dominante foi testado e piora sprites pequenos; mantenha BOX + soften. Um erro de script em teste headless deixa o processo pendurado: sempre redirecione a saída para arquivo e procure `SCRIPT ERROR`.
- (M10) `create-character-v3` exige canvas >= 32 px e preenche o canvas mesmo se pedir figura pequena; animal pequeno sempre sofre downscale (0,45-0,6x). Escolha o comprimento-alvo pela régua (real x exagero por porte), não pelo que o sprite "aguenta". Testados e rejeitados: cor dominante e paleta de 9-14 cores. Antes de gastar, promova candidatas já geradas (a galinha PixelLab estava pronta e superior à arte aprovada de 12x10).
