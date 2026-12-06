# PF41: regressões de integração

Godot canônico `4.6.3.stable.official.7d41c59c4`, Linux headless, áudio Dummy,
passo fixo de 60. Cada ensaio usa um `XDG_DATA_HOME` isolado. Não são capturas
nem teste físico Android.

`summary.json` registra as oito suites: tempo dos moradores/visitantes,
carregamento, relógio/HUD, modal, sono, contrato de oclusão, serviços e
reimplantação territorial. O gate exige saída
zero, marcador presente e ausência de erros de script, recursos ou vazamentos.
Os logs são preservados por suite; não somar suas asserções como quantidade de
defeitos do jogo.

## Falha intermediária preservada

`initial-summary.json` e `initial-npc_time.log` guardam a primeira integração.
A fixture de modelo usa valores booleanos no dicionário de NPCs para exercitar
os ticks sem criar apresentação. O novo callback de movimento tentava tratá-los
como `Node`: a suite imprimia seu marcador de aprovação, mas havia erros reais
de tipo. Por isso o gate também examina o log e reprovou a execução.

O callback e a reconciliação de saltos agora verificam a capacidade do nó antes
da chamada. O modelo isolado continua utilizável, sem relaxar o gate nem apagar
a falha. O rerun de tempo dos moradores passou com 43 verificações e log limpo.

Os testes novos de rotas/migração/conversa e de copas têm escopos próprios nos
índices adjacentes. O CI da fonte publicada ainda precisa confirmar importação,
regressões integrais, imagens, projeto e APK.
