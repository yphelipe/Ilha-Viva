# MM14 | Resultado (Claude) — produção visual e mundo vivo

Branch `claude/novo-rpg-base-limpa`. **Nada aqui é aprovação artística**: CI verde não é aceite; Jarbas audita e Yan aprova. Sem teste físico no S23. Nenhuma paridade com Stardew é afirmada.

## Entregas por família (com prova)
| Família | O que entrou | Prova | Créditos F |
|---|---|---|---|
| **A · terreno/vegetação** | `praca_f1`/`servico_f1` (Wang 16, gate de materiais) + 8 famílias de flora por habitat: baobá, mangueira, flamboyant, coqueiro, bambu, ravenala, bananeira, hibisco; 282 objetos no layout (gerador determinístico); árvores antigas convertidas em massas por habitat, áreas lavráveis preservadas | `mm14_tests` 137/0, `check_escala`, `evidencias/mm14/antes_depois_{fazenda,lagoa,pomar}.png` (mesmo zoom/hora/posição) | 9 gastos nesta fase (9 restantes) |
| **B · culturas** | milho e abóbora completas (8 estágios, sementes, ícones, catálogo, pedidos), testes de compra/plantio/estação | `mm14_tests`, `mm05_tests`, `longrun_tests`, `ui_tests` | 4 restantes |
| **C · fauna** | **zebus** (create-character-v3 template `horse` + animate v3 `walking`), 4 direções × 8 quadros reais; régua `bovino_zebu`, verificador/método de **animal** (família `animal` no `pl_metodo`), `Rebanho` na simulação (rotina dia/noite, afastar-se do jogador, sem teleporte), render por quadros reais | `rebanho_tests` 51/0, `evidencias/mm14/zebu_sequencia_caminhada.png` | 9 gastos (6 restantes) |
| **D · moradores** | **Bento anda** com arte PixelLab própria (sul 6 quadros, norte 8, oeste 8; direita = oeste espelhado em runtime). Residente da oficina: rotina bancada→escritório sem teleporte; conversa/encomendas continuam válidas | `bento_tests` 10/0, `check_escala`/`check_personagens` OK, `evidencias/mm14/bento_oficina_sequencia_caminhada.png` | 4 gastos (≈3 restantes) |

## Falhas e limites (registrados, não escondidos)
- **Bento:** o conjunto "east" gerado saiu virado para a **esquerda** (mesmo lado do oeste) → descartado (1 crédito perdido). Quadros sul 00 e 07 têm 23 px de largura (limite 22): excluídos do ciclo (sul = 6 quadros) em vez de afrouxar a régua. Parado-sul = quadro real 03 da caminhada (a rotação sul não veio no estado). `tools/integrar_bento.py` documenta e é reproduzível.
- **Lúcia:** continua **estática** (caminhada anterior reprovada por altura 32–33 px com coque; `normaliza_canvas` corrige canvas/pés, não altura). Não repago sem nova decisão; lacuna aberta.
- **Galinhas:** continuam com salto provisório (animação falsa). Bloqueio exato: PixelLab exige canvas mínimo 32×32 e a galinha mede 11×12 px (escala fiel perderia 3× de definição ou viraria objeto fora da régua). Lêmure rejeitado por escala. Fauna: 6 créditos não gastos por falta de método seguro, sem burlar.
- **Frente A:** discos de areia/terra assados sob alguns sprites ainda dão aspecto de "tapete"; flamboyant lê rosado/outonal; samambaia rejeitada (`art_rejeitados/veg_mm14`); bordas sul ainda de conífera repetida. Revisão integral das artes antigas **não concluída**.
- **Frente B:** milho estágio 1 mais alto que 2/3; tomate estágio 1 e ícone `semente_nabo` ainda faltam; ouro do bot ativo na partida longa (≈63 mil) pede revisão de balanceamento.
- **Frente D arquitetura:** **transição contínua exterior↔interior NÃO resolvida** (o modelo atual troca de cena; falta base de engenharia — interior renderizado no mesmo mundo com oclusão de parede/porta). Mercearia: planta própria e fachada não refeitas; arquitetura 7 créditos intocados; oficina composta segue candidata.
- Créditos: 22 gastos antes da integração MM14 + os desta fase; o "74 restantes" do pedido não bate exatamente com o ledger (ver `ledger/pixellab_ledger.json`, saldo API 1082,4; reserva 300 intacta).

## Comparação concreta com Stardew (referência, sem cópia)
- Vegetação: antes, mata de carvalho/conífera uniforme; agora silhuetas distintas (copas largas do baobá, leque da ravenala, colmos do bambu, coqueiros na margem) e leitura de habitat — **superior em identidade, inferior em densidade de sub-bosque e variação sazonal** (Stardew troca copas por estação; aqui flora tropical ainda sem variante sazonal).
- Fauna: zebu animado com patas em contato e sombra, **comparável em leitura**, ainda poucos animais (1 espécie) → inferior em variedade.
- Moradores: Bento com 3 direções reais e rotina; **inferior** a Stardew em número de poses (sem tarefas animadas: serrar, escrever).
- Interiores: continuam cortados do exterior → **inferior** (eliminatório até a transição existir).
