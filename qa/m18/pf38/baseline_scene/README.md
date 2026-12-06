# PF38: sonda inicial de chegada, fonte cd21c4b

Cópia literal da sonda da raiz sobre `cd21c4b230e708315c996f307a91732fb880fe71`, antes das correções de PF38. A ave comprada não foi reposicionada pelo roteiro; o herói foi colocado fora da rota para permitir observação.

Em 7.200 passos físicos de 1/60 s, com 120 minutos de jogo simulados, a ave foi de `(735, 438)` a `(735, 440.076)`, percorrendo **2,075958 px** de recuperação física da caixa. O cocho ficou em **0,378 kg C**. O estado foi validado; o ensaio terminou com exit 0, o que significa conclusão da sonda e não aprovação da chegada.

O aumento de `fedToday` nos samples veio sem retirada do cocho; não o apresente como consumo da ração comprada. O campo `open_door_sweep_blocked` é uma única consulta diagnóstica e não isola o colisor responsável. O conjunto não prova sozinho uma falha da geometria do vão. Sem imagens, sem prova de legibilidade e sem aprovação humana.

`report.json`, `run.log`, `execution.json` e `probe.gd` são cópias byte a byte. Caminhos absolutos dentro do comando e do `out` do probe são proveniência da sessão. Para repetir, use o script em uma cópia temporária com saída própria; o manifesto mapeia os arquivos persistidos com caminhos relativos à raiz. Dados XDG e o diretório `setup` não fazem parte deste pacote. A prova final de cena permanece sob responsabilidade da raiz e não foi alterada.
