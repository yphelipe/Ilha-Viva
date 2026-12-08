# Plano do lote B de arte PixelLab (PILOTO EXECUTADO em 09/12/2026 — 10,0 de 25 créditos)

Data: 08/12/2026 · MM04 · **Nenhuma geração foi feita. `pl.py` continua TRAVADO (`aceite_yan=false`).** Este documento só prepara a decisão do Yan.

## Base de custo (ledger real, 87 entradas, 89,6 créditos gastos)
| Tipo de chamada | Custo real médio | Amostra |
|---|---|---|
| Imagem/objeto/tileset/ícone/UI (1 geração) | **1,00** | 50+ entradas |
| Animação de personagem (1 direção × 1 ação) | **1,02–1,05** | 28 entradas |
| Personagem base (rotações) | **2,00** | 2 entradas |
| Retrabalho por rejeição (histórico do lote A) | ≈ 15–25 % das gerações | apurado nas entradas `v2/w/x` |

Saldo verificado **1267,4** · reserva intocável **300** · saldo utilizável **967,4**. Regra de planejamento: custo estimado = nº de gerações × custo médio × **1,25** (margem de retrabalho). O custo real continua sendo o delta de saldo medido por `pl.py`.

## Prioridades (ordem de retorno visual e de jogabilidade)
Itens marcados **[prov]** hoje são primitivas/placeholders do motor ou recolor provisório, e nenhum deles pode ser declarado arte final.

| Prio | Pacote | Gerações | Custo base | Com margem 25 % | Depende de | O que corrige (inferioridade registrada contra Stardew) |
|---|---|---|---|---|---|---|
| P1 | **Ícones de itens** (≈ 20: 3 peixes, 4 pratos, ração, adubo, mel/melhorias, flor, ovo, nabo, ouro…) | 20 | 20,0 | 25,0 | nada (prompt de ícone aprovado no lote A) | inventário/mochila/catálogo ainda usam retângulos e texto **[prov]** |
| P1 | **Teo: personagem + 4 direções + retrato** (morador hoje é recolor da protagonista **[prov]**) | 2 + 4 + 2 retratos | ≈ 10,5 | 13,0 | identidade visual do Teo aprovada pelo Yan | morador sem identidade própria |
| P1 | **Duelo da pesca: barra, zona, peixe, boia, "!"** | 6 | 6,0 | 7,5 | nada | pesca desenhada com primitivas **[prov]** |
| P2 | **2ª cultura (couve/tomate): 4 estágios + semente + ícone** | 6 | 6,0 | 7,5 | decisão de dados (já na sim) | agricultura com uma só planta |
| P2 | **Galinha andando/bicando (4 dir) + pinto** | 10 | 10,2 | 12,8 | galinha base aprovada | animais sem animação de manejo |
| P2 | **Interior: 6 móveis (cama, mesa, fogão, estante, tapete, janela com luz)** | 6 | 6,0 | 7,5 | piso/paredes do interior aprovados | interior vazio frente ao Stardew |
| P2 | **UI: painéis do Diário, botões, abas, caixa de diálogo, moldura de retrato** | 8 | 8,0 | 10,0 | — | menus ainda com painel único reaproveitado |
| P3 | **Celeiro + oficina (construções do plano de expansão)** | 4 | 4,0 | 5,0 | decisão de design de expansão | expansão da propriedade sem arte própria |
| P3 | **Vegetação sazonal (3 árvores × 4 estações, arbustos, flores)** | 24 | 24,0 | 30,0 | arte-base de árvore aprovada | variação sazonal só por tinta no motor |
| P3 | **Aparência do personagem: 3 cabelos × 2 corpos + 4 camisas (camadas)** | 10 + 8 anim | ≈ 19 | 23,8 | decisão sobre camadas vs recolor | criação de personagem com variação limitada **[prov]** |

## Totais
- **Pacotes P1 (executar primeiro, depois de aceite):** 36,5 base → **≈ 45,5 créditos** com margem.
- **P1 + P2:** 76,7 base → **≈ 96 créditos**.
- **P1 + P2 + P3 (lote B completo):** ≈ 125 base → **≈ 156 créditos**, deixando saldo ≥ 1100 e a reserva de 300 intacta.
- Sugestão de teto para o aceite: **100 créditos (P1+P2)**, com checkpoint de revisão visual após cada pacote.

## Dependências e riscos
1. Nada é gerado sem **aceite explícito do Yan** (teto e escopo) e sem prompt aprovado por pacote; `pl.py` mantém a trava.
2. Fluxo obrigatório do lote A: **1 amostra por pacote → validar em cena Godot (captura real, escala 16 px, paleta) → só então multiplicar**.
3. Teo e aparência dependem de decisão de identidade (idade, roupa, cabelo) antes de gastar.
4. Cada asset entra apenas com linha no `MANIFEST.json` (job, sha256, custo, status).
5. Nenhuma referência do Stardew é copiada: referências guiam proporção/legibilidade, não pixels.
6. Programação **não bloqueia** pelo lote: todos os pontos têm estado provisório honesto no jogo e sobem de nível quando a arte chegar.

## Resultado real do piloto (09/12/2026, autorização do Yan: teto 25)
| Família | Gasto real | Resultado |
|---|---|---|
| Galinheiro | 3,0 (c1, c2 rejeitados; c3 aprovado) | pixflux + side + COLOR_REF = fachada frontal coerente; **aprovado em cena** |
| Vegetação | 1,0 | `pinheiro_a` na floresta mista; **aprovado em cena** (pendência: mais variedade) |
| Teo | 5,0 (personagem 2,0 + caminhada 3 dir ≈ 1,0 cada) | **aprovado em cena com ressalva** (cabelo como o da protagonista; sem retrato) |
| Interface | 1,0 | ícone 16×16 ilegível (10×6 após recorte): **família interrompida** |
| **Total** | **10,0** | saldo 1257,4; reserva 300 intacta; 15 créditos do teto NÃO usados |
Custo real por chamada confirma a tabela: imagem 1,0; personagem 2,0; animação ≈ 1,0 por direção.
Próximos passos com novo aceite: ícones em 32×32 (testar 1 amostra), retrato do Teo, 2ª cultura, interior (móveis), animações de galinha.

## Rodada 2 do lote B (09/12/2026) — resultado real (autorização do Yan: usar os 15 créditos restantes por prioridade, sem gastar automaticamente)
| Família | Gasto | Resultado |
|---|---|---|
| Teo v2 (cabelo/gorro) | 5,0 (personagem 2,0 + caminhada 3,0) | **aprovado** em cena; v1 (5,0) substituído |
| Retrato do Teo | 1,0 | **aprovado** (pixflux 64×64 + paleta do personagem) |
| Tomate (4 estágios) | 6,0 (4 + 2 regerações) | **aprovado com ressalva**: estágio 1 rejeitado 2× e dispensado |
| Ícone 32×32 (amostra) | 1,0 | **legível**; não expandido |
| **Total rodada 2** | **13,0** | lote B: **23,0 / 25**; saldo 1244,4; 2,0 não usados |
Lição de custo: regerar o personagem inteiro (5,0) foi caro; vale julgar cabelo/gorro na amostra do personagem (2,0) **antes** de gerar a caminhada.
