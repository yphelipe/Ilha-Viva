# PF-38 | Diagnóstico da expectativa de bem-estar

Base publicada: `a6fc4406f2856d78cb9eb97ffdff1819c673788c`. Engine Godot 4.6.3. Cada execução usou diretórios XDG separados. Esta pasta fica fora das evidências finais versionadas; os diretórios XDG não fazem parte do pacote de provas.

## Causa reproduzida

O teste original completo terminou com exit 1 e uma falha: fração alimentada de 0,1618123 para 0,1231878. São a mesma galinha, id 111, e o mesmo horário, 06:30, nos dias 102 e 107. `welfare.fed` é a fração de ingestão desde a meia-noite, sem incluir reservas ou consumo dos dias anteriores. O denominador nutricional permaneceu 0,03708 kg C; nenhuma mistura de espécies explica o resultado.

Sem ração, a ave come sementes na posição externa da porta e acumula 0,006 kg C nos primeiros 30 minutos diurnos. Com ração, primeiro caminha ao cocho externo e acumula 0,004567804 kg C nessa janela. A ave chegou ao ponto (1272, 352), retirou 0,108271216 kg C de ração nos três dias e aumentou sua reserva. Porta fechada não separa a ave externa do cocho externo. Validação e C/N permanecem corretos.

O probe pareado preserva estado, relógio e posição iniciais. O controle sem ração também come sementes e pode ter fração maior, embora sua reserva seja menor. Aos 180 minutos, a diferença de reservas coincide com a assimilação de ração e sementes, com erro de 8,67e-17 kg C. Não há prova de falha de acesso ou metabolismo nesse caso. O fallback geométrico é de modelo, sem substituir a prova física da cena.

## Correção restrita ao teste

Somente `godot/scripts/tests/progress_tests.gd` foi alterado. A comparação usa dois clones reais, com e sem abastecimento, durante os 300 minutos já definidos por `Fauna.FEED_MINUTES`. Não altera posição, reserva, idade, relógio, fisiologia ou limiar nutricional.

O braço com ração compara sua fração final com a própria inicial, no mesmo dia, e exige consumo real com débito C/N do cocho igual à ingestão registrada. O ganho de `fedToday` corresponde à ração ingerida. O controle exige zero consumo de ração, sem pressupor que sementes alimentam menos. Ambos preservam a mesma ave viva e os balanços. Os três dias e o horário da fixture original continuam executados separadamente, com provas de consumo, identidade, sobrevida e C/N. Os demais testes foram preservados.

O teste completo corrigido passou em 2,069 s: `M06_PROGRESS_OK`, zero falhas, exit 0, sem erros de script ou limpeza. A refeição medida passou de 0,1618123 para 0,9861867 e consumiu 0,030567804 kg C e 0,001940813 kg N. Os scores históricos 0,50 e 0,47 continuam no log como medições de manhãs distintas. `notes.welfare_case` registra os relógios, posições, porta, estoques e identidade de cada braço.

## Arquivos

- `original-progress.log` e `original-result.json`: execução integral antes da correção, com hashes antes/depois.
- `progress_probe.gd`, `probe.log`, `probe-result.json` e `probe-execution.json`: instrumento externo e trace, sem editar produção.
- `analysis.json`: conclusão inicial somente de leitura, incluindo pareamento e escopo.
- `fixed-progress.log`, `fixed-result.json` e `final-result.json`: execução integral após a correção, notas, hashes e confirmação de produção/dados inalterados.
- `progress_tests-before.gd`, `progress_tests-after.gd` e `progress_tests.patch`: versões exatas e diff para revisão.

Nenhum commit foi feito. O indicador geral de bem-estar ainda usa ingestão diária e contribuição estrutural da segurança; isso não é prova de condição corporal ou abrigo físico. Essas semânticas de apresentação não foram alteradas nesta correção de fixture.
