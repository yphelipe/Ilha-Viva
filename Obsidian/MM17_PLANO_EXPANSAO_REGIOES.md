# MM17-H1 | Plano de expansão do povoado por regiões (PLANO, não entrega)

Base: `godot/data/farm_layout.json` (mapa 80×38, 474 objetos, commit e5a7ae4). Tudo abaixo é **planejamento**: nenhuma região nova foi construída
nesta rodada, nenhuma arte nova de arquitetura foi gerada e nada é aprovado (Yan aprova arte; Jarbas audita). As células citadas foram lidas
do layout real, não estimadas.

## 1. Diagnóstico do mapa atual (por que expandir por regiões e não por aglomeração)
| Região | Retângulo (x0–x1, y0–y1) | Conteúdo real hoje | Leitura |
|---|---|---|---|
| R1 Fazenda | 0–36, 9–21 | casa (4,7), canteiros 60 (+roça leste 2 degraus), lagoa (27–36, 11–16), pomar, galinheiro, celeiro | densa, bem resolvida |
| R2 Povoado | 40–78, 8–22 | cabana do Teo (43,8), mercearia (44,16), oficina (64,17), praça irregular (54–62, 17–19), pátio de serviço (72–76, 13–20) | 4 construções, espaçadas; praça orgânica desde 6b07b6d |
| R3 Terras do Sul | 0–40, 22–38 | 3 lotes (`sul_a` 3–11, `sul_b` 13–21, `sul_c` 29–37; y 26–33), trilha central x≈24–26, pedras (picareta) y=24, tocos (machado) | **só recursos e lotes vazios**; é a região de crescimento da propriedade |
| R4 Costa sudeste | 44–79, 30–37 | mar/estuário (227 células de água no retângulo), sem construção | vazia: pesca, cais |
| R5 Nascente nordeste | 62–72, 1–9 | rio estreito (37 células de água) sem uso | vazia: moinho/mata ciliar |
| R6 Norte alto | 0–60, 0–8 | grama + 3 bolsas de terra (caminhos de gado) | vazia: pasto de zebus |

Densidade: 0 construções em R3–R6 contra 3 em R2 (cabana, mercearia, oficina). Qualquer lote novo ao lado da praça aumentaria a aglomeração que o Yan
reprovou; por isso a expansão obedece às regras da seção 2.

## 2. Regras de implantação (valem para qualquer região nova)
1. **Uma construção por bolsão de 12×12 tiles** (≥ 6 tiles de espaço livre entre pegadas), exceto cercados/anexos do mesmo lote.
2. **Cada região tem 4 elementos antes de receber o segundo prédio**: estrada/trilha de ligação (não reta, com 1 desvio), marco legível a ≥ 8 tiles,
   conjunto de flora do habitat (sem fileira regular > 4 árvores iguais) e fauna residente compatível com o habitat.
3. **Nunca gramado uniforme**: toda região usa pelo menos 2 superfícies (terra batida, cascalho, areia, lama de beira d'água) com borda irregular, como feito
   na praça (`make_layout.py`, elipse gasta RNG 5521).
4. **Cada prédio**: arquitetura, cômodos e mobiliário próprios (planta validada por `tools/check_plantas_funcionais.py`), acesso pelo portal único (check_acessos_edificios), sombra e base
   integradas ao terreno. Sem prédio sem função de jogo.
5. **Reservas gravadas no layout** (`lotes`/`expansoes`) e testadas por `check_implantacao`: nenhum objeto decorativo dentro de reserva.
6. **Mapa só cresce para baixo/direita** (coordenadas existentes não mudam; saves preservados), como na migração 26→38 linhas.
7. **Arte**: só PixelLab rastreável, dentro dos tetos por categoria e da reserva de 300; fachadas só pelo método aceito em MM17 (piloto modular),
   `interior_casa_d` como entrada paga só com autorização específica; sem recorte/escala/recoloração de arte gerada.

## 3. Ordem proposta (cada fase só começa com a anterior jogável e testada)
| Fase | Região | Entrega jogável | Pré-requisito de arte | Estado |
|---|---|---|---|---|
| E1 | R3 Terras do Sul | lotes `sul_a/b/c` com função (galpão de ferramentas, curral, horta de lote), trilha ramificada, mais tocos/pedras/capim já funcionais | reaproveita celeiro/galinheiro e o estado de obra existente; 0 arte nova obrigatória | **parcial**: recursos prontos (e5a7ae4), lotes ainda vazios |
| E2 | R6 Norte alto | pasto de zebus com cerca e bebedouro; rota de gado; habitat de lêmure/ave | fauna pequena (teto H1 fauna) | não iniciado |
| E3 | R4 Costa | cais e pesqueiro (pesca na lagoa já tem estoque finito — MM17-H1-C4; falta pesca marinha) | arquitetura do cais (1 peça) + peixe marinho | não iniciado |
| E4 | R5 Nascente | moinho/ponte pequena para beneficiamento de grão (ligação com Casa de Beneficiamento) | fachada própria (padrão casa_d só com autorização) | não iniciado |
| E5 | R2 Povoado | 2 casas novas para NPCs (Lúcia/Bento com casa própria) em bolsões distintos, não na praça | 2 fachadas distintas + interiores | bloqueado pela trava de interiores |

## 4. Verificações exigidas por fase
- `check_implantacao` / `check_mapa_estrutura` / `check_acessos_edificios` verdes com os novos prédios (inclui reservas).
- Teste headless de reserva (nenhum decor na reserva) + QA em cena real com `qa_captura.gd` antes/depois e movimento com colisão.
- `check_materiais_terreno`: novas superfícies com transição; perf display (xvfb) sem regressão; save/migração testados.
- Relatório com evidência visual e pendências; **sem** declarar paridade ou aprovação artística.

## 5. Limites honestos desta rodada
- Plano baseado em leitura do layout; não houve revisão visual de uma região nova (não existe).
- Contagens de "tiles por prédio" derivam do JSON atual e mudam com cada fase.
- Nenhuma região foi aprovada pelo Yan; nada validado em aparelho (S23).
