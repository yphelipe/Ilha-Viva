# MM32-J2 | Beneficiamento com lotes mistos, coleta seletiva e calendário

12/12/2026. Base 200586b. A candidata reúne o caderno de receitas flexíveis e melhorias no beneficiamento, sem alteração da branch em execução pelo Codex.

## Evidência da referência e limite

Nesta sessão reabri o split_content.apk disponível localmente (361.158.047 bytes, 3561 membros ZIP, 3550 XNB). Data/Machines.xnb foi lido com CRC do membro, comprimento XNB, descompressão LZ4 quando aplicável, tabela completa de 39 leitores, raiz e contagem declarada de 39 entradas. O payload descomprimido mede 30.790 bytes, com início do dicionário na posição 6510. Os leitores distinguem máquina, regra de saída, gatilho, itens adicionais, bloqueadores de tempo, efeitos, áudio e modificadores de quantidade. Não foi realizada deserialização integral dos objetos refletivos nem extração de código. Documentação complementar verificada: https://stardewvalleywiki.com/Modding:Machines. Ela descreve gatilhos de entrada e coleta, duração, critérios de insumo e a distinção entre consultar e efetivamente produzir. Os detalhes de estrutura e design seguintes são implementação autoral, não cópia do original.

## Diagnóstico e aplicação

No Ilha Viva, ben_iniciar aceitava somente um produto por comando; ben_recolher agrupava todas as saídas prontas numa única transação. Isso preservava atomicidade, porém uma pilha cheia bloqueava todos os produtos, mesmo os de outros tipos. A produção da cabana possui quatro receitas existentes, duas vagas e prazo de um dia por receita. Não alterar esses números, preços ou rendimentos.

- Lote misto: permite reservar receitas diferentes no mesmo comando, somando os débitos antes de iniciar. Se qualquer insumo faltar ou qualquer vaga estiver indisponível, não produz nada. O rascunho não altera estoque nem relógio.
- Gestão de bancadas: lista paginada de lotes e estado pronto/em produção, coleta por bancada ou conjunta. Lotes não selecionados permanecem na fila. Botão antigo de coleta conjunta continua disponível. Callback antigo com fila divergente é recusado.
- Integração com ação do jogador: múltiplas bancadas no momento de recolher abrem o gerenciamento; uma bancada mantém coleta rápida, com acesso ao gerenciamento quando a saída não cabe.
- Planejamento em Diário → Calendário: marca B de beneficiamento, mostra os produtos previstos na data e as saídas atrasadas ainda pendentes no dia atual. Consulta pura, sem recolhimento remoto.
- A UI solicita salvamento após operações bem-sucedidas. Se a gravação falhar, informa ao jogador. Sem novo campo no save, sem nova arte, sem alteração de catálogo, produção automática ou aumento de capacidade.

QA: teste de acesso físico à cabana reformada, validação de quantidades, débito agregado, mistura via botões reais, qualidade, previsão, persistência, coleta seletiva com outro produto lotado, callback obsoleto, capacidade de saída e contadores. A suíte é nova e será executada na CI junto às antigas. Nenhum teste físico no S23 nesta etapa.

A escolha de conservar preços, rendimentos e capacidade protege a economia e os saves. Ainda falta expandir as máquinas físicas e seus assets PixelLab em coordenação com Codex, sem promover candidatas por esta alteração.
