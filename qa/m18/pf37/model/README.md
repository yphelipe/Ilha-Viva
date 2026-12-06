# PF-37: primeiro dia e continuidade dos modelos

Evidência local sobre a base `c2834dc35e423ddab70a94171362439b1a65e146`, com Godot 4.6.3, execução headless, áudio Dummy e XDG isolado. Fonte final publicada: [3ff8d3c8e9f5c9dfe662cb63074be16295a1e719](https://github.com/yphelipe/Ilha-Viva/commit/3ff8d3c8e9f5c9dfe662cb63074be16295a1e719). Os hashes dos arquivos testados, dos cinco logs e os resultados locais completos permanecem em [resultado_modelo.json](resultado_modelo.json).

## Três causas reproduzidas e corrigidas

1. **Virada dos moradores:** `Moradores.step` passava o subestado de moradores a `daily`. Depois do primeiro sono, o mundo estava no dia 101, os moradores no dia 100 e aparecia `moradores.moradores` no save. A chamada recebe agora o estado raiz.
2. **Save inválido depois de vender madeira:** uma encomenda natural de Tobias retirava 4 kg C e pagava 8 moedas, mas a identidade da madeira ignorava a venda. O save falhava com `madeira: 10.575 vs 6.575`. A entrega registra `soldWoodC/N`, e a identidade inclui essa saída específica, preservando `woodTakenC/N` e a validação de corrupção.
3. **Encomenda de cultivo impossível no prazo:** a primeira colheita de alface liberava todos os cultivos. Helena pediu feijão no dia 127, com prazo 133, enquanto o primeiro plantio só poderia amadurecer no dia 152. O histórico agora é por produto colhido; saves antigos usam evidência específica do lote de origem `land` ou do canteiro com `cutDay` associado à cultura.

## Resultados locais preservados

| Log | Resultado observado |
|---|---|
| [first-day-current.log](first-day-current.log) | 87 verificações, 0 falhas, exit 0, `PF37_FIRST_DAY_OK` |
| [first-day-baseline.log](first-day-baseline.log) | Mesma versão do teste na base isolada: 83 verificações, 13 falhas de asserção esperadas, exit 1 |
| [encomendas-current.log](encomendas-current.log) | 0 falhas, exit 0, `M11_ENCOMENDAS_OK` |
| [servicos-current.log](servicos-current.log) | 0 falhas, exit 0, `M08_SERVICOS_OK` |
| [campaign-current.log](campaign-current.log) | 0 falhas, exit 0, `M06_CAMPAIGN_OK` |

As 13 asserções negativas representam as três causas acima. A base executa quatro verificações a menos porque rejeita os saves necessários para essas continuidades. As três regressões existentes passaram antes da última guarda contra saída de madeira negativa ou não finita; o teste final de primeiro dia foi executado novamente após essa guarda e verifica esses casos.

O percurso usa o orçamento inicial de 500 moedas, as bandejas do kit, água e madeira coletadas, reforma com tempo real de jogo, compras pagas, uma noite, retirada, primeiro ovo vendido, encomenda natural e primeira colheita. Faz gravação e recarga em disco entre etapas. Ao meio-dia inicial: 82 moedas gastas, 45 recebidas por metas cumpridas e saldo de 463. Não concede recursos ou desbloqueios.

## Confirmação integrada da fonte final

A raiz confirmou o integrado [47594384495](https://github.com/yphelipe/Ilha-Viva/actions/runs/47594384495) com **completed/success** e o diagnóstico [47594384500](https://github.com/yphelipe/Ilha-Viva/actions/runs/47594384500) com **success**, ambos da fonte `3ff8d3c`. O integrado repetiu as suítes e confirmou primeiro dia **87/0**, sono **5/0**, modal **90/0** e ícones **17/0**.

As referências para essa confirmação são [resultado_ci.json](../resultado_ci.json) e [inspecao_integrado.json](../ci/inspecao_integrado.json), cuja consolidação cabe à raiz. Esses resultados de CI são um registro separado: os logs locais, seus hashes e o momento das três regressões acima permanecem preservados.

## Limites preservados

- Saves válidos sem os campos novos continuam aceitos. Saves antigos já inconsistentes pela venda de madeira permanecem recusados. A correção não presume venda para fechar uma discrepância; `fin.log` retém 40 linhas e pode não provar todo o histórico necessário para uma migração.
- O percurso de modelos não conduz os nós visuais dos animais ao abrigo. A galinha chega ao portão e o LOD não consumiu a ração do cocho distante; o percurso terminou no dia 136 sem galinhas. Estes resultados não comprovam acesso físico ao cocho ou manejo prolongado. Essa verificação pertence ao percurso de cena.
- Os logs deste diretório comprovam execuções locais. Esses logs locais não estabelecem aprovação visual, teste físico, APK ou sucesso de CI; a confirmação integrada usa as referências externas da seção anterior.

Revisão independente de leitura por `ci_audit`: nenhuma regressão concreta encontrada nos três diffs de produção. O revisor não executou suítes nem editou os modelos.
