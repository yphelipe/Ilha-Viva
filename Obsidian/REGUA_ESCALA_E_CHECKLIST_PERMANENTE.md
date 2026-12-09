# Régua universal de escala + checklist permanente (vale para TODA geração futura)

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.

Contrato visual obrigatório: [skill stardew-visual](../.claude/skills/stardew-visual/SKILL.md). **NPCs adultos seguem a mesma faixa da protagonista, sem exceção não autorizada.** O teste adicional `tools/check_personagens.py` mede todo idle/walk e registra envelopes de ações; não substitui inspeção do corpo e âncora em cada quadro.

Fonte de verdade executável: `godot/data/regua_escala.json` · teste: `python tools/check_escala.py` (roda no CI; sem classe = defeito).

## Régua (16 px = 1 m; protagonista PROT = 28 px úteis = 1,75 m)
| Classe | altura útil (px) | largura (px) | relação |
|---|---|---|---|
| protagonista | 26–30 | 12–22 | 1,0 PROT |
| galinha | 9–14 | 9–14 | ~0,4–0,5 PROT |
| flor | 8–14 | 6–12 | até a canela |
| cultura estágio 0/1/2/3 | ≤10 / 9–15 / 12–19 / 16–22 | cresce a cada estágio (área estritamente crescente) | estágio 3 pode passar de 16 (sobreposição leve, como a referência) |
| arbusto | 14–26 | 16–26 | cintura da PROT |
| pedra | 10–20 | 12–28 | joelho/cintura |
| árvore | 52–80 | 36–56 | ~2,3 PROT |
| caixa de remessa | 16–24 | 18–28 | cintura |
| placa | 20–30 | 14–24 | ~PROT |
| galinheiro | 40–56 | 64–88 | ~1,8 PROT |
| casa (cabana) | 80–100 | 96–120 | porta 26–32 ≈ PROT |
| interior da casa | 176–208 | 240–272 | 16×12 células, 1:1 (sem escalar) |
| ícone UI | 9–16 | 9–16 | cabe no slot 24 |

## Regras de geração (aprendidas e comprovadas)
1. **Tamanho do canvas = tamanho da coisa.** O PixelLab preenche o canvas: peça 16×16 para coisa de ~10 px, 24×24 para ~19 px. Pixflux exige área ≥ 32×32 e pixen exige quadrado quando um lado < 32.
2. **Objeto pequeno em `pixen` vira "ladrilho isométrico com chão"** (diamante). Use `pixflux` (`isometric:false`, `view side`) e, para harmonizar paleta, `color_image` de um ativo aprovado. Coisas que se sustentam sozinhas (árvore, galinha, flor, cultura) saem bem em pixen 16–24.
3. **Interior em área própria:** piso/parede de base opaca quando necessário (`OPAQUE=1`), móveis e volumes preferencialmente em peças PixelLab independentes com âncora e colisão próprias. Perspectiva frontal 3/4 ortogonal; canvas nativo adequado à planta de cada edifício, sem escala artificial. Sem `OPAQUE` a geração da base pode apagar o chão.
4. **Terreno**: sempre `lower_reference_image` = grama aprovada (mesma textura em todos os tilesets); rótulos lower/upper da API são instáveis → `tools/norm_tileset.py` decide por conteúdo (l = base/grama).
5. **Animação de personagem**: `v3` + `enhance_prompt` + `description` citando o objeto grande e visível; texto sem isso gera ferramenta fina e movimento tímido (comparação v1×v2 em `qa/`).
6. **Nada de escalar pixels.** Se a escala está errada, regera-se (ou ajusta-se o canvas); o ativo anterior fica fora do manifesto, o custo fica no ledger.

## Checklist por ativo (antes de integrar) — marque TODOS
- [ ] classe na régua definida e **medida** (`check_escala.py` OK)
- [ ] mesma perspectiva (frontal 3/4, sem diamante/isométrico) · contorno escuro seletivo 1 px · luz topo-esquerda · paleta da família
- [ ] lado a lado com a protagonista e a galinha (folha de escala) — nada "do tamanho da dona"
- [ ] fundo transparente (ou opaco só quando deve) · sem halo/ruído · bordas nítidas em 1:1 e 4×
- [ ] integrado na cena e **capturado dentro do Godot** (mesma câmera, antes/depois); colisão compatível com o visual
- [ ] estágios/variantes consistentes (crescimento monotônico; variantes do mesmo tamanho)
- [ ] manifesto (job, hash, custo, estado) e ledger conciliados (`check_art.py`)
- [ ] custo registrado, falhas cobradas contadas; sem geração repetida sem diagnóstico

## Checklist de cena (por lote)
- [ ] transições de terreno sem frestas (solo lavrável nunca encosta no caminho — testado)
- [ ] sombras suaves sob objetos/personagens; gradação de cor global; luz coerente dia/interior
- [ ] interior: circulação (piso livre 55–85 %, sem bolsões, saída só pelo capacho — testado)
- [ ] animações: pés sem deslizar, ferramenta visível, ciclo sem pulo; checadas em cena nas 4 direções
- [ ] comparar com a referência de estudo (presskit Stardew, sem cópia) e listar o que ainda é inferior


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.
