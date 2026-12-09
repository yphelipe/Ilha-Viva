# Ilha Viva | Checkpoint mestre de retomada

**Atualizado:** 09/12/2026, 17h18 BRT. Yan pediu que o diagnóstico, decisões e próximas tarefas permaneçam salvos para abrir novos chats sem reiniciar o projeto.

## 1. Como retomar
- Repositório privado `yphelipe/Ilha-Viva`; branch principal de produção `claude/novo-rpg-base-limpa`.
- Esta retomada está na branch `novo-rpg/mm17-retomada-h1`, baseada no último commit de Claude observado, 144309aa59d3b7e64bcfd9adabd3ad4c363364be, e incorpora o levantamento 0a5603019404876cb1bce54c0085fe5788bca5e3. Antes de editar, conferir head real, CI, ledger e possíveis commits novos. Não confundir snapshot histórico com estado atual.
- Última versão funcional confirmada nesta consulta: 3e984ca, run 48394698052 success (testes e APK). 144309a só documenta as correções; run 48396016454 em execução ao consultar. Consultar novamente, não presumir.
- Ler este arquivo, `00_CHECKPOINT.md`, `GDD_FAZENDA.md`, `MM17_AUDITORIA_PARIDADE_STARDEW.md`, `MM17_PRODUCAO_MASSIVA_JOGO_COMPLETO.md`, `MM17_H1_PROXIMA_MISSAO.md` e `MM17_RESULTADO_CLAUDE.md`, além de AGENTS.md/CLAUDE.md e skills. Ler ledger/manifesto e testes correspondentes antes de alterações.
- Claude produz arte e código na sessão autenticada PixelLab. Jarbas (ChatGPT) audita, pesquisa e implementa fatias complementares no GitHub, evitando conflito e perda de commits. Codex pode executar programação em branch separada. Yan aprova a experiência e arte finais. "Seg" significa executar a próxima fatia útil, "Novidade" significa conferir o remoto e evidências, não fingir acesso a alterações locais do Claude.
- Não exigir do Yan repetir decisões já documentadas. Registrar cada entrega com commit, branch, CI, APK, capturas, crédito, gates, pendências e teste humano. Não afirmar trabalho em segundo plano. A documentação é recuperável em novo chat independentemente de memória de conversa.

## 2. Identidade e regras permanentes
Ilha Viva, YNOVIQ Studios. RPG rural 2D para Android (S23 é aparelho-alvo do Yan), Godot 4.6.3, offline, orientação paisagem obrigatória. Objetivo: qualidade da família visual e da experiência completa de Stardew Valley, melhorada de forma autoral, sem copiar assets, texto, mapa, personagens ou código.
- Ilha oceânica fictícia inspirada em Madagascar, biodiversidade por habitat com pesquisa científica, regiões úmida/seca/planalto/costa. Sem combate do jogador; proteção não violenta, ecologia e exploração substituem combate.
- Arte definitiva 100% originada do PixelLab, com manifesto, hash e ledger. Não criar placeholders em produção. Gabaritos, métricas e fixtures são ferramentas, não arte. Preservar variantes boas; não relaxar régua para aprovar defeitos.
- Perspectiva top-down frontal 3/4 ortogonal, personagem em pé, proporções coerentes, pés/patas ancorados, sombra de contato, oclusão pela base física, colisão e porta alinhadas. Tile atual 16 px; manter pixels nativos, sem distorcer sprites.
- Interiores fechados **separados com transição breve**, decisão explícita de 09/12 que substitui a regra antiga de continuidade. Exterior contínuo. Engenharia MM15 fica preservada para futuras exceções abertas. Quatro salas atuais; Teo voltou à planta 11×9/rev2, migração rev0/rev1. Nunca fazer downgrade destrutivo.
- Mundo precisa parecer habitado: geografia orgânica, construções úteis, rotinas, alimentação, reprodução, decomposição, clima, água, solo e relações. Simulação por níveis de detalhe, sem grind nem exigência de IA complexa em cada frame.
- Não aprovar arte ou declarar superioridade apenas pela CI, quantidade de PNGs ou objetos. Não inventar percentual geral de conclusão. Não gastar créditos fora dos lotes e categorias.

## 3. Estado técnico e conteúdo conhecido
**Versão 3e984ca/Q5:** mapa 80×26 (324 objetos de layout, não 324 artes únicas). Casa, galinheiro, mercearia, Teo, oficina, ruína; salas casa 16×12, mercearia 16×12, oficina 15×10, Teo 11×9. Exterior único; sem regiões expandidas comprovadas. Gramado e caminhos repetitivos, praça artificial, pouca profundidade, ainda abaixo da referência.
- Nova carreira: modos História e Vida Livre, dificuldades Tranquilo/Clássico/Desafio; valores candidatos 350/12/0, 250/12/0 e 150/8/0 moedas/sementes/aves; introdução pulável. Criativo planejado, não funcional. Saves v11 nas novas carreiras configuradas; legados v9/v10 preservados. Campo inicio=classico antigo = 100 moedas, 12 sementes, 2 galinhas, 6 rações; não confundir com dificuldade Clássico nova.
- Cinco culturas: nabo, tomate, milho, mandioca, abóbora. Laranjas coletáveis. Tomate ainda repete estágio. Batata-doce rejeitada. Solo, rega, compostagem, irrigação, sazonalidade, 8 receitas e 2 insumos, 4 perícias e 9 famílias de melhorias.
- Comércio: Lúcia vende sementes da estação e ração no balcão, galinhas por encomenda; Bento obras, Teo equipamentos de pesca, estrada fallback. Teo entrega a vara a partir do dia 2 em nova carreira. Legados mantêm vara. Mercado v2 com saturação apenas em v11, cotação/liquidação comum; economia ainda favorece pesca. Três espécies pescáveis; estoque da lagoa ainda não é população física.
- Teo, Bento e Lúcia: diálogos, amizade, presentes, aniversários, rotinas. Teo anda fora, Bento anda dentro, caminhada da Lúcia pendente. Galinhas com estado de produção/reprodução e comportamento; animação ainda provisória. Zebus ambientais animados. Lêmure, pato e camaleão reprovados por escala/paleta. Sem romance, casamento, filhos, pets ou projetos comunitários completos.
- Quatro feiras, 12 cenas de texto de objetivos no modo História, carta e cena de pesca puláveis; cutscene dirigida com câmera/atores ainda pendente.
- Q5: mandioca, tamarindo, jacarandá, ráfia, cafeeiro, acácia, frangipani, pandano, buganvília, aloe, pervinca e samambaia integrados como candidatos. Casa vila B f4, celeiro f3 e estufa f2 classificados, ainda sem integração funcional. Catálogo tem ícones 32 px; semente de nabo ainda em sigla.
- CI 371f7e0 falhou por cafeeiro em spawn da regressão; cc3a639 realocou. QA cc3a639 cancelado por paginação, 3e984ca corrigiu. Não tratar falhas como resolvidas sem CI. Sem prova humana S23 nesta rodada.

## 4. Orçamento e produção em massa
Saldo registrado 1029,4 (GET reconciliado às 19h30 UTC, 09/12), reserva 300. H1-H4 registrados e aceitos no ledger; 680 no total; H1 42/170, sobram 128 em H1 e 638 no conjunto H.
| Categoria H1 | Teto | Gasto | Restante |
| --- | ---: | ---: | ---: |
| Arquitetura | 40 | 9 | 31 |
| Personagens | 40 | 0 | 40 |
| Fauna | 20 | 6 | 14 |
| Vegetação/terreno | 35 | 12 | 23 |
| Culturas | 15 | 12 | 3 |
| Objetos/UI | 15 | 3 | 12 |
| Cutscenes | 5 | 0 | 5 |

Outros lotes aceitos têm saldos vinculados a escopo, conferir ledger; não somar categorias indiscriminadamente. Não mudar reserva. Não registrar novamente H nem substituir ledger. Sempre conciliar saldo real e jobs locais antes de pagar; `pl.paid` serializa cobrança, preparação e programação podem correr em paralelo. Somente custos observados e procedimento aprovado. Priorizar famílias funcionais e testar amostra antes de multiplicar; não repetir falhas de geração.

## 5. Levantamento e direção de execução
Auditoria de 25 frentes em MM17_AUDITORIA_PARIDADE_STARDEW.md. Prioridades: geografia e composição, construção/reforma/decoração persistentes, expansão do povoado e NPCs, agricultura/pecuária/maquinário, coleta/ferramentas, fauna/ecologia, exploração, cutscenes/família e interface/áudio. Não criar conteúdo sem função nem deixar programação bloqueada aguardando uma arte.
Metas cumulativas propostas MM17: 15–20 construções/estados úteis, 12–18 moradores, 20–30 culturas, 18–24 famílias de fauna, 6–10 peixes inicialmente, 25–40 acontecimentos narrativos; quatro regiões ambientais principais. Não confundir meta com entrega nem substituir profundidade por quota. Construção, cura das lacunas e expansão por famílias são objetivos H1/H2.
Próxima missão detalhada: MM17_H1_PROXIMA_MISSAO.md. A ordem de implementação é orientação técnica de Jarbas; números de balanceamento e arte final dependem de avaliação. Não autoriza créditos além dos tetos atuais.

## 6. Frase de retomada para um chat novo
"Continue Ilha Viva/RPG Madagascar pelo arquivo Obsidian/00_RETOMADA_PROJETO.md da branch novo-rpg/mm17-retomada-h1 em yphelipe/Ilha-Viva. Confira a branch atual do Claude, leia o checkpoint e execute a próxima etapa da MM17."


## MM17 | Melhoria e progressão obrigatórias (Yan, 09/12/2026)
Yan reforçou que ferramentas, construções e demais sistemas precisam de evolução progressiva como fundamento da experiência. Auditoria a0519ac: nove famílias Defs.MELHORIAS + ampliação de galinheiro, níveis persistidos em Progresso, entrega no dia seguinte; novas obras têm dinheiro/materiais/prazo. O renderer da casa permanece fixo, portanto não confundir bônus de sono com reforma física. Novo adendo `Obsidian/MM17_PROGRESSAO_MELHORIAS.md`: integrar melhorias e obras existentes, níveis sequenciais, custos/prazos e materiais, serviço físico, UI de benefícios, efeitos reais e variantes PixelLab, reformas e ferramentas com ações, automação e progressão comunitária. Preservar níveis, pedidos, migrações e saves v12; balancear em 7/28/112/336 dias. Sem alterar preços, runtime, ledger ou autorizar crédito adicional. Próxima prioridade: primeira reforma física da casa + evolução funcional das ferramentas atuais, depois machado/picareta/foice e ampliação de instalações. Verificar head e CI do Claude. Branch `novo-rpg/mm17-progressao-melhorias`.


## MM17 | Arquitetura espacial obrigatória (Yan, 09/12/2026)
Yan exigiu distribuição de casas, ambientes e interiores com rigor máximo. Nova diretriz `Obsidian/DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md`, cumulativa com progressão e volume/perspectiva. Base a0519ac: CI 48401557188 success, mapa 80×38, 463 objetos, obras v12; casa e mercearia compartilham máscara 16×12; balcão bloqueia 3 fileiras, Lúcia está em célula bloqueada; Teo e oficina são espaços únicos. Medição de piso estática e três capturas históricas inspecionadas. Priorizar mapa diretor, lote com uso/vizinhança, planta funcional antes de arte, circulação, espaços público/privado/trabalho, mobiliário, reformas e identidade. `tools/check_plantas_funcionais.py` e `godot/data/contratos_arquitetura.json` introduzem gate técnico para novas/alteradas plantas; legado explícito pendente, não aprovado. CI nova a validar. Sem alteração de runtime/layout/save, zero créditos. Branch `novo-rpg/mm17-arquitetura-implantacao` incorpora também adendo de melhorias 6d45971. Não sobrescrever Claude; conferir head real antes da integração.


## Revisão visual da estufa e do celeiro (09/12/2026, H1-B)
Yan observou a construção da estufa/celeiro e questionou se a imagem estranha era apenas uma prévia fantasma. Auditoria do remoto 09b81336d653752998ad9f170eb098a58aee1f22: CI 48409725177 success. A função WorldView._atualiza_previa usa sprite do projeto com Color(0.75,0.95,1.0,0.62), isto é, tintura azulada e 62% de opacidade. Após conclusão, o renderer usa a mesma estufa_f3 (90×68 px) ou celeiro_f3 (142×86 px), ambos candidatos. Estufa_f2 anterior foi rejeitada por perspectiva isométrica. Não atribuir problemas do sprite ao efeito de transparência. Capturas reais inspecionadas em Obsidian/evidencias/mm17/h1/: h1_obra_dialogo_estufa.png, h1_estufa_pronta.png, h1_estufa_vasos.png, h1_celeiro_pronto.png. Avaliação independente: celeiro com orientação lateral/projeção e contraste do telhado destoantes, faixa amarela de solo embutida na base; estufa pequena com fachada quase plana, leitura limitada do volume/profundidade do vidro e sem pátio/caminho próprio. A tela de encomenda também deixa o resumo ultrapassar o painel; tela de vasos lista texto sem representar espaço interno. A estufa funcional atual tem 6 vasos via menu, não um interior caminhável. Celeiro funciona como silo, não abrigo completo com interior. Não aprovar artisticamente essas construções nem usar como referência de estilo para multiplicar famílias. Preservar funcionalidades validadas, reavaliar fachada/planta/lote/porta/volume e desenhar interiores funcionais separados antes de novas gerações; revisar UI e prévia para que não esconda a própria construção. Evidência de aceite deve incluir prévia, estado em obra e edifício concluído, na mesma escala e junto a casa/personagem. A imagem específica que Yan viu na sessão local não foi compartilhada, portanto a auditoria não identifica qual quadro ele viu. Sem alteração de runtime/ledger, zero créditos gastos. Esta nota é um adendo documental em branch separada, não substitui código novo do Claude.
