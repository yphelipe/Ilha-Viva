# MM17-INT | Comparativo: linguagem anterior x candidatos modulares (2026-12-09)

Decisao do Yan (mensagem de 09/12): **parar novas geracoes de interiores**; preservar engenharia modular, plantas, paredes e divisao de comodos; **nao substituir artes anteriores por inferiores**; arquivar as pecas novas como candidatas; nao multiplicar o estilo ate corrigir paleta, contornos, textura, iluminacao, perspectiva e acabamento.

Evidencia: `comparativo_anterior_vs_candidato.png` (mesma escala nativa, 2x/3x sem reamostragem: anterior = `interior_mercearia_f1`, `interior_casa_d`, `interior_oficina_f1`; candidato = casca da mercearia modular + folhas de moveis casa/naval/oficina) e `kits_candidatos_3x.png` (7 kits). Referencia Stardew Valley consultada localmente (`qa_local_stardew/cena_stardew_press_kit.png`, nao versionada) apenas para linguagem (saturacao, contorno, sombreamento), sem copia.

| Criterio | Linguagem anterior (casa_d/mercearia_f1/oficina_f1) | Candidatos MM17-INT | Veredito |
|---|---|---|---|
| Paleta | madeiras em 4-5 tons com variacao de matiz, sombras frias, acentos (colcha, vidro, jarros) | quase tudo no mesmo salmao/terracota (a paleta autoral do pipeline puxa laranja); 2 tons de piso muito proximos; paredes creme chapadas | **inferior** |
| Contorno | contorno escuro seletivo, volumes legiveis | contorno claro/fino em varios moveis; pecas "chapadas" | **inferior** |
| Textura | tabuas com veios, juntas e desgaste; pedra com rejunte | piso repete 32x32 com ruido uniforme; parede creme pontilhada | **inferior** |
| Iluminacao | sombras no piso, luz de janela/lareira, vinheta | sem luz propria nem sombra de contato; tudo na mesma luminosidade | **inferior** |
| Perspectiva | 3/4 ortogonal coerente | 3/4 ortogonal coerente; escala dos moveis ok com o jogador (~28 px) | comparavel |
| Acabamento | cena com objetos pessoais e historia | moveis isolados corretos, mas genericos; "rosto" de parede sem profundidade | **inferior** |
| Estrutura (nao e arte) | uma sala retangular opaca | paredes de 2 celulas, pisos por comodo, portas, circulacao | **superior (engenharia)** |

Conclusao: os candidatos **nao** substituem a arte anterior. Em relacao ao Stardew Valley (saturacao rica, contorno marrom escuro, 3-4 tons com deslocamento de matiz, texturas densas) o resultado ainda esta **inferior**; nada foi aprovado (Yan aprova, Jarbas audita).

## O que foi preservado (engenharia, sem arte nova)
- `tools/plantas_producao.py`, `tools/salas_producao.py`: plantas autorais -> salas modulares (paredes 2 celulas, comodos, portas, moveis por pegada).
- `godot/scripts/world/sala_modular.gd` + suporte em `world_view.gd` (casca por componentes, moveis independentes ordenados por Y).
- Piloto `godot/data/pilotos/mercearia_modular.json` (gerado por `tools/piloto_mercearia_modular.py`), verificado por `tools/check_interiores_modulares.py` e `godot/scripts/tests/sala_modular_tests.gd`.
- O jogo continua com a arte anterior (nenhuma sala modular em `farm_layout.json`).

## Travas
- `tools/bloqueio_interiores.json` (lido por `tools/gen_sprite.py`): bloqueia `kit_*`, `moveis_*`, `interior_*` ate decisao registrada do Yan.
- Custo da rodada: 8 creditos (7 kits + folha de moveis da loja) + 5 (folhas casa/naval/oficina/benef/rural) = 13 creditos, todos arquivados como candidatos; nenhuma geracao apos a decisao.

## Para corrigir antes de qualquer nova geracao (proposta, depende de aprovacao)
1. Paleta: usar como referencia/forca de paleta a propria `interior_casa_d` (aprovada na integracao) em vez da paleta autoral de arquitetura.
2. Contorno e sombreamento: exigir contorno escuro seletivo e 3-4 tons com deslocamento de matiz (como no Stardew) no prompt e no gabarito.
3. Iluminacao: sombras de contato e luz de janela fazem parte do kit (pecas `sombra_*`), nao do jogo.
4. Texturas: pisos com 2+ variacoes de tabua e juntas; paredes com rodape e friso diferenciados.
5. Comparar **no jogo** (captura da cena, mesma escala) ao lado da linguagem anterior antes de integrar.
