# Revisão visual em cena | Ilha Viva

## Procedimento permanente

1. Escolher no catálogo referências da mesma função e registrar números, origem e limitações. Separar estudo de material, planta e cena jogável. Quando houver dúvida técnica ou falha recorrente, consultar fonte primária, registrar a descoberta e testar a hipótese na engine. Preservar arte original PixelLab e universo fictício.
2. Antes de gerar variantes, comparar a cena atual com a referência. Identificar o que preservar, o que falha e uma mudança verificável. Isolar os materiais na medição. Excluir personagens, UI e itens soltos da classe de fachadas e separar amostras por estação e luz. Auditar a lista de arquivos e as máscaras. Croma agregado serve para triagem.
3. Comparar antes e depois com mesma coordenada de câmera, zoom, resolução, hora, clima, estação e posição do avatar. Fazer uma captura de conjunto com telhado inteiro e outra no zoom de partida com interface. Conferir em 1× e 2×, avaliando valores de luz e sombra, silhueta, cores de acento e leitura das portas.
4. Percorrer rua, quintal, entrada e interior nos dois sentidos com toque e analógico. Verificar pés, oclusão, alvo de interação e devolução de controle. Repetir com morador presente. Separar suspeita visual de colisão reproduzida. Corrigir a causa e repetir nas mesmas condições. Preservar regressão executável quando possível.
5. Atualizar o checkpoint e STATUS por lote. Registrar data, revisão, arquivos, referências, capturas, resultado, teste, plataforma, custo e próximo passo. Diferenciar arte candidata, integrada, testada e aprovada. Comunicar à produção achados reproduzíveis e fontes. Não repetir etapas já demonstradas sem mudança relevante.

## Revisão inicial | 16/12/2026 | Lote 21 em andamento

| Evidência | Leitura e ação |
|---|---|
| Ref. 83 e grade3.png | O beiral separa planos e a janela contrasta com a madeira. Preservar as três silhuetas distintas, o toldo listrado da Lúcia, as estacas do Teo e o anexo do Bento. Conferir a escada do Teo contra o ponto de acesso. |
| lucia_antes.png e lucia_depois.png | O frontão e as frutas dão identidade ao comércio. A câmera se deslocou lateralmente e corta o topo. Os sacos se sobrepõem à porta na vista nova. Reposicionar os itens de exposição para liberar a soleira, verificar entrada e repetir o par. Nenhuma colisão confirmada pela imagem. |
| Ref. 05 e prancha interiores_salas | A referência diferencia usos por áreas de cor, luz e móveis. A prancha reúne salas e módulos isolados. Comparar as três salas mobiliadas em jogo antes de julgar o resultado. |
| Ref. 77 e praça | Estudar as bordas irregulares de solo e relva. Rever trechos retos de calçamento que terminam abruptamente, preservando leitura da rota. |
| Prancha fachadas_construcoes | Há figuras humanas, poço e objetos no conjunto. Conferir a classificação antes de usar a razão de croma 0,44 para orientar mudanças. |

## Fontes consultadas e aplicação proposta

- [Eric Barone em entrevista à PC Gamer](https://store.steampowered.com/news/posts/?appgroupname=Stardew+Valley&appids=413150&enddate=1461785882&feed=pcgamer) relata revisões sucessivas. Aqui, comparar o resultado em jogo e preservar acertos entre revisões.
- [Pixel Joint, Cure](https://pixeljoint.com/forum/forum_posts.asp?TID=11299) fundamenta o estudo de contraste de luminosidade e variação de matiz nas sombras e luzes.
- [Godot, múltiplas resoluções](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) orienta avaliar escala inteira para evitar pixels de larguras desiguais. Testar antes de mudar a configuração móvel.
- [Godot, CanvasItem](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html) descreve ordenação Y. Conferir origem e profundidade na base quando aplicável, inclusive no desenho personalizado.
