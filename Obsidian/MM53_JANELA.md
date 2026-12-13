# MM53 | A janela de Almir e a vida da vila

13/12/2026. Integração sobre 317f72c na linha única de Ilha Viva. Versão de desenvolvimento 0.1.53, código 53, Android com.ynoviq.fazenda.ilha51. A partida de Yan continua fora dos testes. A expansão permanece aberta.

## Da horta à janela

O bilhete da primeira colheita sugere guardar um nabo. Entre em casa, siga em frente até a janela da parede norte e use a mão. O botão de ação e o toque no peitoril abrem os dois vasos. Cada vaso tem seu próprio calendário. Escolha na mochila um nabo, milho, tomate, mandioca, batata-doce ou abóbora. O plantio consome uma unidade e uma carga do regador. A próxima rega pode ser no dia seguinte ou mais tarde. Depois de outra noite, recolha três sementes dessa cultura. O primeiro exemplar de cada variedade entra no registro cumulativo. As estações continuam valendo na hora de semear ao ar livre.

O vaso não recebe chuva através do vidro. Uma viagem longa não perde o que já foi investido. Ao amanhecer há um lembrete da rega ou da coleta. A mochila entrega primeiro os produtos comuns e a confirmação avisa se só houver selecionados. A transação de estoque precede o gasto de água ou a remoção da planta. Se a pilha estiver no limite, a colheita continua disponível. Os campos opcionais de progresso guardam apenas o tipo, as datas e as variedades concluídas. A validação recusa datas futuras, segunda rega no mesmo dia, índices inválidos e registros pela metade.

## Cenas e movimento

* A janela aproveita os potes da própria prateleira e brotos do catálogo das seis culturas. O vidro reage ao tempo e à passagem do dia. A escala é nativa e os vasos não ocupam o piso.
* Os torrões, a semente em arco, os respingos e a colheita só aparecem após a confirmação da simulação. O conjunto transitório usa oito sprites reutilizáveis. Trocar de lugar ou de partida limpa os efeitos.
* Na prensa, o queijo assenta durante o aperto do fuso. Ao retirar o lote, o eixo volta ao repouso. Carregar uma partida não repete a animação. A Casa das Redes e o pano do estandarte da feira reagem ao vento e ao clima com os suportes fixos.

## A visita seguinte

A rotação antiga combinava os pesos 7 e 3 com um módulo 5. Em visitas diárias o avanço era 10, sempre o mesmo resto. Teo, Lúcia e Bento agora têm 132 textos no novo repertório. Há 25 pares de entrega e lembrança. Por exemplo, Lúcia usa a flor como marcador no caderno da venda e na primeira conversa comum do dia seguinte conta como a encontrou. A conversa de aniversário e as falas de eventos conservam prioridade sobre o reencontro. Sem ponto extra por repetição.

## Provas e limites

Godot 4.7.2 local sem tela. A simulação percorreu 17 dias e as seis variedades. O teste de geometria confrontou 625 pares de ocupação dos vasos. O teste de toque forneceu um nabo e um milho no início, percorreu 42 passos e realizou seis leituras do save por protagonista, em duas proporções de tela. A horta cobriu 32 combinações de personagem, ação e direção. A prosa passou em 416 verificações. A prensa passou em 261 e o percurso da queijaria em 574 passos. As rotas de início dos ofícios e da pesca passaram em seis partidas cada.

Reprodução pela rotina tools/qa_mm45.sh com tela virtual. No ambiente sem tela, executar os casos janela, janela_visual, prosa_vila, brisa, prensa_movimento e gesto_horta em godot/scripts/tests e o percurso tools/janela_mm53.gd. A automação com tela coleta cinco imagens por protagonista e as ações da horta. As composições locais de sprites em CPU servem para examinar encaixe e movimento. Ainda é preciso conferir a câmera, a leitura do menu e o desempenho no Android.

Zero gerações novas. Reaproveitamento da arte PixelLab em uso, sem promoção de candidatos pendentes. Sem alteração de zoom, música ou compressão. A referência de tamanho da MM48 é 40.660.407 bytes. A meta parcial física é 60.660.407 bytes e exige também 20.000.000 bytes líquidos jogáveis elegíveis. Aferir a nova versão somente após a exportação ARM64 assinada.

## Referências consultadas em 13/12/2026

* [Eric Barone, notas de atualização 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/) para estudar a variedade de reações e situações sociais. Textos e situações de Ilha Viva são próprios.
* [Godot, Sprite2D](https://docs.godotengine.org/en/4.6/classes/class_sprite2d.html) e [CanvasItem](https://docs.godotengine.org/en/4.6/classes/class_canvasitem.html) para recortes, ordenação visual e modulação da cor.
* [[MM52_INTEGRACAO]] e [[MM51_OFICIOS]].
