# MM21 | Expansão do mundo vivo: Mata dos Baobás (11/12/2026)

Branch `claude/novo-rpg-base-limpa`. Primeira região nova funcional do mundo, **sem uma única geração PixelLab** (só ativos já aprovados no MANIFEST; saldo 921,6, reserva 300 intacta, trava de interiores ativa).

## O que existe agora
- Mapa **128×38** (era 80×38). Coordenadas antigas estáveis; a estrada de terra da vila (linhas 19-20) continua pela borda leste e entra na mata (`placa` "Trilha da Mata dos Baobás" em 80,21).
- **Ferramenta determinística** `tools/expandir_mundo_mm21.py` (semente 2121, idempotente, BFS de alcance): terreno por ruído de valor, trilhas sinuosas (Chaikin + discos de raio variável, borda irregular), vegetação por **manchas** (ruído + disco de Poisson, sem fileira), valida alcance (1172/1180 células andáveis) e quebra automaticamente fileiras de 4 árvores com passo regular.
- **Geografia**: tronco de trilha (largura 3) que se bifurca em 4 trilhas estreitas; **clareira da manhã** irregular (flores silvestres, girassóis, banco de tronco, placa); **lago interno** alimentado por riacho que nasce na borda leste e termina nele (nada fica isolado); **enseada** ligada ao mar do sul; **savana dos baobás** (baobás espaçados ≥5 células, acácias, aloés, pedras, capim de foice); **floresta densa do norte** (tamarindo, pandano, ravenala, bambu, rafia, mangueira, bananeira) com sub-bosque de arbustos e clareiras de ruído; **faixa costeira** de coqueiros/pandanos; **pedral seco** (pedra, pedra grande, acácia rala); **acampamento do coletor** (lenha, barril, banco, varal, caixote, tocos) sobre um pátio de terra batida.
- **Atividades reais**: coleta com a mão de `aloe` (rebrota 7 dias; venda 26; único item novo — o catálogo inteiro tem de caber na mochila 12×3 sem páginas, regra do teste `economy_tests`; fibra de junco e broto de samambaia foram descartados por isso e juncos/samambaias ficam como ambiente), listado em Coleções/Natureza; capim de foice (ração, rebrota 6) e galhadas (madeira, rebrota 5) como na fazenda; 6 placas de descoberta + textos de lugar nos objetos do acampamento.
- **Circulação**: o Teo ganhou duas visitas por agenda de dados (`teo_enseada_mata`: verão/outono, ter/sáb, sol → enseada 93,27; `teo_lago_mata`: primavera/inverno, sex, sol → margem do lago 108,10), andando pela estrada, 25 s de caminhada, sem teleporte.
- **Quebra de fileiras do mapa original** (`tools/quebrar_fileiras_mm21.py`, idempotente): 18 cadeias de 4+ árvores com passo regular nos cinturões de borda → 2; 41 árvores deslocadas, 16 retiradas (clareiras). Melhora **parcial**: a coluna de pinheiros do limite oeste ainda lê como cinturão.

## Prova (pente-fino)
- `mata_baobas_tests` **59/0** (CI: `MATA_BAOBAS_OK`): estrutura 128×38, ≥250 objetos, 22+ tipos, nada em trilha/água, zero fileiras, lago/trilhas, **caminhada real** (mover/colisão do jogo) estrada→acampamento/clareira/enseada/margem/pedral e retorno, travessia da antiga borda (x=79), placas, coleta com a mão do aloé (item/XP/energia/estatística, rebrota exata, save/load), Coleções, catálogo ≤36 itens, agenda do Teo andando sem salto >3,6 px, pasto do rebanho intacto.
- Regressões: ui 334/0 (teste da mochila agora tolera paginação), economy 37/0 (catálogo cabe sem páginas), agenda_povoado 158/0, mm11 152/0, gado 51/0, rebanho 51/0, colisoes_atores 9/0, check_mapa_estrutura/implantacao/art/escala/ci_yaml OK.
- Capturas reais em cena (1170×540, xvfb/OpenGL): `Obsidian/evidencias/mm21/` (trilha, clareira, savana, acampamento, enseada, floresta, pedral, costa; antes/depois da borda oeste).

## Limitações e pendências (cumulativas)
- Julgamento Stardew (IV-21): a mata tem densidade, trilhas e atividade comparáveis a uma região secundária de Stardew, mas **não verificado como superior**; nenhuma aprovação artística (Yan aprova, Jarbas audita). Baobás grandes não aparecem como marco visual (arte 44×56 pequena frente às acácias); marco vertical/mirante pendente.
- Lêmures: a arte existente (`lemure_f1/f2`) está **rejeitada por escala**; a clareira só os cita em texto. Fauna da mata depende de nova produção PixelLab (autorização/lote).
- O aloé some ao colher (reaproveita a arte da planta); estado "colhido" visual próprio e ícone do item pendentes (`aloe` em `sem_icone`). Mais itens de coleta exigem ampliar a mochila (cap. 36 atingida).
- Sem ponte (riacho termina no lago; não há travessia), sem NPC residente novo, sem edifício novo; a enseada pesca com a mesma regra da lagoa.
- Não testado em aparelho S23. APK: ver CI.
- Acabamento masculino (rosto/ferramentas) **não iniciado** nesta macromissão (exige geração paga PixelLab; permanece pendente).

## CI remoto
Run 48844944564 (commit f9fc026): `testes` success, `apk` success (artefato `Fazenda-APK-debug`). Um run anterior (48844676027, 649f5eb) falhou no passo `Layout do mapa` porque o CI regenera o mapa por `tools/make_layout.py` e exige `git diff --exit-code`; causa corrigida encadeando os remendos MM21 ao final de `make_layout.py`. Também o QA em cena estourava o tempo (busca de margem de lagoa com BFS por célula de água); otimizado em `qa_play.gd`. Sem teste em aparelho S23.


## MM21-F | Ultimo refinamento antes do Codex (11/12/2026)
Entregue na branch `claude/novo-rpg-base-limpa` (commits `50d737b`, `6a0045a`). Tudo PixelLab, nada aprovado artisticamente (Yan aprova; Jarbas audita).
- **Icones leite e aloe** (H2 objetos_ui, 2,0 creditos observados): `sprites/icone32_leite.png` (14x25) e `icone32_aloe.png` (15x23), pixflux 32x32 so com texto. Integrados em `ui_tests.gd` (`com_icone`; `sem_icone` agora so `semente_nabo`, `queijo_fresco`). Limitacao: o aloe tem contraste baixo sobre o slot escuro; candidato, comparar lado a lado no jogo.
- **Aloe colhido** (H2 vegetacao_terreno, 1,0 credito): `sprites/aloe_f2.png` (26x25). `world_view.gd` (`_aloes`) troca f1<->f2 pelo estado do recurso, mantendo a mesma base/centro (antes o objeto sumia). Honesto: o f2 gerado e uma roseta sem a espiga laranja sobre terra nua, NAO um toco cortado; le como "colhido/rebrotando" mas e fraco. Retentar com outro prompt custa 1 credito. Regressao: `mata_baobas_tests` 61/0 (existencia/escala f2 + wiring) e QA em cena `QA_FIM falhas=0`.
- **Mata - sombras**: alfa/raio das sombras de contato de baoba, tamarindo, pandano, ravenala, palmeira_rafia, coqueiro, acacia, aloe aumentados (alfa 0,18-0,22 -> 0,26-0,30). Evidencia: `evidencias/mm21/mata_04_savana_baobas_sombras_f.png` (6532 px diferentes do antes; efeito sutil). Bases de arvore: medidas, todas com folga 0 abaixo do sprite (ancora "pe" correta); escala NAO alterada (proibido reescalar arte).
- `regua_escala.json`: +3 classes (`aloe_f2`, `icone32_leite`, `icone32_aloe`); check_escala OK.
- **Creditos MM21-F**: 3,0 (saldo 921,6 -> 918,6; reserva 300 intacta; trava de interiores ativa).
- **NAO feito (pendente cumulativo)**: refino do personagem masculino e consistencia das ferramentas (exige rig PixelLab ~10 + animacoes; nao cabia no limite semanal); lemures/fauna da mata; baoba monumento; ponte; S23 nao testado; inventario fica com o Codex (catalogo = 36 itens = capacidade da mochila).
