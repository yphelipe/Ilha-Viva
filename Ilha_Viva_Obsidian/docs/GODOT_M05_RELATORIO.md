# Godot M05 | Realismo físico, artístico e ecológico

Branch `claude/ilha-viva-m04-continuidade-jfymjf`, base `c8d5a96` (M04). O CI do M04 (run 46661034918) fechou com sucesso em todos os passos antes de qualquer alteração. Godot 4.6.3, GDScript, Compatibility. O Campo 20 HTML continua oráculo imutável.

Incorporação seletiva de `planejamento/pipeline-arte-skills`: skill `pipeline-producao-sprites`, missão [[MISSAO_CLAUDE_ARTE_SKILLS]], padrão de desenho em [[ARTE]], `SKILLS_PROJETO` e `INICIO`/`CLAUDE.md`. Os blocos duplicados da branch não foram copiados para AGENTS, GDD e roteiro; ficou uma referência única.

## Frente 3 | Biomassa zero em ~701 dias e sustentabilidade ecológica

**Reprodução e causa.** No log do M04 a biomassa vegetal total cai de 930 para 0 kg C em 701 dias. Ablação por espécie (6 espécies, 1100 dias):
- sem fauna a biomassa oscila entre 600 e 960 kg C;
- só a vaca (60 kg C, ~2,1 kg C/dia) derruba o mapa a zero: 839 kg C pastados e 1258 kg C de ração injetada;
- sem coelhos o resultado é igual ao completo.

Mecanismos:
1. a vaca pastava sem resíduo mínimo e se deslocava célula a célula por todo o vale;
2. o crescimento da gramínea era proporcional à biomassa (`clamp(grassC/0,08)`), então zero é um estado absorvente: sem banco de sementes não havia regeneração;
3. a "ração" reposta quando a reserva baixava mascarava o colapso e criava massa sem origem ecológica.

**Correções, todas com balanço de C e N fechado.**
- Resíduo de pasto por dieta (vaca 0,06 kg C/m², coelho 0,02) e cercado de 1 célula de raio para a vaca (2 para as aves).
- Banco de sementes de gramínea e de leguminosa, com chuva de sementes (jul–set), dispersão pelo vento, germinação por temperatura, água e espaço. A regeneração a partir de zero foi testada (0,085 kg C/m² em 240 dias).
- Fenologia (graus-dia), polinizadores limitados pela chuva e pela luz, flores → frutos → sementes.
- Madeira e folhas decompostas por temperatura × umidade. Queda foliar do dossel em outono e galhos, com N tirado do N mineral da célula.
- Mastro com anos de safra variável, frutos de borda de mata e cache de esquilo.
- Capacidade de suporte a partir da produção primária líquida medida (média móvel). O coelho dispersa quando a população passa de K; a vaca ainda depende de feno.
- Dietas específicas:
  - coelho: gramínea e leguminosa (prefere leguminosa), sementes, serapilheira de inverno com assimilação 0,35;
  - raposa: fruto, carne e carcaça;
  - esquilo: cache, mastro, fruto e semente;
  - galinha e galo: sementes e serapilheira (invertebrados);
  - vaca: pasto.

**Fronteiras ecológicas legítimas versus compensação artificial.**

| Classe | O que é | Regra |
|---|---|---|
| Ecológica | ingestão de paisagem de quem tem área de vida maior que o mapa (raposa 82%, esquilo 40%, cardeal 50%, coelho 12%); imigração e emigração | fração da necessidade com sorteio independente da fome; imigração de coelho a taxa constante (~7/ano), sem "efeito resgate"; reocupação de território vago de raposa |
| Manejada | feno e ração comprados para vaca e aves cercadas | contabilizada à parte (`purchasedC`), primeiro vem a forragem da horta; custo futuro na economia |
| Compensação artificial | refill por fome, imigrante só quando falta um sexo | **removidas** (`artificialC == 0`, teste) |

Dependência externa medida em 6 anos (base): vaca 80% (comprada), raposa 81% (paisagem), coelho 12%, esquilo e cardeal ~40%. A fazenda de 0,56 ha não sustenta uma vaca a pasto; isso é um achado, não um defeito escondido.

**Bugs de demografia achados pelos testes plurianuais.**
- O `peakC` do filhote era definido antes do ajuste da massa ao nascer, e todos morriam de fome no primeiro dia.
- O leite usava C:N 4 (esgotava o N da mãe); corrigido para 6,5.
- Filhotes desmamados não formavam reserva de segurança; a meta de ingestão agora inclui 2 dias de manutenção.

**Matriz plurianual** (`godot/scripts/tests/world_tests.gd`, 11 cenários, sementes diferentes, seca ×0,55, úmido ×1,4, ±2,5 °C, 0/2/3 vacas, +8/+10 coelhos, superpastejo):

| Cenário | Anos | Biomassa mín. / final (kg C) | Coelhos mín–máx | Dias sem coelho | Raposa presente | Nascim. / abates / fome | Vaca ext. | Raposa ext. | Resíduo C/N (kg) |
|---|---|---|---|---|---|---|---|---|---|
| base | 6 | 403 / 456 | 6–46 | 0.0% | 100% | 472 / 29 / 107 | 80% | 81% | 1.1e-09 |
| coelhos+8 | 4 | 412 / 448 | 7–59 | 0.0% | 100% | 320 / 28 / 92 | 80% | 82% | 1.1e-09 |
| duas_vacas | 4 | 409 / 425 | 6–51 | 0.0% | 100% | 376 / 17 / 66 | 86% | 82% | 1.0e-09 |
| fria | 4 | 353 / 388 | 3–41 | 0.0% | 100% | 180 / 24 / 50 | 82% | 85% | 8.1e-10 |
| quente | 4 | 466 / 497 | 6–42 | 0.0% | 100% | 352 / 23 / 60 | 85% | 84% | 1.2e-09 |
| seca | 5 | 228 / 596 | 2–55 | 0.0% | 100% | 408 / 30 / 189 | 79% | 79% | 1.1e-09 |
| sem_vaca | 4 | 421 / 443 | 3–49 | 0.0% | 100% | 208 / 28 / 56 | 0% | 87% | 1.1e-10 |
| semente17 | 5 | 393 / 454 | 5–52 | 0.0% | 100% | 412 / 26 / 157 | 82% | 80% | 1.3e-09 |
| semente903 | 5 | 378 / 422 | 4–51 | 0.0% | 100% | 488 / 26 / 111 | 80% | 81% | 8.8e-10 |
| superpastejo | 4 | 454 / 510 | 8–64 | 0.0% | 100% | 528 / 15 / 125 | 87% | 79% | 1.2e-09 |
| umida | 4 | 359 / 390 | 1–36 | 0.0% | 100% | 176 / 22 / 73 | 82% | 81% | 9.7e-10 |

Critérios: validação mundial a cada 90 dias, balanço < 1e-6 kg, biomassa mínima > 150 kg C (60 no superpastejo), sem compensação artificial, sem ração comprada para espécies silvestres, raposa ≥ 85% dos dias, coelhos < 70, regeneração a partir de célula pastada até zero. Resultado: `M04_TESTS_OK`, 0 falhas.

## Frente 1 | Biomecânica animal

**Diagnóstico do arrastar.** O M04 avançava 4 px de caminhada por quadro para todas as espécies (ciclos de 16 a 24 px), com a velocidade definida pelo estado de comportamento e sem relação com o apoio dos pés. Os quadros aprovados não eram o problema principal: a variação de silhueta entre quadros consecutivos medida foi raposa 26% (rig novo 18%), coelho 11,5% (17%), vaca 8,2% (13,5%), galinha e galo 6,8% (13%), esquilo 7,9% (16%). O arrastar vinha de passada, cadência e velocidade não terem relação com a distância que o pé de apoio precisa recuar, e de a mesma pose deitada ser usada como "parado" na raposa (M03).

**Modelo novo** (`tools/animal_rig.py` → `godot/data/animal_rig*`):
- Cada quadro vem de um modelo de passada com perna de 2 ossos (cinemática inversa). O pé de apoio recua no corpo exatamente a distância percorrida: `D = S/duty` (px por ciclo = `D_local × k`).
- Alcance verificado automaticamente: 0 pés apoiados fora do alcance em 392 quadros. Quando a perna não alcançava, o gerador falhava; foi isso que levou a aumentar as pernas da vaca, da galinha e do galo.
- Marchas por espécie:
  - raposa: andar, trote e galope (padrão lateral e padrão diagonal);
  - vaca: andar e trote;
  - galinha e galo: andar e correr;
  - coelho e esquilo: salto lento e salto de fuga, com fases de apoio e voo.
- Vistas E/W (espelho), S e N; poses de parado, alerta, comer ou bicar, dormir (deitado), bote da raposa.
- O manifesto guarda a posição de cada pé por quadro e se está apoiado.
- Em jogo (`animal.gd`): a fase da marcha avança com a distância realmente percorrida, não com o tempo. A cadência surge da velocidade. Aceleração, frenagem e taxa de giro por espécie; a velocidade cai com o corpo desalinhado. A marcha só muda dentro de uma faixa de histerese de ±10 px/s. O coelho completa o salto no ar antes de parar. A direção só muda após 0,18 s. Sombra de contato (menor e mais clara no ar) e sprite em pixel inteiro.
- Velocidades (px/s), derivadas da passada × cadência natural: raposa 48/81/165 (andar/trote/galope), vaca 35/86, coelho 42/165, esquilo 44/152, galinha 26/96, galo 31/110. Algumas ficaram **maiores** que no M04, porque o quadro agora acompanha o chão.

**Testes** (`gait_tests.gd`, script real `_animate_rig`, 3 velocidades × 3 vistas × 13 marchas, posição de mundo dos pés apoiados recalculada a partir do manifesto):

| Marcha | D (px) | Velocidade (px/s) | Cadência (Hz) | Deslizamento / tolerância (px) | IoU mín. | Salto do centroide (px) | Oscilação do pivô (px) |
|---|---|---|---|---|---|---|---|
| cow/trot | 28.8 | 62–107 | 2.2–3.7 | 3.57 / 3.72 | 0.79 | 1.25 | 0 |
| cow/walk | 17.6 | 12–47 | 0.7–2.7 | 2.18 / 2.32 | 0.85 | 1.13 | 0 |
| fox/gallop | 34.4 | 122–227 | 3.5–6.6 | 4.07 / 4.42 | 0.67 | 0.68 | 0 |
| fox/trot | 19.2 | 74–107 | 3.9–5.6 | 2.33 / 2.52 | 0.74 | 0.56 | 0 |
| fox/walk | 14.2 | 12–59 | 0.8–4.2 | 1.76 / 1.89 | 0.8 | 0.55 | 0 |
| hen/run | 16.0 | 60–127 | 3.8–7.9 | 1.88 / 2.12 | 0.83 | 0.87 | 0 |
| hen/walk | 10.0 | 12–45 | 1.2–4.5 | 1.2 / 1.37 | 0.83 | 0.78 | 0 |
| rabbit/hop | 12.6 | 12–67 | 1.0–5.3 | 1.46 / 1.69 | 0.74 | 1.28 | 0 |
| rabbit/sprint | 30.6 | 82–207 | 2.7–6.8 | 3.55 / 3.95 | 0.65 | 2.14 | 0 |
| rooster/run | 18.4 | 64–137 | 3.5–7.5 | 2.28 / 2.42 | 0.82 | 0.89 | 0 |
| rooster/walk | 11.9 | 12–49 | 1.0–4.1 | 1.46 / 1.61 | 0.84 | 0.92 | 0 |
| squirrel/hop | 11.7 | 12–67 | 1.0–5.7 | 1.4 / 1.58 | 0.72 | 1.48 | 0 |
| squirrel/sprint | 23.4 | 82–187 | 3.5–8.0 | 2.73 / 3.05 | 0.68 | 2.17 | 0 |

A tolerância é um passo de quadro (`D/N`); o deslizamento medido é a quantização dos 8 quadros por ciclo, não deriva contínua. Pés apoiados tocam a linha do chão em todos os quadros. Resultado: `M05_GAIT_OK`.

**Comparação visual honesta** (`qa/m05/evidencias/comparativo_sprites_animais.png`): os sprites aprovados do Campo 20 têm sombreamento e anatomia mais ricos (vaca e raposa em especial) do que o rig procedural, que usa 4 a 5 tons e tem a vaca com pernas mais grossas e curtas. O ganho do rig é a locomoção travada ao chão e as vistas S/N inexistentes; a qualidade artística é inferior e precisa de revisão humana. A arte aprovada **não foi apagada**: `ProjectSettings ilhaviva/animal_art = "approved"` ou `--art=approved` restaura os quadros aprovados (com a locomoção antiga); o padrão é `rig`.

**Limitações.**
- Cardeal permanece com os quadros aprovados do M04 (sem rig).
- Vistas S/N de comer e dormir usam a pose lateral.
- A arte é candidata procedural e **depende de aprovação humana**.
- Gaits no Android e FPS físico pendentes.

## Frente 2 | Produção artística

**Auditoria do acervo.** O `ART.json` tem 127 imagens, todas já no runtime (135 PNGs importados); nenhuma é nova. As 35 pranchas originais do Gemini **não estão no repositório**. `Ilha_Viva_Base_v0.47.zip` e o CP22 não contêm PNGs. Recuperação impossível sem o pacote integral; nenhuma recuperação foi declarada.

**Ferramentas.** PixelLab: trial com 1 geração e US$ 0. Higgsfield MCP: plano gratuito com 0,55 crédito. Nenhum crédito foi gasto. Arte 100% original procedural em Pillow (pipeline reproduzível, sem asset externo). Os sprites aprovados não foram substituídos; o rig é um conjunto candidato carregado quando existe para a espécie.

**Lotes** (`tools/world_art.py`, 65 sprites): gramado em camadas por estação (16 tufos), flores (8), samambaias (4), arbustos (4 estações, com frutos no verão), juncos (8), rochas (3), tronco; culturas em 5 estágios; canteiros de torrões (seco, úmido, neve); balde, regador, caixote, cisterna (4 níveis), espantalho, carrinho de mão, cavalete de ferramentas, lanterna. Rig animal: 392 quadros.

## Frente 4 | Profundidade do mundo

- Dispersão determinística validada contra prédios, horta, rio, árvores e o pixel do chão (só grama).
- Margem do córrego: juncos e pedras ao longo da margem. Árvores e arbustos trocam com a estação.
- Lanternas com `PointLight2D` acendem à noite (poças de luz sobre o caminho). Sombras direcionais das árvores seguem o sol.
- A cisterna e o balde mostram o estoque real. Canteiros e culturas mostram o estágio real da célula.
- Animais percebem alimento na dieta (célula mais rica) e a raposa busca frutos.

## Pendências e riscos

- Arte do rig e do cenário sem revisão humana e sem Android físico.
- Cardeal sem rig; filhotes usam o sprite adulto reduzido; vistas S/N de comer e dormir ausentes.
- Aves e vaca ainda dependem de manejo comprado; sem economia para registrar o custo.
- Parâmetros ecológicos ilustrativos, sem calibração de campo.
- 35 pranchas Gemini fora do repositório.

## Próximo (M06)

Fisiologia e ciclos vitais por espécie, relações tróficas adicionais (insetos, roedores), economia de ração e rebanho, rig do cardeal e vistas S/N de comer, lotes de interiores e NPCs, TileMapLayer e chunks.
