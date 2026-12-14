# Vila em conjunto · ensaio de 14/12/2026

Rascunho de manutenção sobre #21 c020823. Combina #22 b7d0f61 e #24 fc9ad17, sem promover #15. Nenhuma arte nova, alteração de mapa, interior, diário ou crédito. Os registros e o vídeo em g2b são históricos da #24.

## Comparação com HUD

Godot 4.6.3, OpenGL, primavera 3, sol, 10h, mesma personagem de frente para o norte. Cada par mostra a mesma câmera em 576×270 e 1152×540. Para reproduzir, usar o mesmo tools/vila_hud.gd nas duas revisões após importar godot, com COSTA_OUT apontando para uma pasta existente. A cena fixa usa um perfil de controle com 100 moedas. A carreira abaixo é independente.

| Vista | G1 | Conjunto |
|---|---|---|
| Mercearia | [1×](evidencias/integracao/g1/feminino_sol_loja_1x.png) · [2×](evidencias/integracao/g1/feminino_sol_loja_2x.png) | [1×](evidencias/integracao/integrado/feminino_sol_loja_1x.png) · [2×](evidencias/integracao/integrado/feminino_sol_loja_2x.png) |
| Jardim | [1×](evidencias/integracao/g1/feminino_sol_jardim_1x.png) · [2×](evidencias/integracao/g1/feminino_sol_jardim_2x.png) | [1×](evidencias/integracao/integrado/feminino_sol_jardim_1x.png) · [2×](evidencias/integracao/integrado/feminino_sol_jardim_2x.png) |
| Pátio de Bento | [1×](evidencias/integracao/g1/feminino_sol_bento_1x.png) · [2×](evidencias/integracao/g1/feminino_sol_bento_2x.png) | [1×](evidencias/integracao/integrado/feminino_sol_bento_1x.png) · [2×](evidencias/integracao/integrado/feminino_sol_bento_2x.png) |
| Telheiro | [1×](evidencias/integracao/g1/feminino_sol_lenha_1x.png) · [2×](evidencias/integracao/g1/feminino_sol_lenha_2x.png) | [1×](evidencias/integracao/integrado/feminino_sol_lenha_1x.png) · [2×](evidencias/integracao/integrado/feminino_sol_lenha_2x.png) |
| Praça | [1×](evidencias/integracao/g1/feminino_sol_praca_1x.png) · [2×](evidencias/integracao/g1/feminino_sol_praca_2x.png) | [1×](evidencias/integracao/integrado/feminino_sol_praca_1x.png) · [2×](evidencias/integracao/integrado/feminino_sol_praca_2x.png) |

Na [composição inicial](evidencias/integracao/bruto/feminino_sol_loja_2x.png), a pedra translúcida assentava diretamente na grama lateral. A franja também tratava a soleira como rua. Em tools/vila_acostamento_g2.gd a máscara em (49,17) passou de 9 para 0. Agora o acesso compartilha uma única lista de células com a exclusão da franja e recebe terra sob a pedra. Testadas também (50,17) e (49,18). Permanecem 90 células de borda, 4.290 pixels de acabamento e 28 células de praça na amostra.

No pátio, as tábuas marcam as pilhas e deixam o corredor livre. A faixa escura em L já era piso de serviço em G1. O telheiro e a pervinca perdem opacidade na passagem e recuperam ao sair. A 1×, o jardim continua denso junto à cerca e a sacaria clara chama atenção ao lado da porta. Confirmar leitura em tela pequena com jogador sem roteiro.

## Percurso e limites

Rodar bash tools/qa_quadra_g2b.sh em display real ou virtual. Vida livre, clássico, sem introdução, perfis temporários separados. Em cada avatar, 1.009 passos de simulação externa e 13 toques contados pelo percurso da quadra. Caminho da fazenda até Lúcia, Teo, Bento, praça e nova volta exterior. Alterna trechos planejados pelo jogo com entrada sintética, incluindo arrasto, cancelamento, retomada, saída e ação próxima. Compra de cinco sementes por 90 moedas, de 250 para 160. A obra de 600 fica bloqueada. Após salvar e carregar, conferir 17 sementes, saldo, amizades e quadro. A regressão independente G2B_ENCOMENDA usa saldo preparado só para a encomenda. O emulador recebe o save normal.

Os destinos já eram conhecidos. O teste verifica retorno aos serviços e a indicação das placas. Não mede descoberta espontânea, cansaço humano ou conforto em aparelho. Consultar a PR para resultados por SHA. Aceite artístico e físico pendentes.
