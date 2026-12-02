# Comunidade e IA comportamental offline | M08
Implementado (substitui a "arquitetura proposta" de `ARQUITETURA_COMUNIDADE_FAUNA_M07.md` para o que consta aqui). Arte dos moradores: **temporária** (reutiliza os corpos animados dos protagonistas com perfis de aparência próprios, rótulo "[arte temporária]" na cena); nenhum crédito foi gasto neles.

## Núcleo de IA (`godot/scripts/sim/agent_ai.gd`, puro e determinístico)
- **Utility AI**: considerações com curvas (linear, inverso, quadrática, raiz, degrau, sino), pesos escalados por personalidade (traços mudam o que importa, não os dados), veto, desempate por semente explícita; `explain()` devolve o motivo ("opção (score): fator contribuição…").
- **Memória episódica** com esquecimento exponencial (meia-vida de 6 dias) e reforço do mesmo lugar; capacidade limitada.
- **Aprendizagem comportamental limitada e verificável**: habituação (0–0,8) cresce com encontros inofensivos, cai pela metade com um susto, decai 0,03/dia e reduz a distância de fuga em até 36%. Testada em `ia_tests.gd`; aplicada à fauna (`animal.gd`: coelho/galinha/vaca toleram o jogador que anda calmo).
- **Rastro de decisões** (buffer circular) compartilhado por animais e moradores; inspetor em jogo na tecla **F9** (animal mais próximo: estado, motivo, habituação; moradores: atividade, necessidades, fatos conhecidos, relação, últimas decisões com hora).

## Moradores (`sim/moradores.gd`, dados em `design/moradores_m07.json` e `design/dialogos_m07.json`)
- **Helena Duarte** (venda do cruzamento), **Tobias Wren** (carpinteiro), **Clara Whitfield** (veterinária rural itinerante): profissão, traços (sociabilidade, curiosidade, cautela, bom humor), casa (borda leste/oeste do mapa), local de trabalho/almoço, rotina por horário, interesses.
- **Movimento sem teleporte**: posição autoritativa no modelo, 36 px por minuto de jogo, caminhando pelo **grafo de caminhos** (BFS); teste: deslocamento por passo nunca excede a velocidade. Fora do mapa = em casa.
- **Necessidades** (energia, social) e **lazer por Utility AI** (visitar a propriedade, passear, descansar) com veto por chuva forte para cautelosos; "abrigar" na chuva forte para muito cautelosos (visível no rastro).
- **Percepção limitada e conhecimento situado**: só aprendem um fato ao passar a menos de 95 px da âncora; ou ouvindo de outro morador (conversa independente do jogador, ≤1 por par/dia); ou (futuro) o jogador contando. Cada fato guarda a **fonte** (`obs`, id do morador, `jogador`).
- **LOD**: passos de 5 min perto do jogador, 30 min longe; teste mostra que o resultado em período estável (11 h) é equivalente.
- **Diálogos contextuais** (60 falas): seleção por clima, estação, hora, relação, número de conversas, fatos que o morador sabe, ciclo de espera por fala (dias) e histórico das últimas 6 falas; falas de notícias recentes têm peso dobrado; o texto cita a fonte real ("Eu vi que…", "Ouvi de Tobias Wren que…"). Teste: 14 conversas seguidas sem repetição em sequência, ≥ 5 falas distintas, nenhum fato desconhecido, relação e memória no save.
- **Cenas emocionais opcionais** (`cutscenes_m07.json`): "Primeira noite", "A vizinha chega" (Helena caminha até o jogador; recompensa única de 12 moedas, idempotente) e "A primeira colheita"; condições por estatística, conhecimento do morador, relação e hora; puláveis, persistidas, devolvem o controle.
- Persistência aditiva: `state.moradores` (criado sob demanda; saves antigos migram intactos).

## Limites declarados
Sem profissões jogáveis ainda (loja, obras, clínica), sem relações entre moradores além da contagem de conversas, sem família/romance (propostas apenas), arte provisória, sem revisão humana dos textos, nenhum teste em aparelho físico. A "inteligência" é utilidade + máquinas de estado + memória; não há LLM nem rede.

## Atualização M09 (CP-58): serviços e vida autônoma
- **Serviços** (`moradores.gd`: `service_block/request_service/sell_to_helena`; botão contextual "Vender à Helena", "Contratar Tobias", "Pedir consulta à Clara"): só no expediente e com o morador no lugar; pagamentos pela contabilidade da campanha (vendas pela fronteira de mercado, C/N conservados; bônus de amizade 5–15%; demanda diária de 12 ovos e 6 kg por dia), Tobias trabalha na obra real enquanto estiver presente, Clara diagnostica a partir do bem-estar real das galinhas e relata rastros de raposa quando houve.
- **Conhecimento**: crenças falsas só são revisadas ao rever o lugar; fatos da aldeia (`aldeia:true`) nascem de eventos independentes (balcão, atendimento, feira) e circulam por conversas de vizinhos e encontros da rota da Clara.
- **Tempo**: moradores seguem o relógio da simulação (dormir, 10×, 60× e saltos), troca de dia detectada pelo relógio do mundo.
- **Teste**: `servicos_tests.gd` e `mundo_vivo_tests.gd`.
