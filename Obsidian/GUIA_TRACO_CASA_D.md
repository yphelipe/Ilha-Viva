# Guia de traço | a casa do jogador (casa_d) é a referência

**Decisão do Yan (15/12/2026):** a casa do jogador original (`godot/art/sprites/casa_d.png`, fachada) e o interior dela (`godot/art/sprites/interior_casa_d.png`) **são a referência de traço para o jogo inteiro**. Preservar o desenho; não simplificar, não "limpar". Uma troca de paleta não resolve divergência de traço: o que muda entre prédios é arquitetura, cor e identidade, **não** o modo de desenhar. As 83 referências Stardew (`Obsidian/MM40B_83_REFERENCIAS.md`, `REGUA_VISUAL_83.md`) apoiam a leitura e a riqueza; a casa_d define o traço.

Exemplos: `Obsidian/guia_traco/casa_d_fachada_4x.png` e `Obsidian/guia_traco/casa_d_interior_3x.png` (ampliados, mesmo desenho do jogo).

## 1. Como a fachada da casa_d é desenhada
| Aspecto | O que a casa_d faz | Medida |
|---|---|---|
| Contorno externo | linha escura contínua de **1 px** em toda a silhueta (telhado, paredes, chaminé, degraus); quase preto, levemente quente | 75% da borda opaca com luminância < 45; 32% de todos os pixels < 35 |
| Linhas internas | cada **telha** é contornada (escama escura + borda superior clara); cada **tora/tábua** tem junta escura e nó; batentes e venezianas têm moldura escura própria | vizinho-igual 0,43 (textura densa) contra 0,65-0,86 dos demais prédios |
| Formas | poucas formas grandes e legíveis (telhado, empena central, alpendre com dois esteios, duas janelas, porta, floreira), detalhe miúdo só dentro delas | silhueta distinguível a 1× |
| Escala do pixel | 1 pixel de arte = 1 pixel de tela x zoom inteiro; nenhuma reamostragem; detalhes de 1-2 px (pregos, nós, escamas de 3-4 px) | tela 16 px/célula; personagem ~28 px |
| Textura | madeira com veios e juntas, telhas em fileiras escalonadas, pedra com rejunte, musgo/grama no pé | 90 cores únicas |
| Volume por luz/sombra | luz de cima-esquerda: 3 a 4 tons por material (luz, meio, sombra, contorno); beiral projeta faixa escura sobre a parede; plinto de pedra escurece na base | faixas de sombra sob beirais e batentes |
| Assentamento | base de pedra + capim e sombra elíptica no chão (`SOMBRAS` em `world_view.gd`) | sombra rx 50, a 0,14 |

## 2. Como o interior da casa_d é desenhado
- **Contorno de cada móvel**: linha escura fechada de 1 px (cama, mesa, banquetas, fogão de pedra, barril, estante, quadro, janela).
- **Espessura dos tampos**: tampo visível com 3 a 4 px de espessura frontal (faixa clara em cima, escura na frente), pés finos com contorno.
- **Perspectiva**: vista frontal com topo visível (3/4 ortogonal): paredes de 64 px de altura, piso em ~2/3 da cena; objetos mostram o tampo de cima e a frente.
- **Piso**: tábuas longas verticais, juntas escuras irregulares, rachaduras e nós; manchas de luz da janela como polígono mais claro; tapete com franja.
- **Parede**: reboco/pau-a-pique em dois tons com vigas escuras de moldura, rodapé escuro, janela com vidro azul e caixilho.
- **Sombras de contato**: cada objeto tem faixa de sombra escura de 2 a 3 px colada à base (assenta no chão); a luz da janela cria o retângulo claro no piso.
- **Objetos pessoais**: colcha de retalhos, abajur, jarros de conserva, quadro de paisagem: contam quem mora ali.

## 3. Critério para as demais artes (aplicar em fachadas, interiores, móveis, vegetação, terreno, personagens, animais, animações, interface)
1. Contorno externo escuro contínuo de 1 px (tom quente do material, nunca cinza chapado), mais linha interna onde há mudança de material.
2. Fileiras/juntas visíveis nos materiais (telha, tábua, tora, pedra, palha): sem grandes áreas lisas; **adaptar o detalhe ao tamanho** (elemento de 16 px não leva escama de 3 px).
3. Volume por 3-4 tons por material, luz de cima-esquerda, faixa de sombra sob beirais, tampos e copas.
4. Sombra de contato que assenta cada objeto no chão (rx/ry/alfa por classe em `SOMBRAS`).
5. Escala de pixel única (1:1, sem reamostragem), perspectiva 3/4 ortogonal de frente, porta/portas legíveis para o personagem de 28 px.
6. **Cada lugar é único** por fora e por dentro: arquitetura, planta, móveis e objetos pessoais coerentes com o morador e a função. Proibido repetir o mesmo cômodo com cores trocadas.
7. Cores próprias por ambiente/horário (a harmonização é feita por luz e tom do local, sem filtro uniforme).
8. Gate técnico: `tools/pl_metodo.py` aceita para a família construção o perfil da casa_d (borda escura fechada, até 128 cores); `tools/check_traco.py` mede pixels escuros, borda escura, cores e densidade e aponta o que destoa.

## 4. Medição de todo o jogo contra a casa_d (15/12/2026, antes da revisão)
| tipo | id | arte | px | cores | pixels escuros | borda escura | vizinho igual |
|---|---|---|---|---|---|---|---|
| fachada | apiario | oficio_serra_melaria | 90x73 | 28 | 0.0 | 0.05 | 0.65 |
| fachada | cabana | casa_vila_b_f4 | 118x89 | 30 | 0.0 | 0.09 | 0.7 |
| fachada | casa | casa_d | 128x104 | 90 | 0.32 | 0.75 | 0.43 |
| fachada | casa_teo | oficio_rua_varanda | 103x98 | 26 | 0.0 | 0.18 | 0.75 |
| fachada | celeiro | celeiro_f3 | 142x86 | 22 | 0.0 | 0.23 | 0.73 |
| fachada | cura | oficio_encosta_varanda | 92x90 | 30 | 0.0 | 0.21 | 0.48 |
| fachada | entreposto | oficio_rota_alfandega | 108x71 | 22 | 0.0 | 0.09 | 0.82 |
| fachada | estufa | estufa_f3 | 90x68 | 26 | 0.0 | 0.0 | 0.49 |
| fachada | estufim | oficio_rota_orquidario | 106x84 | 24 | 0.0 | 0.16 | 0.53 |
| fachada | galinheiro | galinheiro_casa_poedeiras | 94x78 | 19 | 0.0 | 0.02 | 0.67 |
| fachada | mercearia | mercearia_f5 | 126x113 | 30 | 0.0 | 1.0 | 0.72 |
| fachada | moinho | oficio_rua_pedra | 96x88 | 18 | 0.0 | 0.23 | 0.65 |
| fachada | oficina | oficio_rua_encaixes | 122x85 | 13 | 0.0 | 0.15 | 0.75 |
| fachada | padaria | oficio_rua_pao_quente | 118x98 | 21 | 0.0 | 0.0 | 0.78 |
| fachada | ruina | ruina_f2 | 90x74 | 20 | 0.0 | 0.88 | 0.65 |
| fachada | secagem | galpao_enseada_fibras | 120x69 | 13 | 0.0 | 0.0 | 0.84 |
| fachada | tinturaria | fachada_casad_tinturaria_cabo_empena | 122x87 | 15 | 0.0 | 0.22 | 0.8 |
| fachada | trancado | trancaria_enseada_fibras | 120x86 | 10 | 0.0 | 0.0 | 0.86 |
| interior | apiario | oficio_serra_parede | 82x46 | 14 | 0.0 | 0.0 | 0.93 |
| interior | celeiro | interior_celeiro_f1 | 240x160 | 25 | 0.0 | 0.06 | 0.86 |
| interior | cura | oficio_encosta_parede | 82x46 | 11 | 0.0 | 0.0 | 0.95 |
| interior | entreposto | oficio_rota_lambril | 80x48 | 14 | 0.0 | 0.01 | 0.82 |
| interior | estufa | interior_estufa_f1 | 224x160 | 30 | 0.0 | 0.96 | 0.85 |
| interior | estufim | oficio_rota_parede | 80x48 | 13 | 0.0 | 0.01 | 0.77 |
| interior | mercearia | interior_mercearia_f1 | 256x192 | 31 | 0.0 | 0.47 | 0.84 |
| interior | moinho | interior_celeiro_f1 | 240x160 | 25 | 0.0 | 0.06 | 0.86 |
| interior | oficina | interior_oficina_f1 | 240x159 | 27 | 0.0 | 0.61 | 0.81 |
| interior | padaria | interior_mercearia_f1 | 256x192 | 31 | 0.0 | 0.47 | 0.84 |
| interior | remendos | abrigo_pescadores | 240x160 | 26 | 0.0 | 0.98 | 0.91 |
| interior | secagem | ventilado_enseada_fibras | 240x160 | 14 | 0.0 | 0.97 | 0.87 |
| interior | teo | interior_teo_f1 | 176x144 | 31 | 0.0 | 0.01 | 0.79 |
| interior | tinturaria | interior_tinturaria_cabo | 304x160 | 23 | 0.0 | 0.97 | 0.91 |
| interior | trancado | saleta_enseada_fibras | 240x160 | 22 | 0.0 | 0.97 | 0.92 |

Leitura: **somente a casa_d** tem contorno escuro (0,32 de pixels < 35; borda escura 0,75; 90 cores; densidade 0,43). Todas as outras fachadas e interiores têm 0 pixel quase preto, 10-31 cores e áreas lisas (0,65-0,95). Os que têm "borda escura" alta (mercearia, estufa, remendos, tinturaria, trancado, secagem) são interiores cuja moldura é escura, mas o interior dos móveis é liso. **Divergência de traço no jogo inteiro; é preciso redesenhar, não repintar.**

## 5. Método de geração para igualar o traço
- Fachadas: `bitforge` com `style_image = casa_d.png` (canvas 128x104 igual ao da casa_d: exigência da API) + gabarito de massa em `init_image`; saída recortada pela caixa útil. `pixen` reproduz o detalhe, mas não controla projeção (gerou isométrico em 15/12): descartado para fachadas.
- Registro: referência liberada em `tools/ativos_referencia.json` (`aprovados` → `godot/art/sprites/casa_d.png`) por decisão expressa do Yan.
- Todo candidato é verificado em cena real, no mesmo zoom, ao lado da casa_d, com o personagem; "compilou" não é aprovação.

## 6. Revisão intermediária (15/12/2026)
- Painéis reais (mesmo zoom/luz, protagonista em cena): `producao/revisao_casa_galinheiro_personagem.png` e `producao/revisao_interiores_casa_d.png`.
- O galinheiro integrado é **provisório** (gabarito de código como init_image, proibido como referência aprovada): não usar como `init_image` nem como `style_image`. Só a `casa_d` é referência.
- Pegada: as seis células do telhado (dy=−4) têm 60–79 % de pixels opacos; bloquear é correto. Verificar sempre a pegada por pixels **antes** de mexer em contagens esperadas.
- Aprendizado de captura: a câmera precisa de ~150 quadros para assentar (`captura_predio.gd`, opção `--vagas=N` para testar estados de ampliação).
- Próximo passo PixelLab (não executado): `/edit-image-pro-flash` ou `/create-image-pro-flash` com `casa_d` como estilo; custo 5–6 por chamada (consulta gratuita); máximo 2 tentativas.


## 5. Arquitetura própria por construção (diretriz do Yan, 15/12/2026)
Resumo operacional (texto completo, auditoria e plano em `DIRETRIZES_YAN_ARQUITETURA_GEOGRAFIA.md`):
- Traço = casa_d; **estrutura = projeto próprio**. Variar silhueta, volumes, alturas, telhado (duas águas, quatro águas, uma água, saltbox, mansarda), vãos, materiais, varandas, anexos e implantação.
- A fachada tem de bater com a planta, os andares e a porta jogável; sem andar fantasma.
- Rejeitar "mesma estrutura, outra cor". Medir com `python tools/check_contorno.py --exigir <predios>` e confirmar a olho em capturas lado a lado, mesmo zoom, com o personagem.
- Fluxo PixelLab que funcionou (lote 20): `edit-image-pro-flash method=reference`, `image` = peça antiga no canvas, `reference_image` = recorte da casa_d; para **mudar a silhueta** o prompt precisa nomear a forma do telhado e dizer "mesmo bounding box, mesma porta"; pedir anexos novos faz o modelo ampliar a escala e devolver um fragmento (rejeitado duas vezes). Peças com forma pequena (móveis/vegetação) funcionam sem máscara de silhueta.
