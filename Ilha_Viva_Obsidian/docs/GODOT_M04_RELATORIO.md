# Godot M04 | Relógio global, clima, solo, horta e fauna integrada

Branch de trabalho `claude/ilha-viva-m04-continuidade-jfymjf`, base `missao/campo-continental` em `506843c` (M03). Godot 4.6.3, GDScript, renderizador Compatibility. O HTML Campo 20 continua sendo o oráculo imutável (SHA-256 `a32b1068…aa86a`), sem alterações.

## O que foi implementado (nativo, testado)

| Frente | Estado | Evidência |
|---|---|---|
| Clima determinístico (normais NOAA Asheville 1991–2020, anomalias sintéticas) | N | `sim/climate.gd`; 3650 dias comparados ao oráculo, erro máximo 3,6e-15 |
| Relógio global, calendário (365 dias), estações, fotoperíodo, altura do sol, temperatura horária | N | `sim/world_sim.gd`; HUD, capturas `01`–`07` |
| Ciclo dia/noite | N | CanvasModulate por altura do sol; interior iluminado à noite; capturas `03_entardecer` e `04_noite` |
| Chuva/neve visível | N | Horas chuvosas determinísticas a partir da chuva diária; neve quando ≤ 0,5 °C; captura `07_inverno_neve` |
| Solo, microbiologia, fertilidade, hidrologia superficial, gramíneas/leguminosas, fixação de N | N | `sim/land.gd`; 730 dias, 9670 comparações, erro relativo 2e-16 |
| Hortelão (cisterna), horta, inventário (mudas, forragem C/N, cisterna) | N | `sim/farm.gd`; 13 ações do jogador com mensagens idênticas ao oráculo; resíduo C/N 1,1e-11 kg |
| Água doce ligada ao relógio | N | Passo diário do córrego com o clima do dia; balde do córrego para a cisterna registrado como saída do trecho (balanço do córrego fechado) |
| Persistência versionada | N | `sim/save_store.gd`: envelope JSON, payload binário exato, SHA-256, gravação atômica, `.bak`, validação de balanços, gancho de migração; autosave diário, botões salvar/carregar |
| Fauna ligada aos estoques | N | `sim/fauna_eco.gd`: metabolismo contínuo, pastejo real das células, folhiço/sementes, predação com carcaça, decomposição, lactação, dispersão, fronteiras explícitas |
| Comportamento | N/P | `animal.gd`: ciclo diel, percepção (raio + linha de visada; audição do jogador correndo), memória de comida e de ameaça, alimentação, fuga, perseguição com histerese, bote, comer carcaça, repouso/sono, busca de parceiro; validação visual em aparelho pendente |
| Piscada dos animais | N (medida) / pendente confirmação visual do usuário | Ver seção própria |
| Mapa | P | Horta movida para fora da estrada, cercada e com caminho; caminhos com bordas irregulares; chão e copas das 4 estações |
| Sprites | P | 21 quadros aprovados novos integrados (88 no total, eram 67); comedouro/bebedouro/feno do atlas; nenhum sprite gerado |

N = nativo testado no escopo indicado; P = parcial.

## Investigação da extinção dos coelhos e da morte da raposa (Campo 20)

Reprodução no oráculo, sem alterar o HTML: `tools/investigate_campo20_fauna.py` → `qa/m04/fauna_campo20_investigation.json` (3 anos simulados).

- **Linha de base:** a raposa morre de fome no dia 127, só 28 dias após o início (dia 99). O último coelho some no dia 141. Houve 1 abate em 10 tentativas, **0 concepções e 0 nascimentos**.
- **Sem predação:** a raposa morre de fome igualmente (dia 121). Mesmo assim os coelhos nunca concebem e são extintos no dia 600 (uma morte por fome e uma por idade).
- **Causas encontradas:**
  1. *População fundadora inviável:* apenas 2 coelhos (1 F, 1 M). Qualquer morte encerra a reprodução.
  2. *Migração de schema* criou os fundadores com reserva 0. Começaram famintos.
  3. *Acasalamento impossível:* exigia o macho a menos de 135 px, sem comportamento de busca. A distância mínima observada foi 139 px (mediana 203). Em 32 de 32 dias o macho estava longe demais.
  4. *Alimentação só "ao chegar"* ao pasto escolhido no mesmo dia. Alvos além do alcance diário davam ingestão zero, e a fêmea morreu de fome com 447 kg C de plantas no domínio.
  5. *Raposa estruturalmente insustentável:* o domínio tem 56 células de 100 m² = 0,56 ha, uma fração mínima da área de vida de uma raposa-cinzenta. A demanda anual é ≈12,8 kg C, contra 0,36 kg C de coelhos e frutos só de junho a setembro. A reserva inicial (0,28 kg C) dura cerca de 8 dias.
  6. *Ninhada de 2*, abaixo do típico para *Sylvilagus floridanus* (3–8 filhotes, várias ninhadas por ano).
- **Correções no modelo nativo (sem respawn mágico):**
  - 6 fundadores (3 F/3 M) com reservas.
  - Busca ativa de parceiro.
  - Ingestão proporcional ao tempo de pastejo onde o animal está (em tempo real) ou por LOD diário.
  - Ninhada de 4, lactação com ingestão maior e amamentação antes da checagem de fome.
  - Dieta invernal de material seco/lenhoso (assimilação 0,35) e escavação de neve rasa.
  - Dispersão juvenil dependente de densidade (exportação registrada).
  - Raposa com território maior que o mapa: os dias fora são uma fronteira explícita (importação de presas da paisagem, exportação de excretas). As visitas ao vale são episódicas.
  - Recolonização rara por dispersores: entrada registrada no razão quando falta um sexo, e reocupação de território de raposa vago.
- **Resultado em 5 anos autônomos (`world_tests.gd`):**
  - Coelhos sempre presentes: mínimo 2, máximo 22, picos no verão e baixas no inverno.
  - Raposa presente nos 1825 dias.
  - 208 nascimentos, 64 concepções, 61 predações, 36 mortes por fome, 8 por idade, 105 emigrantes e 1 imigrante.
  - Balanço C/N da fauna fechado em 4,2e-10 kg; balanço terrestre integrado em 4,9e-10 kg.
  - Os parâmetros são hipóteses ilustrativas (escala de Kleiber), não calibração de campo.

## Piscada da raposa e dos animais

**Causa no M03:**
- Quando a raposa desacelerava por um quadro (colisão, aceleração, desvio), `animal.gd` trocava a caminhada pela pose **deitada** (`rest[0]`, usada como "idle").
- As trocas stalk/chase a 55 px eram reavaliadas a cada 0,12 s, sem histerese.
- O sprite usava posição subpixel sob zoom 1,35.

**Correção no M04:**
- Pose parada em pé (`walk[0]`); a pose deitada fica só para o sono.
- Cada pose permanece no mínimo 0,22 s.
- Histerese de velocidade suavizada (entra em 6 px/s, sai em 2,5 px/s).
- A direção só inverte após 0,18 s de movimento persistente.
- stalk ↔ chase com faixa de histerese (45/70 px).
- Sprite em pixel inteiro e `snap_2d_transforms_to_pixel`.
- A pose enrolada `rest[1]` foi excluída por estar em escala maior que o corpo.

**Medição** (`tests/flicker_compare.gd`, mesmo cenário, script M03 congelado × M04, 20 s por cenário):

| Cenário | Métrica | M03 | M04 |
|---|---|---|---|
| Vagar entre obstáculos | trocas andar ↔ parado | 11, sendo o "parado" a pose **deitada** | 3, parado **em pé** |
| Vagar entre obstáculos | trocas < 0,22 s | 0 | 0 |
| Limiar de caça | trocas < 0,22 s | 3 | 0 |
| Perseguição | trocas < 0,22 s | 0 | 0 |

No limiar, as trocas de silhueta restantes do M04 são botes repetidos a cada recarga, porque a presa do teste não morre; não são piscadas. O smoke na cena real registrou 0 trocas curtas e taxa máxima de 0,4 troca de pose por segundo.

**Não declarar resolvido no Android antes da confirmação visual do usuário.**

## Mapa, arte e sprites

- **Horta:** os canteiros do Campo 20 eram pintados sobre a estrada principal (célula 28). A horta nativa usa as células 36/37/44, ao sul da estrada, com cerca, portão e caminho próprio. Árvores e pedras foram removidas do recinto. A paridade com o oráculo continua testada com as células originais.
- **Chão por estação:** 4 versões geradas pelo pintor original (`paintGround`) com detalhes naturais. Copas das 4 estações (`copa{s}_{v}` aprovadas) trocam conforme o calendário.
- **Caminhos:** mesma paleta da estrada, bordas irregulares por pixel e junções sem faixa escura.
- **Clipes recuperados do atlas aprovado:**
  - raposa: sono, comer carne, bote;
  - coelho, galinha, vaca, esquilo e cardeal: repouso.
- **Adereços:** comedouro (3 níveis), bebedouro (3 níveis) e fardos de feno. Comedouro e bebedouro mostram a forragem e a cisterna reais.
- **PixelLab:** a conta está em trial com **1 geração restante e US$ 0** de crédito. Não houve geração neste marco, e nenhum sprite aprovado foi substituído.
- **Acervo Gemini (35 pranchas):** continua fora do repositório. Pendente.

## Testes e entregáveis (execução local; CI pendente de acesso)

O push para o GitHub foi recusado (403, app sem acesso ao repositório nesta sessão), então o GitHub Actions não pôde rodar. O workflow `godot-native.yml` foi atualizado para o M04. O script `tools/m04_local_pipeline.sh` reproduz a mesma sequência localmente.

| Item | Resultado |
|---|---|
| `run_tests.gd` (clima, solo/horta, mundo 5 anos, determinismo, save/load, adulteração, pastejo) | `M04_TESTS_OK` |
| Smoke na cena real (portas, interiores, horta, perseguição, piscada, consumo real, ações, água, save) | `M04_SMOKE_OK` |
| `flicker_compare.gd` | tabela acima |
| Capturas reais Linux/Xvfb (14) | manhã, horta após 24 dias, entardecer, noite, verão, outono, inverno com neve, 4 interiores, 3 da raposa |
| Vídeo real (Movie Maker do Godot, 30 fps) | `Ilha_Viva_M04_demo.mp4` |
| APK debug arm64 | exportação local, assinatura conferida com `apksigner`; **sem teste em aparelho físico** |
| Projeto editável | ZIP sem `godot/data` (regenerável pelo importador) |

## Limitações e riscos

- Os módulos do Campo 20 de decomposição de madeira/folhas/fungos, fenologia, reprodução vegetal, fauna florestal (mastro) e frutos ainda não foram portados. A dieta do esquilo e do cardeal usa o folhiço como substituto. Bovinos e aves recebem ração comprada como fronteira explícita quando falta pasto.
- O relógio roda a 1 min de jogo por segundo, com opções 10× e 60×. O metabolismo é contínuo; a demografia é diária.
- Comportamentos novos foram validados por testes e capturas, não por avaliação artística ou em aparelho.
- O save usa a serialização binária do Godot (exata). A portabilidade para outra engine exige um exportador. O resumo JSON acompanha o arquivo.

## Próximos passos (M05)

1. Portar a fenologia e a decomposição detalhada; frutos e mastro para a raposa, o esquilo e o cardeal.
2. Rebanho com balanço de pasto.
3. Culturas adicionais e ferramentas.
4. Lotes de sprites com o acervo Gemini, quando disponível.
5. Validação no S23.
