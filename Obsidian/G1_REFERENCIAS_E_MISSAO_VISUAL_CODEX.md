# G1 | Referências selecionadas e missão de produção visual para Codex

**Data da decisão:** 13/12/2026, horário de Brasília. **Natureza:** curadoria e instrução de implementação futura, não arte gerada, código de gameplay concluído nem aceite. Mantida em branch documental `novo-rpg/direcao-criativa-e-checkpoint-mm60`, PR #16.

## Ponto de partida sem refazer trabalho

- Jogo: `yphelipe/Ilha-Viva`. Cabeça verificada da implementação MM60: `novo-rpg/mm60-missao-costa-viva` @ `c6c5d9224a225baae9b17290f97d21ab56c58b58`.
- CI MM60, CI geral e boot Android verdes na referência, mas falta o **aceite artístico/funcional humano**. Issue #12 permanece aberta. Antes de programar conferir HEAD atualizado, e não interferir em mudanças simultâneas.
- A auditoria de mapa por habitat/interiores já existe em PR #17 (`tools/auditar_composicao_visual.mjs`, `Obsidian/MM61_AUDITORIA_COMPOSICAO_VISUAL.md`) e o checkpoint de direção em PR #16. **Não reconstruir esses scripts nem reiniciar do zero**.
- Corpus original das 83 referências: `Obsidian/MM40B_83_REFERENCIAS.md` (83 itens, 81 arquivos distintos; arquivos 20=14 e 36=10). Arquivos incluem capturas, mods, montagem, diagrama e ilustração: **não pressupor escala original, mecânica ou pixel nativo pelas dimensões do JPG**.
- Fontes para comparação de composição e função, não para copiar arte: [mídia oficial Stardew](https://www.stardewvalley.net/media/), [wiki oficial, Fazenda](https://stardewvalleywiki.com/The_Farm), [wiki oficial, Casa](https://stardewvalleywiki.com/Farmhouse), [wiki oficial, categoria de interiores](https://stardewvalleywiki.com/Category:Farm_interiors) e [edifícios agrícolas](https://stardewvalleywiki.com/Category:Farm_building_images). Consultadas em 13/12/2026.
- Norma vigente: arte final 100% PixelLab, assinatura autoral de Ilha Viva, frontal top-down 3/4 ortogonal, tile 16 px e protagonista com 26 a 30 px úteis. Referência de acabamento interna `godot/art/sprites/interior_casa_d.png`; aplicar `stardew-visual` e régua vigente. Sem trocar perspectiva, alterar a identidade do jogo, escalar pixels para consertar sprites ou copiar elementos protegidos.

## Referências focadas e problema observável

| Cena | IDs do catálogo 83 | O que estudar em Stardew (função, não reprodução) | Lacuna atual do Ilha Viva | Meta verificável |
|---|---|---|---|---|
| Fazenda e primeira saída | 06, 16, 52, 76 | Recuo da casa, pátio, acesso a horta e aves, contraste entre solo bruto, sulco e grama | Layout funcional, mas escala/ordem de canteiros, caminhos e volumes ainda precisam de unidade visual | Protagonista encontra casa, canteiro e galinheiro sem procurar em menus; câmera antes/depois |
| Vila e duas residências | 07, 19, 77, 83 | Soleira legível, rua conectada, hierarquia de quintais e fachadas distintas | Ruas e manchas de piso rígidas; quintais se misturam a espaços públicos | Percurso contínuo vila → casa de Teo → oficina, com dois limites de propriedade perceptíveis |
| Mata e lago | 09, 10, 46, 50 | Copas que enquadram clareira, transição da trilha e beira acessível de água | Vegetação isolada e solo poligonal, caminhos com bordas muito geométricas | Conjuntos botânicos orgânicos preservam caminhos, pesca, oclusão e marca de destino |
| Restinga e costa | 49, 64, 70 | Da mata à areia, borda de água rasa e acesso de serviço legível | Centro gramado homogêneo, recorte da restinga e sinalização repetida | Gradiente mata abrigada → restinga → areia/rocha → água, Vigia e maré funcionando |
| Interiores residenciais | 02, 05, 11, 23, 41 | Circulação entre alas, mobiliário que define uso, cama/mesa/fogão alcançáveis | Salas pequenas ou genéricas; proporções/margens a validar em APK | Uma casa com cômodos com personalidade, acessos, mobiliário, iluminação e saída correta |
| Oficina Bento | 26, 33, 35, 74 | Zonas de trabalho, corredores, bancada, luz da porta e janela | Enquadramento 15×10 em viewport-base 480×270 deixa fundo potencial grande; identidade e uso incompletos | Entrada, bancada, conversa, serviço, saída e save, todos demonstrados sem tarja preta indevida |
| Protagonista, NPC e diálogo | 28, 37, 78, 73 | Identidade legível da figura pequena, gesto/retrato e ocupação de tela em diálogos | Falta validar expressões e contorno na mesma cena, interface pequena no Android | Personagem/NPC coerentes em movimento, retrato e cena, leitura em dispositivo móvel |

**Atenção:** referências 81 (estufa em corte isométrico) e 04 (mod de figurino) servem só para compreender função/identidade, jamais para mudar a perspectiva ou copiar traços de mod. A wiki mostra que Stardew permite ampliar/renovar a casa com cômodos funcionais; nossa decisão de design é criar progressão própria com portas, móveis, cozinha e uso real, sem copiar plantas ou custos.

## Missão de execução para Codex: primeiro piloto visual, não outra auditoria

**Pré-condição:** concluir MM60 na branch ativa ou executar sobre commit estável em worktree isolada e sem mudar arquivos do Codex simultaneamente. Ler `AGENTS.md`, `Obsidian/00_CHECKPOINT.md`, `GDD_FAZENDA.md`, `stardew-game-director`, `stardew-visual`, `MM61_AUDITORIA_COMPOSICAO_VISUAL.md` (PR #17) e issues #12–#15. Conferir HEAD/CI do repositório. Se MM60 alterou a costa, recalcular baseline, não sobrescrever melhorias.

**Piloto A, região costeira (primeiro trabalho técnico):**
1. Registrar captura real do Godot `restinga_1x`, `aberta_1x`, com horário/clima, posição, zoom e avatar fixos. Conferir agora `costa_viva_view.gd`, `world_view.gd`, `habitats.gd` e dados da zona C; usar script PR #17 como triagem, não como arte.
2. Projetar **geografia e função** antes de mexer em arte: preservar acessos, praia, maré, circulação da Vigia, arte autoral aprovada e IDs de saves. Mapear massas de árvores, clareira, restinga, areia, pedra e água com transições coerentes e sem grama uniforme extensa na orla.
3. Implementar uma **única cena-piloto**, preferencialmente com recursos PixelLab já integrados. Ajustar colocação e composição de objetos e materiais existentes; não gerar imagens pagas antes de comparar o piloto e fechar uma ficha de necessidade de família.
4. Validar caminho a pé e com ambos avatares, estados da Vigia, maré/baixa/alta, legibilidade do HUD, colisão, save/reload, render 1×/2×, CI da MM60 e geral no novo HEAD, APK ARM64 quando possível. Não reduzir asserções para passar.
5. Entregar lado a lado **mesma câmera/estação/zoom**: anterior → atual → defeitos restantes, com vídeo curto e parecer técnico/artístico separado. Não chamar aprovada a arte que não recebeu aceite humano.

**Piloto B, vila (somente depois do aceite visual de A):** desenhar uma quadra com duas casas e oficina, recuos, solo público/privado, quintais, entradas, jardins, caminho principal/serviço e portões funcionais. Fachadas, plantas, proporções e circulação em uma gramática visual. Sem gerar lotes caros ou construir dez casas clones.

**Piloto C, interiores (depois de B):** corrigir enquadramento da oficina de Bento e de uma residência, com teste real de viewport 480×270 e tela Android alongada, paredes/cômodos/móveis/função/identidade, entrada e saída, colliders e persistência. Não usar escalonamento bilinear, cortes ou mobília falsa para esconder margem.

**QA de experiência:** articular com issue #14, sem declarar que simulação roteirizada equivale a um iniciante humano. Registrar onde o jogador entende claramente a navegação e onde a paisagem atrai.

**Entregáveis exigidos por piloto:** ficha `referência do catálogo → propriedade funcional → foto atual → problema → intervenção original → captura final → testes → pendência/aceite`; commits pequenos, resultados CI/APK, changelog Obsidian/GDD/checkpoint atualizado; lista de novas famílias PixelLab somente se comprovadamente faltarem, obedecendo ledger, tetos vigentes e reserva de 300.

**Não fazer:** iniciar três pilotos simultâneos, mexer na main histórica, fechar issue #12/13, aprovar arte com CI, criar dezenas de sprites candidatos ou usar imagens de Stardew diretamente como assets/entrada de geração. PR #16 e #17 são documentais/QA; atualizar sua integração separadamente e de forma segura.

## Checkpoint para outra conversa

Retomar por `AGENTS.md` → `Obsidian/00_CHECKPOINT.md` → este arquivo → PR #16, PR #17, issues #12–#15 → HEAD real da implementação. O **próximo ato de produção** é executar Piloto A e mostrar uma imagem de comparação em jogo, não reabrir um brainstorming nem recontar os 83 arquivos. Este documento registra uma missão **preparada**, não enviada automaticamente ao processo do Codex.
