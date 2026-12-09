# MM10 | Stardew Valley melhorado — auditoria, entrega e plano (Claude, 09/12/2026)

Base: `97936ad` (MM09-F, CI verde). Branch `claude/novo-rpg-base-limpa`. Estado: **candidato técnico; nenhuma aprovação artística (cabe ao Yan)**. Leitura obrigatória feita: AGENTS.md, CLAUDE.md, skill `stardew-game-director`, GDD, checkpoint, `HANDOFF_CLAUDE_MM09`, diretriz global, fichas das famílias, método PixelLab. Referências de Stardew só locais (`qa_local_stardew/`, gitignored), nunca enviadas ao gerador.

## 1. Auditoria visual das cenas atuais (antes) — capturas `evidencias/mm10/antes_*`
| Item | Achado | Veredito vs Stardew |
|---|---|---|
| Grama | 3 tiles visualmente idênticos + espelhamento: chão uniforme, sem variação de manto | **inferior** |
| Caminhos/terra | borda dura em dual-grid, mas com transição PixelLab decente | comparável (limite) |
| Lagoa | polígono azul chapado, sem margem vegetal, sem junco/vitória-régia | **inferior** |
| Árvores/arbustos | 2 espécies de árvore + pinheiro + 1 arbusto: pouca diversidade | **inferior** |
| Casa | família `casa_d` (melhor referência interna) | comparável |
| Galinheiro G8 | candidato; abertura das aves lê como segunda porta humana; telhado mais escuro/plano que a casa | **inferior** (não aprovado) |
| Teo/retrato | arte própria 28 px, família da protagonista | comparável (1 morador só: inferior em quantidade) |
| Interface/inventário | grade 32 px ok, mas 18 de 19 itens eram **siglas em cor** | **inferior** |
| Composteira/irrigação/solo úmido/galinhas | só menus e dados; sem objeto no mundo | **inferior (ausente)** |
| Mundo | mapa único 40×26 + interior da casa; povoado só como ponto de feira `[38,20]` | **inferior** |

## 2. O que foi entregue nesta rodada (evidência real, Linux/xvfb; sem aparelho S23)
1. **Terreno/vegetação (1 crédito, lote D vegetação)** — tileset PixelLab `grama_c` (superior = mato alto). Fato novo comprovado: `lower_base_tile_id` **não preserva a paleta** do tileset-base (saiu 7ed36c, verde vivo, contra 96b45b da grama do jogo). Correção sem novo crédito: remapeamento determinístico de paleta por luminância para a família da grama (original em `art_candidatos/terreno_grama_c_raw/`, manifesto reconciliado). Integração em `world_view.gd`: máscara de manchas por ruído de valor (`_mato_celulas`), só gramado livre (margem 1 de caminho/água/lavoura/objeto, longe do spawn), margem de lagoa mais densa (ecótono), cache estático (perf: p95 6,96 ms ocioso/andando, 439 nós, 31 MB). `terreno_tests.gd` (determinismo, limites 40–20 %, segurança, 16 tiles) no CI. Antes/depois: `antes_centro.png` → `depois_centro.png`, `depois_lagoa.png`.
2. **Infra de método**: `/create-tileset` agora está no schema sincronizado e validado (`lineless` permitido só nele; contorno preto segue proibido). `test_metodo.py` positivo/negativo.
3. **Interface (18 créditos, lote D interface)** — amostra (nabo) validada no slot real antes de multiplicar; 17 ícones 32 px na mesma família da carpa. **Integrados 14**: nabo, tomate, ovo, ração, flor, carpa, bagre, semente_tomate, omelete, ensopado, salada, truta_ervas, bolinho_bagre, sopa_tomate. **Reprovados no teste do jogador** (movidos a `art_rejeitados/`): caldo_peixe (lê como almofariz), adubo (vaso de planta), semente_nabo (pergaminho), molho_peixe (torrada) e truta (22×10, fora da classe `icone_item32`, altura mín. 14). Esses 5 seguem em sigla; o teto de interface está esgotado: nova geração exige autorização. `ui_tests.gd` cobre os 19 itens. Prancha: `prancha_icones_32.png`; slot real: `depois_mochila_icones.png`.

Gasto real: 19,0 créditos (1 tileset + 18 ícones). Lote D: **42/60** (Teo 6, arquitetura 15, interface 20, vegetação 1). Saldo **1189,4**; reserva 300 intocada. Restantes: Teo 6, arquitetura 5, vegetação/terreno 7, interface 0.

## 3. Bloqueios honestos (nada foi contornado)
- **Objetos/vegetação em sprite**: `gen_sprite` bloqueia a família `objeto` (sem paleta aprovada — decisão do Yan, `nota_paletas`). Logo juncos, vitórias-régias, tufos, trevos, cogumelos, árvores novas **não foram gerados**; 7 créditos de vegetação ficam intactos.
- **Composteira, reservatório/gotejadores, galinhas animadas, interação física**: precisam de arte de objeto/animação que **nenhuma categoria do lote D cobre**. Não foram transformados em protótipo. Proposta de lote E abaixo.
- **Teo (6)**: sem defeito diagnosticado nesta rodada; não gastar sem diagnóstico (aceite do Yan pendente sobre Teo D/caminhada/retrato).

## 4. Proposta de LOTE E (não autorizado; só custos observados: pixflux/pixen 1,0; animação v3 1,0/direção; tileset 1,0)
Pré-requisito: o Yan aprovar uma **paleta de objetos/vegetação** (proposta: extraída dos ativos já no jogo: árvore, arbusto, flores, cultura, casa_d), senão a família `objeto` continua bloqueada.
| Ativo | Justificativa (Stardew melhorado) | Custo |
|---|---|---|
| Composteira (vazia / ativa / pronta) | sistema MM09-C sem presença física | 3 |
| Reservatório + gotejador (instalado / com água) | MM09-D sem presença física | 3 |
| Juncos, vitória-régia, tufo, trevo/cogumelo | margem de lagoa e manto vegetal | 4 |
| Ícones reprovados (caldo, adubo, semente_nabo, molho, truta) | itens ainda em sigla | 5 |
| Galinha: bicar, empoleirar, carinho (animação v3, 1 direção cada) | MM09-E/F sem comportamento visível | 3–6 |
| **Total estimado** | | **18–21** (teto sugerido 22, pior caso declarado: bitforge/pro-flash proibidos) |
Regra: 1 amostra por família validada na cena antes de multiplicar.

## 5. Plano do mundo conectado (fatias jogáveis; arte sempre PixelLab)
Estudo local de Stardew: a fazenda é só 1/6 do mapa; o povoado fica ao lado e tudo se liga por caminhos curtos com ~25 s de travessia; cada região tem **propósito** (comprar, pescar, coletar, minerar), **habitat** próprio e **moradores com rotina**.
1. **Fazenda (existe, 40×26)**: casa, galinheiro, lagoa, canteiros, roça do leste. Próximo: composteira e reservatório físicos (lote E), mais manto vegetal.
2. **Povoado (a criar, ligado ao leste `[38,20]`)**: praça da feira, mercadinho, casa do Teo, cais — um interior por fatia, mesma família da `casa_d`; pessoas só quando o interior existir.
3. **Mata do pinheiral (oeste/sul)**: coleta, cogumelos, lenha, abelhas; habitat de fauna (sem combate).
4. **Brejo e rio (norte)**: junco, peixes, sapos, ponte; pesca com duelo já existente.
5. **Pedreira/colina (nordeste)**: argila e pedra (artesanato), grutas de morcegos como ecologia, não combate.
Regras: nada de mapa vazio (cada região entrega 1 atividade + 1 morador/fauna + 1 coleta); expansão de culturas por estação, relacionamentos e histórias via eventos de dados. Cada região só entra com arte validada em cena e save versionado (v9 preservado; não fazer downgrade).

## 6. O que ainda é inferior ao Stardew (lista honesta)
Quantidade de moradores/interiores; ausência de povoado; objetos de sistema (composteira, irrigação, galinhas) sem presença visual; diversidade de árvores e flora; lagoa sem juncos/vitórias; G8 (abertura das aves, telhado); 5 itens ainda em sigla; áudio e animações de ofício; sem aparelho S23. **Nada aqui é aprovação artística.**
