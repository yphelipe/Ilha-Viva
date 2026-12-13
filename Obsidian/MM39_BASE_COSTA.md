# MM39 | Acesso à costa antes da expansão

**Base MM38 em `44ad9f8` e conferência na MM39A em `61431cd` · 13/12/2026 · Godot 4.6.3**

O guia alcança **4.044 células exteriores** a partir de (7, 9). Das 7.168 células do mapa de 128 × 56, outras 2.324 são água, 788 estão bloqueadas em terra e 12 estão livres mas fora da busca. O guia exclui sete soleiras para evitar mudanças de cena. A busca física por passos de um pixel confirmou que as outras cinco ficam isoladas no início, com 84 posições de apoio em cada uma. Duas são ilhotas, em (101, 32) e (100, 33), cercadas de água nos quatro lados. As outras três abrem com a coleta de um objeto vizinho.

| Local | Ação com a mão | Distância pelo guia após coleta |
| --- | --- | ---: |
| (125, 15) | Recolher a pedra em (126, 15) | 136 |
| (28, 17) | Recolher a pedra em (29, 17) | 55 |
| (103, 29) | Colher a babosa em (104, 29) | 118 |

O [diagnóstico local](../tools/ilhas_guia_mm39.gd) prepara o personagem em uma célula que o guia alcança, usa a ação de coleta e recalcula a rota. Na babosa, também testa entrada e saída a pé. Após a coleta no dia 1, o acesso continua livre no dia 7. Na virada tardia para o dia 8 a planta volta e o personagem acorda em casa, com apoio livre. A nova coleta reabre a rota de 118 passos. A medição das cinco áreas usa obstáculos fixos. O ensaio de movimento e a coleta usam as regras do jogo.

## Rotas a partir da fazenda

| Destino | Célula | Passos do guia | Passos na simulação |
| --- | --- | ---: | ---: |
| Pomar do Sul | (19, 41) | 50 | 50 |
| Foz no guia | (20, 52) | 62 | 62 |
| Foz do rio no Diário | (20, 53) | 63 | 63 |
| Rancho da Foz | (44, 45) | 73 | 73 |
| Margem próxima ao Rancho | (37, 51) | 72 | 72 |
| Margem abaixo do Pomar | (24, 53) | 61 | 61 |

## Duas entradas possíveis

**Rancho, (37, 51).** A margem fica a 13 passos do Rancho. Há três células livres lado a lado, de x = 36 a 38. Propor uma passagem alta de uso permanente, que mantenha a circulação durante a chuva. A coluna 37 ainda tem quatro células de água até a borda atual, de y = 52 a 55. Preservar a acácia em (33, 51) e o banco em (41, 47).

**Pomar, (24, 53).** São 17 passos do Pomar e quatro da medição da Foz. O caminho termina em (24, 52). Abaixo da margem há duas células de água, em (24, 54) e (24, 55). O atalho pode alagar se o guia indicar o desvio antes da bifurcação. A samambaia em (25, 53) permite passagem. Manter o junco em (23, 53), a mangueira em (27, 51), a placa em (20, 51) e a água em (20, 54), alvo do regador apontado para baixo.

As duas margens distam 17 passos pelo exterior existente. A última linha do mapa é água. Cada acesso exige construir uma travessia ou redesenhar a margem, preservar a drenagem e verificar o habitat aquático. As medições terminam em terra firme. Nenhuma passagem nova foi aberta.

## Como repetir

Na raiz do repositório, com o projeto já importado, executar o [ensaio](../tools/base_costa_mm39.gd).

```bash
godot --headless --path godot -s "$PWD/tools/base_costa_mm39.gd"
godot --headless --path godot -s "$PWD/tools/ilhas_guia_mm39.gd"
```

O ensaio começa no dia 1, às 6h, com sol, no modo História e dificuldade Clássico, pulando a introdução. A contagem usa a busca ortogonal do [guia](../godot/scripts/sim/guia_mundo.gd), que ignora atores temporários e trata a célula inteira dos troncos como obstáculo. O movimento pode passar nas bordas de alguns troncos.

Em cada uma das seis rotas, uma carreira nova segue as indicações do guia com atores ativos. A simulação chama `tick_mundo` e `mover` oito vezes por passo, a 1/32 de segundo por chamada. Confere a célula e a posição dos pés a cada passo. O resultado foi `BASE_COSTA_FIM falhas=0` em duas execuções. As distâncias entre destinos foram calculadas pelo guia. Chuva, feira, toque no Android, oclusão e travessias futuras exigem ensaios próprios.
