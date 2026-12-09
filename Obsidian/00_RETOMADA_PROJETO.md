# Ilha Viva | Checkpoint mestre de retomada

**Atualizado:** 09/12/2026, após entrega H1-B. Yan pediu que o diagnóstico, decisões e próximas tarefas permaneçam salvos para abrir novos chats sem reiniciar o projeto.

## 1. Como retomar
- Repositório privado `yphelipe/Ilha-Viva`; branch principal de produção `claude/novo-rpg-base-limpa`.
- Esta retomada está na branch `novo-rpg/mm17-h1-arquitetura-progressao`, baseada em 09b8133 (entrega H1-B do Claude). Consolida as decisões 234842a, 6d45971 e 8ecc5be, e a correção de contexto de encomendas de Jarbas. Antes de editar, consultar head, CI e ledger atuais.
- Última versão funcional confirmada: 09b81336d653752998ad9f170eb098a58aee1f22, run 48409725177 success. Nova branch de Jarbas exige CI antes de integração. Não presumir novas alterações locais do Claude.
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
**Base 09b8133, H1-B:** mapa 80×38, 466 entradas (inclui condicionais e decoração). Terras do Sul com alameda, costa/baía e 3 lotes de obra. Casa, galinheiro, mercearia, Teo, oficina e ruína/cabana; quatro interiores separados, sem novas salas produtivas. O mapa ainda tem caminhos uniformes, lotes pouco caracterizados e vegetação repetitiva. Não declarar arte aprovada.
- Obras: reforma da cabana em 3 dias, 480 moedas/10 madeira/6 pedra; celeiro em lote em 4 dias, 900/16/10 e 6 vagas de galinheiro; estufa em 5 dias, 1400/18/10 e dia 8. Projetos por dados, materiais, prévia fantasma, estados e save v12; realocação quando obra conclui sobre jogador. Celeiro tem silo de 60 rações; beneficiamento 2 filas (farinha, fubá, achard); estufa 6 vasos via menu, fora da estação e sem rega. Não são interiores caminháveis; fachadas candidatas. Coleta manual de galhos/pedras e venda de materiais pelo Bento. Machado, picareta e foice com ações próprias pendentes.
- Nova carreira: História/Vida Livre, Tranquilo/Clássico/Desafio, valores candidatos 350/12/0, 250/12/0, 150/8/0 moedas/sementes/aves; introdução pulável. Criativo não funcional. Saves v9/v10/v11/v12 com migração preservada; início classico legado 100/12/2 e 6 rações, não confundir com nova dificuldade Clássico.
- Agricultura: nabo, tomate, milho, mandioca, abóbora. Laranja coletável. Solo, compostagem, irrigação, sazonalidade; 8 receitas culinárias, 2 insumos, 3 produtos de beneficiamento, 4 perícias e 9 famílias de melhorias + ampliação de galinheiro. Melhorias antigas principalmente numéricas, entrega no dia seguinte; novas obras materiais e prazos. Tomate e batata-doce têm lacunas de arte; melhoria visual física da casa ainda não feita.
- Comércio: Lúcia sementes da estação/ração imediatamente, galinha por encomenda; Bento obras, materiais e melhorias estruturais; Teo equipamentos de pesca após vara entregue no dia 2; estrada fallback. Mercado v2 só em carreiras configuradas. 3 peixes, estoque ecológico pendente; simulação de beneficiamento/estufa e equilíbrio por estratégia pendentes.
- Três moradores: Teo, Bento, Lúcia; amizade/presentes/aniversários/rotinas; Lúcia ainda estática. Galinhas e zebus ambientais; lêmure/pato/camaleão rejeitados por escala/paleta. Sem família, pets ou comunidade completa. 4 feiras e 12 cenas textuais; primeira cutscene com movimento/câmera pendente.
- Q5 integrou mandioca e flora tropical (tamarindo, jacarandá, ráfia, cafeeiro, acácia, frangipani, pandano, buganvília, aloe, pervinca, samambaia). Ícones de materiais e produtos novos; ícone de madeira fraco e semente de nabo pendente. Prévia fantasma de construção usa mesma arte que a concluída, com 62% de opacidade; não confundir.
- Arquitetura: exigência permanente do Yan, projetar região/lote/fachada/planta/mobiliário/uso antes de gerar. Auditoria de casa, mercearia, oficina e Teo, gate de circulação com legado pendente. Mercearia não tem corredor lógico atrás do balcão; Lúcia fixa em célula bloqueada. Próxima revisão deve contemplar divisão de ambientes, acesso, função, vizinhança, reformas e migrações.
- CI 09b8133 verde, 100 verificações de obras e QA em cena. Jarbas identificou e corrigiu contexto de placa/lote na branch complementar, CI pendente. Sem S23, sem aceite final.

## 4. Orçamento e produção em massa
Saldo registrado 1020,4 (GET 21h13 UTC, 09/12), reserva 300. H1-H4 já registrados no ledger: 680, H1 51/170, 119 restantes em H1, 629 no conjunto H. Não registrar novamente.
| Categoria H1 | Teto | Gasto | Restante |
| --- | ---: | ---: | ---: |
| Arquitetura | 40 | 10 | 30 |
| Personagens | 40 | 0 | 40 |
| Fauna | 20 | 6 | 14 |
| Vegetação/terreno | 35 | 12 | 23 |
| Culturas | 15 | 12 | 3 |
| Objetos/UI | 15 | 11 | 4 |
| Cutscenes | 5 | 0 | 5 |

Conferir saldo real, jobs e categorias vigentes. Lotes antigos têm saldos vinculados a escopo; não realocar. Preparação paralela, cobrança serializada pl.paid, amostra por família e procedência. Não gastar por quota. Sem novas autorizações nesta rodada.

## 5. Levantamento e direção de execução
Auditoria de 25 frentes em MM17_AUDITORIA_PARIDADE_STARDEW.md. Prioridades: geografia e composição, construção/reforma/decoração persistentes, expansão do povoado e NPCs, agricultura/pecuária/maquinário, coleta/ferramentas, fauna/ecologia, exploração, cutscenes/família e interface/áudio. Não criar conteúdo sem função nem deixar programação bloqueada aguardando uma arte.
Metas cumulativas propostas MM17: 15–20 construções/estados úteis, 12–18 moradores, 20–30 culturas, 18–24 famílias de fauna, 6–10 peixes inicialmente, 25–40 acontecimentos narrativos; quatro regiões ambientais principais. Não confundir meta com entrega nem substituir profundidade por quota. Construção, cura das lacunas e expansão por famílias são objetivos H1/H2.
Próxima missão detalhada: MM17_H1_MISSAO_ARQUITETURA_PROGRESSAO.md. Leitura adicional obrigatória: DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md e MM17_PROGRESSAO_MELHORIAS.md. A ordem de implementação é orientação técnica de Jarbas; números de balanceamento e arte final dependem de avaliação. Não autoriza créditos além dos tetos atuais.

## 6. Frase de retomada para um chat novo
"Continue Ilha Viva/RPG Madagascar pelo arquivo Obsidian/00_RETOMADA_PROJETO.md da branch novo-rpg/mm17-h1-arquitetura-progressao em yphelipe/Ilha-Viva. Confira a branch atual do Claude, leia o checkpoint e execute a próxima etapa da MM17."


## MM17 | Bloqueio de deriva artística dos interiores (09/12/2026)
Yan rejeitou a mudança perceptível da linguagem gráfica nas montagens e kits modulares mostrados na sessão do Claude às 19h29–19h38. Preservar a engenharia modular e o trabalho de plantas/portas/colisões, mas suspender novas gerações pagas dessa família e promoção dos novos kits enquanto a incompatibilidade visual não for revisada. Não descartar ou sobrescrever assets anteriores nem afirmar que algum candidato antigo é aprovado. Arquivar originais, registrar ledger real, comparar as montagens no Godot com as capturas anteriores e referências Stardew, no mesmo zoom e condições de luz: densidade de pixels, contorno seletivo, textura, contraste, paleta autorizada, volume e perspectiva frontal 3/4, escala e âncoras dos móveis. Exigir uma sala-piloto completa e revisada antes de multiplicar famílias. Continuar programação, plantas e outras frentes sem alterar a direção gráfica. A imagem local ainda não foi publicada no GitHub; o marco público é 0aed611, CI verde. Não confundir a aprovação do método modular com aprovação das artes. Ler Obsidian/MM17_CONTROLE_IDENTIDADE_VISUAL.md. Esta medida é documental; não interrompe automaticamente a sessão local nem altera ledger/runtime. Jarbas não gastou créditos. Integrar sem sobrescrever trabalho concorrente.


## Referência visual positiva indicada por Yan (09/12/2026, 19h43)
Na prancha comparativa enviada pelo usuário, Yan circulou o interior original da casa do jogador e destacou sua beleza. Jarbas conferiu o PNG do repositório `godot/art/sprites/interior_casa_d.png` em 0aed611: corresponde à imagem marcada (cama de colcha quadriculada à esquerda, janela e fogão na parede de fundo, mesa no canto inferior esquerdo e baú de pedra à direita). Preservar esse patamar de acabamento como referência diagnóstica específica: contornos escuros definidos, textura detalhada da madeira, volume e sombras do mobiliário, paredes legíveis, contraste e paleta harmoniosos. A nova organização compartimentada/modular deve alcançar ou superar essa leitura, não substituir por superfícies planas, desbotadas ou mobiliário simplificado. O elogio do Yan à aparência não é aceite automático de toda a planta, outras artes ou autorização para alterar a allowlist de referência paga. Comparar sala-piloto em escala nativa no Godot, com peças novas e antigas, preservando o PNG original e os gates. Não gerar novas famílias enquanto a divergência não estiver resolvida. Nenhum gasto ou mudança no jogo nesta atualização.
