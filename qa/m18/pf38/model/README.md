# PF-38: modelos de manejo

Base: `cd21c4b230e708315c996f307a91732fb880fe71`. Ensaios locais em Godot 4.6.3. Os seis arquivos finais de entrada foram conferidos byte a byte contra a fonte publicada `a6fc4406f2856d78cb9eb97ffdff1819c673788c`. Os resultados de CI pertencem ao fechamento da raiz; este diretório não declara APK nem aprovação física/artística.

## Causas e correções

- A galinha entregue mantinha o lar no portão. A busca de alimento ignorava o cocho, e o LOD só procurava células de solo. O percurso agora usa destinos canônicos e segmentos transitáveis, com velocidade e minutos limitados. A cena fornece sua física real; o modelo isolado usa geometria dos JSONs.
- Ração, frio e proteção eram concedidos por proximidade ampla ou estado global do prédio. O cocho real é externo, com alcance curto e dono; abrigo exige posição interna; proteção contra raposa exige também porta fechada. Novas galinhas e galos nascem seis pixels ao sul da caixa, sem reposicionar saves.
- A virada ainda acrescentava até oito intervalos de alimentação sem tempo decorrido. Isso foi retirado somente para aves próprias em campanha. A consulta incremental também interrompia uma refeição iniciada ao cruzar 90% da reserva; agora ela completa o alvo fisiológico existente dentro do tempo e estoque disponíveis. Preços, necessidades, teto diário, probabilidades de postura e parâmetros de predador não mudaram.

## Evidência

| Ensaio | Resultado real |
|---|---|
| Suíte dedicada atual | 133 verificações, 0 falhas, exit 0 |
| Mesma suíte contra modelos originais de cd21c4b | 133 verificações, 39 falhas esperadas, exit 1 |
| Primeiro dia PF-37 | 87 verificações, 0 falhas, exit 0; galinha viva no dia 136 |
| Virada, antes | 0,04 kg C extra sem minutos de comer; 126 verificações, 2 falhas |
| Só retirada do complemento diário | Extra 0; 126 verificações, 1 falha de produção, expondo a interrupção da refeição |
| Refeição parcial, antes/depois | 133/2 para 133/0; alvo 0,03708 kg C, ingestão após 240 min de 0,03423 para 0,03823 |

As 39 falhas negativas são asserções, não 39 defeitos distintos. Na cópia isolada, WorldSim, Fauna e Campaign permanecem byte a byte na base; apenas o teste e os novos PoultryCare/AnimalRoute foram copiados para compilar as comparações. `repro_baseline.gd` reproduz o diagnóstico inicial na base, incluindo a constante antiga de alcance, e não é o executor da versão corrigida.

No ciclo final de 36 dias, uma galinha produziu 27 ovos, permaneceu viva e consumiu 1,37638 kg C da ração paga. O maior residual de C/N ficou abaixo de 1,55e-11. A rotina abre a porta durante o dia e só fecha depois da entrada espontânea. Compra, ração e recursos vêm do primeiro dia real; nenhum animal, alimento, dinheiro ou deslocamento é concedido nesse percurso.

## Limites e reprodução

As fixtures espaciais isoladas comparam dono, reforma, distância, frio e predador; elas não provam caminhada. O percurso, o teste da refeição e os ciclos de 36 dias não atribuem posições às aves. A geometria isolada não descreve toda decoração procedural/fachada; o harness de cena verifica essas colisões com o adaptador físico. A equivalência de velocidade por minuto é de 1×; a separação herdada entre relógio acelerado 10×/60× e animação física permanece declarada.

Saves antigos válidos não precisam de campos novos. Posição, identidade e matéria permanecem; lar é retomado pelo manejo, e a migração anterior de layout continua inalterada. Uma posição antiga sobreposta a um sólido não é teleportada pelo modelo isolado; a cena usa sua recuperação física. Não há alegação de S23, arte humana ou equivalência total entre LOD e a cena.

Executar `Godot_v4.6.3-stable_linux.x86_64 --headless --audio-driver Dummy --path godot --script res://scripts/tests/husbandry_tests.gd`. Marcador: `PF38_HUSBANDRY_OK`. O JSON local contém comandos, resultados, hashes dos logs e dos arquivos finais; regressões adicionais e inspeção visual pertencem à integração da raiz.
