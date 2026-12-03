# Piloto do lote qualidade 800 | gate 1 (03/12/2026)
## Autorização e configuração (antes de gastar)
- Autorização conferida no repositório: `AUTORIZACAO_LOTE_QUALIDADE_800.md` (branch `planejamento/m06-propriedade-abandonada`, commit 761b2e49) e mensagem direta do usuário na sessão. Até **800 créditos adicionais**, reserva 300 intocável, piloto ≤80, depois ≤300, depois ≤800.
- Guard (`tools/pixellab_budget_m06.mjs`): fase `lot5` com tetos por categoria (personagens 170, construções 160, interiores/mobília 130, fauna 120, vegetação/terreno/água 80, ações 60, UI 30, contingência 50) e gates 80/300/800 em `ledger.lot5_gate`. Self-test **60/60** (limite por categoria e gate, categoria não autorizada, dupla cobrança por id e por job, reserva pendente, rejeição paga conta no teto, reserva 300) e auditoria do ledger real executados no CI. Commit `edbde2f`, anterior a qualquer gasto.
- Saldo conferido por `GET /balance`: 1558/2000 (= ledger, 442 cobrados) antes; **1538** depois do piloto.
## Recursos verificados na API (sem gasto)
`/v2/openapi.json` lista 149 operações; relevantes: `/create-room` (20 gerações, 10 a mais com peças; vistas top-down/isométrica/oblíqua; portas posicionáveis; `style_room_id` para famílias), `/rooms/{id}/cut-out-furniture`, `/generate-image-v2` (Pro), `/inpaint-v3`, `/edit-images-v2`, `/create-character-pro`, `/portrait-character-pro`, `/characters/{id}/equipment/*` (roupas como itens), `*-pro-flash`. Disponibilidade na conta confirmada **só** para `/create-room` (Tier 1); os demais Pro **não foram testados** (nada é presumido).
## Piloto executado
| ID | Chamada | Custo real | Resultado |
|---|---|---:|---|
| m18_sala_casa_a | `/create-room` | 0 | rejeitada na validação (tema >300 caracteres); registrada como falha de custo zero |
| m18_sala_casa_b | `/create-room` top-down, porta sul | **20,0** | sala completa mobiliada, 256x256 px, células de 32 px |
Fontes e kit: `godot/art_pixellab/m18/salas/m18_sala_casa_b/` (`sala_v1.png`, `kit/` com piso/paredes/portas, `sala.json`). Comparativo: `qa/m18/piloto_sala_casa_comparativo.png` (piloto 2:1 | nossa casa atual no jogo | referência Stardew nível 1).
## Leitura honesta do resultado
- **Qualidade:** muito acima do interior atual: cama com colcha, fogão com chaleira, pia, mesa com duas cadeiras sobre tapete redondo, armário, planta, cortinas, piso em tábuas com emendas; móveis nas paredes, centro livre, entrada marcada — o princípio observado na referência (ver `ANALISE_REFERENCIAS_STARDEW_M18.md`).
- **Escala (bloqueio de integração):** a 32 px por célula a cama tem ~70 px e o herói tem 36 px (régua 20,6 px/m): mobília ~1,6–1,9x maior que a régua. Redução 2:1 por cor majoritária **foi testada e reprovada**: contornos picotados (visível no comparativo). Não integrado: integrar assim quebraria a régua ou a qualidade.
- **Perspectiva:** a sala é top-down com faixa de parede de fundo; o interior atual do jogo é corte oblíquo em losango. Integrar exige novo polígono de piso, colisores de parede e de móveis, porta alinhada à fachada e ajuste das auditorias (`interior_checks`, `colisao_checks`).
- **Não é aprovação artística humana.** Nenhum teste no S23.
## Próximos passos (gate 1 ainda tem 60 de 80 créditos)
1. Resolver escala: testar `/resize`, `/unzoom`, `image-to-pixelart-pro-flash` (custo medido antes) ou redesenhar peças por família na régua; escolher por custo por ativo aceito.
2. Integrar a casa completa (fachada + interior) em cena real e comparar antes/depois.
3. Piloto de rosto/cabelo do personagem no tamanho nativo (`create-character-pro`/`portrait-character-pro`, se disponíveis), com recolor protegido pelo contrato PF-02.
4. Só então liberar gate 2 (até 300).
## Rede
Liberados no ambiente (aprovação do usuário): `www.stardewvalley.net`, `stardewvalleywiki.com` (referências) e `backblaze.pixellab.ai` (download da imagem da sala paga). Mudança no ambiente Default.
