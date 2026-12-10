# MM17 | Piloto modular com o acabamento da `interior_casa_d` (padrão definitivo do Yan)

Estado: **candidato, não aprovado**. O aceite visual é do Yan; CI/gates comprovam funcionamento, não equivalência estética.

## Método (custo 0, sem nova geração)
- `tools/extrair_casa_d.py` extrai componentes independentes de `godot/art/sprites/interior_casa_d.png` (SHA-256 `64bc2b94…c717f1`, conferido a cada execução; o PNG original permanece intacto): piso A/B, rosto de parede, lateral (viga vertical), padieira de porta, soleira (capacho) e 10 móveis/objetos (cama, mesa com lâmpada, 2 banquetas, barril, lareira, prateleira com potes, bancada de pedra, janela, quadro).
- Só recorte por coordenadas fixas e remoção do fundo por preenchimento a partir da borda barrado pelo contorno escuro; sem escalar, recolorir, espelhar ou redesenhar. Peças montadas (rosto, lateral, padieira) = colagem de recortes (coordenadas no `source` do manifesto).
- Procedência: ledger `A_interior_casa_d` (custo registrado na origem; esta extração custa 0). Manifesto: status `candidato`.
- Montagem: o mesmo motor modular (`SalaModular` + `tools/salas_producao.py`) sobre a planta autoral `casa_inicial` (2 cômodos, 1 porta interna), `tools/piloto_casa_casad.py` → `godot/data/pilotos/casa_casad_modular.json`. Novo no motor: `modular.laterais` (peça própria para parede vertical).

## Comparativo (mesma escala 3x, jogador de 28 px ao lado)
`comparativo_casa_d_vs_piloto_3x.png`: A = original; B = piloto modular; C = `interior_mercearia_f1` (arte atual em produção).
Imagem B composta pelo pipeline do motor (`dump_sala.gd`, Godot headless); jogador colado depois. **Não é captura da cena de jogo** (o piloto não entrou em `farm_layout.json`).

| Critério (IV-21) | Veredito | Evidência |
|---|---|---|
| Paleta, contorno seletivo, textura, sombra de móveis e pisos | **Equivalente à casa_d (são os mesmos pixels)** | B vs A |
| Perspectiva frontal 3/4, pixel nativo, escala do jogador | Equivalente | B vs A |
| Paredes (altura/profundidade) | **Inferior**: o motor usa parede de 2 células (32 px) e a casa_d tem ~64 px com vigas e janela; a lareira ficou sem chaminé | B vs A |
| Composição/riqueza (tapete, feixe de luz, sala preenchida) | **Inferior**: sala esparsa | B vs A |
| Planta/divisão de cômodos, circulação, porta interna | Superior à casa_d (2 cômodos com parede física) | gate `check_interiores_modulares` |
| Interiores atuais da mercearia/Teo/oficina/estufa/celeiro (`*_f1`) | **Linguagem diferente da casa_d** (planos chapados, tons laranja/dessaturados) → família a corrigir | C vs A |

Conclusão: o desvio visual anterior (kits PixelLab com paleta autoral) ficou **resolvido para pisos e móveis** neste piloto (pixels da casa_d); falta **altura de parede** (decisão de engenharia: planta de 3 células de parede ou peça de topo/viga), **chaminé/lareira completa**, tapete e feixe de luz. Nada disto é aprovado.

## Limitações honestas
- Piloto não está no jogo (sem captura da cena real; sem teste no S23).
- O catálogo de móveis é doméstico (casa). Para loja/oficina/celeiro/estufa faltam famílias de móveis e materiais: exigem geração. A hipótese a testar é o método `pixen` (o que produziu a casa_d), não `pixflux` com paleta forçada; ver `Obsidian/MM17_CONTROLE_IDENTIDADE_VISUAL.md`. Nenhum crédito foi gasto nesta etapa.
- Uso da `interior_casa_d` como entrada PAGA de referência continua dependendo do fluxo de procedência/allowlist (`tools/ativos_referencia.json`): sem autorização específica registrada, **não** usada.

## Fachada piloto (teste pago único, 1,0 crédito) — **REPROVADA, achado negativo**
- Teste da hipótese "o método `pixen` (que produziu a casa_d) mantém o acabamento": `H1_fachada_casa_p1`, `/create-image-pixen`, 128×128, seed 4101, categoria H1 arquitetura (agora ≈ 28/40), saldo 1003.4 → **1002.4** (reserva 300 intacta). Nenhuma referência/imagem enviada (pixen não aceita).
- Resultado (`fachada_pixen_p1_REJEITADA_5x.png`; arquivo em `art_rejeitados/…`, manifesto `rejeitado`): **acabamento rico (madeira texturizada, contorno escuro, vigas, vidro) mas projeção ISOMÉTRICA em losango** — eliminatória (perspectiva vigente: top-down frontal 3/4 ortogonal). O verificador também apontou contorno preto fechado (98%), 67 cores e 23,3% fora da paleta.
- Causa provável (hipótese, não provada): o corpo do `pixen` descarta `isometric:false`/`shading` e o endpoint não recebe a restrição de ortogonal; sem imagem de entrada o modelo escolhe a vista de canto. A casa_d (interior) funcionou porque a cena frontal de um cômodo não induz isometria.
- Conclusão: **`pixen` não serve para fachadas** com o prompt atual. Não repetir sem mudança de método. Opções (decisão do Yan; não executadas): (a) `pixflux` com `view=side`+`direction=south`+`isometric=false` e paleta autoral extraída da casa_d (exige registrar autorização para usar `interior_casa_d` como fonte de paleta em `tools/ativos_referencia.json` — nenhuma alteração feita); (b) manter a fachada atual `casa_d` exterior e corrigir só volume/base; (c) 1 crédito adicional de pixen com negativo "isometric, diamond, corner view".
- **Fachada representativa: NÃO validada.** Pendência cumulativa.
