# Janelas, estoque e fibras · revisão de 1b41ae87

[Oito acessos e vídeo da base](ACABAMENTO_OFICIOS.md) · [Critérios das 83 referências](REGUA_VISUAL_83.md)

Comparei no ZIP das 17h12 as vistas 02, 08 e 11 para o relevo das paredes, vãos e incidência de luz. Em 26, 29 e 33 observei o limite das bancadas, a identificação visual das atividades e o espaço entre fileiras. O arquivo foi usado apenas na inspeção. As origens da arte estão em [recibos](../ledger/oficios_exclusivos), [manifesto](../godot/art/MANIFEST.json) e [extrato](../ledger/pixellab_ledger.json).

A caixa oblíqua ficou fora do jogo. O cesto de Teo e a travessa da secagem anteriores saíram do pacote. Os cinco PNGs ativos novos preservam a escala nativa e os pixels do recorte alfa PixelLab. A cena continua com uma balança, uma baia de remendo e um único varal funcional. O estoque não gera itens. Os apoios mantêm as colisões originais. O peitoril do galpão termina em y=61 e a malha começa abaixo. O vidro da loja e seu foco de luz caminharam juntos 22 pixels para a direita. Os oito acessos mantêm as soleiras da base.

A prova histórica de turnos usava uma planta mais larga que a oficina atual. A largura fazia a cena procurar os móveis de um anexo ausente. A composição passou a conferir a presença da ala antes de tentar carregar suas peças. O teste de turnos segue intacto.

Seis chamadas síncronas a 1 crédito. Saldo confirmado de 610,6 para 604,6. Sem pendências. Os identificadores terminados em `:sync` são chaves locais das respostas síncronas.

## Pedidos

| Resposta | Uso | Recorte | Custo | Saldo | SHA-256 do PNG |
|---|---|---|---:|---:|---|
| [H2_oficio_mercearia_caixote:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_caixote.json) | [Recusada · diagonal](../art_candidatos/oficios_exclusivos/oficio_mercearia_caixote.png) | 32 × 23 | 1 | 609,6 | `76df60e55d9cf0c649db37d858f529a7098b5073dc9a2b9738800679dc343555` |
| [H2_oficio_mercearia_feijao:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_feijao.json) | [Jogo](../godot/art/sprites/oficio_mercearia_feijao.png) | 22 × 36 | 1 | 608,6 | `90e443e6b008b79c293ad069088aa24049db6f1c643c05abe54ff3be0b7ce592` |
| [H4_oficio_teo_nassa:sync](../ledger/oficios_exclusivos/H4_oficio_teo_nassa.json) | [Jogo](../godot/art/sprites/oficio_teo_nassa.png) | 42 × 21 | 1 | 607,6 | `54642aab8c03005de36ad6841f1dabf66473101f4387f1735d2c5eb465cd4156` |
| [H3_oficio_remendos_bandeira:sync](../ledger/oficios_exclusivos/H3_oficio_remendos_bandeira.json) | [Jogo](../godot/art/sprites/oficio_remendos_bandeira.png) | 48 × 19 | 1 | 606,6 | `dae9cbae4620e670da4dc01653ff557f219e2a8cba7d90a9e12a268f424338c6` |
| [H4_oficio_secagem_portico:sync](../ledger/oficios_exclusivos/H4_oficio_secagem_portico.json) | [Jogo](../godot/art/sprites/oficio_secagem_portico.png) | 80 × 55 | 1 | 605,6 | `3c55b6f52f6feaa76ce3a1659d913dccb490e78396a21cf9bec6ef3e4f1d847f` |
| [H2_oficio_mercearia_tabua:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_tabua.json) | [Jogo](../godot/art/sprites/oficio_mercearia_tabua.png) | 36 × 21 | 1 | 604,6 | `8f194f3b22fadea4b96a1e9c1034167632d7bcd157b24ca0eecc35fbea625cad` |

## Capturas do Godot 4.6.3

Base [1b41ae87](https://github.com/yphelipe/Ilha-Viva/commit/1b41ae87) à esquerda, revisão [b0497613](https://github.com/yphelipe/Ilha-Viva/commit/b0497613) à direita. Cada imagem abre o quadro de 576 × 270, sem recorte, em 1×. Mesmo clima de sol, relógio de 12h ou 21h, pé, câmera, personagem, HUD e controles. O aviso temporário da fibra úmida pode variar de opacidade durante a transição.

A prova de composição posiciona o avatar no posto. A prova do varal acompanha a encomenda em jogo, com a câmera sobre a posição alcançada a pé. Apenas hora e clima são fixados para fotografar cada fase. O roteiro confere a volta ao estado vazio depois da retirada e salva entre etapas.

[Verificador dos pares](../tools/comparar_estoque.py) · [Postos e acessos](../tools/vistas_soleiras.gd) · [Três estados e persistência](../tools/vistas_varal.gd). Nos dois percursos, 192 pares fixos em oito ambientes, incluindo as vistas a 2×, e 12 pares da simulação a 1×. Os postos dos outros quatro interiores ficaram idênticos pixel a pixel em 1×. Abaixo estão os quatro postos alterados e a demonstração das fases.

### Avatar feminino

| Local e hora | Antes | Depois |
|---|---|---|
| Lúcia · dia | [![feminino · Lúcia · dia · antes](padaria_moinho/estoque/feminino/antes_mercearia_posto_dia_1x.png)](padaria_moinho/estoque/feminino/antes_mercearia_posto_dia_1x.png) | [![feminino · Lúcia · dia · depois](padaria_moinho/estoque/feminino/depois_mercearia_posto_dia_1x.png)](padaria_moinho/estoque/feminino/depois_mercearia_posto_dia_1x.png) |
| Lúcia · noite | [![feminino · Lúcia · noite · antes](padaria_moinho/estoque/feminino/antes_mercearia_posto_noite_1x.png)](padaria_moinho/estoque/feminino/antes_mercearia_posto_noite_1x.png) | [![feminino · Lúcia · noite · depois](padaria_moinho/estoque/feminino/depois_mercearia_posto_noite_1x.png)](padaria_moinho/estoque/feminino/depois_mercearia_posto_noite_1x.png) |
| Teo · dia | [![feminino · Teo · dia · antes](padaria_moinho/estoque/feminino/antes_teo_posto_dia_1x.png)](padaria_moinho/estoque/feminino/antes_teo_posto_dia_1x.png) | [![feminino · Teo · dia · depois](padaria_moinho/estoque/feminino/depois_teo_posto_dia_1x.png)](padaria_moinho/estoque/feminino/depois_teo_posto_dia_1x.png) |
| Teo · noite | [![feminino · Teo · noite · antes](padaria_moinho/estoque/feminino/antes_teo_posto_noite_1x.png)](padaria_moinho/estoque/feminino/antes_teo_posto_noite_1x.png) | [![feminino · Teo · noite · depois](padaria_moinho/estoque/feminino/depois_teo_posto_noite_1x.png)](padaria_moinho/estoque/feminino/depois_teo_posto_noite_1x.png) |
| Remendo · dia | [![feminino · Remendo · dia · antes](padaria_moinho/estoque/feminino/antes_remendos_posto_dia_1x.png)](padaria_moinho/estoque/feminino/antes_remendos_posto_dia_1x.png) | [![feminino · Remendo · dia · depois](padaria_moinho/estoque/feminino/depois_remendos_posto_dia_1x.png)](padaria_moinho/estoque/feminino/depois_remendos_posto_dia_1x.png) |
| Remendo · noite | [![feminino · Remendo · noite · antes](padaria_moinho/estoque/feminino/antes_remendos_posto_noite_1x.png)](padaria_moinho/estoque/feminino/antes_remendos_posto_noite_1x.png) | [![feminino · Remendo · noite · depois](padaria_moinho/estoque/feminino/depois_remendos_posto_noite_1x.png)](padaria_moinho/estoque/feminino/depois_remendos_posto_noite_1x.png) |
| Secagem · dia | [![feminino · Secagem · dia · antes](padaria_moinho/estoque/feminino/antes_secagem_posto_dia_1x.png)](padaria_moinho/estoque/feminino/antes_secagem_posto_dia_1x.png) | [![feminino · Secagem · dia · depois](padaria_moinho/estoque/feminino/depois_secagem_posto_dia_1x.png)](padaria_moinho/estoque/feminino/depois_secagem_posto_dia_1x.png) |
| Secagem · noite | [![feminino · Secagem · noite · antes](padaria_moinho/estoque/feminino/antes_secagem_posto_noite_1x.png)](padaria_moinho/estoque/feminino/antes_secagem_posto_noite_1x.png) | [![feminino · Secagem · noite · depois](padaria_moinho/estoque/feminino/depois_secagem_posto_noite_1x.png)](padaria_moinho/estoque/feminino/depois_secagem_posto_noite_1x.png) |
| Ganchos livres · dia | [![feminino · Ganchos livres · dia · antes](padaria_moinho/estoque/feminino/antes_varal_vazio_dia.png)](padaria_moinho/estoque/feminino/antes_varal_vazio_dia.png) | [![feminino · Ganchos livres · dia · depois](padaria_moinho/estoque/feminino/depois_varal_vazio_dia.png)](padaria_moinho/estoque/feminino/depois_varal_vazio_dia.png) |
| Ganchos livres · noite | [![feminino · Ganchos livres · noite · antes](padaria_moinho/estoque/feminino/antes_varal_vazio_noite.png)](padaria_moinho/estoque/feminino/antes_varal_vazio_noite.png) | [![feminino · Ganchos livres · noite · depois](padaria_moinho/estoque/feminino/depois_varal_vazio_noite.png)](padaria_moinho/estoque/feminino/depois_varal_vazio_noite.png) |
| Em uso · dia | [![feminino · Em uso · dia · antes](padaria_moinho/estoque/feminino/antes_varal_umido_dia.png)](padaria_moinho/estoque/feminino/antes_varal_umido_dia.png) | [![feminino · Em uso · dia · depois](padaria_moinho/estoque/feminino/depois_varal_umido_dia.png)](padaria_moinho/estoque/feminino/depois_varal_umido_dia.png) |
| Em uso · noite | [![feminino · Em uso · noite · antes](padaria_moinho/estoque/feminino/antes_varal_umido_noite.png)](padaria_moinho/estoque/feminino/antes_varal_umido_noite.png) | [![feminino · Em uso · noite · depois](padaria_moinho/estoque/feminino/depois_varal_umido_noite.png)](padaria_moinho/estoque/feminino/depois_varal_umido_noite.png) |
| Retirada · dia | [![feminino · Retirada · dia · antes](padaria_moinho/estoque/feminino/antes_varal_pronto_dia.png)](padaria_moinho/estoque/feminino/antes_varal_pronto_dia.png) | [![feminino · Retirada · dia · depois](padaria_moinho/estoque/feminino/depois_varal_pronto_dia.png)](padaria_moinho/estoque/feminino/depois_varal_pronto_dia.png) |
| Retirada · noite | [![feminino · Retirada · noite · antes](padaria_moinho/estoque/feminino/antes_varal_pronto_noite.png)](padaria_moinho/estoque/feminino/antes_varal_pronto_noite.png) | [![feminino · Retirada · noite · depois](padaria_moinho/estoque/feminino/depois_varal_pronto_noite.png)](padaria_moinho/estoque/feminino/depois_varal_pronto_noite.png) |

[Coordenadas e percursos](padaria_moinho/estoque/feminino/ensaios.txt) · [galpao](padaria_moinho/estoque/feminino/galpao_1x.png) · [fala_5](padaria_moinho/estoque/feminino/fala_5_1x.png) · [lucia](padaria_moinho/estoque/feminino/feminino_lucia.png) · [semente_nabo](padaria_moinho/estoque/feminino/feminino_semente_nabo.png)

### Avatar masculino

| Local e hora | Antes | Depois |
|---|---|---|
| Lúcia · dia | [![masculino · Lúcia · dia · antes](padaria_moinho/estoque/masculino/antes_mercearia_posto_dia_1x.png)](padaria_moinho/estoque/masculino/antes_mercearia_posto_dia_1x.png) | [![masculino · Lúcia · dia · depois](padaria_moinho/estoque/masculino/depois_mercearia_posto_dia_1x.png)](padaria_moinho/estoque/masculino/depois_mercearia_posto_dia_1x.png) |
| Lúcia · noite | [![masculino · Lúcia · noite · antes](padaria_moinho/estoque/masculino/antes_mercearia_posto_noite_1x.png)](padaria_moinho/estoque/masculino/antes_mercearia_posto_noite_1x.png) | [![masculino · Lúcia · noite · depois](padaria_moinho/estoque/masculino/depois_mercearia_posto_noite_1x.png)](padaria_moinho/estoque/masculino/depois_mercearia_posto_noite_1x.png) |
| Teo · dia | [![masculino · Teo · dia · antes](padaria_moinho/estoque/masculino/antes_teo_posto_dia_1x.png)](padaria_moinho/estoque/masculino/antes_teo_posto_dia_1x.png) | [![masculino · Teo · dia · depois](padaria_moinho/estoque/masculino/depois_teo_posto_dia_1x.png)](padaria_moinho/estoque/masculino/depois_teo_posto_dia_1x.png) |
| Teo · noite | [![masculino · Teo · noite · antes](padaria_moinho/estoque/masculino/antes_teo_posto_noite_1x.png)](padaria_moinho/estoque/masculino/antes_teo_posto_noite_1x.png) | [![masculino · Teo · noite · depois](padaria_moinho/estoque/masculino/depois_teo_posto_noite_1x.png)](padaria_moinho/estoque/masculino/depois_teo_posto_noite_1x.png) |
| Remendo · dia | [![masculino · Remendo · dia · antes](padaria_moinho/estoque/masculino/antes_remendos_posto_dia_1x.png)](padaria_moinho/estoque/masculino/antes_remendos_posto_dia_1x.png) | [![masculino · Remendo · dia · depois](padaria_moinho/estoque/masculino/depois_remendos_posto_dia_1x.png)](padaria_moinho/estoque/masculino/depois_remendos_posto_dia_1x.png) |
| Remendo · noite | [![masculino · Remendo · noite · antes](padaria_moinho/estoque/masculino/antes_remendos_posto_noite_1x.png)](padaria_moinho/estoque/masculino/antes_remendos_posto_noite_1x.png) | [![masculino · Remendo · noite · depois](padaria_moinho/estoque/masculino/depois_remendos_posto_noite_1x.png)](padaria_moinho/estoque/masculino/depois_remendos_posto_noite_1x.png) |
| Secagem · dia | [![masculino · Secagem · dia · antes](padaria_moinho/estoque/masculino/antes_secagem_posto_dia_1x.png)](padaria_moinho/estoque/masculino/antes_secagem_posto_dia_1x.png) | [![masculino · Secagem · dia · depois](padaria_moinho/estoque/masculino/depois_secagem_posto_dia_1x.png)](padaria_moinho/estoque/masculino/depois_secagem_posto_dia_1x.png) |
| Secagem · noite | [![masculino · Secagem · noite · antes](padaria_moinho/estoque/masculino/antes_secagem_posto_noite_1x.png)](padaria_moinho/estoque/masculino/antes_secagem_posto_noite_1x.png) | [![masculino · Secagem · noite · depois](padaria_moinho/estoque/masculino/depois_secagem_posto_noite_1x.png)](padaria_moinho/estoque/masculino/depois_secagem_posto_noite_1x.png) |
| Ganchos livres · dia | [![masculino · Ganchos livres · dia · antes](padaria_moinho/estoque/masculino/antes_varal_vazio_dia.png)](padaria_moinho/estoque/masculino/antes_varal_vazio_dia.png) | [![masculino · Ganchos livres · dia · depois](padaria_moinho/estoque/masculino/depois_varal_vazio_dia.png)](padaria_moinho/estoque/masculino/depois_varal_vazio_dia.png) |
| Ganchos livres · noite | [![masculino · Ganchos livres · noite · antes](padaria_moinho/estoque/masculino/antes_varal_vazio_noite.png)](padaria_moinho/estoque/masculino/antes_varal_vazio_noite.png) | [![masculino · Ganchos livres · noite · depois](padaria_moinho/estoque/masculino/depois_varal_vazio_noite.png)](padaria_moinho/estoque/masculino/depois_varal_vazio_noite.png) |
| Em uso · dia | [![masculino · Em uso · dia · antes](padaria_moinho/estoque/masculino/antes_varal_umido_dia.png)](padaria_moinho/estoque/masculino/antes_varal_umido_dia.png) | [![masculino · Em uso · dia · depois](padaria_moinho/estoque/masculino/depois_varal_umido_dia.png)](padaria_moinho/estoque/masculino/depois_varal_umido_dia.png) |
| Em uso · noite | [![masculino · Em uso · noite · antes](padaria_moinho/estoque/masculino/antes_varal_umido_noite.png)](padaria_moinho/estoque/masculino/antes_varal_umido_noite.png) | [![masculino · Em uso · noite · depois](padaria_moinho/estoque/masculino/depois_varal_umido_noite.png)](padaria_moinho/estoque/masculino/depois_varal_umido_noite.png) |
| Retirada · dia | [![masculino · Retirada · dia · antes](padaria_moinho/estoque/masculino/antes_varal_pronto_dia.png)](padaria_moinho/estoque/masculino/antes_varal_pronto_dia.png) | [![masculino · Retirada · dia · depois](padaria_moinho/estoque/masculino/depois_varal_pronto_dia.png)](padaria_moinho/estoque/masculino/depois_varal_pronto_dia.png) |
| Retirada · noite | [![masculino · Retirada · noite · antes](padaria_moinho/estoque/masculino/antes_varal_pronto_noite.png)](padaria_moinho/estoque/masculino/antes_varal_pronto_noite.png) | [![masculino · Retirada · noite · depois](padaria_moinho/estoque/masculino/depois_varal_pronto_noite.png)](padaria_moinho/estoque/masculino/depois_varal_pronto_noite.png) |

[Coordenadas e percursos](padaria_moinho/estoque/masculino/ensaios.txt) · [galpao](padaria_moinho/estoque/masculino/galpao_1x.png) · [fala_5](padaria_moinho/estoque/masculino/fala_5_1x.png) · [lucia](padaria_moinho/estoque/masculino/masculino_lucia.png) · [semente_nabo](padaria_moinho/estoque/masculino/masculino_semente_nabo.png)

## Verificação jogável local

- Vila, por avatar — 1.008 passos e 13 toques, conversa com Lúcia, compra de semente de nabo por 90 moedas, Teo e Bento, retorno e restauração com 160 moedas.
- Teo e remendo — ida, carta, corda, reabertura junto à bancada e pagamento único de 45 moedas. A auditoria encontrou as 16 origens esperadas nas duas salas.
- Enseada — travessia, coleta, secagem, retirada, aula e troca até o dia 4, três adubos. A auditoria encontrou 35 texturas do percurso, incluindo as duas fases de fibras.
- Broa — 679 passos por percurso, vida livre no feminino e história no masculino. Moagem, forno e venda terminaram com 610 moedas. O HUD passou nas 1.294 verificações.
- A base passou no [Android emulado de 1b41ae87](https://github.com/yphelipe/Ilha-Viva/actions/runs/49397233975) com APK de 41.249.026 bytes. A CI separada dessa base falhou no teste histórico da oficina, reproduzido e corrigido em b0497613.

## Android da revisão b0497613

[Boot no emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49399843713) aprovado. ARM64, API 35, 41.253.821 bytes físicos, +4.795 bytes sobre 1b41ae87. Sobre a base fixa MM48 de 40.660.407 bytes, +0,593414 MB físicos. O ganho elegível estimado é de 361.282 bytes e faltam pelo menos 19.638.718 para o marco líquido. A auditoria encontrou 78 texturas, 39.120 bytes comprimidos. SHA-256 `1f9dc822be049bfc62289433c2b6d00b97067595dced973825edd922f631395c`. [Adendo posterior do HUD e do cesto](SOLEIRA_LUCIA_E_TEO.md).
