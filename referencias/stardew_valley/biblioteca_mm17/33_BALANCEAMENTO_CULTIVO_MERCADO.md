# MM19 | Laboratório de agricultura, qualidade e mercado
Data: 11/12/2026. Base autoral validada f1bf624, CI 48816844767. Pesquisa cumulativa, não nova extração do APK. Binário original indisponível nesta sessão.

## Evidência pública complementar
- https://stardewvalleywiki.com/Modding:Crop_data : crescimento por fases, rebrota independente, exigência de água, quantidade e limites de qualidade por cultivo.
- https://stardewvalleywiki.com/Farming e https://stardewvalleywiki.com/Fertilizer : qualidade é calculada ao colher; fertilizantes de velocidade e qualidade têm papéis distintos; rebrota não é reiniciar crescimento inicial.
- https://stardewvalleywiki.com/Modding:Machines : regras distintas de entrada, quantidade, tempo, efeitos, qualidade, contexto e saída. Consulta de aceitação não deve consumir recursos.
Documentação comunitária consultada 11/12/2026. Não é execução observada no Android. Não copiar dados, fórmulas ou conteúdo do jogo comercial.

## Ensaio reproduzível
tools/lab_balanco_cultivo_mm19.mjs lê os seis cultivos e os preços de Defs e as constantes de mercado de FarmSim; executado nesta sessão pelo mesmo corpo de função JS publicado. Node reproduz localmente o relatório completo. 216 cenários-base + 1080 sensibilidades; quatro épocas de início, 28/112/336 dias e 1/12/48 canteiros. Regrowth 3/5/7/10 dias e hipótese de 25% de unidades premium com +20% de preço, sem estoque por qualidade separado. O ensaio não roda Godot. Rega perfeita, capital e estoque ilimitados, venda imediata, sem adubo, perícias, feira, energia, saúde do solo, tempo de deslocamento ou eventos. Não prever lucro real de jogador nem aprovar balanceamento por este ensaio. Não ativar parâmetros candidatos. Margem = receita menos custo nominal de sementes, não lucro líquido total.

## Resultado: margem anual em 12 canteiros
- mandioca: 8502 moedas; 156 unidades; 936 canteiro-dias de rega.
- batata_doce: 7730 moedas; 120 unidades; 600 canteiro-dias de rega.
- tomate: 5022 moedas; 108 unidades; 648 canteiro-dias de rega.
- nabo: 4740 moedas; 240 unidades; 960 canteiro-dias de rega.
- milho: 4491 moedas; 108 unidades; 648 canteiro-dias de rega.
- abobora: 3393 moedas; 36 unidades; 288 canteiro-dias de rega.
Tomate: 3 dias -> 16606 moedas (204 unidades); 5 dias -> 9684 moedas (120 unidades); 7 dias -> 7656 moedas (96 unidades); 10 dias -> 5172 moedas (72 unidades).
Rebrota frequente elimina parte do custo de replantio e aumenta oferta; saturação reduz margem em volume, mas não basta por si só. Não ativar rebrota sem contrapartida de preço, trabalho, nutrição e arte pós-colheita distinta. Qualidade testada somente como sensibilidade de preço; não há RNG nem lotes reais.

## Contrato para implementação
Preservar identidade base e separar grau de qualidade e variante. Uma única operação de transferência/consumo deve planejar quantidades por lote e confirmar atomicamente. Na migração, todos itens sem metadado tornam-se normais; soma dos lotes == quantidade total em cada compartimento. Nenhuma exceção de remessa, despensa, presente, consumo, culinária, pedidos, máquinas, cartas ou compras. Saturação compartilhada por item base; definir ordenação dos lotes para cotação e liquidação antes de habilitar qualquer bônus. Rebrota exige relógio pós-colheita, arte PixelLab apropriada, rega, previsão de pedidos, sazonalidade, recuperação de save e testes. Máquinas devem reutilizar ObrasProp e reservar entradas/saídas uma vez. Não ativar protótipo antes dos gates.

## Correção concreta
A demanda cheia exibida estava uma unidade abaixo da cotação: fator_mercado usa limite inclusivo, mas demanda_cheia subtraía sem +1. Mantivemos a fórmula econômica e alinhamos a informação ao preço efetivo. 15 novos checks na suíte de profissões cobrem 0/9/10/11/19 de saturação, total cotado e unidade seguinte. Sem alterações de preço, arte, save, esquema, mercado real, sementes ou ledger. Sem Godot local/S23. CI candidata pendente. Não integrar antes de CI verde. O estudo não representa conclusão de toda a engenharia reversa.
