# MM15 | Handoff de produção PixelLab da residência do Teo

> **Registro histórico, não é tarefa vigente.** Em 09/12/2026 Yan escolheu áreas internas separadas para construções fechadas. A engenharia aqui descrita é preservada, mas não deve ser multiplicada como padrão. Seguir [MM15_DECISAO_INTERIORES_SEPARADOS.md](MM15_DECISAO_INTERIORES_SEPARADOS.md) para as próximas alterações.

Base técnica integrada: 8ab018c. Ler MM15_CONTINUIDADE_ESPACIAL.md e data/pilotos/teo_continuo.json. A fachada atual casa_teo_v2 e o interior_teo_f1 foram inspecionados. O interior legado (176×144) tem móveis fundidos ao piso; não reutilizar como textura única ou redimensionar. A fachada é candidata, não aprovada. Preservar ambas as origens.

## Geometria da família (não arte)
Envelope nativo 112×112, origem de mundo (928,80), porta local tile (2,6), largura 16 px; corredor público e lagoa preservados. Base dos quatro móveis em px locais: fogão (32,32), cesto (72,32), cama (88,64), mesa (32,80). Pegadas respectivamente 2×1, 1×1, 1×3, 2×2 tiles; medir dimensões opacas, apoio e altura separadamente. Os retângulos do teste do renderer são controles geométricos, não especificações de altura da arte final. Preservar corredor e margem dos pés (10×6 px). Paredes e porta com recortes transparentes e abertura real. Piso sem móveis, recortes de parede/soleira, cobertura e fachada fechada devem pertencer ao mesmo volume 3/4 frontal. Não copiar Stardew.

## Sequência de execução e orçamento
Restam 7 créditos de arquitetura do lote F. Proposta máxima, condicionada ao ledger atualizado e aos custos observados: 1 amostra de piso; 1 fonte de paredes/soleira (recortes rastreáveis, sem criar pixels); 4 móveis individuais; 1 fachada/cobertura compatível. Não assumir que 7 gerações bastam; parar a família se a primeira amostra falhar ou houver incompatibilidade. Não realocar outros tetos, não usar gerador desconhecido, não multiplicar por tentativa cega. Se uma fonte gerar múltiplas peças válidas, registrar derivação, regiões e hashes no manifesto. Nenhuma chamada paga nesta tarefa Jarbas. Saldo registrado 1082,4; reserva 300.

## Aceitação
1. Preparar gabarito geométrico apenas para referência de geração; nenhum desenho manual vira arte final.
2. Gerar amostra PixelLab de piso, paredes e depois peças independentes usando método documentado e paleta autorizada. Comparar em 1:1 com protagonista e exterior; recusar se perspectiva/altura/volume não bater.
3. Registrar cada PNG em MANIFEST e ledger; compor arte_continua com IDs, offsets, bases e tamanhos medidos. Gate offline verifica estrutura, origem e pegada; não substitui inspeção.
4. Medir fachada/abertura e sombra; garantir que a vista fechada e aberta representem a MESMA residência. Não ampliar sprite ou esconder incompatibilidade com zoom.
5. Migrar layout via gerador determinístico, conservar leituras e rotinas, usar revisão de planta 1 e migração v9→v10. Não alterar outra sala nesta fatia.
6. Câmera e jogador contínuos, oclusão das peças, chuva/luz coerentes, vizinhança visível, sem salto, save e reload, Android. Capturas da caminhada real e comparação com referência; aceite final do Yan. Sem arte provisória no mapa.
