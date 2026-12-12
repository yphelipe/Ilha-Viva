# MM23 | Auditoria e fila de produção artística

Inspeção local em 12/12/2026. Nesta etapa, zero chamadas pagas, zero novos originais, nenhuma alteração no ledger, manifesto ou runtime. Foram medidos todos os quadros dos dois protagonistas e inspecionadas visualmente amostras dos giros, movimentos, plantas, objetos e fauna. Faltam revisão visual integral, captura das candidatas no jogo, S23, auditoria de Jarbas e aceite de Yan.

## Reprodução offline

Na raiz, com as dependências Python de arte do projeto, executar

```sh
python tools/test_arte_mm23.py
python tools/arte_mm23.py
python tools/arte_mm23.py --painel > /tmp/rigs-mm23.html
python tools/arte_mm23.py --tomate godot/art/sprites/cultura_tomate_3.png
python tools/arte_mm23.py --tomate godot/art/sprites/cultura_tomate_2.png
```

O HTML aponta para arquivos locais e abre em tamanho nativo. A ampliação opcional serve para inspeção. As duas últimas chamadas são controles negativos e devem terminar com código 1. Para analisar um original novo, passar seu caminho a `--tomate`. Código 0 significa ausência desses alertas geométricos e de cor. Ainda é necessário conferir procedência, paleta, contorno, âncora real, flores, frutos e cena. O script recusa imagens vazias e canvas acima de 128 px.

Passaram quatro testes locais e os scripts `check_escala`, `check_personagens`, `catalogo_animacoes`, `check_culturas_ativas`, `check_art` e `check_implantacao` em tools. Estágios candidatos continuam pendentes mesmo com os testes verdes.

## Ordem de trabalho

Antes de produzir, seguir [o adendo](MM23_MCP_PRODUCAO_AUTORIZADA.md) e [o método](METODO_GERACAO_PIXELLAB.md). Conferir saldo real, jobs e acervo, escopo e margem por categoria e reserva de 300. Usar apenas referências permitidas e paletas liberadas. Uma amostra original PixelLab por vez pelo fluxo com trava e registro de `pl.paid`, custo conhecido, job registrado e reconciliação antes do próximo. Parar a família se faltar alguma condição. Preservar as restrições de interiores. Medidas abaixo em pixels úteis com alfa > 25. Metas propostas para triagem não alteram as réguas do projeto.

### 1. Tomate adulto colhido

H2 culturas, teto histórico 20, reconfirmar. Descrição para uma amostra original em vista frontal 3/4 ortogonal, sem usar o estágio em revisão como imagem de entrada

> Single mature tomato plant immediately after picking, upright branching stems, full irregular green leaf canopy with open gaps, bare fruit stems, short central stem touching ground at bottom center. Native 19 by 20 pixel silhouette. No fruit of any color, no flowers, no planter, no soil patch, no trellis, no text.

O estágio 0 mede 8×10. O jovem 2 mede 13×18, sobreposição de 0,477 com o adulto e deslocamento de base de +2 px. O maduro 3 mede 19×20 e tem 38 pixels quentes na copa. Ambos falham como pós-colheita. A triagem compara interseção sobre união das máscaras alinhadas pelo centro inferior do recorte. Metas de 17–20×18–22, sobreposição ≥0,65 e deslocamento médio da última linha ≤1 px. O alerta de cor ignora cinco linhas inferiores para evitar o solo. Pode confundir caule quente com fruto ou deixar passar fruto verde ou baixo.

Comparar antes/depois e retorno à maturidade lado a lado em terreno seco e molhado, ao lado de personagem e fileira vizinha. Exigir chão estável, copa adulta sem fruto e leitura de colheita indisponível. Manter rebrota inativa até a aprovação e os testes da mecânica.

### 2. Identidade masculina e ferramentas

O painel reúne 256 quadros masculinos e 260 femininos. Cada rig possui oito poses paradas, caminhada nas quatro direções com oito ou nove quadros e seis ações de nove quadros em quatro direções. Borda preta medida em 0% nos dois. No giro, chapéu, jardineira azul e camisa verde aproximam os protagonistas. A ausência de trança distingue melhor as costas que a expressão frontal. Conferir rosto e cabelo sob a aba e leitura das mãos, preservando os originais.

Revisar início, contato e retorno das seis ações do painel. A última linha opaca nas poses paradas é y=29. Na caminhada masculina sul varia entre 33 e 34. Na foice masculina leste varia de 32 a 34 e na rega feminina oeste de 33 a 35. O implemento também pode alcançar essa linha. Conferir separadamente pés, sombra e pivô sobre o mesmo tile, sem inferir flutuação só pela caixa total. Manter corpo adulto 12–22×26–30, escala nativa.

Não repetir criação do zero com borda preta. H2 personagens tinha 8,8 livres, insuficientes para estado de custo observado 10. Verificar se há correção gratuita no próprio serviço ou escopo e limite válidos para acabamento H4 antes de qualquer chamada.

### 3. Interface e aloé

Testar em slot de 32×32 com área útil de 28×28 e quantidade no canto. Avaliar em inventário e loja, com fundos claro, escuro e seleção. H2 objetos_ui apenas após preflight. Conferir antes de gastar a amostra `icone32_semente_nabo__H1_icone32_semente_nabo.png` de 22×23, pacote rosa amarrado com nabo branco. Não ativar pelo nome nem repetir pacote parecido com pergaminho ou folhas que excedem o slot. Para queijo fresco, propor peça branca úmida e arredondada com corte visível, sem furos ou casca dura. Conferir distinção do queijo comum.

O ícone de aloé de 15×23 perde contraste no fundo escuro. A roseta `aloe_f2` de 26×25 carece de cortes legíveis. Testar folhas externas cortadas com pontas claras, miolo preservado, mesma base da planta íntegra e recuperação visível.

### 4. Fauna e marco ambiental

Manter `lemure_f1` 29×29 e `lemure_f2` 24×27 rejeitados. A tentativa p20 de 13×14 perdeu legibilidade e teve borda preta de 62%. Suspender novas chamadas até demonstrar método com paleta controlada e régua própria. Proposta para lêmure-de-cauda-anelada diurno na savana seca da mata, com apoio das patas em um tile de 16 px, corpo horizontal de 12–16×8–12 e cauda anelada medida à parte. Testar repouso, observação e marcha em quatro direções, distância do jogador, obstáculos e retorno ao habitat. A cauda não deve aumentar a colisão.

O baobá atual de 44×56 supera a acácia de 43×50 por apenas 6 px em altura. Propor uma amostra de marco de 48–56×72–80 dentro da régua de árvore, com tronco volumoso, copa recortada e raízes legíveis na savana. Conferir escopo de vegetação antes de produzir. Testar pegada do tronco, sombra, passagem à frente e atrás, distância mínima de cinco células entre baobás e visibilidade da bifurcação da trilha. Preservar a floresta densa ao norte e a abertura da savana.


## MM27 · [Voltas da ilha](MM27_VOLTAS.md)

Nenhum ativo novo. Preservar lote e método do tomate colhido. Gelo precisa de textura PixelLab própria, sem filtros substitutos.

## MM28 · [Produção e galeria](MM28_CADERNO.md)

Seis gerações liquidadas. Revisar gelo, trilha, baobá, queijo e Bento antes de nova despesa nas famílias. Tomate com fruto arquivado. Não usar esse original como referência. H2 personagens dispõe de 7,8. Preservar os limites individuais e a reserva de 300.
