# Novo RPG rural | Contrato de produção YNOVIQ Studios
Data: 08/12/2026. Decisão de Yan: iniciar uma base nova, inspirada na simplicidade visual de Stardew Valley, ligeiramente aprimorada, autoral. Não continuar a direção artística rejeitada do Ilha Viva. Nome e ambientação definitivos ainda em aberto.

## Responsabilidades
- Yan: direção geral, decisões de produto e aceite dos marcos representativos; não é operador de QA.
- Claude Code: responsável pela implementação Godot/GDScript, produção artística 100% PixelLab MCP, integração, execução de testes, build, commits, Obsidian e correções. Delegar frentes internas quando útil, evitando duplicação e conflito.
- Jarbas (ChatGPT): direção criativa e técnica, game design, pesquisa, priorização, revisão independente do GitHub e das capturas, identificação de causas e critérios de correção. Não criar implementação concorrente por padrão; ajudar tecnicamente quando houver necessidade acordada. Não alegar execução de Claude nem aprovação que não ocorreu.

## Base limpa e decisões iniciais
- Godot 4.6.3, Android offline, paisagem. Manter escolha da engine para reduzir infraestrutura. Novo repositório ou raiz/branch limpa isolada; Claude deve preparar e publicar a base. Não apagar, resetar ou sobrescrever Ilha Viva antigo. Última base histórica conferida: 44b21ba10de8a0052024b0dcbb327a51a29cfa59, branch claude/chatgpt-m18-continuidade.
- Arte visual definitiva 100% PixelLab; programação é de Claude. Não copiar, extrair ou importar sprites, mapas, textos, música, personagens ou interface de Stardew. Reutilizar referências apenas para estudo; acervo histórico de 466 imagens e galeria 63 na branch antiga. Aproveitar código anterior somente depois de validar mérito e compatibilidade, sem importar a direção visual rejeitada.
- Direção: pixel art top-down frontal 3/4, próxima da linguagem gráfica de Stardew, com tiles de 16 px como hipótese de piloto, pixels nítidos, paleta controlada, silhueta clara, perspectiva comum, detalhes seletivos, interiores acolhedores. Não perseguir realismo ilustrativo, texturas ruidosas ou dioramas incompatíveis.
- Preservar como princípios de produto: fazenda e vida rural, agricultura, animais, moradores, relações, clima, estações, progressão, narrativa, ecologia e mundo vivo. Sem combate do jogador conforme decisão anterior. A sequência de implementação não é remoção de conteúdo; decisões novas do GDD devem ser registradas, não presumir que tudo foi aprovado.

## Primeira entrega obrigatória: fatia vertical pequena e completa
Claude deve criar uma cena autoral de propriedade com casa, galinheiro, vegetação, terreno, caminhos, protagonista, interior funcional e interface mínima com acabamento. Validar estilo em cena antes de multiplicar assets. A etapa jogável deve incluir caminhar, usar ferramenta, cultivar, descansar, salvar/reabrir e interação contextual básica. Acrescentar em lotes integrados o restante das mecânicas e conteúdo após a aprovação do padrão. Não entregar só prancha, relatório, vídeo conceitual ou placeholder como jogo pronto.
 
## Pente-fino (aplicar em cada lote)
1. Pixels: alfa, contorno, agrupamento de cor, textura, iluminação e leitura no tamanho real, sem blur, halos ou ruído gratuito.
2. Arte: coerência de silhueta, anatomia, materiais, escala, portas, pés, perspectiva e identidade em todas as direções, estados e quadros. Comparar famílias completas, não sprites isolados.
3. Cena: composição, hierarquia, espaço de circulação, caminhos funcionais, vegetação e arquitetura integradas, interiores, sombras, oclusão e clima. Capturas Godot antes/depois na mesma câmera; comparar com referências concretas.
4. Gameplay: fluxos completos, controles táteis, feedback, economia, IA, diálogo com expressão contextual, animação, áudio, acessibilidade, saves e casos de interrupção.
5. Engenharia: testes positivos/negativos, regressões, todos os assets importados, CI, APK ARM64 de teste, logs, boot, memória/frametime; S23 físico separado da evidência Linux. Não enfraquecer testes ou esconder defeitos.
6. Procedência: manifesto com job PixelLab, fonte, dimensões, hash, custo, status e evidência; sem assets órfãos ou placeholders de produção.
7. Aceite: diferenciar candidato, integrado, testado, aprovado e bloqueado; nenhuma nota de qualidade por quantidade de arquivos, commits ou CI verde. Jarbas revisa a evidência; Yan aprova marcos representativos. Não exigir que Yan descubra cada erro.

## Eficiência e custo
Consultar saldo atual e ledger antes de gerar, preservar reserva de 300, não transferir automaticamente autorizações antigas para novo escopo. Último saldo histórico registrado: 1357 (não consulta atual). Definir teto do primeiro lote mínimo e conferir autorização; reutilizar referência de estilo própria aprovada, testar primeiro uma família e uma cena, editar regiões necessárias, evitar chamadas repetidas, não regenerar tudo por defeito localizado. Se uma tentativa falhar, diagnosticar antes de repetir. Um escritor no ledger; contabilizar falhas cobradas. Evitar leitura integral repetitiva, sessões de planejamento e relatórios duplicados. Quando arte estiver bloqueada por acesso/orçamento, Claude avança programação independente e testes, sem inventar arte definitiva. Não baixar a régua para economizar.

## Continuidade
Um checkpoint curto por marco no Obsidian com HEAD, estado real, decisões, ledger, resultados, evidências, pendências e próxima ação. Manter GDD, checklist e skills como fontes vivas. Jarbas revisa commits publicados e retorna problemas concretos e prioridades ao Claude. Não prometer 100% sem validação; objetivo é cobertura total dos componentes e correção dos defeitos observados.

Estado deste documento: contrato de direção, não implementação. Nenhuma nova base de código publicada por Jarbas, nenhuma geração PixelLab ou novo crédito gasto. Claude ainda precisa iniciar a base limpa.

## Estudo técnico e fluxo de referência (08/12/2026)
Ler [[NOVO_JOGO_METODO_STARDEW]] uma vez na entrada do novo projeto. Pesquisa de fontes primárias de Barone, documentação de mapas/cultivos/NPC/eventos e ferramentas Godot/PixelLab aplicada à produção. Sem combate é regra definitiva; arquitetura e parâmetros iniciais são propostas de piloto, não cópia do benchmark. Claude implementa e testa, Jarbas audita; conservar economia de contexto e créditos. Não substituir o GDD nem repetir o planejamento. Incorporar a nota ao Obsidian da nova base ao iniciar o trabalho.
