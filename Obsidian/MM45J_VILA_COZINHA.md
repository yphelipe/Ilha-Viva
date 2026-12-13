# MM45J | Da roça à mesa da vila

13 de dezembro de 2026 · YNOVIQ Studios · Base dc4c588 da MM44

## O que muda na carreira

No fogão da casa, a terceira página de Técnicas oferece três preparos que aceitam produtos de diferentes colheitas. Cada técnica produz um prato já conhecido na mochila. O jogador vê quais ingredientes vai gastar antes de confirmar. A despensa só participa se ele escolher essa opção.

| Estação da encomenda | Morador | Preparo que habilita a oferta | Perícia | Ingredientes |
|---|---|---|---|---|
| Primavera | Lúcia | Omelete da roça | Agricultura 1 | Ovo e uma opção entre nabo, tomate e milho |
| Verão | Bento | Bolinho de bagre da feira | Culinária 2 | Bagre e uma opção entre mandioca, batata-doce e milho |
| Outono | Bento | Truta ao molho de laranja, já disponível na MM42 | Pesca 2 | Truta, laranja e uma opção entre milho, mandioca e abóbora |
| Inverno | Lúcia | Caldo da canoa | Pesca 3 | Carpa e uma opção entre milho, mandioca e batata-doce |

O primeiro preparo fica registrado. Na estação correspondente o prato pode entrar na seleção de pedidos do morador conhecido, conforme os recursos disponíveis. O pedido semanal é rotativo. Um contrato ativo conserva seu prazo. O morador recebe o prato da mochila, independentemente da receita usada para a próxima porção.

Há oito falas novas. Lúcia, Teo e Bento comentam a primeira colheita de laranjas, o primeiro composto, o primeiro pinto que cresceu e o primeiro pódio da feira. Cada evento tem dois interlocutores. Cada reação pode ser ouvida uma vez por interlocutor em até quatro dias. Mantêm-se os diálogos especiais e os pontos de amizade. Partidas antigas não recebem lembranças inventadas.

## Testes e medição

No Linux, importar o projeto com Godot e executar `python3 tools/qa_mm45j.py` e `python3 -B tools/test_auditar_conteudo_mm38.py`. Em Godot 4.7.2, as 48 execuções locais passaram. O teste de pedidos somou 77 verificações, o de tópicos 75 e o de preparo e interface 5.234. Os testes das encomendas posicionam a personagem no fogão e no balcão. Verificam a estação, o sorteio real, a persistência e a tentativa de pagamento repetido.

Em prova separada, `tools/rota_mm45j.gd` percorre os lotes de 60, 70 e 80 canteiros. Nos três trajetos, o jogador sai de casa, abastece o regador, pesca nas duas margens, passa pelo exterior da mercearia e pela praça e volta ao ponto inicial. O teste usa a física de deslocamento e simula o sucesso do duelo de pesca. Também há verificação da retomada no dia 69 com os dois protagonistas. Esses ensaios não medem o desempenho no S23.

A exportação de boot da MM44 tinha 34.536.279 bytes. O objetivo progressivo é atingir ao menos 400.000.000 bytes com conteúdo efetivamente usado. Os destinos do mapa permanecem 21 nesta frente. A expansão da costa segue em paralelo. O catálogo de pedidos passou de 36 para 40, as técnicas de 12 para 15. Sem gasto adicional de PixelLab nesta frente.

A auditoria da exportação Android com `--codigo HEAD --sem-recibos` confere os identificadores de sete catálogos contra `tools/conteudo_mm45j.json`. Uma exclusão ou duplicação interrompe essa verificação e exige revisão. Uma substituição que preserve o total também é detectada. Para duas exportações, usar `python3 tools/auditar_conteudo_mm38.py atual.apk --anterior anterior.apk`. Registrar o resultado do pacote gerado e do emulador em separado. A contagem de bytes não comprova a duração da partida.
