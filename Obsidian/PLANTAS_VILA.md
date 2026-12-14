# Vila | Plantas de 14 de dezembro

Candidata sobre f3e5b7b. [Catálogo de referências](MM40B_83_REFERENCIAS.md). Sem geração ou gasto novo. A trava de geração permanece ativa.

![Antes à esquerda e proposta à direita](evidencias/plantas_vila/comparativo.png)

Comparação na escala nativa, com a composição estática do Godot em dump_sala.gd. Sem personagens, iluminação dinâmica ou HUD.

* Teo, 02 e 23. A passagem de duas células ao lado da mesa liga cozinha e alcova. A cama saiu do corredor. A lamparina tem leitura própria.
* Lúcia, 29. O balcão mantém o atendimento. A ala lateral reúne a gôndola, os pedidos e a planta de teste. As leituras são narrativas, sem inventário por prateleira.
* Bento, 35. Do piso de pedra ao anexo de madeira por vão duplo. O molde e o cavalete contam de quem é a encomenda. A função do torno foi preservada.

Gerar com python tools/make_layout.py. Exercitar com godot --headless --path godot -s res://scripts/tests/alas_vila_tests.gd. Houve ida e volta simulada pelas três alas. Rodaram também sala_save, circulacao_vila, lucia_rotina, composicao_vila, mm12, residencia e cena_social em Godot 4.7.2.

Pendente conferir molduras, acabamento dos recortes, câmera, sobreposição dos tapetes e circulação com moradores em Android. Sem aceite visual, APK ou medição de crescimento.
