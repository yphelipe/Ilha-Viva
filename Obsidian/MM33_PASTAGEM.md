# MM33-J3 | Pastagem física e manejo

12/12/2026. Base 22ee286, consolidação da previsão de safra 86d936c com Codex d7ed59b. CI conjunta e revisão visual obrigatórias.

## Estudo direto da referência

Reaberto localmente split_content.apk, 361.158.047 bytes, 3561 membros ZIP. Leitura dos membros XNB, CRC ZIP, descompressão LZ4, conferência de tamanho e tabela completa de leitores. Resultados estruturais, não deserialização refletiva integral:

|Catálogo|Entradas declaradas|Leitores|Payload em bytes|
|---|---:|---:|---:|
|FarmAnimals|14|24|12009|
|Buildings|25|41|23047|
|Pets|3|31|13872|
|FruitTrees|8|25|5286|
|GiantCrops|5|20|3854|
|Machines|39|39|30790|

Leitores distinguem produção animal, gênero, formas de compra, pele, sombra, comportamento e animações; construções distinguem materiais, ocupação, portas, camadas, objetos internos e conversões. Nenhum algoritmo recuperado integralmente ou ativo comercial publicado. Consulta complementar: https://stardewvalleywiki.com/Modding:Animal_data , https://stardewvalleywiki.com/Modding:Buildings e https://stardewvalleywiki.com/Modding:Pets . Os esquemas públicos distinguem consumo de grama, abrigos e estados de comportamento.

## Aplicação autoral

Antes: dois capins de recurso na campina dos zebus, nenhum na área física do galinheiro. Os animais circulavam, mas dependiam da mochila ou silo para alimentação. Agora, candidata:

- 20 touceiras com arte ativa de capim_alto, oito no terreiro e doze na campina. Gerador determinístico, sem mover solo, portas, sólidos ou recursos anteriores. Disponíveis após o circuito de Vola, evitando alterar a economia inicial.
- Animais > Pastagem: permissão explícita persistida, suspensa por padrão. A cada 0,5 s no tick real, busca local de até três passos dentro da área de circulação, raios de 18/36 px. Galinha adulta elegível pela rotação consome uma touceira; zebu consome duas ou nenhuma. Só atores parados em pasto, sem refeição dupla ou geração de itens. No inverno, chuva, neve, noite ou calor forte do zebu, sem pastar.
- A foice disputa os mesmos recursos. Rebrota em seis dias, visibilidade pelo renderer existente. Não modifica rendimentos, preços, qualidade, capacidade, silo ou alimentação própria de pintos e bezerra. Pasto finito é complemento, não autossuficiência.
- Testes de geometria, desbloqueio, clima, ordem de alimentação, transação inteira, produção, save/load, rebrota, tick e UI. Há fixtures de posição: não comprovam que a navegação autônoma encontra todas as touceiras em uma jornada. Movimento dirigido à forragem e animação de bicar/comer ficam pendentes. CI e S23 não testados neste momento. Nenhum crédito PixelLab ou PNG novo.

Próximas lacunas: animais domésticos, outros tipos de pecuária, portas e abrigos físicos, consumo animado e comportamento por espécie. Manter produção original, regras da direção visual e reserva de créditos.


## MM33-J3a | Revisão de CI
Run 49029782194: PASTAGEM checks=51 falhas=0, porém UI geral reprovou por sobreposição entre o texto de cuidado opcional e abrir_pastagem na aba Animais. Botão reposicionado em y159, entre a última linha da ficha e os controles de paginação, sem retirar testes. Nova CI obrigatória.
