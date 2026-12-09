# MM12 | Produção em famílias (autorizada por Yan)
Saldo registrado 1173,4; reserva 300; D remanescente 14, E 10. Prioridade: acelerar a expansão com qualidade e posição coerente.

| Categoria | Teto autorizado F | Entrega alvo |
|---|---:|---|
| arquitetura | 22 | comércio, residência, interiores e anexos coerentes |
| vegetacao_terreno | 25 | famílias naturais, margens, transições e variações |
| personagens | 28 | até quatro moradores com identidade, giros, caminhada, retrato |
| culturas | 20 | três culturas completas, estágios, sementes, itens, economia |
| fauna | 15 | bases e ações com método animal validado e custo confirmado |
| objetos_ui | 10 | remessa reconhecível, mobiliário, ofícios e ícones |
| total | 120 | teto, não obrigação de gastar |

Uma amostra representativa por família, comparação em escala/cena; depois variações especificadas em sequência, sem pagamentos concorrentes. Preparar prompts, gabaritos, mapas, interações e testes paralelamente. Implantação definida antes de gerar. Revisar objetos antigos, acessos, sobreposição, save, renderer e APK; parar famílias com defeito recorrente e diagnosticar. Prioridade: conexão fazenda-povoado e regiões com atividades, não catálogo de sprites. Espécies após pesquisa regional. Lote F autorizado explicitamente por Yan em 09/12/2026 e registrado no ledger; não usar custos desconhecidos ou contornar bloqueios. Saldo teórico após D/E restantes e F integral: 1029,4. Nenhuma arte aprovada automaticamente.



## MM12 | Lote F autorizado por Yan (09/12/2026)
Yan respondeu **Sim** à proposta de lote F de 120 créditos. Ledger registra arquitetura 22, vegetacao_terreno 25, personagens 28, culturas 20, fauna 15, objetos_ui 10. Último saldo registrado 1173,4 (não reconfirmado nesta edição), D 46/60, E 12/22; reserva 300. Saldo teórico após F integral 1053,4, ou 1029,4 se também consumir os 24 restantes de D/E. Nenhum crédito gasto por Jarbas. Conciliar lotes existentes, preservar tetos/categorias e não realizar novas calibrações de custo desconhecido. Acelerar por famílias completas, amostra em cena antes das variantes, planejamento e engenharia em paralelo; revisão espacial de cada objeto e conjunto. Ver `MM12_PRODUCAO_EM_FAMILIAS.md`. Aprovação de orçamento não aprova arte. Branch QA `novo-rpg/mm11-integracao-qa` 643fa79 contém remessa reposicionada, sobreposição arbusto/cerca corrigida, inventário e gates espaciais; rebase/merge consciente sobre povoado MM11-6, sem sobrescrever layout, ledger ou novos ativos. CI 48277235379 falhou sem jobs; causa não comprovada, não declarar versão tecnicamente validada. Sem teste S23.

## Ordem de execução
1. Encerrar MM11 com capturas, documentação de resultados e conciliação D/E. Verificar problemas do Actions; se indisponível, executar testes locais com Godot e renderer real, registrar logs e APK, não afirmar CI verde. Integrar revisão espacial antes de expandir objetos.
2. Primeira fatia F: dar identidade própria à mercearia e casa do Teo; entrada, balcão, interiores, praça e serviços na região contínua existente. Definir caixa de expedição reconhecível, localização e acesso antes da arte. Revisar toda a cena, não apenas sprites.
3. Produzir famílias de terreno/vegetação coerentes com a ambientação, com variações e transições planejadas. Estudar habitats e espécies antes de gerar. Organizar novos moradores com rotinas, casas, diálogos e atividades; culturas completas com estágios, itens, sazonalidade e economia; fauna com método e escala próprios.
4. Pipeline de produção: preparar especificação, amostra representativa, comparação real, sequência de variantes autorizadas, integração em lote e revisão completa. Nenhum pagamento concorrente, nenhuma geração fora da categoria, nenhum custo desconhecido. Usar as duas skills obrigatórias, ledger, manifesto, GDD, Obsidian e checkpoints. Manter Android paisagem offline, sem combate e direção artística definida. Entrega obrigatória é uma região jogável melhorada, não uma pasta de PNGs. Não declarar paridade Stardew ou aceite final.

Uma amostra representativa por família, comparação em escala/cena; depois variações especificadas em sequência, sem pagamentos concorrentes. Preparar prompts, gabaritos, mapas, interações e testes paralelamente. Implantação definida antes de gerar. Revisar objetos antigos, acessos, sobreposição, save, renderer e APK; parar famílias com defeito recorrente e diagnosticar. Prioridade: conexão fazenda-povoado e regiões com atividades, não catálogo de sprites. Espécies após pesquisa regional. Lote F já autorizado e registrado no ledger; não usar custos desconhecidos ou contornar bloqueios. Saldo teórico após D/E restantes e F integral: 1029,4. Nenhuma arte aprovada automaticamente.


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores distintos com continuidade espacial. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.


## MM13 | Encerramento técnico e retomada Claude (09/12/2026, Brasília)
MM13-M/T/S/A/R concluídas tecnicamente: geometria 80×26, classes de materiais (praça 36/pátio 22, texturas ainda pendentes), serviços físicos, agenda/contratos comunitários e presença residencial do Teo. Runs 48304054807, 48305433683, 48308631580, 48310227126 e 48311765270 concluídos com sucesso (testes e APK). Serviços 27/0, agenda 126/0, residência 45/0, QA_FIM falhas=0. Última medição Linux/xvfb: p95 andando 15,82 ms, memória estática 38,4 MB, texturas 11,7 MB, 207 draw calls, 699 nós, boot 504 ms. Sem validação S23 e sem aprovação artística. Save v9 preservado (campo opcional de dono de pedido). Lote F 46/120, saldo registrado 1127,4, 74 restantes; reserva 300. Nenhum crédito consumido por Jarbas na MM13. D/E ainda limitados por categoria e sujeitos à conciliação. Próxima macromissão: Obsidian/MM14_PRODUCAO_VISUAL_E_MUNDO.md. Não refazer as entregas validadas; partir da geometria atual e avançar famílias gráficas e profundidade de jogo.
