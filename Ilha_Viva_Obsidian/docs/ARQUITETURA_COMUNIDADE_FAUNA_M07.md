# Arquitetura de comunidade, fauna, ecossistema e ciclo rural | M07
Documento de **arquitetura e propostas registradas** (nada aqui é implementação concluída; ver painel). Família, casamento e número de moradores são **propostas**, sem decisão fechada.

## 1. Moradores e comunidade (0 NPCs implementados)
- **Dados por morador** (`godot/design/moradores_m07.json`, a criar): `id`, `nome`, `profissao`, `personalidade` (traços que alteram falas), `necessidades` (fome, social, trabalho), `rotina` (blocos horários por local), `memoria` (flags de interação, presentes, ajuda), `relacao` (valor inteiro por jogador), `loja` (itens e preços vindos do mercado regional), `dialogos` (linhas com **condições** reutilizando `Cutscenes.cond_ok`).
- **Reuso do que existe**: eventos e encontros são cutscenes (`chegada_morador_X`, festivais, reformas) com condições `dia`/`estrutura`/`cutscene_vista`; diálogo contextual reaproveita o painel de legendas; comércio reaproveita `campaign.gd` (compra/venda inteiras, receitas fora da renda de mercado).
- **Anti-repetição**: seleção de fala por peso decrescente e histórico por morador (critica de referência: diálogo repetitivo, NPC plano).
- **Passos faltantes**: `mover` para atores ≠ herói; retrato na legenda; agenda (rotina) com pathfinding simples em grade, reuso do BFS de interiores.
- **Arte**: depende do lote E; até lá, silhuetas provisórias claramente marcadas, não contam como arte final.

## 2. Fauna e ecossistema (sem combate tradicional)
- Espécies e comportamentos próprios já cadastrados em `fauna_eco.gd` (raposa, vaca, galinha, coelho, esquilo, cardeal…). Renovação de arte (lote D) mantém as regras: proteção **não letal** (cercas, portões, galinheiro fechado à noite, dissuasão), atrativos e barreiras ecológicas separados de manejo.
- Preparação para galo (alerta ao amanhecer, hierarquia no galinheiro), coelho (toca, horta), esquilo (estoque de sementes), cardeal (território): comportamento por espécie em tabela de dados, **sem gerar arte nova até o lote D**.
- Profundidade do ecossistema: regeneração, capacidade de suporte, fenologia e fluxo de nutrientes já testados (regressão verde); lacunas: IA mais profunda e calibração.

## 3. Ciclo rural (lacunas verificadas)
Existe: preparar/plantar/regar/colher (4+ culturas), estocar (depósito), vender, comprar galinha, alimentar, reformar, dormir, progressão. Faltam (sem arte nova possível a curto prazo): **processamento e conservação de alimentos** (receitas em dados + estragar menos), **múltiplos canteiros**, **compra de outros animais**, ferramentas por habilidade, pesca/nado (inativos, `ativo:false`), exploração com descobertas (cutscenes). Cada item deve nascer com teste de conservação de massa (sem criar/destruir carbono/nitrogênio).

## 4. Críticas de referência a evitar (checklist de design)
Grind artificial → XP com retorno decrescente (feito), diálogo repetitivo → pesos+memória, NPC plano → personalidade/rotina, viagem lenta → corrida e atalhos, inventário frustrante → depósito reformável (feito parcialmente), sobrevivência punitiva → bem-estar com avisos, tutorial confuso → metas no Diário (feito) e cutscene de chegada, sem endgame → sandbox permanente com metas abertas, economia dependente de multiplayer → economia local/regional determinística.

## 5. Expansão continental
Mantida a arquitetura de chunks/biomas (`MUNDO_CONTINENTAL_E_BIODIVERSIDADE`, `SANDBOX_PERMANENTE_EXPANSOES`); o Vale do Amieiro é a primeira região. Nenhuma alteração de escopo nesta janela.
