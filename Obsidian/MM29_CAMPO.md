# MM29 · Cartas de campo

12/12/2026 · novo-rpg/mm22c-codex · origem 3719cd8 · jogabilidade 2699030 e 8a87ac9 · produção 9f8cfb8 · interface e testes 1a873c7 + a9e7d13. Usar o conjunto completo a partir de a9e7d13. O teste de abertura exige a correção do índice de espera desse commit.

## Como experimentar no jogo

- Comece uma carreira e lavre o primeiro canteiro. Observe o custo acima da personagem. A enxada só debita no impacto. Vale para os dois protagonistas, inclusive regador, colheita e três ferramentas de coleta. O plantio sem clip continua imediato.
- Abra **Planejar → Pesca** para comparar espécies, valor e reposição nas três margens. A carpa desacelera na curva, o bagre procura o fundo e a truta repousa 180 ms antes do arranque. No duelo, a dica muda após 2,5 s. O peixe continua sujeito à população local.
- **Amigos** mostra conversa, presente do dia e limite da semana. Volte a falar com Lúcia quando tiver pintinhos, com Bento levando bolinho de bagre e com Teo na chuva após receber a vara. Fora da feira, esses reencontros usam o estado atual e preservam a pontuação diária.
- No amanhecer seguinte às condições abaixo, abra **Diário → Cartas**. A botânica Ria envia três notas independentes. A leitura entrega o anexo uma vez. A releitura recalcula o rodapé e oferece um atalho. As cartas funcionam na carreira sem instalar a personagem no mapa.

| Carta | Condições acumuladas | Anexo | Consulta |
|---|---|---|---|
| Uma folha na rede | 2 pescarias bem-sucedidas e 1 colheita | 1 flor | Maior aumento de população pescável se a margem descansar |
| Sementes na dobra | 5 colheitas e 100 de amizade com Lúcia | 2 sementes de tomate | Janela de 6 noites com rega diária |
| Pegadas no viveiro | 2 galinhas e 3 colheitas | 2 rações | Necessidade das aves e estoque na mochila |

| Menu | Correspondência |
|---|---|
| ![Pesca](evidencias/mm29/base/pesqueiros.png) | ![Margens](evidencias/mm29/base/ria_margens.png) |
| ![Amigos](evidencias/mm29/base/amigos.png) | ![Ninho](evidencias/mm29/base/ria_ninho.png) |

## Revisão para Yan · somente no ensaio

Originais PixelLab, sem promoção. Na primeira coluna está a cena ativa. A segunda usa o projeto temporário ou uma camada de comparação. A câmera e os pontos de apoio são os mesmos.

| Base | Proposta |
|---|---|
| ![Lago](evidencias/mm29/lago_inverno_base.png) | ![Geada](evidencias/mm29/lago_inverno_ensaio.png) |
| ![Campo](evidencias/mm29/campo_outono_base.png) | ![Barro](evidencias/mm29/campo_outono_ensaio.png) |
| ![Praça](evidencias/mm29/praca_outono_base.png) | ![Borda](evidencias/mm29/praca_outono_ensaio.png) |
| ![Baobá](evidencias/mm29/base/baoba.png) | ![Tronco](evidencias/mm29/ensaio/baoba.png) |
| ![Oclusão](evidencias/mm29/base/copa.png) | ![Sob a copa](evidencias/mm29/ensaio/copa.png) |
| ![Bento](evidencias/mm29/base/bento.png) | ![Identidade da MM28](evidencias/mm29/ensaio/bento.png) |
| ![Queijo](evidencias/mm29/base/mochila.png) | ![Pilha com 12](evidencias/mm29/ensaio/mochila.png) |

**Gelo e caminho.** A variante névoa ainda tem listras. Preferir escarcha. A grade dupla consulta ruído contínuo nos quatro cantos com semente 2903. A máscara da margem recorta o gelo sem alterar a colisão. A modulação fria reduz o bege. Restam contornos claros em ilhas de geada. Barro recorta a grama pela relação vermelho/verde e conserva parte do relevo da trilha inicial. Avaliar a borda escura e as interrupções perto de pontes, praça e água antes de expandir as estações.

**Baobá.** A primeira silhueta útil mede 49×72. A segunda mede 50×73 e alarga o tronco. A troca em toda a mata é só um teste de volume e oclusão. Para um marco singular, selecionar uma árvore e validar a pegada. A copa continua compacta.

**Bento e cultivos.** A tentativa de expressão com mesma semente e paleta [mudou a barba](../art_rejeitados/mm29/bento_feliz_mm29.png). Parar a série até autorização do retrato neutro como referência. O [tomateiro](../art_rejeitados/mm29/tomate_folhas_mm29.png) mudou de Pixen para Pixflux com negativo explícito, descrição de folhas, paleta forçada e margem. A terra castanha gera alerta de vermelho, a planta mede 22×26 e a sobreposição é 0,373. Rejeitado. A rebrota segue bloqueada até provar copa adulta sem frutos e base alinhada. O queijo da MM28 passou pela mochila temporária. Obras cobre leite, espera, coleta, pilha cheia e save. Ainda requer aprovação do ícone.

### Ria em movimento

| Caminhada | Diálogo |
|---|---|
| ![Ria](evidencias/mm29/ria_trilha.png) | ![Retrato](evidencias/mm29/ria_conversa.png) |

O protótipo isolado usa 8 giros, 32 quadros de caminhada sem espelhar e retrato próprio. O lenço ocre e a jaqueta azul unem as escalas. Conferir olhos na caminhada frontal. Rotas com chegada e saída, chuva, fim de semana, amizade em quatro níveis, aniversário e presentes. Os primeiros alvos (64,9) e (30,18) colidiam. Os substitutos (64,11) e (30,19) passaram. Faltam paginação de Amigos para o quarto morador, migração de vínculos e validação da convivência na feira antes de instalar.

### Interiores sob trava

| MM28 | MM29 |
|---|---|
| ![Oficina](evidencias/mm28/oficina_600.png) | ![Bento em serviço](evidencias/mm29/oficina_780.png) |
| ![Cozinha](evidencias/mm28/cozinha_comunitaria_600.png) | ![Preparo](evidencias/mm29/cozinha_comunitaria_780.png) |
| ![Recepção](evidencias/mm29/oficina_1080.png) | ![Refeição](evidencias/mm29/cozinha_comunitaria_1200.png) |

Oficina com prensa, cavalete, ferragens, madeira, bancadas, estoque, arquivo e recepção. Cozinha com água, farinha, prateleiras, forno, preparo, balcão e seis assentos. Portas, paredes altas, janelas e dois pontos de luz por ambiente. Foram reaproveitadas peças existentes, inclusive bancada no lugar do torno. Bento percorreu 12 paradas e Lúcia 14, com espera por posto ocupado, cliente no balcão e verificação de colisão. As salas ainda precisam de acabamento coeso, móveis próprios, atendimento público e integração com saves. A oficina e o serviço da praça no APK continuam nas plantas anteriores.

## Produção, custos e procedência

Saldo REST inicial 912,6. Verificação individual dos dois UUID da MM28 e dos oito da MM29 em GET /background-jobs/{job_id}. Todos concluídos. IDs terminados em :sync são registros locais de chamadas síncronas. Nenhuma das seis gerações anteriores foi repetida. A API recusou target_palette no modo standard com HTTP 422 e custo zero. Não houve troca automática para pro.

| Lote | Débito MM29 | Acumulado | Composição nova |
|---|---:|---:|---|
| H2 | 5 | 44,2 / 185 | 3 terrenos, 1 expressão e 1 cultura |
| H3 | 18 | 19 / 180 | 2 baobás, 10 pelo estado de Ria, 4 pela caminhada, 1 retrato e 1 fauna |

Saldo final verificado **889,6**, reserva 300, pendências locais zero. 14 chamadas liquidadas e 94 PNGs no [manifesto](../godot/art/MANIFEST.json). 91 candidatos e 3 rejeições, incluindo camaleão com 69% da borda preta e 46,9% fora da paleta. Consultar [ledger](../ledger/pixellab_ledger.json) antes de qualquer outra geração. O saldo disponível não amplia o teto de categoria. H2 personagens está em 33,2/40.

## Engenharia aplicada

[Estudo reproduzível](evidencias/mm29/estudo.txt) sobre agregados autorizados da biblioteca MM17. Não havia novo APK fonte montado. O estudo cruza distribuições já decodificadas e testes novos do Ilha Viva. Nenhum código, sprite ou mapa comercial foi extraído ou incorporado.

- AlwaysFront ocorre em 89/134 mapas com Paths e 15/125 sem a camada. A associação não prova como o motor ordena os objetos. No ensaio separamos máscara de terreno, copa e apoio no chão. Conferir a passagem sob o baobá.
- Decoração, quadros e tapetes somam 68,2% do catálogo estudado. A contagem de tipos não mede ocupação de sala. Separar ornamentos e sólidos deixou 206/252 células de chão livres na oficina e 125/167 na cozinha.
- A média de 3,78 etapas temporizadas por entrada inclui remissões. O maior roteiro tem 4,88 vezes a mediana de segmentos. Ria usa horários distintos e pequenas intervenções opcionais. As cartas combinam dois requisitos cada e independem de ordem. Nas coleções estudadas há 20 alternativas acima das vagas. Aqui as recompensas evitam criar um ciclo de renda infinita.
- Consulta ao XML gerado por Godot 4.6.3 com --doctool, incluindo Animation.TYPE_METHOD, AnimatedSprite2D.frame_changed e CanvasItem.y_sort_enabled. O acesso web à documentação retornou 403. O jogo usa quadros por tempo. O evento atravessa um limiar em segundos, inclusive num salto de 910 ms, em vez de depender da observação de um índice exato. A intenção é retirada antes da transação. Energia, alvo, ferramenta e contexto são revistos. Perda de foco ou mudança de dia cancela.
- [Direita](evidencias/mm29/contato_dir.png), [esquerda](evidencias/mm29/contato_esq.png), [frente](evidencias/mm29/contato_baixo.png) e [costas](evidencias/mm29/contato_cima.png) mostram os dois protagonistas, índice escolhido em verde. A ação usa a mediana dos pés da caminhada. Não usar a ponta da ferramenta como pivô. Roupa, rosto, cabelo e chapéu permanecem os originais. A leitura do rosto no personagem masculino e o contato de costas ainda merecem revisão artística.
- [QA](evidencias/mm29/qa.txt) e [jogada local](evidencias/mm29/jogada.txt) com 288 verificações e 74 fotos. O teste gráfico usa Mesa llvmpipe, sem equivalência com o S23. A CI intermediária 49000134701 falhou na etapa gráfica sem log disponível nesta sessão. O boot intermediário passou. Conferir os workflows no SHA final.

## Reprodução sem cobranças

Na raiz, com Godot 4.6.3 importado, Python e display OpenGL. Usar uma pasta vazia e perfil de teste.

```bash
export MM29_OUT="$(mktemp -d)"
python tools/estudo_mm29.py
python tools/ambientes_mm29.py > "$MM29_OUT/plantas.json"
MM28_OUT="$MM29_OUT" godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/turnos_mm28.gd" -- "$MM29_OUT/plantas.json"
godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/cena_mm29.gd" -- --saida="$MM29_OUT"
godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/contatos_mm29.gd"
AMOSTRAS=mm29 bash tools/amostras_mm28.sh "$MM29_OUT"
python tools/ria_mm29.py
godot --headless --path godot -s res://scripts/tests/mm29_tests.gd
```
