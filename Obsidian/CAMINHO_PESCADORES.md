# Caminho dos Pescadores

## Primeiro marco jogável
Derivado da Enseada em 20dc0db. Fachada, barco, circulação da vila, ponte e terreno salvo preservados. Da soleira em (60,12) siga a trilha a leste pelo norte da oficina, desça e vire na estrada de areia até (93,27). Na sala, leia a carta com A e siga para cima na porta à esquerda do fogão. Para retornar desça pela abertura central do galpão.

Godot 4.6.3 no desktop, primeira ida e volta feminina com os controles do jogo e recarga verificada no anexo. As vistas repetem o ponto de câmera. O desvio pelo galpão adianta o relógio exterior. O novo anexo tem 46 células livres conectadas. Planta, acessos, mundo e régua passaram. Em revisão visual, sem aceite definitivo. Encomenda e Android seguem no marco seguinte.

| Vista | Antes | Caminho |
|---|---|---|
| fachada 1× | ![](evidencias/pescadores/antes/fachada_1x.png) | ![](evidencias/pescadores/depois/fachada_1x.png) |
| fachada 2× | ![](evidencias/pescadores/antes/fachada_2x.png) | ![](evidencias/pescadores/depois/fachada_2x.png) |
| sala 1× | ![](evidencias/pescadores/antes/sala_1x.png) | ![](evidencias/pescadores/depois/sala_1x.png) |
| sala 2× | ![](evidencias/pescadores/antes/sala_2x.png) | ![](evidencias/pescadores/depois/sala_2x.png) |
| via_65 1× | ![](evidencias/pescadores/antes/via_65_1x.png) | ![](evidencias/pescadores/depois/via_65_1x.png) |
| via_65 2× | ![](evidencias/pescadores/antes/via_65_2x.png) | ![](evidencias/pescadores/depois/via_65_2x.png) |
| via_82 1× | ![](evidencias/pescadores/antes/via_82_1x.png) | ![](evidencias/pescadores/depois/via_82_1x.png) |
| via_82 2× | ![](evidencias/pescadores/antes/via_82_2x.png) | ![](evidencias/pescadores/depois/via_82_2x.png) |
| via_93 1× | ![](evidencias/pescadores/antes/via_93_1x.png) | ![](evidencias/pescadores/depois/via_93_1x.png) |
| via_93 2× | ![](evidencias/pescadores/antes/via_93_2x.png) | ![](evidencias/pescadores/depois/via_93_2x.png) |
| galpao 1× | Inédito | ![](evidencias/pescadores/depois/galpao_1x.png) |
| galpao 2× | Inédito | ![](evidencias/pescadores/depois/galpao_2x.png) |

PixelLab H3 arquitetura, 726,6 → 720,6. Seis pedidos PixFlux síncronos conciliados de 1 crédito cada, sem repetição. IDs no ledger com prefixo H3_ e sufixo _pescadores, na ordem carta, vigia, banco, abrigo, remendo, boias. PNGs de runtime em godot/art/sprites, hash e procedência em MANIFEST.json. Cofo, malha pendente, pisos, capim, pedra e junco do acervo.

## Encomenda integrada · 8de43ab4

[Vídeo da partida, 37,8 segundos](evidencias/pescadores/percurso.mp4) · [Diário](evidencias/pescadores/ela/diario.png) · [Registro dos testes](evidencias/pescadores/rotas.txt)

Em uma manhã de sol, fale com Teo junto ao barco e escolha **Rede do barco**. Entre na casa de telhado azul, use a mão na mesa e siga a trilha pelo norte da oficina. Puxe a rede em (93,27) olhando para o sul. De volta à casa, suba pela porta ao lado do fogão. No galpão, retire a corda do cesto à esquerda, use a bancada e desça pela saída central. Fale com Teo para receber 45 moedas. A entrega se encerra ali.

A versão jogável desloca o rótulo da carta para a faixa de contexto. No ensaio anterior a indicação cobria a superfície da mesa. Às 12h30 Teo também ocupava a única célula de retorno da casa. A parada agora é ao lado da soleira, em (61,12). O exterior mantém 5.320 células alcançáveis no perfil inicial e 38 destinos de mapa. O anexo acrescenta 46 células livres internas. Os juncos novos ficam junto à água. O capim e as pedras acompanham a transição de terra para areia.

### Cenas finais do Godot

Desktop com controles de toque, HUD ativo e câmeras de 576 × 270 e 1.152 × 540. O vídeo reúne 529 quadros da partida em 1.170 × 540, com cortes entre ações e trechos de deslocamento a 14 quadros por segundo. O relógio do jogo avança em passos de simulação. Os testes usam um caminho conhecido e não medem se um jogador novo encontra o destino sem ajuda.

| Momento | 1× | 2× |
|---|---|---|
| Convite | ![](evidencias/pescadores/ela/fala_0_1x.png) | ![](evidencias/pescadores/ela/fala_0_2x.png) |
| Sala | ![](evidencias/pescadores/ela/sala_1x.png) | ![](evidencias/pescadores/ela/sala_2x.png) |
| Rede na água | ![](evidencias/pescadores/ela/via_93_1x.png) | ![](evidencias/pescadores/ela/via_93_2x.png) |
| Galpão | ![](evidencias/pescadores/ela/galpao_1x.png) | ![](evidencias/pescadores/ela/galpao_2x.png) |
| Pagamento | ![](evidencias/pescadores/ela/fala_5_1x.png) | ![](evidencias/pescadores/ela/fala_5_2x.png) |
| Segunda partida · sala | ![](evidencias/pescadores/ele/sala_1x.png) | ![](evidencias/pescadores/ele/sala_2x.png) |
| Segunda partida · margem | ![](evidencias/pescadores/ele/via_93_1x.png) | ![](evidencias/pescadores/ele/via_93_2x.png) |
| Segunda partida · galpão | ![](evidencias/pescadores/ele/galpao_1x.png) | ![](evidencias/pescadores/ele/galpao_2x.png) |

### Procedência e medição

Consulta gratuita autenticada em 14/12/2026 às 17h26 UTC, com o método balance de tools/pl.py. Saldo **720,6** confirmado, zero pendências no ledger. Restam 6 créditos no teto de arquitetura H3. Sem compras ou recargas. Cada pedido teve prévia sem custo, um débito e consulta de conciliação antes do próximo. Os gabaritos em tools/guias servem só para a criação. A soma dos PNGs originais é 9.636 bytes. A medição do pacote considera as texturas importadas pelo Godot.

| ID síncrono | Dimensões do PNG | Cena | Créditos |
|---|---|---|---|
| H3_carta_pescadores:sync | 54 × 28 | Mesa de Teo | 1 |
| H3_vigia_pescadores:sync | 42 × 36 | Janela | 1 |
| H3_banco_pescadores:sync | 46 × 22 | Banco de madeira | 1 |
| H3_abrigo_pescadores:sync | 240 × 160 | Casca do galpão | 1 |
| H3_remendo_pescadores:sync | 90 × 34 | Bancada | 1 |
| H3_boias_pescadores:sync | 66 × 36 | Boias suspensas | 1 |

[Fontes e hashes da partida feminina](evidencias/pescadores/feminino-texturas.json) · [Partida masculina](evidencias/pescadores/masculino-texturas.json) · [Manifesto](../godot/art/MANIFEST.json) · [Ledger](../ledger/pixellab_ledger.json). Seis peças novas em uso na branch experimental. Nenhum descarte neste lote. A rede suspensa da MM48 e o cofo voltam como objetos de trabalho. A bancada de conserto é um serviço próprio do Teo. Aprovação visual final em aberto.

### Regressões locais

- Partidas novas, dois protagonistas. Toque no chão, analógico nas portas e botão A. O roteiro aciona o sinal dos botões de diálogo. Verifica o Diário, a colisão na água e na bancada, o desaparecimento da rede, a reserva da corda, as recargas após recolher, antes e depois do reparo e após a entrega. Recusa o contexto antigo e o segundo pagamento. O pedido semanal continua disponível.
- O ensaio de limites reabre os saves da bancada e força apenas condições de teste. Houve 180 ciclos completos pela porta com seis horários, três climas e dois avatares. Quatorze estados inválidos foram recusados sem mutação. O anexo manteve as colisões. A regressão da Enseada passou com ambos, incluindo ponte, Bako, limites e 26 fontes. Nenhuma alteração na travessia.
- O primeiro CI teve saída 139 no bloco de compatibilidade. As quatro migrações da MM45, a viagem das seis canções (2.578 quadros) e o gesto de 1.450 ms (60/60) passaram isolados e o bloco passou na revisão seguinte. Causa da interrupção inicial indeterminada.

Após importar o projeto no Godot 4.6.3 com tela disponível, a sequência abaixo usa perfis descartáveis.

```sh
export PESCADORES_OUT="$PWD/qa_out/pescadores"
bash tools/qa_pescadores.sh feminino masculino
godot --headless --path godot -s "$PWD/Obsidian/evidencias/pescadores/limites.gd"
bash tools/qa_fibras.sh feminino masculino
```

### Android assinado · 8de43ab47cc583a5dbb98d98edd92fed998f76b8

[Execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663902) · [APK validado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663902/artifacts/16787644929) · [Prova do emulador e auditoria](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663902/artifacts/16788864582)

APK de teste em paisagem, ARM64, sem permissão de internet. O emulador API 35 em modo avião abriu o jogo, validou os prólogos, retomou na bancada o save feminino percorrido no desktop e reconheceu o conserto por A. A região do galpão teve diferença RGB média de 0,11 na comparação automática com a referência desktop. A coleta de memória indicou PSS de 616.655 KiB no emulador. Sem prova em aparelho físico. As capturas Android estão no artefato da execução, incluindo rede_teo e rede_consertada. O download local desse artefato devolveu HTTP 403. A verificação Android usa os resultados publicados pelo executor. As imagens incorporadas acima vieram do Godot desktop.

| Medição física | Resultado |
|---|---|
| Enseada → Caminho | 41.065.769 → **41.087.909 bytes** (+0,022140 MB) |
| Variação de conteúdo calculada por meta_expansao_mm50 | +12.005 bytes úteis estimados sobre a Enseada |
| Texturas novas comprovadas | 6 CTEX distintas, 4.212 bytes comprimidos dentro do APK |
| Base fixa MM48 → Caminho | 40.660.407 → 41.087.909 bytes (+0,427502 MB) |
| Alvo de 60.660.407 | Faltam 19.572.498 bytes físicos e pelo menos 19.705.915 úteis para o incremento pedido |
| Alvo de 400.000.000 | Faltam 358.912.091 bytes físicos |
| Conteúdo no pacote | 38 destinos, 40 alvos de guia, 49 pedidos catalogados, 30 técnicas e seis canções da MM46. A rede é uma interação própria do Teo |

SHA-256 do APK assinado, antes da embalagem do artefato do GitHub
`968f9bcc0a6df9c672f57f884a363b58a5b60fa3dbcb0d3672bc2d251f4e0eed`

A [regressão da quadra, Enseada e Pescadores](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663874) passou nas duas partidas. [Capturas e relatórios do executor](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663874/artifacts/16788273465). A comprovação técnica não certifica o aceite artístico.

[CI geral em 8de43ab4](https://github.com/yphelipe/Ilha-Viva/actions/runs/49346663749) concluída com sucesso. Passaram o percurso de fazenda e costa, os testes de simulação e de cena, a verificação de desempenho, assinatura, orientação em paisagem e abertura isolada do pacote. A filmagem automática exclusiva das branches MM40B a MM49 não se aplica a este ramo. O APK indicado para teste é o artefato da execução Android 49346663902 acima, cujo hash corresponde ao ensaio em modo avião.
