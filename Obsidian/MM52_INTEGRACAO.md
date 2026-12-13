# MM52 | Um único Ilha Viva

13/12/2026. A orientação é começar a jogar quando a experiência estiver pronta. A partida pessoal ainda não começou. O desenvolvimento continua com dados de teste isolados. Não excluir nem migrar dados de telefone e não pedir uma nova partida a cada etapa.

## Conteúdo acumulado

A versão de integração reúne a MM51 (a0cf7bf), a MM51B (4d7236b) e o percurso de validação da vila (578b855). A linha de desenvolvimento é `novo-rpg/mm17-android-boot-oficios-na-roca`. O histórico antigo `main` é de outro projeto Git sem ancestral comum. Não foi reescrito. Esta é uma integração parcial, sem novas artes, músicas ou destinos.

* A pessoa escolhe a horta ou a pesca para chegar às duas oficinas na primeira semana. O quadro confirma o preço da troca antes de retirar os itens. O prazo do desafio depende da inscrição. Ver [[MM51B_TROCA_DA_VILA]].
* O clique na ponta da prensa pronta precisa resistir a cancelamento e repetição, sem duas retiradas. A mesma sessão passa pela venda, carta da Lúcia, conversa com Bento, mochila e omelete do rancho. A prova da cozinha fornece os ingredientes. Ver [[MM51_OFICIOS]].
* O teste de cena aguarda o aviso anterior sair para não mostrar orientação vencida. A arte continua a do projeto. Nenhuma aprovação artística decorre desse teste.

## Instalação e manutenção

Usar o nome Ilha Viva e manter `com.ynoviq.fazenda.ilha51` independente da numeração. O 51 é parte do identificador original. Versão interna 52, 0.1.52-debug, ARM64 paisagem. O teste lê a identificação do manifesto compilado, valida o rótulo e registra o certificado de teste no relatório antes da instalação em emulador. O percurso e os prólogos rejeitam o identificador paralelo da MM51B.

Conforme o [guia Android de atualização](https://developer.android.com/google/play/app-updates) consultado em 13/12/2026, o sistema exige identidade e certificado compatíveis e código de versão não inferior. Os executores geram certificados de depuração locais. A mesma identidade evita ícones paralelos, mas não garante atualização de um debug anterior. Preservar uma chave de distribuição privada antes da primeira entrega pública. Nunca incluir credenciais na árvore ou nas evidências.

## Evidência e limites

No Godot 4.7.2 sem janela, PCK de conteúdo da MM51B, SHA-256 1412a22701f48970697037dcd72bdcd7963b662678babd14b90747274c8fff7e, com os scripts integrados. Verificação dos 21 hashes. As 12 simulações da primeira semana pulam o prólogo e partem com a mochila normal. Horta termina no dia 7 e pesca no dia 5. Dois protagonistas, três dificuldades, 84 recargas ao todo. Na interface dirigida, 12 telas da troca e 20 sequências de toque. Os guias passaram em 140 verificações e 50 rotas. A prova integrada de ofícios terminou com OFICIOS_MM51_OK. Não há avaliação humana do ritmo.

O teste da automação Android local usa comandos simulados. Confirmar exportação, emulador, fotografias da cena e tamanho nos fluxos da revisão integrada. A MM51 tinha 40.766.671 bytes e a referência MM48 tem 40.660.407 bytes. A meta de 20 MB úteis está em aberto. Não somar os APKs. Usar apenas o APK da execução Android validada, com seu SHA-256. Não confundir versão de integração com jogo terminado.

## Segunda etapa na mesma linha

Ao comparar a revisão 713ac1b com a MM50C, identifiquei duas funções que não tinham acompanhado as oficinas. A integração de e71a2c4 mantém os ícones, o retrato e as leituras da prensa e da irrigação da MM51B. A configuração de aplicativo separado da MM50C fica só no histórico. Sem novo ativo, áudio, destino ou gasto. O ramo experimental dos Serões, com testes anteriores falhos e uma versão diferente do secador, fica fora desta integração.

* Ao concluir a semana, o quadro dá a resposta de Lúcia ou de Bento de acordo com a rota e o prêmio. Reler a resposta e consultar a troca não concedem uma segunda recompensa. O cabeçalho separa as ações. Ver [[MM50C_BILHETES]].
* O editor grava ao sair com alterações. Fechar ou trocar de aba após falha mantém o desenho disponível para tentar novamente. O teste em emulador exige um nabo regado e 13 pedras antes de suspender, na pausa e no arquivo lido após a retomada. A validação do desenho usa as seis linhas completas, sem repetir os gestos do jogador.
* No ensaio local com Godot 4.7.2 sem janela, carreguei os scripts atualizados com os recursos do PCK da MM51B. As duas novas partidas saem da criação, pulam a introdução, percorrem 325 passos e 30 ações cada e chegam ao dia 5 com sete releituras cada. Uma escolhe três adubos e a outra oito rações. As 12 partidas da prensa e pesca continuam chegando ao prêmio. Os dois bilhetes, as duas releituras, 2.318 verificações do editor e 28 testes Python passaram. Conferir a execução Android do commit integrado para o resultado do APK.
