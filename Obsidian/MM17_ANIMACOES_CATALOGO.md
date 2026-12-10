# MM17 | Animações por dados e estudo de dimensões do Stardew Android

## Fonte reaberta
A cópia disponível em /mnt/data na retomada tem 332.251.136 bytes, está truncada no banco de música (music.xwb); diretório central ZIP ausente. Recuperados integralmente os dois APKs iniciais e 273.483.761 bytes do conteúdo, usando cabeçalhos locais/deflate. Antes do arquivo musical truncado foram localizados os 3.550 XNB; contagens visuais abaixo obtidas desses registros, não do arquivo musical. Não foi instalado nem executado Stardew, não foram copiados sprites ou código. As métricas anteriores de tamanho completo não são independentemente confirmáveis nesta cópia.

Dimensões lógicas dos XNB móveis, separando o tamanho físico empacotado:
- Characters: 215 texturas; 167 com largura 64; 191 com ambas dimensões múltiplas de 16.
- Animals: 43 texturas, todas múltiplas de 16, 42 com largura 64 ou 128.
- Portraits: 101/101 texturas múltiplas de 64.
- Buildings: 47/47 texturas múltiplas de 16.
- TileSheets: 40/41 texturas múltiplas de 16.

Essas contagens sustentam organização de folhas/quadros por família e grade; não demonstram FPS, ordem, número de quadros, pivôs, código de animação ou o tamanho de cada personagem. A solução abaixo é própria e deriva exclusivamente do nosso manifesto PixelLab.

## Defeitos no Ilha Viva (b750419)
- Bento tem seis frames de caminhada south_01..06. O renderer procurava south_00, contava zero e usava repouso enquanto ele andava ao sul. Corrigido com listas explícitas.
- NPCs consultavam ResourceLoader.exists repetidamente a cada frame; agora índice carregado uma vez. Sem promessa de ganho percentual antes de perf em dispositivo.
- Bloqueio de input fixo 0,57s e animações de 9 quadros/14 FPS (~0,643s) divergiam. Agora a mesma duração, calculada do clip, controla ambos.
- Mantidos os espelhamentos vigentes de Teo, Bento e Lúcia, cadência de 10 FPS na caminhada humana e 14 FPS nas ferramentas. Zebu continua animado pela distância, oito quadros por direção. Sem deslocar pivôs, recolorir, cortar ou esticar PNGs.

## Entrega
Catálogo gerado de ativos não rejeitados do manifesto (schema 1, 5 atores, 391 arquivos: zebu_f1 36, bento 25, fazendeira_b 260, lucia 38, teo 32). `python tools/catalogo_animacoes.py --gerar` regenera após nova produção; CI verifica paridade e integridade sem escrever. Renderer consulta o mesmo catálogo para jogador/NPCs/zebu. Testes selecionam texturas reais, confirmam Bento, espelhamento, seis ações × quatro direções, repouso, ciclo e zebu. Gate do APK exige o JSON exportado. Nenhum gasto, alteração de arte, ledger, save ou mecânica de economia. Não implica aceite artístico. CI candidata e validação Android pendentes.
