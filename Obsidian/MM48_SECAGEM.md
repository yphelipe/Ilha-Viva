# MM48 | Secador do cais e Serões da ilha

13/12/2026. Base 573f4c4 da Feira das Marés. A [prova Android MM47](https://github.com/yphelipe/Ilha-Viva/actions/runs/49120687640) usa um APK ARM64 assinado de 40.626.033 bytes. A variação da MM48 exige uma nova exportação assinada. A meta de 10 MB adicionais equivale a 50.626.033 bytes ou mais.

## O que procurar na cena

A faixa de água de colunas 70 e 71 nas linhas 65 a 67 recebe as estacas do Secador. O caminho pelo norte termina em (70,64). A segunda bandeja fica um passo a leste. A estrutura aberta combina peças PixelLab já presentes no projeto. A comparação com a tela da feira da MM47 orientou a escolha do espaço. A fileira de circulação permanece livre, com as bandejas voltadas para o usuário e o toldo do lado do mar. O varal e a canoa da primeira distribuição foram deslocados para separar os volumes. Sem nova colisão em terra ou alteração das correntes. Revisar as nove cenas em escala nativa e ampliada, com destaque para a distinção entre carga e produto na bandeja. Não há aprovações artísticas implícitas.

O lote exige insumo, lado, mão e direção corretos. Proteções contra repetição incluem dia, etapa, carreira e total de ciclos. A transação de estoque precede a mudança da obra. Uma recarga recupera etapa, ingrediente, dia e número de vezes que o jogador retirou o produto. Custos e receitas em [[GDD_FAZENDA]]. Maré e chuva não removem lotes sob a cobertura.

## Provas reproduzíveis

- Após importar o projeto, executar `python -B tools/qa_mm45j.py` e `python -B tools/check_mundo_mm24.py`.
- Usar `tools/conexoes_costa_mm46.gd` com os dois valores de ROTA_AVATAR. Com sol, 30 idas e voltas por protagonista. O guia desvia de Teo perto da nascente. A rota continua temporária.
- O runner gráfico de `tools/qa_mm45.sh` produz imagens em `qa_out/mm45/secador` e a página de instruções em `qa_out/mm45/guia47`. Os ensaios dirigidos usam materiais e posições preparados. A avaliação no S23 permanece separada.
- Partituras em `tools/partitura_mm48.py`. Conferir os oito arquivos Vorbis distintos e os seis cantos anteriores no APK com `tools/auditar_conteudo_mm38.py`. O menu de Serões libera 16 minutos e 26 segundos ao cumprir todos os marcos.
- A tarefa de arte da Casa das Redes usa a própria branch. O único responsável pela chamada paga é o Codex dessa tarefa. Esta branch não executa geração paga.
