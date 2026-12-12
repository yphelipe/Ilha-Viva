# MM30-J2 | Caderno de gostos dos moradores

12/12/2026. Base de integração 07cdf04da25843335b140830c144fdace8dea66f (arquitetura Codex 68b010c + memória de acontecimentos Jarbas). Candidata para CI combinada; não sobrescrever novo-rpg/mm22c-codex.

## Estudo novo da referência, com aplicação

APKS Stardew Valley Android 1.6.15.3 (245) recuperado anteriormente da Library. Nesta rodada, nova leitura direta das 12 variantes de assets/Content/Data/NPCGiftTastes*.xnb, com descompressão e leitor de dicionário string/string. Cada variante tem 39 entradas. A base sem sufixo contém 34 perfis individuais com 11 campos delimitados (cinco pares reação/seletores e terminador) e cinco categorias universais. Os campos de seletores dos perfis individuais somam 205, 282, 158, 114 e 20 entradas posicionais, 779 ocorrências ao todo. São ocorrências, não 779 itens exclusivos. A documentação pública distingue IDs de objeto, categoria e tags; confirma também a descoberta progressiva de preferências pelo registro de presentes na aba social.

Fontes consultadas em 12/12/2026:
- https://stardewvalleywiki.com/Modding:Gift_taste_data
- https://stardewvalleywiki.com/Modding:NPC_data
- https://stardewvalleywiki.com/Friendship

Aplicação autoral no Ilha Viva: manter gostos, regras, preços, amizade e textos próprios dos quatro moradores. Separar uma dica já disponível no menu de uma reação que o jogador realmente observou ao presentear. Não importar textos, seletores, personagens ou algoritmos comerciais. Não introduzir decadência de amizade, novo custo ou alteração de calendário neste pacote.

## Entrega jogável candidata

Amigos -> Presentes em cada ficha, inclusive Ria na segunda página. O caderno registra item, reação observada, quantidade de entregas bem-sucedidas e último dia absoluto, mostra quantidade na mochila e pagina os registros (quatro por página, por recência). Dicas antigas continuam acessíveis no caderno e não aparecem como entregas feitas. Navegação é consulta pura. O primeiro registro começa a partir da versão que instala o sistema; saves anteriores não ganham histórico fictício. Ainda não há descoberta de novas pistas por bilhetes ou terceiros nem quinto nível de reação. Isso não é romance/casamento.

memoria_presentes.gd usa chaves opcionais limitadas ao catálogo e ao morador, em progresso.stats: contagem, último dia e reação efetivamente retornada. FarmSim registra após entrega concluída e dispatcher; tentativas negadas, limites semanais e falta de itens não geram descoberta. A validação rejeita chaves desconhecidas, trio incompleto, reação/data inválidas e contagens acima dos presentes registrados no contador histórico. Preserva compatibilidade de saves e não altera a versão do schema.

Testes adicionados: memoria_presentes_tests (entregas, recusa diária/semanal, Ria, reações negativas, segunda semana, JSON, adulteração, legado), UI tests (abertura por botão, diferença entre dica e reação, layout, consulta sem mutação). A suíte entra na CI. A execução final no Godot/CI ainda é necessária; nenhuma arte, saldo ou ledger alterado e nenhum teste físico Android realizado nesta rodada.

## Handoff

Integrar apenas após CI combinada verde e checar o HEAD do Codex. Não restaurar arquivos antigos sobre trabalho concorrente. Manter diretriz de identidade arquitetônica, orçamento e aprovação visual de Yan. Próximos estudos devem virar sistemas reais e não apenas novas páginas de relatório.
