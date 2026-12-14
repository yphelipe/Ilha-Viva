# Vila · arquitetura no jogo

[PR experimental #33](https://github.com/yphelipe/Ilha-Viva/pull/33) sobre 893a40c2. As imagens desta página são saídas do Godot fora do pacote. As dez referências foram consultadas separadamente e ficaram fora do repositório.

## Vistas comparáveis

Mesma entrada, personagem e escala nas três primeiras linhas. Antes em 58afd5a3, depois nesta revisão. Os horários de chegada a Teo e Bento mudaram com o desvio para a galeria e o galpão. O enquadramento novo desloca a sala para manter distância da barra. As plantas são as camadas de arquitetura do próprio compositor, sem atores e mobiliário. Clique para abrir no tamanho nativo.

Imóvel | Antes com HUD | Planta atual | Depois com HUD | 2×
---|---|---|---|---
Teo | ![Antes](antes/teo_1x.png) | ![Casa](depois/teo_planta.png) | ![Depois](depois/teo_1x.png) | [Antes](antes/teo_2x.png) · [Depois](depois/teo_2x.png)
Bento | ![Antes](antes/oficina_1x.png) | ![Oficina](depois/oficina_planta.png) | ![Depois](depois/oficina_1x.png) | [Antes](antes/oficina_2x.png) · [Depois](depois/oficina_2x.png)
Lúcia | ![Antes](antes/mercearia_1x.png) | ![Mercearia](depois/mercearia_planta.png) | ![Depois](depois/mercearia_1x.png) | [Antes](antes/mercearia_2x.png) · [Depois](depois/mercearia_2x.png)
Galpão de Teo | ![Antes](../../padaria_moinho/teo/galpao_1x.png) | ![Galpão](depois/remendos_planta.png) | ![Depois](depois/remendos_1x.png) | [Depois](depois/remendos_2x.png)
Padaria | ![Antes](../../padaria_moinho/sala_1x.png) | ![Padaria](depois/padaria_paredes.png) | ![Depois](depois/sala_1x.png) | [Depois](depois/sala_2x.png)
Moinho | ![Antes](../../padaria_moinho/moega_1x.png) | ![Moinho](depois/moinho_paredes.png) | ![Depois](depois/moega_1x.png) | [Depois](depois/moega_2x.png)

As três últimas linhas usam o antes do dossiê da fornada. O galpão manteve seus dois vãos e a bancada de remendos. A ligação com a casa foi testada nos dois sentidos. Padaria em cotovelo e moinho com corredor entre depósitos já tinham plantas distintas. Suas cascas foram renderizadas novamente com as molduras e a luz de 893a40c2, preservando as substituições da frente paralela. Casa da fazenda, estufa, celeiro, tinturaria do Cabo, trançado e secagem da Enseada ficam fora da vila. Passaram pela verificação de plantas e conservaram suas formas.

## Conferência visual com as dez referências

Referência | Princípio | Evidência e diferença observada
---|---|---
01 | Emoldurar a passagem com volumes | Prateleiras flanqueiam a janela de Lúcia, deixando livre a leitura do balcão. A vegetação é mais esparsa.
02 | Ligar níveis e distinguir materiais | Pedra na oficina, madeira na casa e degraus no acesso ao quarto. São desníveis visuais transitáveis no mesmo interior.
03 | Dormitório com escala própria | Cama estreita, mesa de luz e janela na alcova de Teo. Quarto de Bento com colcha e potes.
04 | Separar usos em salão aberto | Balcão comprido de Lúcia, faixa de atendimento e desvio para as sementes. O corredor à esquerda é de serviço.
05 | Ordenar uma sequência de trabalho | Ferramentas, bancada e encomendas de Bento. O moinho separa recebimento, processamento e saída.
06 | Escada em posição assimétrica | Acesso deslocado à secagem de Teo e quarto abaixo da cozinha de Bento. Os degraus são curtos e ainda têm pouca profundidade.
07 | Alas fora do eixo | O quarto de Bento não segue a largura nem o eixo da oficina. Corredor estreito entre ambos os volumes.
08 | Distribuir a partir de um núcleo | A carta de Teo orienta para o galpão a oeste. A leste fica a cama e abaixo o varal de peixe.
09 | Luz, folhagem e nicho | Pervinca na cozinha de Bento e mudas na galeria de Lúcia. Falta a riqueza de luz e folhagem das referências.
10 | Gradiente entre uso público e familiar | O público sai do salão para a galeria. O outro caminho leva do estoque à copa reservada.

O piso usa células de 16 px e recortes na resolução nativa. Comparei o topo visível das mesas, os pés contra o piso, as molduras escuras das janelas, a separação de cores entre madeira quente, pedra fria e tábuas marítimas, a luz e as sombras. A segunda passagem removeu listras pretas na pedra, separou os fogões e trocou a repetição da bancada de remendos por um varal. As capturas mostram menos sombra de contato e luz de janela que as referências. A carta cruzava a mesa e persistia no galpão. Agora usa a faixa superior e fecha ao atravessar a porta. A ala familiar de Lúcia é visível, com entrada vedada ao visitante. Não há aceite estético.

## Procedência

[Fontes diretamente conferidas, ledger e IDs](fontes.txt). Acrescentar godot/art/ e a extensão .png às chaves sprites/. Em tools/check_origem_vila.py, executar com --json para emitir o inventário do projeto e com --estrito para bloquear também as pendências globais. Os 46 registros do recorte passam por arquivo, SHA-256, registro de geração, ledger e restrição. A auditoria dos arquivos não demonstra sozinha quais quadros apareceram na tela.

No legado, 1.036 arquivos rastreados, 96 com restrição de seleção, godot/icon.svg sem manifesto e 25 scripts a revisar por desenho, inclusive elementos da interface, efeitos e sombra. Essa contagem inclui arquivos sem uso. A revisão global continua aberta. Nenhuma imagem nova incorporada ao runtime. Só recortes de ativos existentes. MCP PixelLab indisponível e cliente local sem PIXELLAB_HTTP_TOKEN1. Sem chamadas pagas. Ledger local de 720,6, sem confirmação remota de saldo.

Para nova seleção PixelLab faltam degraus com espelho e soleira de serviço marítima, piso pétreo contínuo sem borda de bancada, caixilhos com incidência de luz e sombra de contato compatível, mercadorias e objetos pessoais de família em escala de 16 px. Priorizar variantes diurna e noturna. Não usar as capturas como peças.

## Prova de carreira

Godot 4.6.3, OpenGL de compatibilidade. Automação reproduzível, sem sessão manual. Iniciar na raiz com a janela gráfica disponível e um diretório de saída novo. O teste escreve um slot de QA em perfil isolado. Além do marcador final, rejeitar qualquer ERROR no log.

```bash
export COSTA_OUT="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)"
godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync -s "$PWD/tools/rota_arquitetura.gd"
ROTA_AVATAR=masculino VILA_NOITE=1 COSTA_OUT="$(mktemp -d)" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync -s "$PWD/tools/rota_arquitetura.gd"
```

[Percurso diurno](percurso.txt) com os dois protagonistas em carreira livre clássica, 250 moedas iniciais, sem alterar estoque. Conversa com [Lúcia](depois/feminino_lucia.png), [compra](depois/feminino_semente_nabo.png) de cinco sementes de nabo por 90, retorno com 17 sementes e 160 moedas. Galeria, recusa no serviço, [carta de Teo](depois/masculino_carta_teo.png), galpão, dormitório e secagem, [Bento](depois/feminino_bento.png), cozinha, quarto e volta à rua. A seleção de mão e a orientação para cima são assistidas pelo roteiro. Os 20 destinos internos diurnos usam eventos de toque. Entrada, cancelamento por gesto e saída usam analógico virtual. A rota de toque não cruza portas automaticamente. O teste salva e reabre em outra simulação após cada destino.

Bento na cozinha às 18h50 | Teo na alcova às 21h20 | Galpão às 21h30
---|---|---
![Bento](depois/bento_noite_1x.png) | ![Teo](depois/teo_noite_1x.png) | ![Galpão](depois/galpao_noite_1x.png)

A primeira tentativa de entrar na oficina depois das 18h foi barrada pelo horário. Nova prova entrou antes e esperou dentro. Voltando do galpão foi preciso alinhar com a saída da casa. O roteiro agora toca no corredor e só depois usa o analógico para sair. Os dois postos noturnos são verificados por célula.

Separadamente, a fornada feminina usou três pés de milho preparados na lavoura pelo cenário de teste, 679 passos e saldo final de 610. Não conta como carreira começada do zero.

### Regressões

- MM12 33, MM12-ID 250, sala_save 211, carreira_integracao 164 e renderização 69 verificações sem falhas. Dois juncos ficavam visíveis em interiores ou ocultos no retorno. A transição usa o destino visual e a margem acompanha o estado do exterior.
- 1.696 passos controlados e 172 posições migradas pela prova histórica das alas da fornada. Inspeção estática das 12 plantas, 1.274 células. As 115 livres de Lúcia incluem o lado do serviço. A contagem técnica não representa permissão do jogador.
- Seis saves MM47 e MM48 com hash de origem mantido. A divergência no campo revisoes_salas foi reproduzida, e os testes exigem os cinco valores exatos de destino, além da igualdade de todo o resto. Nos três slots diurnos anteriores da vila, as posições de Teo (72, 126), Bento (184, 128) e Lúcia (136, 142.5) e o progresso foram preservados após migrar, gravar e reabrir. Uma posição antiga ocupada pode retornar à entrada da sala.
- [Pendências por caminho e linhas para revisão](legado.txt). QA estrito global continua aberto.

## Catálogo geral e integração

A numeração 01–10 acima é a dos anexos da missão. Em separado, usei as descrições do [catálogo de 83](../../MM40B_83_REFERENCIAS.md) e a [régua da ilha](../../REGUA_VISUAL_83.md). Não houve nova leitura do ZIP. Comparei a articulação da cozinha de Bento (02 e 35), a galeria e o agrupamento de mercadorias (08, 29 e 33), o canto da janela e a mesa de Teo (11 e 41), a altura da bancada diante do corpo (26) e a leitura das passagens à noite (12, 15 e 74). Ainda falta reforçar a incidência de luz junto aos caixilhos e a distinção entre usos na galeria.

O avanço paralelo 912aa6d8 foi mantido nas soleiras e nos testes de migração. O avanço e72ecb19 entra com a auditoria de pedidos liquidados, a prova de pixels e os contratos de câmera, atualizados para alcova na revisão 4. A revisão 893a40c2 fornece a iluminação das superfícies, os encaixes e a oclusão da moega. A travessia atrás dela percorreu 9–10–11 e 11–10–9. [Ver captura](depois/atras_moega_1x.png). A iluminação por shader herdada ainda exige análise de procedência como efeito.
