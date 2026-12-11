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
