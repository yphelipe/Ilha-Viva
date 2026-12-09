# MM16 | Resultado Claude (parcial, cumulativo)

Estado: CANDIDATO, nada aprovado por Jarbas ou Yan. Atualizado a cada marco.

## A. Interiores separados (decisão Yan, `MM15_DECISAO_INTERIORES_SEPARADOS.md`)
Entregue no commit "MM16-A" (zero créditos):
- Teo volta à **sala separada, revisão 2**: planta 11×9 legada + arte `sprites/interior_teo_f1` (retorno técnico, **não aprovada**; uma planta maior substitui após medição, com G arquitetura 12). Residente com 4 lugares e rotina originais.
- Save **v10 mantido**; `SalaSave.preparar` generalizado: cada sala revisionada migra pela **revisão de origem** (`migracoes_planta["0"]`, `["1"]`). `"identica": true` preserva posição válida (v9 → rev 2 não move ninguém); a rev 1 (piloto contínuo 7×7) mapeia regiões funcionais para piso seguro (cama → ao lado da cama, fogão → frente do fogão, porta → célula livre perto da entrada). Revisão futura/desconhecida, sala sem revisão atual, metadados inválidos e migração ausente/insegura são recusados **antes de mutar**. Salas fora da sala migrada e o exterior mantêm todos os campos.
- Gate `check_interiores_continuos.py` agora audita salas **separadas revisionadas**: procedência da arte no manifesto, dimensão nativa = planta×16, `rows`/`w`/`h`, saída no piso, spawn/lugares de residente seguros, migração para TODAS as revisões inferiores, chave de revisão futura recusada; controles negativos em memória (6) + os do contínuo (4) preservados.
- Transição: `WorldView._fade_preto` (0,22 s a partir do preto) ao cruzar fazenda ↔ sala separada; estado muda imediatamente (colisão/save independem do fade). Câmera fixa centraliza a sala; sem chuva dentro; moradores sem duplicata.
- Engenharia contínua preservada (fixture `godot/data/pilotos/teo_continuo.json`, `InteriorContinuo`, `Layout.portal_continuo`, testes de renderer/portal na fixture).

Testes: `sala_save_tests` 210 checks (v9→rev2 em todas as células de piso; rev1→rev2 em todas as células; zonas funcionais; round-trip; disco; revisões inválidas/futuras; migração insegura/ausente por revisão de origem), `portal_tests` 150, `residencia_tests` 45, `mm12_id_tests` 169, `interior_renderer_tests` 54 (xvfb; inclui sala separada: véu, câmera, sem chuva, sem nós vazados), suíte completa local verde. Evidência: `Obsidian/evidencias/mm16/teo_separado/` (sequência fora → porta → dentro → cesto → saída; captura em passo fixo via `captura_teo_separado.gd`).

Limitações: interior 11×9 continua pequeno (176×144 num viewport 480×270) e não é arte aprovada; mercearia/oficina/casa ainda com plantas antigas (próximos marcos); revisão S23 pendente.

## MM16-4 parcial | Tapete de mato e sub-bosque (09/12/2026)
- **Diagnóstico:** o aspecto de "tapete" vem das manchas contínuas de `grama_c` (mato escuro, dual-grid) geradas por ruído de baixa frequência (1/4,5 célula) — blocos de ~8×6 células de cor chapada.
- **Correção (causa, sem arte nova):** ruído de frequência 1/2,6, `MATO_LIMIAR` 0,52→0,63 e `MATO_LIMIAR_MARGEM` 0,34→0,55: manchas pequenas e fragmentadas, ecótono da lagoa mantido mas sem bloco. `terreno_tests` (mato ≥40 células, ≤20 % do mapa, só em gramado livre, determinismo, invalidação) verde.
- **Evidência:** `evidencias/mm16/mato/antes_fazenda.png` × `depois_fazenda.png` (mesma cena, hora 600). Melhora real mas **não aprovação**: os remanescentes ainda são cor chapada; a solução definitiva exige sub-bosque de arte final (Yan decide).
- **Sub-bosque `F_subbosque_folha_f1` (1,0 crédito) REJEITADO:** 5 plantas separadas, porém cada uma nasce sobre disco de terra mesmo com "no ground/dirt/shadow" no prompt e no negativo; 2 viram manchas sem silhueta. Lição registrada: em pixflux `objeto` vista lateral, plantas rasteiras ancoram em patch de terra; só `ravenala_f2` (tronco alto) ficou sem disco. Próximo método a testar (um sprite antes de lote): planta isolada com fundo `MANTER_FUNDO`/init de gramado, ou recorte por máscara aprovada pelo Yan.
- Saldo após os testes: 1071,4 créditos (G intocado; F veg 8 restantes).
