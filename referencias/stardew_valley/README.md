# Referências visuais | Stardew Valley (somente estudo)
Material © ConcernedApe. Coletado em 03/12/2026 por `tools/referencias_stardew.py` (base) e `tools/referencias_stardew_ext.py` (expansão), via curl; `manifesto.json` registra URL, bytes, SHA-256 e finalidade de cada item. **Apenas régua mínima de qualidade** (escala, perspectiva, legibilidade, composição, organização do espaço, materiais, densidade). **Não copiar, não integrar ao jogo, não redistribuir.** A pasta fica fora de `godot/`: o Godot não importa e o APK não inclui.

**Total: 466 itens, 21.7 MB, 14 categorias.**

| Pasta | Fonte e conteúdo | Itens | Tamanho | Serve para |
|---|---|---:|---:|---|
| `personagens_npcs/` | wiki: retratos/expressões de NPC (128 px) | 120 | 0.2 MB | personagem, rosto, NPC |
| `mobilia_e_decoracao/` | wiki: camas, mesas, cadeiras, estantes, tapetes | 70 | 0.1 MB | móveis, decoração |
| `arvores_vegetacao/` | wiki: árvores por estágio/estação, plantas, flores | 60 | 0.1 MB | vegetação, ambiente |
| `construcoes_cabanas_e_lojas/` | wiki: cabanas, lojas, estufa, ferreiro | 44 | 1.2 MB | arquitetura, fachadas |
| `animais_e_pets/` | wiki: galinhas, vaca, gatos, cães | 30 | 0.1 MB | fauna, animação |
| `personagem_roupas_chapeus/` | wiki: chapéus, laços, máscaras (≈18 px) | 28 | 0.0 MB | personagem, customização |
| `terreno_e_caminhos/` | wiki: trilhas, pisos, cercas, mapas | 22 | 1.5 MB | terreno, caminhos, cercas, composição |
| `ui_hud_menus/` | wiki: calendário, energia, inventário, ícones de status | 21 | 0.1 MB | UI, legibilidade |
| `construcoes_externas/` | wiki: casa 3 estágios, celeiro, galinheiro, galpão, estábulo | 17 | 0.1 MB | arquitetura, fachadas, composição |
| `interiores_casa/` | wiki: casa em estágios e plantas | 15 | 0.7 MB | interiores, móveis, composição espacial |
| `iluminacao_clima_estacoes_animacoes/` | wiki: clima, estações, animações (gif) | 13 | 0.1 MB | clima, estações, animação |
| `interiores_comercio_servico/` | wiki: ferreiro, clínica, loja, taverna, rancho | 11 | 1.1 MB | interiores, composição espacial |
| `oficial_presskit/` | stardewvalley.net/presskit (imprensa oficial) | 8 | 15.8 MB | composição, ambiente, UI, luz |
| `interiores_galpao_celeiro/` | wiki: celeiro/galinheiro/galpão por dentro | 7 | 0.6 MB | interiores, arquitetura rural |

## Notas de uso
- Algumas imagens do wiki estão ampliadas 3x (ex.: casa nível 1 = 432 px = 144 x 3) e várias são composições com entorno; medidas em tiles têm incerteza declarada (±15%) nas análises.
- **Lacunas declaradas:** não há folhas de caminhada em 4 direções do protagonista nem das animações de ação em fonte oficial; só retratos, ícones, itens e gifs de clima. Isso limita a comparação de animação a observação, não a medida.
- Análises derivadas: `Ilha_Viva_Obsidian/docs/ANALISE_REFERENCIAS_STARDEW_M18.md` (primeira rodada), `ANALISE_COMPARATIVA_POR_DEPARTAMENTO_M18.md` (por frente) e `CHECKLIST_PRODUCAO_REVISAO_M18.md` (critérios de produção/revisão).
- Reproduzir: `python3 tools/referencias_stardew.py && python3 tools/referencias_stardew_ext.py` (exige acesso aos hosts do wiki e do presskit).
