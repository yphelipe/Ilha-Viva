# Checklist de produção e revisão | critérios derivados das referências (M18, 03/12/2026)

Uso: **antes de gerar** (produção) e **antes de integrar** (revisão). Cada critério diz se há verificação automática (A) ou só revisão visual (V). Nenhum critério V pode ser declarado "aprovado" sem avaliação humana; A só vale se o teste existir e rodar no CI. Referências em `referencias/stardew_valley/` (régua mínima, sem cópia). Escala: herói 36 px, 20,6 px/m.

## Personagem
- [V] Teste de silhueta: a 1 m de distância (tela do S23), cabelo+roupa identificam o personagem sem rosto visível.
- [V] Olho com 4 funções: esclera, íris, brilho de 1 px, pálpebra/sobrancelha separada. Cabelo com 3 tons; contorno do cabelo no tom mais escuro do **próprio cabelo** (nunca preto puro).
- [A] Escala preservada: altura 36 px ±1 em todos os quadros (IV-20; `escala_tests`, `escala_ativos_tests`).
- [A] Pés na linha de base em todos os quadros; sem deslizamento (matriz de quadros da customização).
- [V] Retrato de diálogo ≥ 64 px com expressão neutra e uma emoção (ainda inexistente).

## Customização
- [A] Todo preset oferecido tem corpo próprio (`appearance_tests` PF-09); preset sem arte aparece desabilitado e rotulado.
- [A] Recolor altera só pixels mascarados; pixel escuro mascarado (razão de luminância < 0,40) e pixel não mascarado ficam intactos (`customizacao_matriz_tests`: 6 presets × 4 conjuntos × 2 corpos × quadros, mais 4 fixtures negativas).
- [A] Perfil salvo e recarregado idêntico (save/reload).
- [V] Prévia ≥ 144 px mostrando rosto e cabelo, trocas visíveis a olho nu entre presets.

## Construções e fachadas
- [V] Silhueta única por função (celeiro alto, galinheiro baixo, casa com chaminé); estados de construção mudam o **volume**, não só a cor.
- [V] Porta com soleira/degrau e sombra de contato; animação e som de porta (PF-04, aberto).
- [A] Perímetro fechado: nenhum raio livre entre fora e dentro exceto pelo vão da porta; porta alcançável (`qa_colisoes`, smoke N1–N4).
- [A] Nenhuma sobreposição de construções (testes de layout).

## Interiores
- [A] **Profundidade ≥ 2,5 alturas de herói** (≥ 90 px) para qualquer sala habitável (a casa inicial do SDV ≈ 2,5; a casa da Ilha = 2,9; povoado agora 2,9). Verificação por dados em `tools/qa_interior_criterios.py` (`prof_min_px = 90`, autoteste negativo incluso).
- [A] Piso alcançável a partir da porta (≥ 90% do piso, herói r = 2,5): `qa_interior_criterios.py --check`.
- [A] Cobertura de mobília 15–40% do piso; mais que isso = entulhado, menos = vazio.
- [A] Peças encostadas na parede (≤ 8 px) ou em fileira contínua com peça ancorada; no centro só mesa+cadeira, balcão, maca, banco, carroça, tapete. Cadeira a ≤ 14 px de uma mesa.
- [A] ≥ 6 tipos de peça em sala grande (≥ 8000 px²).
- [A] Corredor porta→estação livre; estações fora de qualquer peça (`interiores_povoado_tests`).
- [A] **Piso**: sem blocos escuros (< 2% dos pixels abaixo de 55% da mediana), desvio-padrão da luminância ≤ 22, contraste local ≤ 7, **luminância média ≥ 85** (`tools/qa_piso_ruido.py --check`).
- [V] Piso em tábuas longas; mobília destaca do piso por valor, não por contorno.

## Mobiliário e objetos
- [A] Escala pela régua (`escala_m15.py audit --strict`): nenhuma peça maior que o alvo da régua, nenhuma ampliada.
- [V] Contato com o chão: sombra de contato de 1 linha; objeto interativo com leitura clara (cama, fogão, bancada).

## Animais
- [V] Silhueta antes do detalhe; molde único com variações de cor (gato/cão com 4 cores no SDV).
- [A] Nenhum animal atravessa prédio: sonda de fauna (`--fauna-colisao`), lacre de portas por camada 4, N4 negativo.
- [A] Sem deslizamento: passo ancorado ao deslocamento (M05).
- [V/decisão] Córrego e animais (PF-08, aberto).

## Vegetação
- [V] Copa em aglomerados de folhas, 3–4 tons com **deslocamento de matiz** (luz amarelo-esverdeada → sombra azul-petróleo); contorno colorido, não preto.
- [V] Estágios de crescimento mudam silhueta (≥ 3 estágios), não só tamanho.
- [A] Colisão de tronco/arbusto na pegada real, testada (PF-01 N1).
- [V] Flores como pontos saturados sobre verde dessaturado; ≥ 3 variações por família.

## Interface
- [V] Moldura de 2 tons quente, miolo opaco ou ≥ 80% opaco; ícone grande e simples.
- [A] Contraste de texto do HUD ≥ 4,5:1 (`tools/qa_hud_contraste.py captura.png`; medido 12,5:1).
- [V] Alvos de toque ≥ 48 px no S23 (confirmar no aparelho; sem S23 = pendente).

## Terreno e composição
- [V] Clusters funcionais (horta+cerca+poço+caminho); trilhas ligando entradas; contraste de valor solo/objeto/prédio.
- [A] Sem sobreposição de colisores e sem buraco no perímetro do território (smoke).

## Processo (vale para todas as frentes)
1. Reproduzir o defeito com número ou captura antes de mexer.
2. Corrigir a **causa** (nada de fade/blur/tolerância para esconder).
3. Teste positivo **e** negativo (fixture que deve falhar).
4. Captura antes/depois, mesma câmera, na cena real.
5. Registro por ID (PF-xx) com estado; "aprovado" só com humano/aparelho.
6. Gasto PixelLab só pelo guard/ledger, medindo custo antes; reserva 300 intocada.

## Fila de prioridade derivada das referências (impacto percebido ÷ custo)
| # | Item | Referência | Custo | Estado |
|---|---|---|---|---|
| 1 | Salas rasas + piso ruidoso/escuro no povoado | interiores_casa, interiores_comercio_servico | 0 crédito | **feito (PF-13/14)** |
| 2 | Rosto/cabelo do protagonista (olho 4 funções, cabelo 3 tons) | personagens_npcs, personagem_roupas_chapeus | gate 1 (60/80 cr. restantes) | aberto, precisa de aprovação do uso de crédito por frente |
| 3 | 4 corpos sem arte própria (M1, M3, F1, F3) | personagem_roupas_chapeus | gate 2 | aberto |
| 4 | Moldura quente e tamanho do texto do HUD (contraste já passa: 12,5:1) | ui_hud_menus | 0 crédito (código) | aberto |
| 5 | Sombra de copa com matiz deslocado; árvore destoante | arvores_vegetacao | gate 2/3 | aberto |
| 6 | Silhueta da fauna (molde + 4 cores) | animais_e_pets | gate 2 | aberto |
| 7 | Porta animada + som | construcoes_* | 0 crédito (código/áudio) | aberto (PF-04) |
| 8 | Profundidade mínima das salas no CI | — | 0 | feito |
