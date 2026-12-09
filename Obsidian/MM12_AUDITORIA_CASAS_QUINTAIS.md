# MM12-ID | Auditoria de casas, quintais, povoado e interiores (prioridade alta)

Pedido do Yan (09/12/2026): casas e quintais parecidos, geometria/terreno/composição fracos, interiores parecidos, pouca profundidade de jogo. **Revisão estrutural, não cosmética.**
Regra de aceitação do Yan: *identidade, coerência espacial, função real, diferença clara, naturalidade, leitura profissional*. Nada entra "porque ficou bonito".
Nada abaixo está aprovado artisticamente: tudo é **candidato** até o Yan decidir; Jarbas audita de forma independente. CI verde não é aprovação artística.

## 1. Auditoria do estado ANTES (commit 56ad318)
Evidências em `Obsidian/evidencias/mm12/ANTES_*.png` e `ANTES_casas_lado_a_lado.png`.

| Construção | Arte | Silhueta | Matiz do telhado (terço superior) | Observação |
|---|---|---|---|---|
| casa da protagonista | casa_d 128x104 | frontal longitudinal + empena central pequena | 22° | cabana de toras |
| galinheiro | galinheiro_g8 90x69 | caixa larga e baixa | 10° | telhado de tábuas marrom |
| mercearia (f1) | mercearia_f1 122x94 | **caixa larga e baixa, mesma proporção 1,30 do galinheiro** | 13° | telhado de telhas marrom |
| casa do Teo (f1) | casa_teo_f1 88x76 | caixa larga e baixa | 13° | telhado de telhas marrom |

**Diagnóstico de repetição (medido):**
1. Todas as casas tinham telhado marrom (10–22° de matiz, saturação ~0,5, valor ~0,35) e **a mesma silhueta**: fachada longitudinal frontal com cumeeira horizontal. A mercearia tinha a mesma proporção do galinheiro (distância de silhueta 0,000). Diferença só por cor de parede/porta = o que o Yan proibiu.
2. **Povoado = dois prédios + um retângulo de terra com caixotes/barris/placa.** Praça sem centro, sem função, caixotes e barris repetidos; três placas rosa idênticas; estrada reta até a praça; sem relação trabalho–moradia (o Teo, pescador, morava longe de qualquer água; a feira acontecia no portão da fazenda (38,20), não na praça).
3. **Quintais = mesma receita**: árvores/flores aleatórias e trilha. Nenhuma peça própria do morador, nenhum objeto de ofício, nenhuma micro-história.
4. **Interiores**: casa e mercearia 16x12 com a mesma saída; só dois interiores no mundo; nenhum com objeto que “diz” algo sobre o morador.
5. **Profundidade**: moradores só conversavam; objetos do mundo eram mudos (nenhuma interação contextual de leitura).
6. **Geometria da fazenda**: composteira, caixa de remessa (arte de caixote genérico), cercas e lagoa funcionam, mas o quintal da casa não conta quem mora ali (sem lenha, sem sinal de uso). *A estrada da fazenda já tem ondulação; o trecho do povoado era reto (corrigido).*

## 2. Proposta de reorganização espacial (decidida ANTES da arte)
Princípio: o povoado gira em torno da **praça** (centro); a estrada da fazenda entra por ela; cada lote liga-se à praça por trilha própria e **o quintal conta o ofício**.

| Lote | Morador | Papel espacial | Silhueta/material | Quintal (peças próprias) | Interior |
|---|---|---|---|---|---|
| Mercearia | Lúcia (comerciante) | noroeste, fachada para a praça | corpo largo + **frontão escalonado com tabuleta + chaminé de pedra**, telhado **verde-musgo**, reboco claro, toldo | caixotes de produto, banco de prosa, varal de aventais | 16x12, balcão em toda a largura, catálogo; 8h–20h |
| Casa do Teo | Teo (pescador, tímido) | norte, junto à **lagoa do povoado** | **empena frontal** em ardosia azul-acinzentada, tábuas verticais, **galpão de redes** anexo voltado para a água | rack de peixe, barco encalhado na margem, juncos | 11x9, porta à esquerda, fogão+cesto, mesa de limpar peixe, cama; circulação em L |
| Oficina | Bento (marceneiro, idoso) | leste, estrada de carga | **telhado de uma água** (cunha) em telha vermelha, vão aberto com bancada, escritório lateral | lenha de pinho (2 pilhas), caixas de tábuas, barril de resina | 15x10, bancada-ilha central (anel de circulação), torno, fogareiro, escrivaninha; 7h–18h |
| Cabana abandonada | — (gancho de restauração) | noroeste, fora do circuito | **cume de palha afundado em V + chaminé de pedra torta**, parede caída, trepadeira | cerca caída, arbustos e flores silvestres, pedra | sem entrada (não há interior vazio) |
| Praça | todos | centro orgânico (elipse deformada) | — | poço (centro), barraca de feira, quadro de avisos, banco; feira passa a ocorrer aqui (57,21) | — |
| Fazenda | protagonista | — | cabana de toras (inalterada) | lenha cortada junto da casa; **caixa de remessa reconhecível** (bandeira vermelha) no mesmo ponto (4,9), acesso pelo sul | — |

Geometria: estrada com onda suave → praça orgânica; trilha praça→Teo→margem da lagoa; trilha mercearia→estrada; estrada de carga praça→oficina; cabana abandonada fora de qualquer trilha. Lagoa nova NE com juncos/taboas na margem (habitat). Construções só sobre grama (testado).

## 3. Implementação (substancial, não cosmética)
- **Mapa/terreno**: `tools/make_layout.py` (povoado v2), lagoa do povoado, praça orgânica, 4 trilhas, 4 lotes, 20+ peças, 15+ micro-histórias; layout continua fora do save (save v9 inalterado).
- **Arte PixelLab (lote F, serial, gabarito antes)**: 5 fachadas (Teo v2, oficina, ruína f2, mercearia f5 + f3 intermediária), 2 interiores (Teo, oficina), 9 objetos (poço, banco, rack de peixe, barco, lenha, caixa de remessa, varal, barraca, cerca quebrada), 1 morador (Bento). Gabaritos geométricos autorais em `tools/guia_povoado.py` e `tools/guia_interiores2.py`.
- **Sistemas**: salas genéricas (Teo, oficina) com planta/porta/horário próprios; mecânica **“Observar”** (`ler`: micro-história ambiental, 0 energia); Bento atendente fixo com falas por amizade/estação/clima/presentes; rotina nova do Teo (pesca na lagoa do povoado → almoço na praça → quintal → lagoa da fazenda); feira na praça.
- **Gate permanente de identidade**: `godot/scripts/tests/mm12_id_tests.gd` (160 checagens): arquivos de arte únicos; silhueta ≥ limiar (não só cor); ≥3 famílias de cor de telhado; mercearia fora do marrom da casa; quintal ≥2 peças próprias por lote e conjuntos distintos (Jaccard < 0,5); funções jogáveis; ≥14 micro-histórias ≤ 64 caracteres; interiores com planta/porta distintas; circulação a pé até cada porta/praça/margem; pegadas sem sobreposição e só em grama; ruína sem interior; save/carga/meia-noite dentro das salas; rotina do Teo livre de colisão.
- **O que o gate achou e foi corrigido**: mercearia ≡ galinheiro em silhueta (regerada com frontão e chaminé, 2 gerações); ruína ≈ galinheiro (regerada com cume em V e chaminé); gatilho da cerca inalcançável (movido); rack do Teo colado à oficina (movido); quintal da oficina fino (barril/caixas); `cavalete` saiu como um **cavalo** (rejeitado, 1 crédito perdido, sem repetir porque a categoria objetos_ui já está no teto).

## 4. Evidências comparativas
`Obsidian/evidencias/mm12/`: `ANTES_*` (56ad318) × `DEPOIS_*` (este commit): casas lado a lado, praça, quintal do Teo, oficina, ruína, lagoa, interiores, fazenda; `DEPOIS_familia_arquitetura_amostras.png`.

## 5. Aceitação contra a regra do Yan (estado: CANDIDATO, aguardando Yan/Jarbas)
| Critério | Evidência | Estado |
|---|---|---|
| identidade clara | silhuetas e materiais distintos, testes medem | candidato |
| diferença real | distância de silhueta mínima ≥ 0,081; Jaccard < 0,5 | medido |
| coerência espacial | circulação BFS, pegadas, lotes por função | testado |
| quintal funcional/narrativo | peças de ofício + “Observar” | implementado; cobertura parcial (ver abaixo) |
| integração morador/povoado | Teo à lagoa, Bento na oficina, Lúcia na loja, feira na praça | implementado |

## 6. Limitações e pendências (honestas)
- **Interior da mercearia ainda é 16x12 com a mesma saída da casa** (arte e objetos diferem, planta não): replanejar como L/14x11 (arquitetura restante 7).
- Bento e Lúcia são **estáticos** (sem caminhada); Bento não sai da oficina; o Teo some ao entrar em casa (ninguém dentro da casa).
- Quintais de casa da protagonista e galinheiro seguem simples; terreno/vegetação (25 créditos) e culturas/fauna ainda não iniciados; a ruína não tem missão de restauração.
- Oficina: o “cavalete” foi rejeitado; o pátio usa lenha/caixas/barril. Praça: três placas rosa idênticas ainda existem (arte placa_a).
- A arte do interior da oficina foi **composta localmente** (piso e parede cortados do interior do Teo) após 3 gerações com fundo transparente (`tools/compor_interior.py`); aceitar ou regerar fica para o Yan.
- Nada testado em S23; CI/APK dos commits recentes ainda não verificados; nenhuma arte aprovada.
