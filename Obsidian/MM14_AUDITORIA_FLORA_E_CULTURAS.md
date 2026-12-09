# MM14-A | Auditoria das novas famílias e regressão agrícola

Base: `25f57bc`, 09/12/2026. CI do Claude: run 48315359056, success. A auditoria não substitui teste no S23 ou aceite do Yan. Nenhum crédito consumido.

## Amostras vegetais inspecionadas diretamente (PNG original)
- ravenala_f1: reprovada como representação da ravenala; copa radial semelhante a palmeira comum, não o leque plano de folhas largas e pecíolos convergentes. Não integrar nem multiplicar a família.
- baoba_f1: reprovada como baobá de Grandidier; tronco fino, sinuoso e ramificado baixo, perdendo a silhueta monumental da espécie. Não integrar; reservar a espécie para região seca oeste/sudoeste ou exemplar cultivado explicitamente justificado.
- bananeira_f1: candidata, cacho reconhecível, porém folhas estreitas e pseudocaule reduzido; comparar com protagonista e corrigir se não ler como bananeira no zoom real. Quintais/pomar manejados, não floresta genérica.
- bambu_f1: candidato; colmos segmentados identificáveis, mas esparsos; avaliar densidade, altura e base física; bordas e bosques em grupos com espécie/habitat definidos.
- hibisco_f1: candidato; flores reconhecíveis; usar como arbusto ornamental de quintal, verificar contraste e tamanho em cena, não presumir espécie endêmica.
- samambaia_f1: manter rejeição do Claude; amostra estreita, sem massa convincente de frondes. Não repetir prompt sem guia de silhueta.

Fontes consultadas em 09/12/2026: Royal Botanic Gardens Kew, https://www.kew.org/plants/travellers-palm (leque foliar, folhas largas, polinização por lêmures); https://www.kew.org/plants/giant-baobab (tronco espesso, copa alta horizontal, sudoeste); Missouri Botanical Garden, https://www.mobot.org/MOBOT/research/vegmad/types.shtml (gradiente de floresta úmida oriental, floresta decidual ocidental e vegetação seca do sul/sudoeste). A ilha é fictícia: usar estes gradientes como referência, não alterar automaticamente clima/estações ou implementar espécies sem estudos. Ravenala não significa palmeira; não assumir que todas as espécies do gênero compartilham o mesmo habitat.

## Regressão agrícola
A leitura de defs.gd confirma quatro estágios visuais por cultura (oito no total), seis dias de milho e oito de abóbora. O longrun anterior só plantava nabo/tomate. O novo candidato acrescenta um terceiro perfil de 3 anos que compra, planta e colhe milho/abóbora respeitando previsão sazonal; os dois perfis anteriores permanecem. MM05 agora exercita compra/entrega, plantio, seca, rega, maturidade, save no meio do ciclo, remessa e virada de estação para ambas. Não afirmar validação antes de CI. Preços atuais (sem bônus): milho 42 de lucro por ciclo, 7 por dia; abóbora 95, 11,875 por dia; tomate 47, 7,833 por dia; nabo 22 por ciclo comprando pacote, 5,5 por dia. Valores não consideram trabalho, risco, energia, fertilizante ou feira. Não mudar preços sem simulação comparativa. Novas receitas, fauna, interiores contínuos e moradores caminhantes permanecem frentes abertas.

## Orçamento
Saldo verificado no ledger em 13:42 UTC: 1098,4; reserva 300. Lote F: 75/120 (arquitetura 15/22, vegetação/terreno 13/25, personagens 21/28, culturas 16/20, fauna 0/15, objetos/UI 10/10). Restam 45 por categoria, não fungíveis. D/E remanescentes separados. Não autoriza geração extra. Prioridade: corrigir silhuetas eliminatórias antes de multiplicar; desenvolver fauna e interiores/rotinas em paralelo à produção de cena.
