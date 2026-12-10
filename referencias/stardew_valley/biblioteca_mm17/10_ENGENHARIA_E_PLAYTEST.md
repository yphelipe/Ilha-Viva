# Engenharia, comparação e garantia de qualidade

Transformar observação em testes, preservar arquitetura existente e provar experiência real.

## Fontes e observações de estudo

| ID | Fonte | O que observar |
| --- | --- | --- |
| E01 | [Godot 4.6: performance](https://docs.godotengine.org/en/4.6/tutorials/performance/index.html) | Perfil, gargalos e medição. |
| E02 | [Godot 4.6: TileMapLayer](https://docs.godotengine.org/en/4.6/classes/class_tilemaplayer.html) | Camadas, desenho, colisão e ordenação. |
| E03 | [Godot 4.6: Sprite2D](https://docs.godotengine.org/en/4.6/classes/class_sprite2d.html) | Âncora, regiões, textura e quadro. |
| E04 | [Godot 4.6: cenas versus scripts](https://docs.godotengine.org/en/4.6/tutorials/best_practices/scenes_versus_scripts.html) | Composição e responsabilidades. |
| E05 | [Changelog Stardew 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/) | Evolução, correções e manutenção de longo prazo. |
| E06 | [MDA](https://aaai.org/papers/ws04-04-001-mda-a-formal-approach-to-game-design-and-game-research/) | Da intenção à mecânica e resultado observável. |

As fontes são um índice de estudo, não transcrição nem comprovação de que todos os vídeos/galerias foram analisados quadro a quadro. Os critérios abaixo são decisões/propostas da equipe Ilha Viva, não citações do criador.

## Critérios de produção

- Não copiar engine ou código de Stardew. Godot e simulador atuais permanecem; preservar schemas, IDs e saves.
- Arte técnica: medir pixels úteis, âncora, proporção, colisão, oclusão e compare em cena. Não substituir revisão humana por testes.
- Antes/depois com mesmo zoom, hora, clima e região. Comparar movimento, não só fotografia favorável.
- Evidência completa: cena, testes positivos/negativos, simulação, CI, APK, perfil de desempenho, avaliação humana e aceite de Yan quando disponível.

## Evidência obrigatória

Roteiro primeira semana, estação e anos; medir CPU/GPU, memória, carregamento, frametime e estabilidade no Android. Não declarar paridade sem prova.

Aplicar a ficha de comparação em 11_PROTOCOLO_COMPARACAO.md. Nunca usar mídia comercial como entrada PixelLab, copiar sprite, mapa, diálogo, trilha ou código.
