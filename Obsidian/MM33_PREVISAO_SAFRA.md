# MM33-J | Cultivo real, agenda de colheitas e produção

12/12/2026. Base 4f56368, CI 49023350298 concluída com sucesso (testes e APK). CI regional 49023029290 também verde. Candidata separada para não interferir no Codex.

## Nova análise direta do APKS

Arquivo Stardew Valley_1.6.15.3_245(1).apks recuperado da Library, 419.940.074 bytes, ZIP completo (base, arm64, conteúdo e manifesto). split_content.apk extraído com CRC conferido, 361.158.047 bytes e 3561 membros. Data/Crops.xnb foi descomprimido LZ4, cabeçalho e 18 type readers conferidos. Modelo refletivo percorrido registro a registro, incluindo listas de estações e fases, rebrota, regras locais, colheita, qualidade e tintas. 50/50 chaves únicas, cursor final 8689/8689 bytes. Nenhum catálogo ou sprite comercial publicado.

- Fases de crescimento: 25 entradas com cinco, 20 com quatro, quatro com duas e uma com três. Soma de dias: mediana 8, intervalo 3 a 28.
- 16 culturas com rebrota, 3 elevadas, 2 de várzea, 1 sem necessidade de rega, 2 com regras de localização, 5 colheitas de método distinto (foice), 10 com rendimento variável. 42 têm uma estação, 4 duas, 1 três, 3 quatro. Dois registros com limite máximo de qualidade.
- Data/Furniture.xnb: 645/645 entradas string/string, cursor 76564/76564, contagem por tipo: 181 decoração, 177 quadros, 82 tapetes (440/645); 44 mesas, 37 cadeiras, 22 camas; outros tipos somam 102. Isso descreve variedade do catálogo, não a densidade de um interior.
- Cabeçalhos refletivos, não deserialização integral: 14 FarmAnimals (24 leitores), 25 Buildings (41), 8 FruitTrees (25), 5 GiantCrops (20), 18 HomeRenovations (12), 39 Machines (39), 91 Locations (36), 807 Objects (23), 3 Pets (31), 77 Shops (30). Não afirmar que todos os algoritmos foram recuperados.
- Referência de esquema consultada: https://stardewvalleywiki.com/Modding:Crop_data ; comparação de planejamento: https://stardewvalleywiki.com/Crop_Growth_Calendars ; estruturas relacionadas: https://stardewvalleywiki.com/Modding:Buildings e https://stardewvalleywiki.com/Modding:Animal_data .

## Aplicação autoral

O catálogo local tem seis culturas de 4 a 8 noites. A consulta previsao_plantio calcula plantio novo; resumo_lavoura conta o estado de hoje. A nova tela Planejar > Prever colheitas compara o primeiro dia de maturidade de cada canteiro, com rega manual diária versus sem rega manual, incluindo chuva, irrigação finita, adubo já aplicado e retenção de solo. A ordem da noite e da perda sazonal segue FarmSim. Usa cópias do solo e reservatório e as funções reais ManejoSolo.noite e Irrigacao.amanhecer, sem criar novo esquema, mudar economia ou salvar.

O horizonte é hoje + sete dias. Culturas maduras, vasos, ovos em incubação e produtos pendentes entram na data de disponibilidade, uma vez. Contagens de campo/vasos são plantas, não garantia de quantidade final; produtos são unidades. Não prevê novos plantios, novas coletas, compras, adubo ou expansão. Não simula mudanças futuras de melhorias ainda não instaladas; perdas são somente de plantas que não chegaram a ficar maduras no cenário. No quadro sem rega manual, chuva e irrigação existente continuam funcionando.

Testes: previsao_safra_tests.gd compara consulta com amanhecer real, perda sazonal, chuva, irrigação finita, maturidade única, adubo, fila, UI e captura. CI conjunta ainda necessária. Sem Godot local, sem teste físico S23, zero créditos PixelLab. A missão de Codex permanece focada nas famílias visuais, fauna, arquitetura e personagens. Não duplicar este planejador.

## Próximas aplicações do estudo
Separar estágio de arte, idade, rebrota, método de colheita e regras de água/estação em contratos próprios, quando houver arte original aprovada. Expandir culturas com lógica agronômica autoral; não importar valores, nomes de dados ou assets da referência. Para móveis, separar decoração não bloqueante, assentos, trabalho, armazenamento e superfícies personalizáveis. A implementação de novos assets pertence à MM33 do Codex, respeitando as travas.


## MM33-J | Integração da previsão de safra
Commit 86d936c aprovado em CI 49025137182 (testes e APK). Incorporado sobre d7ed59b (Codex: CI 49027253653 e boot 49027253662 verdes). Mantidos circuitos, rotas, paisagem, animação por deslocamento, artes candidatas, ledger e todos os testes. Validação conjunta obrigatória.
