# Direção artística e acabamento integral | 02/12/2026
Diretriz permanente do usuário: qualidade comercial autoral desde a primeira tela até cada pixel, sem aparência genérica de geração automática. Stardew Valley é referência de harmonia e beleza, não modelo a copiar. Arte final originada na PixelLab; composição, correção e efeitos integrados ao Godot. Claude está executando M12; não interromper. Auditoria intermediária no commit aa9efa8c379bb03a80891ebd13d988234e253043: poças suaves destoam da pixel art, distribuição vegetal pouco orgânica, HUD ainda carregado, fumaça por horário presumido e insetos apenas visuais. Não confundir estas observações com avaliação da entrega final.

## Critérios de revisão
| Frente | Exigência | Evidência |
|---|---|---|
| Primeira tela e identidade | Logo autoral, composição memorável, tipografia legível e movimento com propósito | Captura e vídeo de abertura, fluxo até partida nova |
| UI e menus | Hierarquia, espaçamento, ícones consistentes, estados de toque, transições canceláveis, HUD discreto | Fluxo touch completo, diferentes proporções de tela, opção reduzir movimento |
| Pixel art | Densidade de pixels, paleta, contraste, contornos, luz, perspectiva, silhuetas e escalas coerentes | Prancha conjunta e capturas em zoom normal e aproximado |
| Terreno | Texturas legíveis, bordas orgânicas pixelizadas, umidade, lama, desgaste e cobertura ligados ao modelo | Comparativos secos/molhados/cultivados; testes causais |
| Ambiente | Composição de clareiras e mata, variedade determinística, profundidade, sombra de contato e clima | Percurso real em horários/estações diferentes |
| Animações | Antecipação, contato, peso, anatomia, transições, ritmo, movimentos específicos e efeitos sincronizados | Vídeos das ações em jogo, não só spritesheets |
| Construções e interiores | Proporções, materiais, circulação, oclusão e funções reais | Antes/depois, navegação e colisões |
| Áudio | Música original memorável, silêncio contextual, efeitos por material e ação, mixagem sem cortes | Escuta humana em gameplay e testes de volumes |
| Narrativa e IA | Falas distintas, motivação, conhecimento situado, consequências e cenas opcionais | Sessões sem debug, diálogos e eventos variados |
| Acabamento técnico | Ausência de flicker, deformações, suavização incoerente, cortes de texto, input preso e perda de save | Regressões, Android físico e revisão humana |

## Pipeline de qualidade
1. Estabelecer uma cena vertical representativa e uma linguagem visual compartilhada (paleta, luz, proporções, materiais, tipografia e componentes). Avaliar conjunto antes de ampliar catálogo.
2. Comparar com a versão anterior e referências autorizadas; preservar ativos melhores. Ajustar composição, pivô, máscara, sombra e render antes de regenerar. Validar técnica em uma amostra antes de um lote.
3. Usar checklist por categoria e registrar problemas com severidade, evidência, solução e status. Nenhum teste automatizado substitui aprovação artística humana. Não usar complexidade ou quantidade de pixels como indicador de qualidade.
4. Integrar apenas candidatos coerentes; manter fallback e checkpoints. Efeitos ambientais devem respeitar as causas da simulação; distinguir representação visual de entidades simuladas. Evitar aparência procedural repetitiva, sem prometer ausência absoluta de falhas.
5. Testar experiência inteira: menu, chegada, exploração, ação rural, comércio, interação social, sono, save/load. Priorizar fluidez, prazer de jogar e desempenho no S23. Não inventar teste físico ou aprovação.
6. Aplicar autonomia de direção concedida pelo usuário: corrigir e simplificar soluções ruins, justificar decisões e testar regressão; preservar pilares e autorizações financeiras.

Complementa [[AMBIENTACAO_SOLO_E_ACABAMENTO_ANIMADO]], [[PORTOES_QUALIDADE_PROFISSIONAL]], [[EXPERIENCIA_DO_JOGADOR_E_RETENCAO]], [[PESQUISA_COMPETITIVA_E_SUCESSO_M12]] e [[ESTRATEGIA_LANCAMENTO_E_CENARIOS]]. Incorporar na próxima missão unificada após auditoria M12. Nenhuma alteração de runtime, geração, teste ou gasto nesta revisão.