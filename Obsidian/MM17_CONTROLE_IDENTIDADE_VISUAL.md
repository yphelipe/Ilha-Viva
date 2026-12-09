# MM17 | Preservação da identidade gráfica durante modularização

Data: 09/12/2026, 19h38 BRT. Yan informou que a arte está mudando e não aceita esse resultado. Na captura às 19h29, aparecem folhas de móveis e montagem compartimentada da mercearia; às 19h31, kits de materiais distintos. As miniaturas permitem levantar suspeita de diferenças de cor, densidade de detalhe e acabamento, mas não medir com precisão o estilo ou afirmar que são definitivas. O último commit publicado observado é 0aed611 (H1-C, CI 48418510953 success), anterior a essas montagens. Saldo publicado anterior 1016,4, reserva 300; gerações locais posteriores precisam de conciliação. Não presumir saldo atual.

## Ação imediata
Suspender novas gerações pagas de kits/mobiliário de interiores dessa abordagem e a substituição em produção até revisar uma amostra. Preservar código, plantas compartimentadas, composição modular, colisão, acesso, animações, arquivos fontes, candidatos e histórico. Não reverter o jogo inteiro, apagar saves ou mudar o ledger para esconder gastos. Manter a produção das demais frentes conforme autorização vigente.

## Critério de retomada
1. Publicar o estado local em checkpoint separado, com provenance, hashes e custos. Recuperar capturas e sprites anteriores para comparação diagnóstica, não como autorização automática de referência paga.
2. Comparar uma única sala-piloto (mercearia) no renderer real em pixels nativos com protagonista, paredes, balcão e móveis, mesma iluminação/zoom da cena anterior. Estudar Stardew sem copiar ativos. Manter paleta autorizada e método oficial do projeto, não introduzir uma paleta incompatível por sala.
3. Exigir parede vertical legível, volume 3/4, rodapé/cantos/aberturas coerentes, contorno seletivo, texturas com detalhe e contraste, móveis em escala, identidade da loja. Não aceitar paredes desenhadas como linhas planas, materiais desbotados, superfícies lisas, sprites recortados com perda de pixels, mudança de câmera ou simples recolor para disfarçar.
4. Validar portas reais, cômodos distintos, circulação e oclusão; preservar os sistemas já implementados. Comparação em cena e revisão do Yan antes de ampliar a mesma linguagem às outras salas. Se falhar, investigar método e corrigir uma amostra, sem multiplicar a falha.
5. Aplicar a mesma exigência aos exteriores: unidade visual entre famílias, silhuetas próprias, profundidade, telhados, implantação, quintais e caminhos.

Este registro complementa as diretrizes permanentes. Não autoriza nova despesa, não altera jogo nem impede tecnicamente o Claude de continuar. A suspensão da família precisa ser comunicada à sessão pelo Yan; conferir novos commits antes de integrar. Branches de trabalho relacionadas: novo-rpg/mm17-interiores-compartimentados e novo-rpg/mm17-exteriores-implantacao.
