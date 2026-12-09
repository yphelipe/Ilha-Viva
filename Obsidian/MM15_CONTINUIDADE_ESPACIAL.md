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


## MM15-P | Planta piloto nativa e travessia da soleira (09/12/2026)
MM15-I b951123: run 48330487038 concluído com sucesso, testes e APK. Novo candidato 4710296: piloto de planta compacta do Teo 7×7 tiles (112×112 px), origem exterior (58,5), soleira local (2,6) corresponde à porta (60,11), retorno (60,12). A análise independente dos dados confirmou 16 células livres conectadas, quatro móveis acessíveis, quatro postos do residente alcançáveis e saída livre quando cada posto é ocupado; nenhum sólido vizinho e nenhuma água/cultivo na projeção. O retângulo é envelope projetado, não licença para bloquear o caminho externo da frente. A planta mantém porta, casa e vizinhança atuais no mapa publicado, sem realocar objetos. É fixture geométrica em data/pilotos, NÃO arte nem sala ativa.
FarmSim e Layout receberam modo de travessia contínua condicionado a configuração explícita e geometria compatível: mesma posição global na entrada/saída, sem centralizar no spawn, pé pode cruzar apenas a faixa da soleira sul, saída exterior respeita sólidos/NPC, entrada ocupada reverte o subpasso. Nenhuma mudança de formato save v9. Testes Godot exercitam a planta em uma cópia da implantação real, ida/volta por movimento, limite de 1,41 px a cada tick de 20 ms, parede e recusa de NPC na soleira. Novo run 48331949361 em execução na consulta. Não confundir teste estático com execução Godot; não declarar continuidade visual pronta.
Próximo passo obrigatório: revisão do desenho compacto com os móveis PixelLab em escala nativa, componentes de cobertura removível e paredes, arte transparente fora do volume físico, renderer comum e câmera contínua. Planta compacta implica nova distribuição dos móveis: antes de ativar, migrar saves do interior antigo (11×9) e revisar rotinas, acessos e renderização. Nenhuma ativação atual; sem alterações de arte/ledger, saldo registrado 1082,4, reserva 300, zero gasto. Escolha técnica de testar uma planta 7×7 não constitui aprovação artística. Documentação técnica consultada em 09/12: https://docs.godotengine.org/en/4.6/classes/class_canvasitem.html (agrupamento de Y-sort, z-index e visibilidade) e https://docs.godotengine.org/en/4.6/classes/class_node2d.html (transformações local/global). Aplicar no renderer futuro sem reamostrar sprites.
