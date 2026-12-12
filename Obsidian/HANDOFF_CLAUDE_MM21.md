# Handoff MM21 para Codex/Jarbas (11/12/2026)

Base: branch `claude/novo-rpg-base-limpa`. Leia primeiro `AGENTS.md`, `Obsidian/00_RETOMADA_PROJETO.md` e `Obsidian/MM21_MATA_DOS_BAOBAS.md`.

## Entregue
- Região leste "Mata dos Baobás" (mapa 128×38) por `tools/expandir_mundo_mm21.py` (determinística, idempotente) e quebra de fileiras do mapa antigo por `tools/quebrar_fileiras_mm21.py`. Zero créditos PixelLab; arte só de ativos aprovados.
- Item de coleta `aloe` (Defs, Colecoes, SIGLAS, ui_tests; o catálogo atingiu 36 itens = capacidade da mochila 12×3 sem páginas); agenda do Teo (`teo_enseada_mata`, `teo_lago_mata`).
- Testes: `mata_baobas_tests.gd` (59/0, no CI), `captura_mata.gd` (capturas em cena). Contrato atualizado: `check_mapa_estrutura.py` e `mm11_tests.gd` agora 128×38.

## Cuidados para quem continuar
- `tools/make_layout.py` gera o layout base 80×38 e **encadeia** `expandir_mundo_mm21.py` e `quebrar_fileiras_mm21.py` no final; o CI roda `make_layout.py` + `git diff --exit-code godot/data/farm_layout.json`. Mude o mapa sempre pela ferramenta (ou novo remendo encadeado) e commite o JSON regenerado; cada remendo tem guarda de idempotência (`w>=128`, `mm21_fileiras`).
- A mochila comporta 36 itens sem páginas e `economy_tests` exige isso: novo item de coleta/produto exige ampliar a grade (ex.: 12×4) antes.
- Sem lêmures: `lemure_f1/f2` rejeitados por escala. Qualquer fauna da mata exige nova produção PixelLab com lote/autorização; manter trava de interiores ativa e reserva 300.
- Não integrar ramos experimentais (MM20 lab-fluxo-il) — só foram consultados como referência de contratos.

## Pendências cumulativas
Aprovação artística (Yan) do rig masculino, batata-doce, zebu e agora da região nova; acabamento masculino (rosto/ferramentas) ainda não feito; marco visual vertical (baobá gigante) e travessia/ponte; fauna da mata; ícone do item `aloe`; fachadas modulares; ícone `leite`; bezerro/cria; animal interior (trava); profissões (aguardam CI verde); teste S23; aprovação interativa do MCP ilha-viva; Context7 (Jarbas).


## MM21-F | Ultimo refinamento antes do Codex (11/12/2026)
Entregue na branch `claude/novo-rpg-base-limpa` (commits `50d737b`, `6a0045a`). Tudo PixelLab, nada aprovado artisticamente (Yan aprova; Jarbas audita).
- **Icones leite e aloe** (H2 objetos_ui, 2,0 creditos observados): `sprites/icone32_leite.png` (14x25) e `icone32_aloe.png` (15x23), pixflux 32x32 so com texto. Integrados em `ui_tests.gd` (`com_icone`; `sem_icone` agora so `semente_nabo`, `queijo_fresco`). Limitacao: o aloe tem contraste baixo sobre o slot escuro; candidato, comparar lado a lado no jogo.
- **Aloe colhido** (H2 vegetacao_terreno, 1,0 credito): `sprites/aloe_f2.png` (26x25). `world_view.gd` (`_aloes`) troca f1<->f2 pelo estado do recurso, mantendo a mesma base/centro (antes o objeto sumia). Honesto: o f2 gerado e uma roseta sem a espiga laranja sobre terra nua, NAO um toco cortado; le como "colhido/rebrotando" mas e fraco. Retentar com outro prompt custa 1 credito. Regressao: `mata_baobas_tests` 61/0 (existencia/escala f2 + wiring) e QA em cena `QA_FIM falhas=0`.
- **Mata - sombras**: alfa/raio das sombras de contato de baoba, tamarindo, pandano, ravenala, palmeira_rafia, coqueiro, acacia, aloe aumentados (alfa 0,18-0,22 -> 0,26-0,30). Evidencia: `evidencias/mm21/mata_04_savana_baobas_sombras_f.png` (6532 px diferentes do antes; efeito sutil). Bases de arvore: medidas, todas com folga 0 abaixo do sprite (ancora "pe" correta); escala NAO alterada (proibido reescalar arte).
- `regua_escala.json`: +3 classes (`aloe_f2`, `icone32_leite`, `icone32_aloe`); check_escala OK.
- **Creditos MM21-F**: 3,0 (saldo 921,6 -> 918,6; reserva 300 intacta; trava de interiores ativa).
- **NAO feito (pendente cumulativo)**: refino do personagem masculino e consistencia das ferramentas (exige rig PixelLab ~10 + animacoes; nao cabia no limite semanal); lemures/fauna da mata; baoba monumento; ponte; S23 nao testado; inventario fica com o Codex (catalogo = 36 itens = capacidade da mochila).

## MM26 · [Estações e evidências](MM26_ESTACOES.md)

Retomar a partir de 69e6c1d e documentação posterior. Preservar o congelamento seletivo, coleta por data e balcões. Rever legibilidade em Android físico e obter avaliação artística de Yan.
