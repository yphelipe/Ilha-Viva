# MM22-B | Receitas, transações e conservação de produtos
Data 11/12/2026. Base MM22-A 536452ab6fa006aaf9f9b51c929cf0f0677af6c7, CI 48884975868 verde, APK 16573019082. Aplicação autoral dos contratos de inventário e produção estudados nos relatórios 31, 33, 34 e 37. Não houve nova análise binária nesta rodada.

## Interface da produção
Cozinha tinha altura proporcional à maior categoria de receitas. Com mais de oito receitas começaria a ultrapassar o viewport lógico. Agora painel fixo 424x240, seis receitas por página, navegação com contador, limites e reset ao trocar de categoria. Opções explícitas de lote e despensa permanecem; a consulta/paginação não consome. Nenhum prato novo, arte ou preço alterado.

## Contrato EstoqueTx
O modelo existente usa contagens por ID em mochila, despensa e remessa. EstoqueTx planeja todas as mudanças antes de confirmar na mesma chamada síncrona. Verifica identidade, quantidade integral finita dentro de faixa, estoque anterior suficiente, saldo final e referências distintas de compartimento. Não usa crédito previsto para satisfazer débito; preserva zero da mochila e remove zeros tocados nas fontes esparsas. Sem espera, callback ou plano externo reutilizável. Planejamento é puro. Limite de 2^31-1 por pilha é proteção numérica já adotada em receitas/despensa, não nova capacidade de gameplay.

Aplicação:
- Remessa: cotação e distribuição usam o mesmo plano; se a retirada exceder pilha, não altera mochila/remessa. Preço e saturação continuam em FarmSim.
- Despensa: movimento entre compartimentos passa pelo helper, preservando o gate físico e retorno original.
- Cozinha: mantém planejador de receitas e autorização explícita; aplica conjuntamente retiradas de mochila/despensa e saída antes de XP/eventos.
- Beneficiamento: reserva ingredientes antes de iniciar; recolher todas as saídas prontas ou recusar sem perder lotes. Estufa: reunir colheitas antes de aplicar entrada e conceder XP/estatísticas. Sem recolhimento parcial.

## Gates
Economy: 150 combinações de duas pilhas pequenas, alias, números inválidos, ID desconhecido, overflow, entrada não financia débito, roundtrip de remessa grande. Receitas: todos os botões acessíveis em páginas reais, opções não alteram estado, troca de aba, layout da segunda página. Obras: dois produtos prontos com uma saída cheia, save da fila recusada, retomada e recolhimento único; estufa mantém vasos e XP quando não cabe. Testes antigos preservados.

## Limitações
Ainda não há lotes por qualidade nem reserva persistente de saída com metadados próprios. Vários fluxos que escrevem diretamente em inv continuam fora do helper (recompensas, compras, entregas, pesca, coleta, colheita comum, presentes etc.); não declarar conservação global. O save atual também precisa revisão de validação de inventário legado antes de migração. Sem novas quantidades/valores econômicos, mapa, schema ou arte, zero PixelLab. Sem execução local do Godot, aceite visual ou S23. Validar CI antes de promover; falhas devem corrigir causa, nunca baixar gate.
