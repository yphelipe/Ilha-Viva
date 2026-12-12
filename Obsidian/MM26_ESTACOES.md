# MM26 · A volta das folhas e as três águas

12/12/2026 · novo-rpg/mm22c-codex · base 8408bc9 · implementação 69e6c1d. A base já contém MM24 e MM25, inclusive o trabalho da praça, cozinha, oficina, pintos e luz. Candidata para avaliação de Yan.

## Antes e depois no Godot 4.6.3

Cena principal a 1170 × 540, zoom de gameplay, 10h, sol, dias 68 e 91. O roteiro coloca o jogador na mesma posição nas duas versões. Atores e animações podem variar. Clique nas imagens para inspecionar a escala real.

| Local | MM25 | MM26 |
|---|---|---|
| Campo, terra e estrada | ![](evidencias/mm26/antes/campo_outono.png) | ![](evidencias/mm26/depois/campo_outono.png) |
| Pomar e margem do Vale | ![](evidencias/mm26/antes/pomar_outono.png) | ![](evidencias/mm26/depois/pomar_outono.png) |
| Praça | ![](evidencias/mm26/antes/praca_outono.png) | ![](evidencias/mm26/depois/praca_outono.png) |
| Lagoa da fazenda | ![](evidencias/mm26/antes/lagoa_inverno.png) | ![](evidencias/mm26/depois/lagoa_inverno.png) |
| Lago da Mata | ![](evidencias/mm26/antes/lago_inverno.png) | ![](evidencias/mm26/depois/lago_inverno.png) |
| Nascente aberta | ![](evidencias/mm26/antes/fonte_inverno.png) | ![](evidencias/mm26/depois/fonte_inverno.png) |

| Coleta no pasto | Degelo no dia 113 |
|---|---|
| ![](evidencias/mm26/depois/folhas_outono.png) | ![](evidencias/mm26/depois/lago_degelo.png) |
| ![](evidencias/mm26/depois/composto.png) | ![](evidencias/mm26/depois/pesqueiros.png) |

## Como jogar

- No outono, procure montes grandes junto à cerca do pasto, ao tamarindo da vila e no pomar do Vale. Aproxime-se com a mão e use A quando aparecer “Juntar folhas”. Os fragmentos pequenos sob copas são cobertura do chão. Cada monte rende um resíduo e volta após cinco dias durante o outono. O depósito cheio preserva a coleta. Planejar → Compostagem indica disponibilidade e progresso. Três resíduos, três camas de galinha e três noites dão dois adubos pelo sistema existente. Uma volta completa rende duas sementes de batata-doce ao falar com Lúcia na mercearia aberta.
- No inverno, a lagoa fechada da fazenda (43 células) e a bacia da Mata (68) têm gelo fino. Sem travessia, pesca ou reabastecimento nessas células. A recusa preserva energia, água e cota. A fonte da vila compartilha a população da lagoa. O curso a nordeste ainda dá acesso aos peixes da Mata. O mar continua aberto. Com a vara de Teo, pesque um peixe em cada habitat e fale com Bento na oficina aberta para ganhar quatro madeiras. Planejar → Pesca acompanha cada captura. Na primavera a água volta a refletir luz, com som e ninfeias.
- Cada presente pode ser recebido uma vez na estação corrente. Uma conversa de memória da cozinha tem precedência. Fale novamente se necessário. A mochila cheia mantém o direito até a virada da estação. Os marcadores opcionais usam dias absolutos em progresso.stats. Não há migração de inventário. O primeiro dia continua com a introdução existente.
- Às quartas de sol (dias 3, 10, 17, 24), Teo sai às 7h para o tamarindo ou a fonte, passa pela praça às 11h e segue às 14h30 para o pasto ou a enseada. A feira conserva prioridade. A agenda usa os caminhos e a velocidade existentes.

## Engenharia reversa aplicada

Reanálise quantitativa dos agregados autorizados de Stardew Valley Android 1.6.15.3 (245). Consulte [tBIN](../referencias/stardew_valley/biblioteca_mm17/metricas_mapas_tbin.json), [camadas completas](../referencias/stardew_valley/biblioteca_mm17/metricas_mapas_il_mm20.json), [contratos](../referencias/stardew_valley/biblioteca_mm17/34_CONTRATOS_SISTEMICOS.md), [rotinas climáticas](../referencias/stardew_valley/biblioteca_mm17/23_ROTINAS_CLIMA_ANIMAIS.md) e [fluxo de residentes](../referencias/stardew_valley/biblioteca_mm17/39_FLUXO_IL_RESIDENCIAS.md). Não houve nova extração nem execução do APK de referência. Os dados sugerem decisões de projeto e não demonstram regras exatas de jogo.

1. Nos 259 mapas, 79,39% das posições somadas entre camadas estão vazias e 1,80% das ocupadas são animadas. Isso mede sobreposição, não área livre para caminhar. Mantivemos a malha física e concentramos a cobertura sob copas, sem repetir outra camada de vegetação por todo o mapa. Gramado ocre, caminhos e terra avermelhada, solo úmido mais escuro, juncos sazonais e perenes com geada diferenciam as estações.
2. Os metadados registram Fall_Objects 42, Winter_Objects 41, SeasonOverride 18 e BrookSounds 16. Apliquei a ideia de exceção local. A propriedade de congelamento do layout orienta pintura, som, ninfeias e interação. Na primeira revisão visual uma faixa azul cortava a margem leste. Corrigi o limite no estreitamento a nordeste. A camada de gelo conserva o relevo do tile, sem a oscilação luminosa.
3. As ocorrências de NoFishing (341), WaterSource (19) e NPCBarrier (180) motivaram a verificação separada de pesca, regador, movimento e acesso. Os presentes exigem contato nos balcões internos e respeitam horários. Os percursos de Teo ligam as pistas externas aos serviços existentes, sem alterar plantas protegidas.
4. A volta liga exploração a uma produção limitada pela cama do galinheiro e ao preparo da primavera. A pesca continua sujeita à população e à cota. Recompensas em espécie e limitadas evitam uma fonte repetível de dinheiro por diálogo. O balanceamento anual com jogadores permanece em avaliação.

## Verificação e limites

Execute python tools/auditar_estacoes_mm26.py. Nas 444 configurações, as distâncias mínimas desde o início variam em células entre 26 e 26 no pasto, 63 e 69 na vila, 49 e 55 no pomar, 66 e 68 na fonte, 124 e 128 no riacho e 34 e 41 no mar. São distâncias da grade. Os testes estacoes_mundo e mata_baobas exercitam movimento, colisão, pescaria, regador, interação e retomada em Godot. captura_estacoes grava 23 imagens. check_capturas_mm26 compara cobertura cromática em quatro câmeras e três épocas. Os testes não certificam diversão, perspectiva comercial ou desempenho em aparelho físico.

**Produção PixelLab.** A instância ativa não declarou vínculo com configuração publicada ou segredos. PIXELLAB_HTTP_TOKEN ausente. Saldo histórico local 918,6, reserva 300, 382 liquidados e 16 falhas históricas, nenhuma reserva ou submissão local pendente. Saldo e jobs remotos não consultados. Consumo MM26 zero. Ledger e manifesto de arte mantidos intactos. O MCP local Ilha Viva passou nas oito ferramentas e captura. O MCP oficial PixelLab não apareceu na sessão.

**Arte e continuidade.** Reutilizei a base de folhas de sprites/samambaia_f1, já ativa, e os tiles PixelLab existentes. Os tratamentos de cor e gelo são efeitos do motor. Falta validar com Yan a leitura dos montes, margens, contraste e transições instantâneas. Continuam abertas as variantes desenhadas específicas, novas famílias de edifícios, interiores, retratos, fauna, animações e estágios de culturas. Nenhum candidato reprovado entrou no jogo. Conferir os dois fluxos do mesmo SHA e testar em Android físico antes de aprovação.
