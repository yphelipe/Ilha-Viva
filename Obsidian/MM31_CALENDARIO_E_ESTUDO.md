# MM31-J | Calendário sazonal ligado ao mundo

12/12/2026. Base 07cdf04da25843335b140830c144fdace8dea66f, que integra a arquitetura MM30 e memória social, CI 49009978349 success. Candidata isolada; não sobrescrever a branch ativa nem a correção do caderno de gostos.

## Nova leitura direta

A cópia montada de Stardew Valley Android 1.6.15.3 (245), nesta sessão, contém 272.629.760 bytes; o ZIP externo não tem diretório central completo. Recuperados base.apk (4.858.693 bytes) e split_config.arm64_v8a.apk (53.857.797 bytes) com fim de deflate e CRC conferidos. O split_content recuperado parcialmente tem 213.871.485 bytes e está truncado no arquivo XACT/music.xwb. Foram indexados 3.554 membros completos, entre eles 3.550 XNB. Não afirmar que o APKS completo foi verificado nesta rodada. Cada XNB estudado foi descompactado e verificado por tamanho e CRC, com leitura de inteiros de 7 bits, type readers, dicionário e fim do payload.

Catálogos string/string integralmente percorridos nesta rodada:
- FestivalDates: oito datas recorrentes (duas por estação). Os oito arquivos individuais contêm 82, 85, 105, 86, 94, 94, 96 e 93 entradas, respectivamente (735 ao todo). Todos têm metadados de nome, condições e configuração; cinco contêm chave mainEvent. Não inferir que três não tenham evento principal por ausência dessa chave.
- animationDescriptions: 105 entradas, 76 com três campos delimitados por barra, 23 com quatro e seis com cinco/seis.
- Quests: 66 entradas (37 com nove campos, 29 com dez).
- TV/TipChannel: 64 entradas. TV/CookingChannel: 32 entradas.
- Também conferidos cabeçalhos e contagens raiz de 25 Buildings, 48 Characters, 91 Locations, 77 Shops, 18 HomeRenovations, 50 Crops, 74 Fish, 33 SpecialOrders e 36 Powers. Leitura de cabeçalho não significa deserialização completa dos leitores refletivos nem execução.

Princípio aplicado: data recorrente, condições, apresentação e interação pertencem a dados diferentes, e o calendário deve derivar do mesmo estado usado pela simulação, não duplicar o conteúdo. Nada do material comercial foi copiado para os assets ou código.

## Produção candidata

Diário > Calendário: 28 dias por estação, navegação entre estações/anos até o próximo ano, retorno à data atual, marcas para feiras, aniversários, último dia de pedidos e data de conclusão de serviços da oficina. Selecionar dia mostra nome/horário/bonificação da feira, aniversários, compromissos registrados e culturas seguras segundo a mesma previsão de plantio (rega diária, sem estufa/adubo). A presença de Ria respeita a disponibilidade do recurso social em carreiras configuradas; não implica presença física. Consulta não avança dia, não altera moeda, amizade, estoque ou save. Sem novo schema e sem gasto de PixelLab. Calendário não inventa previsão meteorológica de longo prazo nem promete que o jogador terá sementes.

Arquivos: calendario_vila.gd, menu_jogo.gd, calendario_vila_tests.gd, ui_tests.gd e CI. Testes exercitam as oito estações de dois anos, transições, feiras reais, aniversário, prazos simultâneos, retirada, plantio e navegação pelos botões reais. A execução ainda depende da CI candidata. Não promover antes de verificar; nenhum teste físico no S23.

## Handoff

Manter Codex trabalhando na produção artística e integração jogável de arquitetura/NPC/fauna, evitando duplicar este calendário. Integrar alterações pontuais sobre HEAD atualizado, preservando o caderno de gostos e a nova diretriz arquitetônica. Próximas frentes sugeridas pela inspeção: calendário de eventos com gatilhos e cenas próprios; animações por ação e expressão; conteúdo culinário e descobertas integrado à progressão. Não tratá-las como implementadas.

## Correção e integração

CI isolada 49012136598: UI 340 verificações aprovadas, calendário 253/254. O teste incorretamente presumiu que o nabo morre ao passar da primavera ao verão. O catálogo autoral permite primavera, verão e outono. Corrigido o teste, com controles para milho, inverno e último plantio seguro. Não alterar a regra de cultivo. Integrar junto ao caderno de gostos validado em fffabed (CI 49011376852 success), mantendo a branch ativa do Codex intacta.
