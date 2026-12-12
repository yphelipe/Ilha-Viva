# MM34-C | Vida na praça e controle visual

Base bbaf704 após CI 49030076163, avanço direto de d7ed59b. Sem mescla da candidata de autonomia animal. Arte e inspeção dbf3f08, jogo e testes 657811a.

## Como experimentar na carreira

- Planejar → Rotas → Vola e Tovo. Cada posto concluído libera seu canteiro, inclusive em partidas antigas. Escolha **Ver horta** para seguir a rota até a célula exata. Com a mão, invista um adubo. A parceria fornece a semente. Alterne o regador com a pessoa indicada. A chuva supre ambos os turnos. Sem rega o desenvolvimento para. Na estação incompatível a plantação termina.
- Casa e nascente dão nabo, pasto e acampamento dão milho, pomar e enseada dão batata-doce, rancho e lago dão mandioca, clareira dá abóbora e a cozinha dá tomate. A colheita manual entrega uma unidade e dois pontos de agricultura. Tomate volta ao estágio sem frutos e rende uma segunda colheita após três noites regadas.
- Depois de 28 dias com Mialy, colha um nabo no canteiro de casa. À mesa, a troca com Soa consome um nabo e rende duas sementes, uma vez por safra, como alternativa ao cuidado diário. A atividade sobrevive à separação. Mialy e os parceiros dos canteiros participam pela lógica e pelos textos. Seus corpos novos continuam fora do jogo.
- Terça com sol ou nuvens e sem feira, entre 20h20 e 21h40, fale com Bento ou Lúcia na cozinha da praça quando ambos tiverem chegado. Sirva um nabo, milho ou tomate. Recupera até 25 de energia e acrescenta 15 de amizade a cada um uma vez naquela noite. Os dois caminham pelas rotas existentes, reservam os pés e deixam de atender no interior enquanto estão fora.
- A indicação de manejo acompanha o estado físico do animal. A ração distingue adultas e pintinhos atendidos. Escovação, carinho e alimentação têm respostas próprias. Permanecem a simulação base, o repouso e a marcha do zebu e a imagem estática da galinha. Nenhum novo ciclo corporal, abrigo, adoção ou fachada foi liberado.
- A cobertura de sub-bosque decorativo varia em dez perfis, seguindo as mesmas posições entre estações. A amostra de teste contou 143, 157, 121 e 74 plantas visíveis, da primavera ao inverno. Canteiros reservam o solo e usam os quatro cantos dos terrenos originais. Mantidos interiores separados e as travas por família.

[Guia](evidencias/mm34/roteiro.png) · [Semeadura](evidencias/mm34/semente.png) · [Florada](evidencias/mm34/florada.png) · [Frutos](evidencias/mm34/frutos.png) · [Rebrota](evidencias/mm34/rebrota.png) · [Mesa](evidencias/mm34/troca.png) · [Manejo](evidencias/mm34/manejo.png) · [Caldo](evidencias/mm34/caldo.png) · [Percurso real](evidencias/mm34/encontro.mp4). O teste avança o relógio por três horários e grava 180 quadros da simulação a 10 Hz.

## Triagem conjunta obrigatória

![Godot 1:1](evidencias/mm34/regua_nativa.png)

A cena de auditoria externa do Godot tem 768 × 270 pixels nativos, sem filtros de escala nem ajuste individual. À direita está o interior casa_d original. Lendo da esquerda para a direita, apenas para conferir depois do teste cego:

1. Protagonistas, Teo, Bento, Lúcia, Ria, Soa, Vola segunda tentativa, Tovo e Mialy segunda tentativa.
2. Galinha ativa, duas poedeiras estudadas, pinto, zebu ativo, zebu estudado, maki, camaleão e fody.
3. Dois cães, dois gatos, primeiros estudos de Vola e Mialy.
4. Mesmo instante da caminhada frontal dos sete rigs disponíveis e do zebu. Não há animações para os pilotos rejeitados.

[Medidas por quadro](evidencias/mm34/apoio.json) · [Comparação externa de retratos e corpos](evidencias/mm34/praca.png) · [Ensaio externo de Ria e Soa](evidencias/mm34/visitas.mp4) · [Porte](evidencias/mm34/porte.png). Estes ensaios documentam falhas, inclusive as cinco poses reprovadas após a primeira triagem. Não utilizar como referência de geração. A marcha do ensaio usa quadros já existentes de Ria e Soa. As outras três poses humanas são estáticas.

O estudo anterior de [39 atlas de Stardew Valley](DIRETRIZ_PERMANENTE_IDENTIDADE_PERSONAGENS.md) informa a leitura da silhueta na célula lógica. A comparação usa os dados publicados no projeto, sem importar arte comercial. Nos cinco adultos ativos de frente há 16–18 px úteis de largura, 28–29 de altura e área 332–361 px com alfa acima de 0,1. O limiar do estudo externo é diferente. A mesma régua gráfica precisa valer para todos, com volumes próprios. Os protagonistas ainda têm silhuetas próximas. Ria e Soa preservam as travas anteriores. Conferir contorno seletivo, direção de luz, volume, materiais e densidade contra casa_d e protagonistas. A linha inferior alfa é um apoio observado, sujeito a revisão quando há cauda, ferramenta ou sombra.

| Família | Diagnóstico e correção necessária antes de qualquer série |
|---|---|
| Vola e Tovo | Vola passou de 14×32 para 12×26. Tovo tem 14×30 e área 277. Refazer construção do rosto e ombros na grade adulta, recuperar os cachos e o avental de Vola e a aba e o lenço de Tovo. Conferir correspondência com os retratos. |
| Mialy | Duas imagens com área 152. A primeira tem contorno preto excessivo e a segunda perde rosto e pernas. Construir cabeça, braços e passada infantis em pixels nativos. Removida a exceção experimental de altura por nome. |
| Galinhas e pinto | A ativa mede 11×12, área 74. Primeira tentativa com 75,8% da borda preta, segunda com 15 de altura acima da faixa. Pinto com altura 12 e área 82, maior que a adulta. Recalibrar a dupla com pés e bico legíveis. |
| Zebu | Área 669 contra 438, borda 100% preta. Preservar o rig atual e a leitura da corcova em vez de aumentar cabeça ou saturação. |
| Gato e cão | Primeiros contornos acima de 93% de preto. Gato seguinte com 25 px de largura perto dos 27 do zebu. Cão com patas finas e massa branca plana. Rever caixa torácica, apoio e volume da pelagem. |
| Fauna | Maki com cauda e torso pouco separados. Fody e camaleão com 42 e 61 cores em 92 e 124 px de área. Reduzir ruído e comprovar perfil, apoio no habitat e gesto específico antes de avançar. |

**Lote encerrado.** 16 pilotos PixelLab, 16 rejeitados, nenhum promovido. Saldo 844,6 → 828,6, reserva 300, pendências zero. [Ledger](../ledger/pixellab_ledger.json) e [manifesto](../godot/art/MANIFEST.json). Nenhum gasto após a interrupção. Reabrir somente com método corrigido e triagem do piloto na mesma cena, respeitando os tetos e o aceite de Yan antes das animações. Nenhum piloto substituto validado.

## Reprodução

Com Godot 4.6.3 e o projeto importado, executar os comandos da CI para mm34_tests.gd, visitas_mm34.gd e regua_mm34.gd. MM34_RAIZ aponta para a raiz absoluta e MM34_OUT para uma pasta existente. FILME34 e VISITAS_FILME são pastas opcionais para sequências PNG. Executar python tools/check_apoio_mm34.py e python tools/check_art.py. O primeiro mede 312 imagens e impede a promoção dos hashes rejeitados. As médias de desempenho locais com llvmpipe foram 19,33 ms em repouso e 20,26 ms andando, p95 de 27,06 ms andando. São medidas de desktop. Validar Android separadamente no workflow do commit.
