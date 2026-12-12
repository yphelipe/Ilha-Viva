# MM28 · O caderno de família

12/12/2026 · `novo-rpg/mm22c-codex` · MM27 em `3f8affc` → originais em `d5b033c` → jogo em `0eb336d`.

## No APK

Na carreira, abra **Amigos → Caderno de família**. O botão inferior indica a próxima parada. As outras rotas apontam para os prédios, mesmo quando o morador saiu. Leve três madeiras à cozinha da praça, das 8h às 18h em dia sem feira. Abra Caderno e confirme. Na oficina aberta, termine a capa no torno da esquerda. Se houver uma medida da praça pendente, ela tem prioridade. Interaja outra vez.

Escolha a ordem das visitas. Fale de perto, fora da feira, toque em **Receita de família** e confirme a entrega. Cada pessoa conta uma lembrança, ganha até 15 de amizade e ensina uma técnica permanente no fogão. A visita não consome o presente normal.

| Pessoa | Entrega única | Técnica em casa | Insumos por lote | Resultado base |
|---|---|---|---|---|
| Lúcia | 1 nabo | Ração da horta | 1 nabo e 1 milho | 25 rações |
| Bento | 1 ovo | Ensopado de milho | 1 milho e 2 ovos | 1 ensopado |
| Teo | 1 bagre | Caldo da foz | 2 bagres e 2 flores | 1 caldo de peixe |

Volte à cozinha da praça para partilhar a cópia e escolher **3 adubos ou 12 rações**. Sem prazo. Não há retirada automática. Se faltar espaço, a escolha continua disponível. O estoque usa a transação comum com qualidade. A cronologia fica em progresso.stats, sem alterar a versão do save. As receitas respeitam lotes, despensa e benefícios anteriores. No preço base, ensopado vale 82 para 94 em insumos e caldo vale 60 para 72. As 25 rações custariam 100 pela proporção do pacote de seis, frente a 110 em insumos. A vantagem é poder trocar excedentes em casa.

![Roteiro de visitas](evidencias/mm28/rotas.png)
![Escolha da horta ou dos animais](evidencias/mm28/caderno.png)

## Produção PixelLab REST

O saldo inicial de 918,6 conferiu com o livro de gastos. O esquema oficial expõe a consulta individual de jobs. A coleção /background-jobs retornou 404, assim como o ID histórico consultado. Os catálogos de terrenos, personagens e objetos responderam. Não havia reserva local pendente. Foram feitas seis chamadas em série via pl.paid, com custeio observado e conferência do saldo. As duas assíncronas concluíram e as outras quatro foram síncronas. O custo é por geração, mesmo quando os 16 PNGs referenciam a mesma cobrança.

| Lote | Destino | Custo | Triagem |
|---|---|---:|---|
| H2 | gelo_mm28 | 1 | 16 peças, fissuras com repetição regular demais |
| H2 | tomate_rebrota_mm28 | 1 | Rejeitado. Fruto vermelho, 68% de borda preta e 63,3% fora da paleta |
| H2 | icone_queijo_fresco_mm28 | 1 | 22 × 20, conferir o tom da borda e a quantidade |
| H3 | baoba_marco_mm28 | 1 | 53 × 71, abaixo do alvo de 72 a 80 de altura. Tronco ainda esguio |
| H2 | retrato_bento_mm28 | 1 | 52 × 61, boina e bigode legíveis. Apenas expressão neutra |
| H2 | trilha_outono_mm28 | 1 | 16 peças, contraste amarelo forte contra o solo |

Novo saldo real **912,6**. Reserva **300**. Pendências locais **0**. Gasto acumulado H1 118,6/170, H2 39,2/185, H3 1/180, H4 0/145. [Auditoria dos hashes e das cobranças](evidencias/mm28/estudo.txt). Os candidatos estão fora dos recursos ativos do APK. [Tomate arquivado](../art_rejeitados/art_candidatos__mm28__H2_tomate_rebrota_mm28/tomate_rebrota_mm28.png).

## Comparações no Godot

À esquerda está o jogo. À direita estão os ensaios externos com as candidatas, sem promoção no manifesto. As imagens usam a mesma câmera por par. Abra em tamanho original para avaliar pixels.

| Base | Ensaio |
|---|---|
| ![Lago](evidencias/mm28/lago_inverno_base.png) | ![Gelo na Mata](evidencias/mm28/lago_inverno_ensaio.png) |
| ![Lagoa](evidencias/mm28/lagoa_inverno_base.png) | ![Gelo na fazenda](evidencias/mm28/lagoa_inverno_ensaio.png) |
| ![Campo](evidencias/mm28/campo_outono_base.png) | ![Trilha](evidencias/mm28/campo_outono_ensaio.png) |
| ![Praça](evidencias/mm28/praca_outono_base.png) | ![Faixa de transição](evidencias/mm28/praca_outono_ensaio.png) |
| ![Baobá](evidencias/mm28/base/baoba.png) | ![Marco](evidencias/mm28/ensaio/baoba.png) |
| ![Atrás do baobá](evidencias/mm28/base/copa.png) | ![Oclusão](evidencias/mm28/ensaio/copa.png) |
| ![Conversa](evidencias/mm28/base/bento.png) | ![Retrato](evidencias/mm28/ensaio/bento.png) |
| ![Mochila](evidencias/mm28/base/mochila.png) | ![Queijo](evidencias/mm28/ensaio/mochila.png) |

## Ambientes em avaliação

As duas plantas receberam paredes altas, pisos, móveis, portas internas e turnos com o motor de residência. A equipe aguarda quando o destino está ocupado e retoma o percurso. Há um cliente parado no balcão. No teste de Bento, o trajeto inclui escritório, depósito, bancada, torno, ferramentas e atendimento. Lúcia passa por caixas, prateleira, preparo, fogão, balcão e três mesas. A primeira disposição escondia os rostos atrás de balcões altos. A revisão usa móveis mais baixos. Há diferença de acabamento entre recortes, e a bancada ainda representa o torno. Faltam arte específica, ajuste das pegadas ao desenho, validação de serviços com público em movimento e migração de saves. Os dois ensaios ficam isolados. O APK mantém a oficina e a barraca existentes.

| Durante o turno | Atendimento |
|---|---|
| ![Torno](evidencias/mm28/oficina_600.png) | ![Recepção](evidencias/mm28/oficina_720.png) |
| ![Fogão](evidencias/mm28/cozinha_comunitaria_600.png) | ![Refeitório](evidencias/mm28/cozinha_comunitaria_900.png) |

## Estudo aplicado

Análise própria em [estudo_mm28.py](../tools/estudo_mm28.py) dos agregados autorizados [Android 1.6.15.3](../referencias/stardew_valley/biblioteca_mm17/). A biblioteca montada não continha o APKS. Não houve nova extração de binários ou uso de conteúdo da referência no gerador.

- Cruzamos as combinações de camadas. AlwaysFront aparece em 89 de 134 mapas com Paths e em 15 de 125 sem Paths. A associação não prova a função de cada camada. No ensaio local separamos máscara de material, circulação e oclusão. O primeiro ensaio sobrepunha o calçamento. Agora preservamos serviços, praça e canteiros. Os dois conjuntos têm o material especial em llll. O gelo usa o contorno da água na margem. Os 13 registros de FloorsAndPaths com textura de inverno reforçam a utilidade de separar estação e conectividade.
- A referência agrupa 24 entregas em 66 missões e 7 grupos com escolha parcial em 31. Aplicamos três páginas independentes, encontros em ordem livre e uma escolha final com confirmação. No piloto de interiores, espera e deslocamento são estados distintos. As 2,78 pausas por fala são uma razão de frequências, sem inferência de duração.
- Modelamos os 432 quadros de ferramenta nos dois protagonistas. A 12 atualizações regulares por segundo, 96 quadros ficam sem amostra. A 15, 24, 30 e 60, todos são amostrados. Isso não mede atraso real nem comprova contato físico. O jogo ainda confirma a ação antes da animação. O bloqueio usa a duração do clipe. A marcha do zebu usa distância. A rota de abrigo durou 78 s de simulação. Os cinco grupos de peixes de vara da referência não foram importados.
- A referência distingue 16 culturas de rebrota entre 50. Mantivemos o tomate bloqueado. A máscara candidata alcançou sobreposição de 0,70 e base centrada, mas a triagem visual mostra um fruto inteiro no lugar da copa adulta.

## Evidências e reprodução

[23 suítes locais e desempenho](evidencias/mm28/qa.txt) · [CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/48994393875) · [Boot API 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/48994393881) · [APK ARM64 de depuração com boot validado](https://github.com/yphelipe/Ilha-Viva/actions/runs/48994393881/artifacts/16625266896).

Godot 4.6.3 Linux, OpenGL llvmpipe, 1170 × 540 no desempenho. Boot 1958 ms, p95 parado 26,12 ms e andando 23,28 ms, 371 chamadas de desenho, 2460 nós antes e depois. Caderno passou em 55 verificações sem tela e 57 com capturas. A inicialização Android foi em emulador. Sem teste físico no S23. O proxy respondeu 403 ao download local do artefato do GitHub.

Para repetir os ensaios a partir da raiz com display X, Godot 4.6.3 e dependências de arte instaladas, use uma pasta de saída nova. Nenhum comando abaixo gera arte paga.

```bash
set -eu
out=$(mktemp -d)
export MM28_OUT="$out"
python tools/estudo_mm28.py
python tools/ambientes_mm28.py > "$out/plantas.json"
godot --headless --path godot --import
godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/turnos_mm28.gd" -- "$out/plantas.json"
godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/caderno_tests.gd
godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/cena_mm28.gd" -- --saida="$out"
bash tools/amostras_mm28.sh "$out"
```

## Pendências

Revisão visual de Yan e auditoria independente, fachada com referência autorizada compatível, interiores próprios, residentes novos, expressões e ferramentas, rebrota, fauna malgaxe e acabamento de estações. A verba remanescente de personagens H2 é 7,8, abaixo do custo observado de 10 para um estado. Não repetir fachadas P1 a P7 nem a rota de fauna pequena sem paleta controlada. Nenhum novo casamento ou sistema de filhos foi implementado.
