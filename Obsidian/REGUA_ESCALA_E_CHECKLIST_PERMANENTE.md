# Régua universal de escala + checklist permanente (vale para TODA geração futura)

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
3. **Interior = imagem única opaca (`OPAQUE=1`)**, "orthographic front view, NOT isometric, NO side walls", canvas = tamanho final (256×192). Sem `OPAQUE` o chão some (fundo removido).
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


## Gate permanente de volumetria e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` em toda criação e revisão, inclusive das artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal: fachadas e volumes verticais legíveis, bases físicas distintas da altura projetada, pés/patas apoiados no chão, oclusão por âncora, iluminação e sombras coerentes, geometria e transições naturais. Casas, quintais e interiores devem ter forma e função próprias. Validar em escala e movimento, no Godot, frente/lateral/atrás e quatro direções, antes de multiplicar a família. Reprovar perspectivas incompatíveis e corrigir a causa; não disfarçar por zoom, estiramento, inclinação ou sombra. Respeitar câmera, PixelLab, orçamento e regras de aceitação existentes.

- [ ] base física, volume vertical e altura projetada separados; fachada/porta e mobiliário em pé.
- [ ] pés/patas em contato com o chão; oclusão em frente, lateral e atrás coerente.
- [ ] não há sensação de tapete, personagens deitados ou construções achatadas; verificar todas as cenas do lote e as quatro direções de movimento.
