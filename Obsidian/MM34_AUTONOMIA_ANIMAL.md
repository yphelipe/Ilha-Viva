# MM34-J | Busca dirigida de alimento e estudo de animação animal

12/12/2026. Base bbaf704. A CI 49029117368 da consolidação MM33-J2 terminou verde; a candidata de pastagem 2ff6e7b passou 51/51 testes específicos, mas falhou na verificação de sobreposição da UI (49029782194). Correção bbaf704, CI 49030076163 a verificar. Esta frente não altera a branch Codex.

## Estudo direto

Nesta rodada o APKS montado estava parcial (278.659.072 bytes); não declarar validação do contêiner inteiro. O split_content.apk local de 361.158.047 bytes abriu como ZIP de 3561 membros. Foram relidos FarmAnimals, Buildings e Pets com LZ4 e tabelas de leitores. A análise nova percorreu o conteúdo de 43 XNB da pasta Animals, formato 0, um nível de textura, CRC ZIP, tamanho XNB e payload íntegros. Nenhum PNG ou pixel publicado.

As dimensões de 32 bits do formato Android apresentaram palavras altas não nulas em 40 arquivos. As palavras baixas correspondem exatamente ao tamanho de buffer RGBA, e em todos os 40 casos os pixels com alfa não nulo ficam dentro do retângulo indicado pelas palavras altas. Três arquivos não têm esse auxiliar. Isso é evidência empírica de área útil, não especificação formal do formato. Não usar dimensões compostas como tamanho de sprite.

|Buffer alocado|Quantidade|
|---|---:|
|64×128|12|
|64×256|3|
|128×256|16|
|128×512|11|
|256×128|1|

Exemplos de grades hipotéticas com área útil e recorte por célula: aves pequenas 4×7 de 16 px (28 células não vazias), variantes de 4×14 (56), quadrúpedes de fazenda 4×5 de 32 px (20), pets 4×8 ou 4×9 de 32 px (32–36 posições). Não assumir uma célula = um quadro distinto ou identificar semântica apenas pela ocupação. A documentação pública confirma que movimento, ações específicas e alimentação são linhas diferentes, e admite variações de direções e tamanho de quadro. Fontes: https://stardewvalleywiki.com/Modding:Animal_data e https://stardewvalleywiki.com/Animals . O original também distingue ingestão, amizade, bem-estar, crescimento e acesso ao abrigo.

No manifesto atual do Ilha Viva, há uma galinha ativa de 11×12 px sem ciclo próprio e 36 arquivos de 48×48 do rig de zebu. Não é prova de aprovação artística ou de equivalência de animações. A nova especificação para o Codex é medir caixa alfa útil, pé/pata de apoio em cada quadro, manter tamanho de canvas e âncora por rig, separar caminhada, repouso e bicar/comer, testar transição em movimento. Não usar as texturas comerciais nem impor seus números às nossas escalas. O script tools/lab_xnb_animais.py reproduz os agregados sem exportar ativos.

## Produção autoral

Pastagem optativa passa a orientar a próxima galinha faminta da rotação para capim existente, usando o BFS de circulação. Zebus comprados recebem destinos onde há duas touceiras ao alcance e pegada livre. BFS restrito à campina, subpassos de 1 px, velocidade e animação por distância existentes, colisões dinâmicas e reserva de destino contra outro zebu. Em alvo bloqueado, retorna à rotina e tenta novamente. Alvos expirados por coleta, alimentação, chuva, noite ou suspensão são descartados. Não altera save de posição, consumo, economia, portas, mapa, clima, nem aumenta a quantidade de capim. O consumo ainda acontece exclusivamente pelo teste local do MM33-J3. Crias e fauna silvestre não recebem esse comportamento.

A suíte autonomia_animal_tests.gd usa atores iniciados em posições naturais, escolhe forragem distante alcançável, testa ausência de débito ao planejar, cancelamento, deslocamento real e ingestão, limites de passos e estado satisfeito. Ensaio do zebu isola um animal comprado, sem fauna ambiente; as suítes anteriores cobrem a circulação com fauna. Não é prova de que todos os animais se alimentam em toda combinação de mapa e clima. CI e inspeção visual ainda pendentes. Não houve teste físico no S23, geração PixelLab ou animação nova de comer.


## MM34-J1a | Diagnóstico e correção candidata
CI 49030873975: AUTONOMIA_ANIMAL checks=21 falhas=2, ambas na alimentação/saciedade do zebu. CI de bbaf704 (49030076163) verde. Inspeção identificou que F._centro usa âncora humana y+14, enquanto os zebus usam y+8; a escolha de par do teste não usava o mesmo centro da navegação. Também foi encontrada possibilidade de movimento aleatório durante espera de replanejamento. A correção usa centro animal único, valida subpassos em todas as arestas da busca, admite sementes de rota alcançáveis da posição real, espera sem caminhada aleatória quando bloqueado e cancela caminho antigo ao interagir com jogador. Mantém as 21 asserções e registra diagnóstico em caso de falha. Causa final do cenário ainda não comprovada por execução; CI nova obrigatória. Sem alterar mapa, rendimento ou custos.
