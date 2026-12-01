# Substituição de arte por PixelLab — estado (M06)

Direção do usuário (2026-12-01): o jogo final terá **100% de arte PixelLab**, com identidade unificada; a arte antiga é **fallback temporário**. **Nenhuma arte está aprovada definitivamente**: a aprovação visual é do usuário e os testes automáticos não a substituem. As artes PixelLab em uso são **candidatas ativas e reversíveis** (tecla F8 ou menu Ações alterna para a arte antiga; `--art=approved` força a antiga). O padrão do projeto passou de `rig` (arte procedural M05 rejeitada) para `approved` (melhores sprites anteriores).

Créditos: `RELATORIO_PIXELLAB_M06.md` (saldo real, tetos, reserva de 300). **Lote 1 não aberto.** Escala: `ESCALA_REFERENCIA_M06.md`. Personalização: `PERSONALIZACAO_IMPLEMENTADA_M06.md`.

## P0 — personagens e animais
| Item | Em uso agora | Observação |
|---|---|---|
| Protagonista | **PixelLab: bases masculina e feminina animadas (aprovadas pelo usuário para animação e integração)** | caminhada, corrida, parada e pegar em 4 direções (oeste espelhado); corpo escolhido pelo perfil de aparência; v2 reprovado fora de uso; enxada/machado/foice/regador/pesca/sono/nado: arte pendente (ver `ACOES_PROTAGONISTA_M06.md`); arte antiga só via F8 |
| Raposa | **PixelLab (candidata ativa)** | ruiva; escala corrigida (25×18); direções: leste/oeste (espelho), **sul e norte próprios** (norte deixou de usar o perfil); deitar/alerta/bote/comer ainda temporários |
| Vaca | **PixelLab (candidata ativa)** | escala corrigida (44×30); leste/oeste (espelho), **sul e norte próprios**; pastar/ruminar/dormir temporários |
| Galinha | arte antiga | candidata PixelLab existe, não promovida (escala 2x e deslizamento acima da tolerância) |
| Galo, coelho, esquilo, cardeal | arte antiga | aguardam lote 1 |

## P1 — construções e interiores
**Interior da casa: mobília PixelLab na escala (candidata ativa)** — ver `INTERIOR_CASA_M06.md`; piso/paredes dos interiores, galinheiro, depósito, celeiro e exteriores **temporários** (arte antiga). Piloto do galinheiro com `/map-objects` rejeitado. Caminho a testar: objeto 1 direção + estados (custo de 10–25 gerações por objeto).
## P2 — móveis, cercas, portões, objetos, ferramentas, cochos, ninhos
**Em cena (casa):** cama, baú, mesa com cadeiras e fogão PixelLab. Ninho e cocho PixelLab gerados, ainda não integrados (galinheiro com arte antiga).
## P3/P4 — terreno, vegetação, água, árvores, flores, caminhos e demais
Todos **temporários** (arte antiga). Nada gerado.

## Como reproduzir
`python tools/animal_sets.py` (animais + herói + máscaras), `python tools/calibra_passada.py fox cow --escreve`, `python tools/escala_prancha.py`, `python tools/pixellab_report.py`; testes: `gait_tests.gd`, `campaign_tests.gd`, `appearance_tests.gd`, `--smoke`, `--smoke --campaign`.
