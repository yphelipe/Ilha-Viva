# MM15-I | Continuidade espacial: contrato de portais e auditoria MM14

Base 3dcd7b7, CI Claude 48326785637 success (testes e APK); sem S23 e sem aceite artístico. Inspeção das três pranchas antes/depois, povoado, sequência de Bento e sequência do zebu em Obsidian/evidencias/mm14. Avanço de diversidade e leitura real, mas não sustenta superioridade gráfica sobre Stardew. Discos de terra assados, ravenala com copa radial, baobá de tronco fino (representações botânicas insuficientes), pouca estratificação de vegetação, bordas rígidas, piso de praça repetitivo, caminhos largos, oficina frontal com pouco volume, interiores sobre fundo escuro. Sequências demonstram posições diferentes de Bento e zebus, não inspeção de todos os quadros em vídeo. Manter tudo candidato. Não multiplicar famílias problemáticas.

## Diagnóstico dimensional (tiles nativos de 16 px)

As pegadas bloqueadas atuais incluem altura projetada das fachadas; NÃO são plantas físicas. Mesmo o envelope generoso incluindo a soleira não contém os interiores.

| Sala | Envelope de colisão + porta | Interior |
| --- | --- | --- |
| Casa | 8×6 | 16×12 |
| Mercearia | 8×7 | 16×12 |
| Teo | 7×7 | 11×9 |
| Oficina | 8×7 | 15×10 |

WorldView.mostrar_local oculta exterior, troca limites da câmera e carrega sala na origem. FarmSim muda loc/pos. Remover o fundo preto não resolve: colaria o interior sobre outros lotes. Não usar reescala ou fade como prova de continuidade.

## Entrega candidata 2ddf844

- Layout.portal_sala deriva edifício/portas dos gatilhos existentes, valida soleiras e retorno/entrada livres, mede translação em pixels 1:1, desalinhamento, largura e projeção do envelope. FarmSim usa o contrato em entrada/saída. Retorno da casa explicitado no gerador (7,9), sem mudar comportamento legado, interação ou save v9.
- portal_tests: transformação inversa, escala, entradas e retornos por movimento, eventos únicos, fixture geométrica 1:1 positiva e rejeições. Novo teste na CI. Renderer contínuo ainda NÃO ativado; nenhuma sala tem geometria compatível.
- Reintegração dos testes agrícolas MM14-A já verdes em 48317484478 e gates de proteção de rotas/expansão MM14-Q, em cima do layout corrigido pelo Claude. Base dos arquivos comparada por SHA antes de copiar. Não sobrescrever novas artes, posições ou ledger. Validação conjunta pendente.

## Próxima fatia

Pilotar a residência de Teo (menor, porta única; decisão técnica, não aceite de arte). Projetar exterior e interior na mesma grade 16 px, medindo cobertura, paredes e soleira reais. Preservar exterior se planta nativa funcional couber; caso contrário reprojetar edifício e lote juntos. Sem reescalar sprites. Projetar componentes PixelLab com cobertura removível, parede frontal e porta, piso e móveis com âncoras; validar procedência e orçamento antes de pagar. Após prova geométrica, renderizar interior no mundo, exterior visível, câmera contínua, movimento na soleira, oclusão por base, colisões corretas e circulação simultânea de jogador/NPC. Testar save/reload, luz/clima, desempenho e Android antes de replicar; mercearia precisa planta própria. Não declarar continuidade pronta pelo contrato ou CI.

## Orçamento
Ledger 1082,4, F 91/120: arquitetura 15/22, vegetação/terreno 16/25, personagens 25/28, culturas 16/20, fauna 9/15, objetos/UI 10/10. Restam 29 créditos F, não fungíveis. Reserva de 300. Zero gasto nesta intervenção; sem autorização extra. Galinha/lêmure seguem bloqueados por escala. Não reduzir ou ampliar sprites para passar gate.
