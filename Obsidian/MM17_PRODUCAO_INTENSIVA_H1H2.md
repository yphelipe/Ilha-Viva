# MM17 | Produção intensiva H1/H2 (10/12/2026) — resultado Claude

Base: gate consolidado 28b083d integrado sobre 9a83e97 (CI verde). Perspectiva **frontal 3/4 ortogonal de Stardew mantida** (decisão definitiva do Yan; nenhuma mudança de direção gráfica para acomodar gerações inadequadas). MCP `ilha-viva` usado por importação Python (medição de sprites, auditorias, saldo) enquanto a ativação interativa está pendente; Context7 é frente do Jarbas.

## 1. Batata-doce corrigida (prioridade 2)
- Série rejeitada (4 estágios 0–3) **retirada de uso** (arquivos e manifesto preservados como `rejeitado`; nunca reaproveitados). Nova arte H1: `cultura_batata_doce_5` (planta jovem 24×26) e `cultura_batata_doce_6` (planta madura com tubérculos 26×27), `pixflux` + paleta de objetos autorizada, 1,0 crédito cada, verificador de paleta/contorno aprovado, **candidatas (não aprovadas)**.
- Broto: **quadro genérico do nabo** (`cultura_nabo_0`, 8×8) nos dois primeiros estágios — `Defs.CROPS.batata_doce.arte = ["nabo_0","nabo_0",5,6]`. Novo `Defs.arte_estagio(cu, visual)` aceita int (quadro próprio) ou String (quadro de outra cultura). Renderer, testes (mm05/batata_doce) e o gate usam a função.
- Gate `tools/check_culturas_ativas.py` agora **estrito sem dívida temporária**: `godot/data/divida_arte_culturas.json` removido; a CI executa o modo estrito (0 defeitos, 22 sprites de estágio auditados; pendências visuais continuam listadas porque candidato ≠ aceito). Selftest cobre quadro de outra cultura.
- Gastos: 3 créditos úteis + **1 crédito perdido** (`H1_cultura_batata_doce_4`, pixen 16×16: saiu um "abacaxi" 12×14 fora da paleta, reprovado pelo verificador). Teto H1 culturas esgotado (15/15).
- Evidência em cena: `evidencias/mm17/producao_h/culturas_batata_doce_refeita_em_cena.png`.

## 2. Fachadas (prioridade 1) — **não resolvido, achado negativo**
- `H1_fachada_casad_p7` (Bitforge `oblique_projection`, paleta casa_d, sem style_image): saiu vista superior com vegetação cobrindo o chalé, contorno preto fechado 38% > 35% → reprovada (1,0 crédito). Somada às p2/p3 (vista de canto), p5/p6 (chapadas) e p1: **6 créditos H1 de arquitetura gastos sem fachada utilizável**. Arquitetura H1 restante: 7.
- Conclusão registrada: nenhuma combinação disponível sem `style_image` de mesmo tamanho (Bitforge) produz frontal 3/4 com o acabamento da casa_d; a casa_d externa está em `reprovados` da política de referência (não é padrão). **Não repetir esses métodos.** Caminhos reais: (a) autorização do Yan de uma referência de fachada do mesmo tamanho do canvas para Bitforge (p. ex. uma fachada candidata existente como style_image 1:1), (b) peças modulares com texturas PixelLab planas (parede/telhado/porta/janela) montadas por ferramenta rastreável — exige gastar o saldo de arquitetura restante (7) e é loteria sem referência.
- Decisão deliberada de **não queimar os 7 créditos restantes** em mais tentativas às cegas.

## 3. Pecuária de zebus leiteiros (prioridade 3)
- Novo `sim/gado.gd`: comprar **por encomenda na mercearia** (1.100 moedas, exige celeiro pronto; duas baias), **alimentar** (2 de ração/dia, à mão ou pelo silo de manhã), **escovar** (1×/dia, afeto 0–10) e **ordenhar** (leite de zebu, 70 moedas; afeto ≥ 8 rende +1). Produção noturna só se foi alimentada no dia; descuido derruba o afeto, **o animal nunca morre nem some** (ecologia não violenta).
- `rebanho.gd`: lista `donos` (inativos até a compra), zebus-donos **mansos** (não fogem; ficam parados perto do jogador e o observam); fauna ambiente inalterada (`animais` com os 2 zebus de antes, testes de ambiente intactos).
- Interação por célula à frente com a mão livre (`zebu_no_alvo`); rótulos contextuais em cena ("Escovar Mimosa (afeto 0/10)", "Ordenhar Mimosa (1)").
- Save: chave `gado` só existe quando há zebu (eleva a versão para 12, como as obras); validação (faixas, baias, exige celeiro, versão antiga recusa); partidas sem gado não gravam a chave. `gado_tests.gd`: 31 verificações (positivos e negativos).
- Arte: reutiliza o zebu PixelLab existente (36 quadros). **Sem ícone do item `leite`** (cai na sigla "Lei"; pendência de interface H1) e **sem cria/bezerro** (arte inexistente; não escalar o adulto).
- Evidências em cena: `evidencias/mm17/producao_h/zebu_do_celeiro_*.png`.
