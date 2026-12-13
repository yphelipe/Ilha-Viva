# MM45 | Uma volta da fazenda à lagoa

Base 5b47f45. [Vistas de referência](evidencias/mm45/antes) em 74c4dfb. A direção e o aceite cabem a Jarbas. Nenhum piloto novo no jogo.

## Produção

O acervo não continha boia PixelLab. O marcador de pesca era provisório. Saldo REST 824,6 e zero pendências locais. H2 objetos/UI em 6/20. Pixen 16×16, um crédito observado, validação a seco. Sem envio de imagens ou de paleta. Para verificação local, paleta objetos_vegetacao_proposta_v1.png autorizada com SHA-256 `cb7439e612c454cf3b992a7202168e3cc0c1466481c11efa4643372cefd1ab2f`.

H2_boia_mm45:sync · [original](../art_candidatos/mm45/boia_mm45.png) · 14×14 · SHA-256 `257a5cf398ec7ee94309396657ac10b0389d607d6a404c8773b74908a923acc7`. Custo real 1. Saldo 823,6 reconciliado, sem pendências. Falha técnica. Os 196 pixels são opacos, incluindo a paisagem escura ao redor. Sem série ou promoção.

A lâmpada de mesa da casa não atende ao uso externo em poste. H2_lamparina_mm45:sync · [original](../art_rejeitados/art_candidatos__mm45__H2_lamparina_mm45/lamparina_mm45.png) · 8×14 · SHA-256 `378b9cc3bf89dbf601f21b2a79141377d24cb66f915d1d631c1a356c67d83d14`. Mesmo método e validação. Custo real 1. Saldo 822,6 reconciliado. Rejeitada pelo verificador com 24,4% fora da paleta, limite de 15%. Nenhuma repetição. Rodada encerrada com 2/12, objetos/UI 8/20, reserva de 300 íntegra.

## Integração antes da extensão

[Antes](evidencias/mm45/antes) · [Depois](evidencias/mm45/depois). Câmera de 576×324 em 1× e 2×. O estudo MM40B guiou a continuação da pedra até a curva, o desgaste da trilha entre cercado e pomar e a atenuação no contorno visível da copa (03, 07, 18, 24, 30, 46, 50, 52, 77 e 83). Solo seco, umidade por vizinhança e broto na primeira noite de crescimento nos lotes de 60, 70 e 80 (16, 24 e 76). Juncos fora dos pés, claridade local no acesso e profundidade da margem (10, 62, 64, 70, 12 e 56). A mão pesca e o regador abastece. A entrada repetida durante 160 ms após lançar a linha não resolve a pescaria. Preservado o marcador funcional anterior.

## O viveiro e a vila

[Mapa inteiro](evidencias/mm45/guia/ilha_inteira.png) · [Travessia alta](evidencias/mm45/guia/travessia.png) · [Viveiro da Foz](evidencias/mm45/guia/viveiro.png) · [Entregas da Foz](evidencias/mm45/guia/entregas.png)

A costa em 95c6337 prolonga a ilha para o sul. As passagens do Rancho e do Pomar substituem seis células de água. As demais 7.162 células antigas mantêm o terreno. A malha passa de 128×56 a 128×72. O [ensaio em e8ac077](evidencias/mm45/base_e8ac077.txt) contou 4.044 células conectadas. O [ensaio integrado](evidencias/mm45/base_integrada.txt) contou 4.387. O ganho de 343 inclui seis células nas pontes e 337 ao sul. Permanecem as sete soleiras e as cinco células fora da busca. As distâncias do guia coincidem com as caminhadas, inclusive as seis anteriores. Da fazenda são 79 passos à travessia, 76 ao canteiro e 82 à entrega. O mapa tem 24 destinos. O guia inclui ainda duas paradas de leitura.

No dia de feira, desça pelo [Rancho](evidencias/mm45/costa/feminino_sol_rancho.png), abra o viveiro com a mão na ponta sul da ponte e [semeie](evidencias/mm45/costa/feminino_sol_viveiro_plantar.png). Volte pelo Pomar. No dia seguinte entre pelo Pomar e confira as [mudas prontas na chuva](evidencias/mm45/costa/feminino_chuva_pronto.png). No canteiro, [leve duas unidades de plantio](evidencias/mm45/costa/feminino_chuva_viveiro_levar.png) no estoque de sementes de nabo. Na cesta a leste, [entregue à comunidade](evidencias/mm45/costa/masculino_chuva_viveiro_entregar.png) e receba um adubo. A cesta passa a mostrar produção e o histórico conserva a primeira entrega, a última e o total. Estoque cheio mantém a safra. A mesma área pode ser semeada novamente. O viveiro de pesca de Teo continua independente.

O estudo MM39 orientou a separação do caminho público e da área de serviço, o vão livre diante das duas pontes e a escolha na segunda visita. As tábuas, bordas, palha, cesto, solo e brotos são recortes nativos de arte PixelLab do jogo. A cena usa a ordem dos pés, sombras e luz localizada. O estado é restaurado pelos dados de carreira. O toque só confirma com a mão adjacente. Um toque sobre a barra seleciona uma ferramenta sem mover a personagem. O percurso verifica a aproximação pelo direcional e as quatro travessias por toque. As duas carreiras voltaram a dormir e reabriram no dia 15.

## Verificação e imagens

- [Percurso com HUD em movimento](evidencias/mm45/rota.mp4) · [Ida e volta dos dois protagonistas](evidencias/mm45/costa) · [Marcos de execução](evidencias/mm45/percurso.txt)
- [Antes em e8ac077](evidencias/mm45/e8ac077) · [Agora](evidencias/mm45/marco). Comparação com tools/comparar_costa_mm45.gd nas mesmas câmeras, dia 68 às 11h15, em 1× e 2×. Ver foz, chuva, pomar, cocho vazio e servido e copa depois da colheita.
- [Cozinha de Jarbas](MM45J_VILA_COZINHA.md) incorporada uma única vez em 118cc92 a partir de a77670e. São 40 pedidos, 15 técnicas e oito novas falas. Três lotes, duas margens e três viagens na prova adicional. Os sete catálogos da exportação incluem agora também os três destinos da costa.
- Godot 4.6.3 importado. [48/48](evidencias/mm45/regressao.txt) com três processos e saves isolados. Passaram os cinco testes da auditoria e a conferência dos identificadores. O teste permanente tools/qa_mm45.sh verifica as provas em janela, estoque, persistência, datas, toques repetidos, câmera, mapa e rotas. A CI inicial de 7d41f87 detectou a falta de classe nos derivados da copa. 8d7d760 registra a classe árvore existente sem alterar a faixa.
- Aceite delegado a Jarbas. A copa só entra em pomar1 pelos dois derivados rastreados e comparados pixel a pixel com a composição aprovada para teste. O cocho usa apenas madeira e palha do jogo sobre G8. Os quatro originais recusados continuam fora da exportação. A jovem não tem substituta. [Medição física do APK](MM45_APK.md).
