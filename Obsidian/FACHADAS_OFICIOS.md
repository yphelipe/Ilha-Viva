# Fachadas e expediente dos ofícios

## 1 · Da venda até a alcova

Base 60bcd2ed, exterior e quarto de fd739dec. Godot 4.6.3, desktop a 585 × 270, sem recortar HUD. ZIP das 17h12, 83 imagens para comparação. Conferi 03, 07, 51, 52 e 83 para sombra do beiral, eixo da porta e distribuição ao longo da rua. Em 02, 08, 11, 26, 29 e 33 comparei a hierarquia da luz, o espaço vazio e o contraste do mobiliário. Nenhuma imagem externa foi usada na geração.

|Base|Revisão|
|---|---|
|![Venda](padaria_moinho/fachadas/loja_sol_base.png)|![Café em juta](padaria_moinho/fachadas/loja_sol_lote1.png)|
|![21h](padaria_moinho/fachadas/quarto_1260_base.png)|![Candeia acesa](padaria_moinho/fachadas/quarto_1260_lote1.png)|

Sacaria de café em dois volumes com costura, sombra no pé e grãos visíveis. Mantidos o expediente, a balança, o toldo e a sinalização. Candeia acesa com intensidade contínua das 17h50 às 19h10 e transição inversa das 5h40 às 6h55. O leme e o vão da alcova continuam no lugar. Os testes rua_lucia e rota_quadra_g2b passaram nos dois avatares, 1.008 passos e 13 toques por rota da quadra.

Nove pedidos síncronos de um crédito, 596,6 → 587,6. Jogo neste ponto: safra e luzeiro. Em avaliação: pao_quente e varanda. Fora: fornaria e azenha (materiais planos), padeiras (suporte preso à parte giratória), marcenaria (beiral diagonal), ribeirao (parede lateral e piso incorporado). O manifesto e os recibos em ledger/oficios_exclusivos usam a chave H2_oficio_rua_ seguida do nome. Revisão visual autônoma do Codex conforme diretriz de Yan.

## 2 · Da chaminé ao trapiche

O jogo usa 21 dos 29 pedidos desta rodada. Os 29 custaram um crédito cada, incluindo as oito recusas. Saldo de 596,6 para 567,6. Sem compras. IDs locais síncronos, recibos brutos da API e hashes abaixo. A auditoria decodifica cada resposta e verifica os pixels do recorte alfa sem redimensionar.

* Na Padaria da Praça, o gablete e a chaminé enquadram as telhas. Os canais de barro vêm de um recorte da cobertura ceramica. O postigo fecha às 22h e a cesta indica broa pronta.
* No Moinho do Ribeirão, o eixo permanece fixo no suporte de pedra. A roda acelera durante a moagem. O saco de fubá aparece sob a descarga até a retirada.
* Na oficina, a ventilação do sótão vem da primeira empena da folha carpintaria. O painel sai do alpendre fora das 7h–18h. Madeira reservada acompanha a obra de Bento.
* Em casa, Teo recolhe a rede na chuva e durante o reparo. A pervinca, a varanda e a vigia distinguem a propriedade. O vidro e a luz da varanda seguem as novas coordenadas.
* Saia da praça a leste para o moinho, ao sul para a padaria. Pedra irregular sob a entrega e terra nos acessos aproveitam os materiais da malha existente. Jardineiras ficam sobre os sólidos do lote. Nenhuma mudança de posição ou tamanho dos gatilhos.

A régua reprovou uma oficina sem ventilação (distância de silhueta 0,083 da loja). Com a mansarda, as 171 verificações passam sem alterar os limites. O teste de projeção distingue a área física de seis fileiras em Teo e Bento das três sob padaria e moinho. O jogador atravessa por trás destes dois com o telhado atenuado. A chegada do outro lado restaura a opacidade.

[Vídeo da roda no Godot, 120 quadros a 20 Hz](padaria_moinho/fachadas/roda.mp4). O relógio da simulação permanece fixo no ensaio de giro. As vistas de produção usam estados preparados, com a cadeia econômica validada separadamente por rota_broa. As capturas são do desktop, sem prova de hardware Android.

### Feminino · Godot 4.6.3 com HUD

**Padaria**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![padaria_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/padaria_sol_1x.png)|![padaria_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/padaria_sol_1x.png)|
|chuva|![padaria_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/padaria_chuva_1x.png)|![padaria_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/padaria_chuva_1x.png)|
|noite|![padaria_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/padaria_noite_1x.png)|![padaria_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/padaria_noite_1x.png)|

**Moinho**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![moinho_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/moinho_sol_1x.png)|![moinho_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/moinho_sol_1x.png)|
|chuva|![moinho_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/moinho_chuva_1x.png)|![moinho_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/moinho_chuva_1x.png)|
|noite|![moinho_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/moinho_noite_1x.png)|![moinho_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/moinho_noite_1x.png)|

**Oficina**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![oficina_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/oficina_sol_1x.png)|![oficina_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/oficina_sol_1x.png)|
|chuva|![oficina_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/oficina_chuva_1x.png)|![oficina_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/oficina_chuva_1x.png)|
|noite|![oficina_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/oficina_noite_1x.png)|![oficina_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/oficina_noite_1x.png)|

**Casa**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![casa_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/casa_sol_1x.png)|![casa_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/casa_sol_1x.png)|
|chuva|![casa_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/casa_chuva_1x.png)|![casa_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/casa_chuva_1x.png)|
|noite|![casa_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/casa_noite_1x.png)|![casa_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/casa_noite_1x.png)|

**Venda**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![venda_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/venda_sol_1x.png)|![venda_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/venda_sol_1x.png)|
|chuva|![venda_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/venda_chuva_1x.png)|![venda_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/venda_chuva_1x.png)|
|noite|![venda_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/venda_noite_1x.png)|![venda_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/venda_noite_1x.png)|

**Quarto**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![quarto_sol_1x.png](padaria_moinho/fachadas/casasAfeminino/quarto_sol_1x.png)|![quarto_sol_1x.png](padaria_moinho/fachadas/casasDfeminino/quarto_sol_1x.png)|
|chuva|![quarto_chuva_1x.png](padaria_moinho/fachadas/casasAfeminino/quarto_chuva_1x.png)|![quarto_chuva_1x.png](padaria_moinho/fachadas/casasDfeminino/quarto_chuva_1x.png)|
|noite|![quarto_noite_1x.png](padaria_moinho/fachadas/casasAfeminino/quarto_noite_1x.png)|![quarto_noite_1x.png](padaria_moinho/fachadas/casasDfeminino/quarto_noite_1x.png)|

![postigo](padaria_moinho/fachadas/casasDfeminino/postigo_1x.png)
![fornada](padaria_moinho/fachadas/casasDfeminino/fornada_1x.png)
![giro](padaria_moinho/fachadas/casasDfeminino/giro_1x.png)
![descarga](padaria_moinho/fachadas/casasDfeminino/descarga_1x.png)

### Masculino · Godot 4.6.3 com HUD

**Padaria**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![padaria_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/padaria_sol_1x.png)|![padaria_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/padaria_sol_1x.png)|
|chuva|![padaria_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/padaria_chuva_1x.png)|![padaria_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/padaria_chuva_1x.png)|
|noite|![padaria_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/padaria_noite_1x.png)|![padaria_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/padaria_noite_1x.png)|

**Moinho**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![moinho_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/moinho_sol_1x.png)|![moinho_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/moinho_sol_1x.png)|
|chuva|![moinho_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/moinho_chuva_1x.png)|![moinho_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/moinho_chuva_1x.png)|
|noite|![moinho_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/moinho_noite_1x.png)|![moinho_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/moinho_noite_1x.png)|

**Oficina**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![oficina_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/oficina_sol_1x.png)|![oficina_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/oficina_sol_1x.png)|
|chuva|![oficina_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/oficina_chuva_1x.png)|![oficina_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/oficina_chuva_1x.png)|
|noite|![oficina_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/oficina_noite_1x.png)|![oficina_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/oficina_noite_1x.png)|

**Casa**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![casa_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/casa_sol_1x.png)|![casa_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/casa_sol_1x.png)|
|chuva|![casa_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/casa_chuva_1x.png)|![casa_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/casa_chuva_1x.png)|
|noite|![casa_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/casa_noite_1x.png)|![casa_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/casa_noite_1x.png)|

**Venda**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![venda_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/venda_sol_1x.png)|![venda_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/venda_sol_1x.png)|
|chuva|![venda_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/venda_chuva_1x.png)|![venda_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/venda_chuva_1x.png)|
|noite|![venda_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/venda_noite_1x.png)|![venda_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/venda_noite_1x.png)|

**Quarto**

|Clima|60bcd2ed|Revisão|
|---|---|---|
|sol|![quarto_sol_1x.png](padaria_moinho/fachadas/casasAmasculino/quarto_sol_1x.png)|![quarto_sol_1x.png](padaria_moinho/fachadas/casasDmasculino/quarto_sol_1x.png)|
|chuva|![quarto_chuva_1x.png](padaria_moinho/fachadas/casasAmasculino/quarto_chuva_1x.png)|![quarto_chuva_1x.png](padaria_moinho/fachadas/casasDmasculino/quarto_chuva_1x.png)|
|noite|![quarto_noite_1x.png](padaria_moinho/fachadas/casasAmasculino/quarto_noite_1x.png)|![quarto_noite_1x.png](padaria_moinho/fachadas/casasDmasculino/quarto_noite_1x.png)|

![postigo](padaria_moinho/fachadas/casasDmasculino/postigo_1x.png)
![fornada](padaria_moinho/fachadas/casasDmasculino/fornada_1x.png)
![giro](padaria_moinho/fachadas/casasDmasculino/giro_1x.png)
![descarga](padaria_moinho/fachadas/casasDmasculino/descarga_1x.png)

## Extrato dos pedidos

|ID e recibo|Recorte|Custo|Saldo|Destino e SHA-256|
|---|---|---|---|---|
|[H2_oficio_rua_safra:sync](../ledger/oficios_exclusivos/H2_oficio_rua_safra.json)|28×25|1.0|595.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_safra.png) · `9de285c64628a27e04c0f6167f0d1357b5842eb974f424577e06bd8e94371931`|
|[H2_oficio_rua_luzeiro:sync](../ledger/oficios_exclusivos/H2_oficio_rua_luzeiro.json)|12×25|1.0|594.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_luzeiro.png) · `518b807d0e95303bb9ac4b87ffef7aa825bf34bbc5de7979831bdcfae93851b5`|
|[H2_oficio_rua_fornaria:sync](../ledger/oficios_exclusivos/H2_oficio_rua_fornaria.json)|122×100|1.0|593.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_fornaria.png) · `62f6c2306408453213e039627deb78bf93779c3bd0bbb3c23c095f4d76f71ba0`|
|[H2_oficio_rua_azenha:sync](../ledger/oficios_exclusivos/H2_oficio_rua_azenha.json)|94×88|1.0|592.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_azenha.png) · `99368566d6d1fa1190f4f337620a559bbca87962e4c1e66693f3dcaac903e6f9`|
|[H2_oficio_rua_padeiras:sync](../ledger/oficios_exclusivos/H2_oficio_rua_padeiras.json)|47×44|1.0|591.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_padeiras.png) · `c2e344fb3ad65af034ae7a40ee4bef9cde3e3907ea20002be864ea4ef61e6476`|
|[H2_oficio_rua_pao_quente:sync](../ledger/oficios_exclusivos/H2_oficio_rua_pao_quente.json)|118×98|1.0|590.6|[histórico de uso](../art_arquivados/oficios_exclusivos/oficio_rua_pao_quente.png) · `0107c36bfa6d7040f266bb6cc6ad21477fda5ad12d86a27aeb503d3223fdbd24`|
|[H2_oficio_rua_marcenaria:sync](../ledger/oficios_exclusivos/H2_oficio_rua_marcenaria.json)|125×87|1.0|589.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_marcenaria.png) · `28301488b9b86f66c312a333c2fc760b2653b89fa446bc49d90763cf180b9794`|
|[H2_oficio_rua_varanda:sync](../ledger/oficios_exclusivos/H2_oficio_rua_varanda.json)|103×98|1.0|588.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_varanda.png) · `b357174c9da02b2095c3b62c7fe4f0352565b99bc42f44e13fd3a0a18dbcb8ec`|
|[H2_oficio_rua_ribeirao:sync](../ledger/oficios_exclusivos/H2_oficio_rua_ribeirao.json)|98×91|1.0|587.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_ribeirao.png) · `e27791b7132662925d6daf0ca173ed5edd535102e12a0159a42a3dd5ba921b30`|
|[H2_oficio_rua_rotor:sync](../ledger/oficios_exclusivos/H2_oficio_rua_rotor.json)|46×46|1.0|586.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_rotor.png) · `40671ead6e80d05ecaa634e1b976a460863ad24ec89e0a7e13edafe442b57b7a`|
|[H2_oficio_rua_veio:sync](../ledger/oficios_exclusivos/H2_oficio_rua_veio.json)|44×12|1.0|585.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_veio.png) · `221996dd80bbfbe69ec93173b57308b50603fc7e0aec3b65db46c0854997acfd`|
|[H2_oficio_rua_alpendre:sync](../ledger/oficios_exclusivos/H2_oficio_rua_alpendre.json)|130×65|1.0|584.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_alpendre.png) · `ca53ecb7ceabe0f55181ef8d3de473976d36115e31e2283d5a5f29c9f28a82e6`|
|[H2_oficio_rua_pedra:sync](../ledger/oficios_exclusivos/H2_oficio_rua_pedra.json)|96×88|1.0|583.6|[histórico de uso](../art_arquivados/oficios_exclusivos/oficio_rua_pedra.png) · `f1e8425fddccce1e91b970ba21b477d1ff4a1e5d5c33fd9ab9bb59dd995d603c`|
|[H2_oficio_rua_palhetas:sync](../ledger/oficios_exclusivos/H2_oficio_rua_palhetas.json)|49×50|1.0|582.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_palhetas.png) · `307529091297e72d780ebbc36b6ed35735c544aa8e7cd4b55c2760d3bf0356b7`|
|[H2_oficio_rua_ceramica:sync](../ledger/oficios_exclusivos/H2_oficio_rua_ceramica.json)|74×33|1.0|581.6|[histórico de uso](../art_arquivados/oficios_exclusivos/oficio_rua_ceramica.png) · `6ccd723d43059cd8739c12319565166699ebdd72d14a37608840892ae84ce6a9`|
|[H2_oficio_rua_arrasto:sync](../ledger/oficios_exclusivos/H2_oficio_rua_arrasto.json)|41×26|1.0|580.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_arrasto.png) · `0602cce26e71841942cd5444a791516d0b1026d67ad3f20e8ee89fe93ba3b12a`|
|[H2_oficio_rua_ferragens:sync](../ledger/oficios_exclusivos/H2_oficio_rua_ferragens.json)|44×26|1.0|579.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_ferragens.png) · `4c87d5ceb9b6e3f1ea4e81cda71ff6753efde2f7930f5580142393dbb44d3233`|
|[H2_oficio_rua_tornos:sync](../ledger/oficios_exclusivos/H2_oficio_rua_tornos.json)|42×26|1.0|578.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_tornos.png) · `4c1ff317ebeaa8d0e68f7a61f5d2a429235bfc89be85f0e1295ca7298227e379`|
|[H2_oficio_rua_postigo:sync](../ledger/oficios_exclusivos/H2_oficio_rua_postigo.json)|48×23|1.0|577.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_postigo.png) · `1f2bdde177a88898fe2f556dbd2002bbba7466bbf30a383d851f39d7b27297c8`|
|[H2_oficio_rua_fornada:sync](../ledger/oficios_exclusivos/H2_oficio_rua_fornada.json)|22×20|1.0|576.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_fornada.png) · `47b489faec954c0ed2e07594fa35ef48699a62ca79fc5a031b7837ed5f883661`|
|[H2_oficio_rua_bica:sync](../ledger/oficios_exclusivos/H2_oficio_rua_bica.json)|30×28|1.0|575.6|[candidato](../art_candidatos/oficios_exclusivos/oficio_rua_bica.png) · `4d299ff3bde48a1e70729ffa4e743e01a99fc85d7f50895b12c2bfabd7ac16ad`|
|[H2_oficio_rua_saca:sync](../ledger/oficios_exclusivos/H2_oficio_rua_saca.json)|22×24|1.0|574.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_saca.png) · `2df8f6427c6b6800b78a0f09de6ff21f297178b433a0e3e703771545b73f6333`|
|[H2_oficio_rua_manjerona:sync](../ledger/oficios_exclusivos/H2_oficio_rua_manjerona.json)|30×26|1.0|573.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_manjerona.png) · `de78faa7320deba2bcaff779effa9c56be98c7fc54144ebc9554d2e7647d02f0`|
|[H2_oficio_rua_folhas:sync](../ledger/oficios_exclusivos/H2_oficio_rua_folhas.json)|36×24|1.0|572.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_folhas.png) · `60f6edc3aa81d4137618e5c54778b87c9754dd612a125b64345daa5529361961`|
|[H2_oficio_rua_tina:sync](../ledger/oficios_exclusivos/H2_oficio_rua_tina.json)|24×32|1.0|571.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_tina.png) · `1929934f306a8da867d2494191c7c82cd7356546aaf5a2200b33f291e277f2ef`|
|[H2_oficio_rua_cordame:sync](../ledger/oficios_exclusivos/H2_oficio_rua_cordame.json)|19×24|1.0|570.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_cordame.png) · `e5a1b8bd57299c9b7786036d8ce3e70f3627a36aae9cc3ebe9eba8880ab46eef`|
|[H2_oficio_rua_encaixes:sync](../ledger/oficios_exclusivos/H2_oficio_rua_encaixes.json)|122×85|1.0|569.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_encaixes.png) · `de43afbd289ef6e51939214775bb30551b9e96c5b47c0f4a5734e6b67e10340b`|
|[H2_oficio_rua_despejo:sync](../ledger/oficios_exclusivos/H2_oficio_rua_despejo.json)|26×26|1.0|568.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_despejo.png) · `9d6100baa4710eba1ddca71f3875a697c78c830f69f29d732c0d714deb7793bc`|
|[H2_oficio_rua_carpintaria:sync](../ledger/oficios_exclusivos/H2_oficio_rua_carpintaria.json)|120×61|1.0|567.6|[aprovado_em_cena](../godot/art/sprites/oficio_rua_carpintaria.png) · `fc3028870d5f5e6a5cd3005e7a46e7bf148e47cfc78c8d8d93da105e171df3bb`|

Outros descartes da rua: rotor com suporte na parte giratória, alpendre com bancada alta demais para o pé-direito, bica em miniatura com leitura de casa.
