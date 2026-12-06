# PF38: cena completa em execução local

`headless-final.log` e `pf38_husbandry_scene.json` registram **31 verificações, zero falhas, zero imagens** no modelo final com alimentação limitada pelo tempo. `execution-final.json` conserva comando, duração e hashes das sete fontes centrais. A preparação reaproveita o percurso PF37 com recursos iniciais reais, 23 verificações e nenhuma captura duplicada. O marcador do roteiro não substitui o gate renderizado de CI.

A galinha é comprada pela campanha. O sono inicial percorre uma rota LOD varrida pelos colisores da cena; depois a IA observada caminha até a ração, foge de uma ameaça real do herói, retoma a alimentação, espera a porta fechada e entra pelo vão quando aberta. O teste salva no abrigo, recarrega, dorme e verifica acesso matinal por LOD. Posições do herói/câmera são dirigidas; posições e destinos da ave não são impostos. O relógio avança por física a 60 Hz ou por minutos efetivos de sono/LOD, em 1×.

`threat-timeout-*` preserva um **erro no limite do roteiro**, não uma regressão do jogo: 15 minutos não bastavam para voltar à velocidade normal depois de uma fuga mais rápida. As amostras mostram progresso contínuo. Com 30 minutos disponíveis, o mesmo cenário retorna ao cocho em 16,4 minutos, sem mudança de produção para esse contraste. Não apresentar esse ensaio como negativo causal do algoritmo.

O manifesto contém hashes dos arquivos copiados literalmente. Caminhos absolutos nos logs indicam a sessão original. Tempos de CPU pertencem ao ambiente Linux local; não constituem FPS ou medição no Galaxy S23. Capturas renderizadas e a auditoria visual ficam nas pastas de CI quando disponíveis.
