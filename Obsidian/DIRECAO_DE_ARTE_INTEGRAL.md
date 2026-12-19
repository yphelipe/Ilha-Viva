# Ilha Viva | Direção de arte e engenharia de jogo

Revisão de 17/12/2026 sobre `2dd63507`. O [painel](00_MISSOES.md) registra 2 OK, 8 parciais e 22 a fazer. M01 registra a direção. A aprovação de cada cena continua independente. Esta proposta complementa a [régua visual](REGUA_VISUAL_83.md). Não altera o estado das missões.

## Primeira comparação em escala de jogo

| Fachada da casa, referência interna | Prévia de compra, alvo da revisão |
|---|---|
| ![Casa](producao/m05/depois/varanda610.png) | ![Zebu](producao/m10/carreira/feminino_previa_zebu.png) |

Abrir os PNGs a 100%. As cenas têm luz e enquadramento diferentes. Comparar desenho e hierarquia agora. Comparar cor absoluta só com a mesma iluminação.

| Aspecto | Casa | Celeiro da prévia | Intervenção original em PixelLab |
|---|---|---|---|
| Telhado | Fiadas claras e escuras seguem a inclinação | Água esquerda quase uniforme e escura | Separar cumeeira, planos e beiral em massas. Sugerir material com grupos de pixels e preservar áreas de descanso. |
| Madeira | Pilares, travessas e fundo têm profundidade | Frente clara, ala esquerda perde leitura na sombra | Trazer meio-tom à parede lateral, reservar o escuro máximo para frestas e contato. |
| Entrada | Degrau, varanda e porta guiam o olhar | Portão marcado em X e acesso lateral pouco distinguível | Desenhar soleira, vão e trilha de terra até o pasto. Confirmar passagem do zebu sem atravessar a ombreira. |
| Escala | Personagem e porta visíveis | Animal em primeiro plano na ilustração | Validar com jogador e animal lado a lado no mundo. Medir largura útil do vão em relação à colisão. |

A casa orienta contorno, volume e iluminação. O celeiro precisa de silhueta rural própria. Usar o mesmo modelo aprovado na loja, confirmação e [fazenda](producao/m10/depois/feminino_baia.png). Conferir que os três recursos carregados correspondem à revisão nova. Manter interiores distintos e coerentes com as aberturas externas.

### Prova visual reproduzível

A prévia do repositório e a confirmação enviada por Yan medem 585 × 270. A tela mudou em 8.384 pixels RGB. Na caixa do celeiro, 0 de 10.947 mudaram. A ilustração completa também coincidiu em 17.920 pixels. É um controle entre estados da compra, sem evidência sobre a versão seguinte. A captura particular ficou fora do Git.

Com Pillow instalado, usar duas capturas opacas da **mesma tela** antes e depois da revisão, no mesmo quadro de animação, câmera, clima, hora e resolução. Para a prévia 585 × 270, executar

```sh
python tools/verificar_mudanca_visual.py antes.png depois.png --box 130 60 253 149
python tools/verificar_mudanca_visual.py antes.png depois.png --box 150 80 189 103
```

Limites direito e inferior exclusivos. Saída 1 indica recorte idêntico, 2 indica entrada inválida, 0 indica diferença a inspecionar. A segunda caixa isola parte do telhado. Remarcar caixas para outras cenas. Um pixel, sombra ou animal em movimento pode alterar a contagem. Exigir também revisão humana do desenho, PNG integral, recorte 1:1 e identificação do recurso carregado.

### Movimento e organização da fazenda

1. Gravar casa → canteiro → cocho → pasto → baia nos dois sentidos. Marcar pontos em que a rota desaparece, o jogador fica encoberto ou toca na cerca por engano. Variar vegetação por umidade e uso, com terreno gasto nas passagens.
2. Na reta, marcar cada casco do contato até o último quadro de apoio. Somar a posição do animal no mundo ao deslocamento local do casco já orientado. Medir a maior distância ao contato inicial em pixels nativos, descontando câmera e zoom. Proposta inicial de tolerância de 1 pixel em reta, a calibrar em vídeo. Medir giros separadamente.
3. Avançar a fase do passo pela distância realmente percorrida dividida pelo comprimento do ciclo. Parar a fase ao bloquear e entrar em repouso. Verificar quatro direções, curva, parada, retomada e chegada à baia em velocidade normal e 0,25×. Ainda sem medição da marcha nesta revisão.
4. Comparar três passagens no mesmo aparelho, save e rota. Separar primeira abertura de Continuar e registrar tempo de quadro e travadas. O S23 é opcional para esta rodada. Identificar emulador e aparelho separadamente.

## Comparação funcional com Stardew Valley

As colunas distinguem comportamento público, evidência local e hipótese de melhoria. Sem inferir código privado ou reproduzir arte, mapas e personagens. A ilha mantém história própria e foco rural sem combate.

| Referência pública | Evidência no Ilha Viva | Próxima decisão |
|---|---|---|
| Cultivo, criação, pomar e máquinas formam uma rotina | M09 tem ciclo agrícola testado no computador. M10 registra compra de galinha e zebu. | Fazer um dia misto e medir se sobra tempo para visitar a vila. Verificar espécies do GDD antes de ampliar a loja. |
| Habilidades abrem receitas e tornam tarefas mais eficientes | M12 e M14 ainda sem aceite | Medir ações poupadas pela primeira melhoria e conferir que a receita tem uso na mesma semana. |
| Agenda e personalidade dos moradores, amizades e família | A vila existe parcialmente. M17 e M22 seguem abertas. | Cruzar clima, horário, afinidade e falas com o mesmo morador. |
| Pesca e atividades sazonais variam a rotina | M07 parcial, M15 e M24 abertas | Comparar habitat, disponibilidade e calendário em estações diferentes. |
| Reconstrução comunitária altera a vila | M20 e M21 abertas | Provar que uma decisão afeta caminho, serviço e reação dos moradores após recarga. |

Fontes externas para consulta [visão oficial](https://www.stardewvalley.net/about/), [alterações da versão 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/), [grupos de pixels](https://www.youtube.com/watch?v=6OlPVIRgLko) e [locomoção e apoio](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter25_Animation-Driven_Locomotion_with_Locomotion_Planning.pdf).

## Matriz de revisão

Os números entre parênteses apontam para o [catálogo de 83 imagens](MM40B_83_REFERENCIAS.md), com 81 arquivos distintos. São pistas de composição e leitura. Os testes de engenharia são propostas do Ilha Viva. A lista usa as notas do catálogo, sem nova inspeção individual de todos os originais. A fazer significa que o painel ainda não registra aceite e pode haver implementação parcial.

| Missão | Painel | Foco e referências | Como decidir |
|---|---|---|---|
| M01 Direção da ilha e paleta | OK | Unidade visual (06 83) | Extrair rampas de telha, madeira e pedra da casa. Comparar luz, meio-tom e sombra em fachada, ícone e miniatura. |
| M02 Vila de Lúcia, Bento e Teo | PARCIAL | Profissão reconhecível (07 35) | Ocultar nomes e reconhecer as três lojas pelos objetos de trabalho. Conferir janela e bancada por dentro. |
| M03 Estabilidade da partida | OK | Dia contínuo (76) | Caminhar, plantar e dormir. Reabrir no amanhecer e conferir posição, energia e cultivo. |
| M04 Circulação e comandos | PARCIAL | Passagem legível (46 53) | Percorrer curvas e degraus nos dois sentidos. Sobrepor colisões ao pé em toque e analógico. |
| M05 Arquitetura restante | PARCIAL | Função pela silhueta (21 01) | Reduzir fachadas a silhuetas e identificar moinho, padaria e casa. Conferir altura da porta com o mesmo personagem. |
| M06 Terreno e regiões | PARCIAL | Habitat e profundidade (18 63 64) | Seguir a água da queda até a margem. Conferir oclusão das copas e continuidade da trilha sob sombra. |
| M07 Estações, clima e luz | PARCIAL | Estações reconhecíveis (25 56) | Fixar a câmera por quatro estações. Testar contraste no outono e borda do gelo no inverno. |
| M08 Mapa e interface móvel | PARCIAL | Interface móvel (58 73) | Tocar no marco e comprovar destino. Repetir com texto longo, tela estreita e botões sobre o terreno. |
| M09 Solo e plantio | PARCIAL | Trabalho legível (16 67) | Cavar em L e regar só o centro. Comparar borda, semente e umidade na chuva. Colher e recarregar. |
| M10 Compra de animais | PARCIAL | Compra e abrigo (03 51) | Comparar os três usos do celeiro. Reservar a última vaga, cancelar e repetir a compra com recarga antes da entrega. |
| M11 Criação e diversidade | A FAZER | Rotina animal (48 52) | Inventariar espécies do GDD. Para cada uma provar abrigo, alimentação, resposta ao cuidado, crescimento e produção aplicável. |
| M12 Casa e cozinha | A FAZER | Casa útil (26 41) | Preparar receita após reforma. Conferir gasto único, efeito, utensílios e planta externa. |
| M13 Obras rurais | A FAZER | Construção (21 81) | Registrar antes, obra e uso. Portas e colisões devem acompanhar o estágio salvo. |
| M14 Ferramentas e ofícios | A FAZER | Ofícios (24 33) | Medir tempo e energia antes e depois da melhoria. Interromper máquina e verificar insumo e saída. |
| M15 Pesca, coleta e exploração | A FAZER | Pesca e coleta (62 70) | Visitar dois habitats em horários diferentes. Medir consumo e recuperação do estoque, sem combate. |
| M16 Comércio e equilíbrio | A FAZER | Economia (13 29) | Conferir saldo inicial mais vendas menos despesas. Comparar margem por dia de plantio e criação incluindo ração. |
| M17 Elenco e rotinas | A FAZER | Vida social (28 37) | Seguir um morador em dia seco e chuvoso. Conferir destino, retrato, expressão, fala e horário. |
| M18 Origens e primeira semana | A FAZER | Origens (61 76) | Completar a primeira semana nas duas histórias. Anotar a primeira decisão distinta e sua consequência no diário. |
| M19 Cenas e persistência | A FAZER | Encenação (54 78) | Interromper diálogo, retomar e conferir posição, foco, controle e recompensa única. |
| M20 História principal | A FAZER | História (68 71) | Vincular cada pista ao capítulo e à mudança visível no mundo. Testar chegada fora de ordem. |
| M21 Escolhas e obras da vila | A FAZER | Vila mutável (19 71) | Duplicar partida antes da escolha. Comparar as duas obras e o adiamento no mapa e nas falas. |
| M22 Amizade e família | A FAZER | Vínculos (60 75) | Testar limites de afinidade, consentimento e mudança de rotina após evento. Conferir convivência salva. |
| M23 Destinos dos moradores | A FAZER | Consequências (28 80) | Comparar agenda e acesso a serviços antes e depois da saída de um morador. |
| M24 Festivais e calendário | A FAZER | Festivais (22 69) | Confrontar aviso, decoração, presença e retorno à praça normal. Testar ausência do jogador. |
| M25 Desfechos e continuidade | A FAZER | Continuidade (43 80) | Reabrir após cada final e verificar trabalho no dia seguinte e memória das escolhas. |
| M26 Revisão visual global | A FAZER | Coerência global (06 48 83) | Montar prancha de chão, planta, casa, bicho, rosto e painel na escala de jogo. Rastrear cada origem PixelLab. |
| M27 Partidas e migração | A FAZER | Persistência (29) | Migrar cópia de save antigo duas vezes. Comparar itens, vínculos, relógio, reservas e lotes. |
| M28 Experiência completa | A FAZER | Experiência livre (76 13) | Sem roteiro, registrar tempo até a primeira colheita e até achar o pasto. Anotar voltas em falso. |
| M29 Android real | A FAZER | Android (58) | Repetir partida offline, suspensão e retorno. Medir tempos de quadro p50, p95, p99 e pior travada no mesmo trajeto. |
| M30 Conteúdo e distribuição | A FAZER | Distribuição (58) | Inventariar bytes por categoria, excluir música da meta e apontar duplicatas, licenças e arquivos sem uso. |
| M31 Candidato final | A FAZER | Candidato (25 37) | Usar um único commit para testes, vídeo e APK. Repetir compra, caminhada, estação e migração. |
| M32 Encerramento do jogo | A FAZER | Entrega (80) | Ligar cada aprovação à versão e evidência. Distinguir pendência aceita, reprovação e teste ausente. |

## Registro por entrega

Anotar missão, commit, cena, ID de referência, observação visual, diferença, ação, captura anterior e posterior, resultado medido, parecer artístico e pendência. Classificar como abaixo, atende, supera ou sem evidência por critério. Só marcar supera quando a vantagem for observável no mesmo cenário. Para as 83 entradas, registrar onde se aplicam ou justificar exclusão, distinguindo mods, diagramas e duplicatas. Manter M10 em revisão até validar celeiro e marcha antes de expandir M11.
