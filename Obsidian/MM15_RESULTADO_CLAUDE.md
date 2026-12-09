# MM15 | Resultado Claude (parcial, 09/12/2026) — CANDIDATO, não aprovado

Branch `claude/novo-rpg-base-limpa`. Jarbas = auditoria independente; Yan = aprovação artística. CI verde não é aprovação. Nenhuma paridade com Stardew é declarada.

## A. Residência do Teo = primeira construção contínua (ATIVA no mapa publicado)
- Base de engenharia do Jarbas (8ab018c, 48c8962) integrada por fast-forward; nada refeito.
- Arte 100% PixelLab (pixflux, lote F arquitetura): casca vazia `F_teo_casca_f2` (112×144) + folha de 4 móveis `F_teo_moveis_folha_f1` (145×52). `tools/integrar_teo_continuo.py` só RECORTA/COLA pixels (sem escalar/recolorir): piso 112×112, parede de fundo 112×48, frente esq./dir., fogão 32×47, cesto 19×19, cama 21×52, mesa 33×27. Procedência no MANIFEST (status `candidato`) e no ledger.
- `make_layout.py`: sala Teo 7×7 com `continua`, `revisao_planta 1`, migração de save (v10 só para mapas revisionados) e `arte_continua`. Residente Teo com 4 lugares na planta nova.
- Contrato relaxado (renderer + gate): parede de fundo pode subir até 48 px acima da planta (49 recusado, testado).
- **Luz e clima corretos** (novo): luz própria do interior (shader `reforco` cancela CanvasModulate só nos nós do interior, no jogador — preservando o recolor — e no morador interno); chuva/neve mascaradas na área coberta e seguem caindo fora (o exterior continua visível); crossfade fachada↔interior de 0,22 s (cópias temporárias; flags lógicas imediatas).
- Provas: `portal_tests` 141/0, `sala_save_tests` 105/0 (fixture legada `pilotos/teo_legado_v9.json` preserva a prova de migração v9→v10), `interior_renderer_tests` 44/0 (pixel, luz noturna, máscara de chuva, parede 48/49 px, crossfade sem vazamento de nós), `check_interiores_continuos.py` (1 sala ativa + 4 recusas), estacao/oclusao/perf OK (perf: 17,4 ms médios, 243 draw calls), QA em cena `QA_FIM falhas=0`, suíte completa verde.
- Captura real (`Obsidian/evidencias/mm15/teo_continuo/`): caminhada de fora → porta → piso → fogão/cama → saída; maior passo do jogador 1,5 px (sem teletransporte), sem tela preta, câmera sem salto; dia, noite, chuva, chuva+noite.

### Limitações honestas (IV-21)
- Qualidade dos móveis **moderada/simples** (moldada pelo gabarito): cama é laje azul plana, fogão simples; interior 7×7 é apertado (planta do Jarbas) e a mesa fecha a coluna da porta (anda-se pelo leste).
- A fachada vira "caixa de corte" — a silhueta do telhado some ao entrar (crossfade suaviza, não elimina). Não aprovado artisticamente.
- Frente da casa (rodapé 8+8 px) derivada da casca: placeholder honesto até haver peça PixelLab própria.
- F arquitetura esgotada (22/22). Expandir para mercearia/oficina exige D arquitetura (5) ou nova autorização.

## Créditos (conferidos no ledger)
Saldo 1082,4 → **1075,4** (7 créditos): 4 fogões rejeitados (construção→edifício; isométrico; strength 400 copia o gabarito), 1 casca rejeitada (`no_background` apagou piso), 1 casca ok, 1 folha ok. Reserva 300 intacta.

## Aprendizados do método (comprovados)
1. Casca retangular opaca exige `MANTER_FUNDO=1` (`no_background:false`), senão o recorte apaga pisos/laterais chapados.
2. Móvel pequeno isolado não funciona (família construção gera edifício; objeto gera prop isométrico). Funciona: **uma folha única** com N peças lado a lado + gabarito com `INIT_STRENGTH` ~100 (≥300 copia o gabarito).
3. Expansão: 1 casca + 1 folha por edifício (≈2–3 créditos) + `integrar_*.py` + gate.

## Pendências cumulativas (MM15 ainda em andamento)
B transformação gráfica do mundo; C fauna pequena/ecossistema (lambari, lêmures, galinhas); D Lúcia/Bento/tomate/semente_nabo/milho/economia; expansão do método às demais construções; aceite Jarbas/Yan; teste S23.
