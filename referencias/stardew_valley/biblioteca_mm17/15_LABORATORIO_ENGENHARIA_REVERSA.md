# MM17 | Laboratório de engenharia reversa orientado à implementação

Yan pediu em 10/12/2026 análise do APK inteiro para aprender sua engenharia e ir aplicando autonomamente no Ilha Viva. A meta é cobrir o jogo todo com mecanismos equivalentes autorais, sem distribuir ou incorporar binários, código, mapas, arte, textos ou música comerciais. Não é uma autorização para trocar Godot, copiar conteúdo, contornar licença ou gastar créditos fora dos limites.

## Evidência obtida nesta sessão

Arquivo disponível 327.991.296 bytes (SHA-256 em metricas_binarias.json), truncado no banco de música. Base.apk e split ARM64 recuperados integralmente; split de conteúdo parcial contém todos os 3.550 XNB anteriores ao truncamento. Lemos diretamente cabeçalhos, descompressão LZ4, leitores de conteúdo, contagem dos catálogos neutros sem localização (69, dos quais 67 contáveis). A biblioteca ARM64 inclui código AOT e store gerenciado XABA v2 com 65 entradas. Recuperamos em memória PE/CLI das bibliotecas principal e GameData, lemos TypeDef, Field e MethodDef; a principal possui 2.876 tipos, 18.884 campos e 30.126 métodos, a de dados 170 tipos, 1.354 campos, 539 métodos. Há corpos IL presentes nos métodos de movimento/colisão consultados, mas ainda não foi feita análise semântica completa ou execução. Tabela dinâmica ELF da principal possui 9.889 entradas (não métodos únicos). Nenhuma DLL, IL, fonte descompilada ou XNB foi commitada.

## Contratos arquiteturais observados nos metadados
- Personagem e movimento: métodos de posição de apoio, caixa de colisão, movimento e busca de caminhos; renderer separado do personagem lógico. A presença destes contratos sustenta separar contato físico, sprite e movimento; não prova a fórmula interna.
- Construções: 55 campos no tipo de dados; incluem tamanho, deslocamentos de desenho/ordenação, máscara de colisão e sombras. No Ilha Viva, comparar todas as pegadas com a arte e o Y-sort, não usar retângulo de canvas como colisor.
- Culturas: 21 campos de dados, incluindo fases/duração, rebrota, rega, condições de plantio e quantidade/qualidade. 50 registros. Implementar agricultura própria por dados e testes sazonais, não importar tabelas.
- Animais: tipo de dados com 62 campos, inclui abrigo, compra, desbloqueios, incubação e produção; 14 registros. Completar baias, alimentação, filhotes e cuidados do nosso mundo; não copiar espécies/valores automaticamente.
- Máquinas: 27 campos no tipo de máquina e 8 no tipo de regra de saída; regras de entrada, saída, consumo adicional, tempo e condições. 39 registros. Usar um mecanismo de produção comum, com receita autoral e estados persistentes.
- Personagens: 61 campos de dados, incluindo identidade, idade, calendário, localização, personalidade e relação. 48 registros; 39 entradas de preferências de presentes. Aprofundar rotinas, retratos, vínculos e famílias da ilha.
- Comércio: 77 catálogos; tipo de loja com 13 campos, proprietários, moeda, tema visual, itens e regras de preço. Separar dados de loja, autorização e transação.
- Objetivos: 33 pedidos especiais, 66 missões, 31 gatilhos declarativos. Tipos de pedidos especiais contêm condições, duração, objetivos e recompensa; gatilhos têm condição e ações. Isso sustenta um motor de condições explícitas no nosso jogo, não a cópia do conteúdo.
- Personalização: metadados de classes de customização, renderização em camadas e animações; 23 entradas de cabelo, 303 de camisas e 122 de chapéus. Produzir avatar masculino próprio PixelLab e variedades, sem usar NPC como substituto.
- Mundo: 91 registros de locais, 2 regiões de mapa global, 645 móveis, 18 reformas. Contagens não equivalem a áreas jogáveis/itens únicos.

## Protocolo cumulativo
Para cada domínio: localizar tabelas/tipos reais -> verificar comportamento e contratos por análise estática/dinâmica quando possível -> comparar com nosso código -> definir requisito independente -> escrever código e dados autorais -> testar em cena, no APK exportado e em aparelho -> integrar somente com gates aprovados. Registrar diferenças deliberadas (sem combate, ecossistema de Madagascar, Godot, arte PixelLab). A matriz não é porcentagem de jogo completo. O APK completo não foi disponibilizado nesta sessão; não há emulador Android funcional nem execução do Stardew. Nenhum algoritmo inteiro foi declarado compreendido só pela presença de símbolos.

## Aplicação realizada nesta rodada
`condicoes_mundo.gd` avalia condições conhecidas sem executar código arbitrário. `pedidos_catalogo.gd` carrega catálogo autoral de 36 ofertas: 26 pedidos do Ilha Viva já existentes, 10 novos de produtos, leite e beneficiamento. Nova carreira filtra ofertas incompatíveis com pesca bloqueada, ausência de animais, cultivo fora do prazo/estação e processamento indisponível. Aceita estoque existente e culturas que já amadurecerão. Escolha de outro morador conhecido se primeiro não tem oferta. Mantém um pedido semanal, recompensa e formato do save. Pedidos legados ativos não são substituídos. Não confundir previsão conservadora com garantia de rendimento; compras, água, energia, estoque de peixe, horário e imprevistos ainda dependem das decisões do jogador. Testes positivos/negativos e inclusão no APK. Base b750419 validada; branch independente enquanto física/avatares está em validação. A CI desta nova fatia ainda precisa passar.

## Ordem de trabalho técnico
P0: colisões, apoio, movimento, avatar masculino e boot Android. Não liberar build que falhe nesses gates.
P1: condições, catálogos, eventos, rotinas, comércio, produção e calendário.
P2: máquinas, cultivo/qualidade, criação de animais, decoração, reformas e expansão regional.
P3: relacionamentos/família, comunidade, objetivos de longo prazo, UI, som e desempenho.
Revisar os sistemas existentes antes de adicionar duplicatas. Nunca tratar número de arquivos como qualidade. Cada avanço precisa produzir um efeito jogável e evidência.

Fontes de formatos: documentação .NET Android AssemblyStores.md (https://github.com/dotnet/android/blob/main/Documentation/project-docs/AssemblyStores.md), MonoGame Content Pipeline (https://docs.monogame.net/articles/getting_started/content_pipeline/content_builder/index.html), Godot 4.6 JSON e FileAccess. O store observado é versão 2, não a versão 3 atual descrita pela documentação. Métricas derivadas do arquivo enviado, não da documentação externa.
