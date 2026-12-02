# Painel de produção e conclusão | revisão CP-58 (M09 consolidação) — CP-57 abaixo, mantido
Data: 2026-12-01. Histórico: CP-55 **46,25%** → CP-56 **49,45%** → **CP-57 59,64%**. Pesos fixos; atualização **somente por evidência** (commits 99f421f, a49e83c e seguintes; capturas e vídeos em `qa/m08/evidencias/`; testes locais e CI). Não é data prevista nem medição do mundo ilimitado. Legenda de estado: *implementado / testado (headless e CI) / aprovado artisticamente pelo usuário / pronto para lançamento*. **Nenhuma frente tem aprovação artística do usuário nem teste em Android físico**; por isso nenhuma passa de 82 e o painel não afirma qualidade final, apenas progresso verificável.

| Frente | Peso | CP-56 | CP-57 | Pontos | O que mudou (evidência) | Lacuna real |
|---|---:|---:|---:|---:|---|---|
| Engine e persistência | 10 | 80 | 82 | 8,20 | `state.moradores` e `state.cutscenes` aditivos; novo jogo com cópia `.save.bak`; volumes persistidos; `acoes/ia/estados` testados | S23 físico, múltiplos slots |
| Ecologia, clima, água, solo | 12 | 75 | 77 | 9,24 | rastro de decisões e habituação da fauna sem alterar balanços (regressão verde) | calibração, IA mais profunda |
| Agricultura, pecuária, sobrevivência | 12 | 50 | 56 | 6,72 | 4 ferramentas animadas ligadas ao contato; **processamento e conservação** (3 receitas, despensa, C/N conservados, teste) | canteiros múltiplos, outros animais, pesca/nado |
| Economia e progressão | 8 | 50 | 53 | 4,24 | produtos conservados com preço e prazo próprios; meta "Despensa cheia" | balanceamento por playtest |
| Construções e interiores | 8 | 55 | 68 | 5,44 | **8 exteriores PixelLab por estado** (casa envelhecida/melhorada, galinheiro ruína/reformado, depósito parcial/reformado, celeiro condenado/reformado), ninho e cocho PixelLab integrados | cercas/portões/pastagem, portas e janelas à parte, interiores dos anexos |
| Protagonistas e ações | 10 | 65 | 78 | 7,80 | enxada, machado, foice e regador nos **dois corpos**, 4 direções, 288 quadros testados (âncora, impacto, aparência/chapéu/cabelo preservados em 1.392 quadros) | sono, pesca, nado, transporte; penteados femininos/barba |
| Fauna e animação | 10 | 50 | 53 | 5,30 | inspetor de decisões (F9) e habituação ao jogador (teste) | cinco espécies ainda com arte antiga |
| Mapa e arte ambiental | 10 | 25 | 52 | 5,20 | terreno composto de tilesets PixelLab (grama, caminho, rio, 4 estações), carvalho/bétula/pinheiro, arbustos, pedras, flores, tufos, juncos, toco, samambaia por estação, vento | pastagem (2 tentativas reprovadas), margens detalhadas, mais variedade de árvores, cercas |
| Moradores e comunidade | 7 | 5 | 38 (CP-58: **50**, +0,84) | 2,66 | 3 moradores com rotina, necessidades, Utility AI, memória, conhecimento situado, conversas entre moradores, 60 falas contextuais, 3 cenas emocionais opcionais, LOD | profissões jogáveis (loja/obras), arte final, eventos sazonais, mais moradores |
| Interface e áudio | 5 | 30 | 48 | 2,40 | menu principal animado sobre o vale real, configurações de som, barramentos independentes, música contextual com silêncio natural, efeitos sincronizados (ferramentas, passos, porta, galinha) | inventário redesenhado, trilha final (a atual é procedural provisória), acessibilidade |
| Exploração, pesca e água jogável | 4 | 25 | 25 | 1,00 | sem mudança | pesca/nado inativos |
| QA e distribuição | 4 | 30 | 36 | 1,44 | CI com `acoes/ia/estados/cutscene`, reconstrução limpa verificada, publicação do release com repetição (403 intermitente observado) | S23 físico, revisão visual pelo usuário |
| **TOTAL** | 100 | 49,45 | | **59,64** | | |

Estágio: alfa em produção avançada, não beta. Não houve inflação por imagens: cada ponto tem teste, captura ou vídeo.

## Orçamento PixelLab (conciliado com `GET /v2/balance`)
Piloto 122/122 (fechado) + **lote 2: 51 de 80** (ferramentas 24/24, construções 8/16, paisagem 19/40: 6 tilesets, 13 sprites). Saldo real **1.827/2.000**; reserva de 300 intocada (guarda bloqueia abaixo dela); lote de 400 fechado. Desperdício assumido: 6 gerações (tileset de neve liso, 2 tilesets de pasto reprovados, 3 sprites de 1ª tentativa rejeitados) + 2 pedidos recusados por validação (custo 0). Sobram 29 no lote 2 (construções 8, paisagem 21), não obrigatórias.

## Próximas entregas
1. Aprovação visual do usuário (paisagem, construções, ferramentas) antes de qualquer expansão.
2. Cercas/portões/pastagem e margens (restante do lote 2, nova técnica para pasto), interiores dos anexos.
3. Moradores: profissões jogáveis (loja da Helena, obras do Tobias, clínica da Clara), arte própria (lote E), eventos sazonais.
4. Gate de lançamento: S23 físico, revisão humana, acessibilidade, trilha final.

## Revisão CP-58 (M09, sessão de consolidação; evidência: `servicos_tests`, `mundo_vivo_tests`, commits 266b769 e seguintes)
Total **60,74%** (CP-57 59,64 + moradores 38→50: +0,84; economia 53→55: +0,16; fauna 53→54: +0,10). Entregue: profissões como **serviços funcionais** (Helena compra com demanda diária e bônus de amizade, Tobias ajuda a obra pagando 20 e avança o reparo mesmo com o jogador longe, Clara examina as galinhas com diagnóstico do bem-estar real), revisão de crenças que deixaram de ser verdade, consequências nos diálogos (compras, obra concluída, ausência), amizade que esfria, relógio de simulação para os moradores (dormir/10×/60× não os congelam), vida autônoma da aldeia (eventos independentes, conversas de vizinhos à noite, rota itinerante da Clara), custo de CPU da fauna reduzido, 7 falas novas de consequência + 5 de aldeia. **Mundo vivo sem jogador** (60 dias): sem teleporte, determinístico, save/load idêntico, balanços C/N preservados, 32 µs por fatia de 5 min dos moradores. Defeitos achados e corrigidos: `daily()` dos moradores nunca rodava em passos curtos; mundo social vazio sem o jogador. Lacunas: serviços ainda sem arte própria nem UI dedicada além do botão contextual; Tobias só ajuda reparos existentes; sem comércio de itens entre moradores; sem eventos sazonais.
