# PF-38 | Fixture de bem-estar e ingestão diária

**Fonte-base:** `a6fc4406f2856d78cb9eb97ffdff1819c673788c`, Godot 4.6.3. A correção foi publicada em `23f6ac57ce21e0bf226f593da559d982e5050186`, com correspondência byte a byte registrada em [manifesto.json](manifesto.json). Este pacote registra execução local, sem atribuir aprovação de CI ou APK à correção.

O nativo `47608720099` reprovou a comparação “alimentar melhora a fração alimentada (0.16 -> 0.12)”. A reprodução local confirmou uma falha e exit 1. Eram a mesma galinha e o mesmo horário, 06:30, nos dias 102 e 107. A fração usa apenas a ingestão desde a meia-noite. Sem ração, a ave comia sementes onde estava; com ração, caminhava primeiro ao cocho. Houve consumo comprado real e aumento de reserva, sem falha de acesso ou balanço nesse caso.

A correção é restrita a `progress_tests.gd`. Clones do mesmo estado avançam os 300 minutos de `Fauna.FEED_MINUTES`. O braço abastecido compara a própria fração antes/depois no mesmo dia e confere ingestão, débito C/N, identidade e sobrevivência. O controle exige zero ingestão de ração, mantendo sementes disponíveis. Os três dias originais, às 06:30, continuam como verificação separada de consumo e sobrevivência. Produção, limiares nutricionais e demais seções do teste foram preservados.

| Evidência local | Resultado |
|---|---|
| [Teste original completo](execucao_local/original-progress.log) | Uma falha, exit 1; reprodução da falha do CI |
| [Probe externo](execucao_local/probe-result.json) | Posições, relógios, fontes alimentares e reservas nos dois braços |
| [Teste corrigido completo](execucao_local/fixed-progress.log) | `M06_PROGRESS_OK`, zero falhas, exit 0, 2,069 s |
| [Patch](execucao_local/progress_tests.patch) | Apenas o teste; 47 inserções e uma remoção |

Na refeição medida, a fração aumentou de 0,1618123 para 0,9861867, com 0,030567804 kg C e 0,001940813 kg N retirados do cocho. Os scores 0,50 e 0,47 das manhãs distintas continuam registrados. `notes.welfare_case` identifica os dias, horários, porta, posições e estoques.

`execucao_local/` preserva os 14 arquivos originais byte a byte, incluindo README, versões antes/depois, logs, probe e manifestos daquele momento. Caminhos absolutos nesses arquivos descrevem o ambiente usado na execução. O manifesto desta pasta confere seus hashes e vincula o teste anterior à fonte-base. XDG e caches foram excluídos. A prova usa o fallback geométrico do modelo e não substitui a validação física da cena. A semântica visual do indicador de bem-estar permaneceu inalterada.
