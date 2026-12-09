# DIRETRIZ ARTÍSTICA CENTRAL | Stardew Valley melhorado (permanente, não negociável)

Decisão do Yan (09/12/2026). Está também em `CLAUDE.md` (raiz). **Direção fechada:** base visual 100% Stardew Valley — mesma linguagem gráfica; mesma coerência de escala, proporção, perspectiva e composição; mesma harmonia entre ambiente, construções, interiores, NPCs, animais, objetos e interface — **com melhoria** de acabamento, riqueza, profundidade e qualidade, sem descaracterizar. Nada de outra direção, nada de misturar estilos, nada destoando; não "inspirado": **claramente da mesma família visual**, melhorado e autoral (sem copiar assets).

## Procedimento obrigatório para toda arte nova ou integração
1. Escolher a referência (local: `referencias/stardew_valley/` do repositório Ilha-Viva; internet quando preciso) para a categoria: cenário, interior, construção, galinheiro, vegetação, caminho, água, NPC, retrato, animal, UI, ícone, cutscene, diálogo.
2. Comparar lado a lado **na mesma escala** com a referência **e** com as artes já aprovadas; registrar a prancha. **Pranchas que contêm recortes do Stardew ficam só localmente em `qa_local_stardew/` (no .gitignore: material © ConcernedApe, não redistribuir)**; no repositório vão apenas as capturas do nosso jogo e a análise escrita.
3. Medir: `tools/check_escala.py` (altura útil dos pixels opacos de todos os quadros) e captura dentro do jogo (`captura_escala.gd` para personagens).
4. Veredito no manifesto (`comparacao_stardew`: referência, veredito, análise, plano, evidência): `comparavel`/`superior` → pode ser `aprovado_em_cena`; `inferior` (pobre, mas coerente), `nao_verificado` e `eliminatorio` → `em_revisao_diretriz`. **Não verificado não é aprovado.** `tools/check_art.py` falha se um ativo aprovado não tiver comparação válida.
5. **Eliminatórios (corrigir antes de avançar):** escala errada · proporção errada · perspectiva errada · arte destoando · personagem parecendo de outro jogo · construção em outra família visual · interface fora do padrão.
6. Corrigir com ativos existentes antes de gastar créditos; gastar só sob autorização explícita (reserva 300 intocável). Não alimentar o gerador com imagens do Stardew (nada de cópia): usar a descrição da linguagem (perspectiva, proporção, contorno, paleta).

## Matriz de conformidade (reavaliação de 09/12/2026, evidências em `evidencias/rodada8/`)
| Família | Situação no jogo | Veredito vs Stardew | Ação |
|---|---|---|---|
| **Galinheiro** (`galinheiro_c3`) | 86×54 px, parede clara e telhado fino, frontal | **ELIMINATÓRIO** (construção em outra família: proporção e telhado) vs Coop 96×109 com telhado dominante, parede verde, palheiro e balde | Regerar em 3/4 de cima **frontal** (não isométrico). Tentativa `galinheiro_d` (1,0 crédito) saiu **isométrica**: rejeitada. Estimativa 3–5 créditos → **requer autorização** (restam 1,0 do lote B) |
| **Teo antigo** (parado + caminhada, `characters/teo`) | Escala corrigida (28 px = protagonista, régua + lado a lado no jogo); acabamento ainda inferior (reamostragem, contorno preto grosso vs contorno tingido da protagonista) | **ELIMINATÓRIO** (parece de outro acabamento) até regerar | Regerar canvas 32 + caminhada 3 direções ≈ 5 créditos → **requer autorização** |
| **Teo D** (MM07, `characters/teo_d`, parado 8 direções) | 28 px = protagonista, contorno tingido, paleta da família, jovem pescador de gorro dobrado/colete; verificador sem falhas; lado a lado em `evidencias/mm07/teo_d_vs_protagonista.png`. **Ressalvas:** gorro azul (a paleta da protagonista não tem o teal pedido); **sem caminhada** (lote C encerrado); não integrado ao jogo | **CANDIDATO** (comparável em escala/contorno; aprovação é do Yan) | Validar o parado; autorizar 3 × 1,0 para a caminhada |
| Retrato do Teo | 50×62, sombreamento plano | inferior | refazer junto com o Teo (~1 crédito) |
| Fazendeira (protagonista) | rig 28 px, contorno tingido | referência interna do projeto; comparável | manter como régua |
| Casa (`casa_d`) | cabana escura, elevação frontal | **não verificada em detalhe nesta rodada**; visualmente mais austera que a casa do press kit (telhado laranja, varanda, detalhes) | auditar na próxima rodada (candidata a eliminatória) |
| Pinheiro, culturas (nabo/tomate) | pequenos/rala frente ao Stardew | inferior (coerentes entre si) | regerar maiores no lote de vegetação/culturas |
| Ícone 32×32 carpa | legível | não verificado | comparar antes de expandir |
| Terreno/caminhos/água | terra marrom plana, lagoa azul lisa; Stardew: terra mais quente e texturizada | inferior em riqueza (não eliminatório) | enriquecer (textura/variação) |
| **UI (menu mochila/HUD)** | MM06: grade 12×3 de slots + barra de ferramentas integrada + painel de informação (estrutura = Stardew); moldura escura, abas sem ícone, **slots com sigla (sem ícones PixelLab)** | **inferior** (estrutura corrigida; acabamento/ícones pendentes; prancha local `qa_local_stardew/ui_mochila_stardew_vs_nosso.png`) | família de ícones 16×16 (amostra boa antes de multiplicar) + moldura clara/abas com ícone: exige autorização |
| Diálogo/retratos | caixa larga com retrato; Stardew: retrato grande ao lado, caixa laranja | coerente na estrutura; acabamento inferior | alinhar moldura/estilo à UI nova |

## Situação financeira da correção
Lote B: 24,0/25 gastos (galinheiro_d 1,0 rejeitado), **1,0 restante**, saldo 1243,4, reserva 300 intacta. Correções pendentes: Teo (~5) + galinheiro (3–5) + UI/ícones + vegetação/culturas: **depende de nova autorização do Yan**; o que depende só de programação (UI em grade) segue sem crédito.


## MM07 — veredito (09/12/2026)
- **Teo C (do zero):** reprovado (contorno 100 % preto, 31 px). **Teo D (estado):** candidato; antigo permanece reprovado e é o que roda no jogo até o Yan validar o D e a caminhada existir.
- **Galinheiro/arquitetura:** nada gerado. Paleta autoral **proposta** (`Obsidian/paleta_arquitetura_proposta.json`, prancha `evidencias/mm07/paleta_arquitetura_proposta.png`); `gen_sprite` bloqueado até validação do Yan. Lote C não tem mais saldo para o galinheiro: precisa de **novo lote autorizado**.
- **Comparativo local (não commitado):** `qa_local_stardew/teo_d_vs_stardew.png` (corpo do fazendeiro Stardew do press kit ao lado). O corpo Stardew é ~32 px com chapéu; o nosso 28 px, na régua aprovada da protagonista. Conclusão honesta: **mesma família, ainda sem a riqueza de sombreamento da referência**.


## MM08-B — veredito de arquitetura (09/12/2026, adendo do Jarbas)
- **`casa_d`: melhor referência interna de arquitetura** (ficha em `FICHAS_FAMILIAS_VISUAIS.md`); não vira referência de API por política vigente.
- **Galinheiro F6: reprovado pelo Jarbas** (vista de canto, acabamento plano) e aposentado. **G8: candidato**, mesma linguagem da casa (fachada longitudinal, toras, contorno escuro, telhado-faixa, 0,85× a largura da casa); ressalvas: abertura das aves igual à porta humana, telhado mais escuro/plano que o da casa. Veredito vs casa: **comparável em perspectiva/acabamento/escala; inferior em reconhecimento da função e no telhado**; vs Coop do Stardew: **inferior** (sem palheiro/balde/volume do telhado). Linha da matriz acima (galinheiro `c3` ELIMINATÓRIO) está **superada** por este veredito.
- **Mesmo rigor nas outras famílias:** `FICHAS_FAMILIAS_VISUAIS.md` §2 (personagens, animais, vegetação, terreno, interiores, interface) com referência interna, o que medir e a situação honesta.
