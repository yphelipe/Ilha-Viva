# Produção do mundo e qualidade | M08 (relatório)
Branch `claude/ilha-viva-m04-continuidade-jfymjf`, a partir de fe79754. Autorização do usuário: lote de **até 80 gerações** (construções 16, ferramentas 24, paisagem 40), tetos e não obrigação; lote de 400 fechado; reserva de 300 intocada. **Consumo: 51** (ferramentas 24, construções 8, paisagem 19). Saldo real 1.827. Guarda atualizado (`tools/pixellab_budget_m06.mjs`: fase `lot2`, categoria `tool_animations`, bloqueio por reserva; 40 autotestes), ledger com `lot2_authorized`, relatório regenerado (`RELATORIO_PIXELLAB_M06.md`).

## Técnicas validadas antes de produzir (e as que falharam)
| Frente | Técnica | Custo | Resultado |
|---|---|---:|---|
| Ferramentas | animação **v3 por texto** a partir do personagem aprovado (`/characters/animations`, 9 quadros: o 1º é a pose em pé) | 1/direção | 1 clipe de 1 direção validado antes; depois 24 gerações (4 ferramentas × 2 corpos × 3 direções, oeste espelhado). Máscaras: cabo e lâmina fora dos materiais (cores exclusivas, abertura morfológica, faixa do tronco, folhas verdes), âncora de pé pelo 1º quadro |
| Terreno | `create-tileset` (pixen, 16 px) + **composição Wang offline** a partir das máscaras do chão original | 1 | grama e caminho muito bons (32 px dava manchas; 16 px segue o traçado); rio ok (degraus de 16 px); neve lisa (substituída por gradação de inverno); **pasto reprovado** (borda preta pesada; 2ª tentativa só contornos finos) |
| Vegetação | `create-image-pixen` sem fundo, 1 sprite | 1 | carvalho, bétula e pinheiro excelentes; arbusto e pedra exigiram nova tentativa com vista "low top-down" + contorno preto; flores vêm com base de terra (recortadas); variantes por estação **sem geração** (matiz das folhas) |
| Construções | `edit-image-pixen` do exterior original com descrição detalhada, mesma tela | 1/estado | forma e pegada preservadas nas 8 edições; a tentativa anterior (M06) falhava por prompt, não por técnica |

## O que entrou no jogo
- **Ferramentas**: enxada (plantar), foice (colher), machado (madeira), regador (regar) nos dois corpos, com o instante de impacto ligado ao efeito no mundo (`impacto` do registro; reserva `pickup` se faltar clipe), aparência, chapéu e cabelo preservados (1.392 quadros de chapéu alinhados, pior 5,4 px).
- **Paisagem**: `ground_s0..3` compostos de tiles PixelLab por estação, árvores/arbustos/pedras/flores/tufos/juncos/toco/samambaia, **vento** (shader de passo inteiro, rajada lenta e chuva), luz existente mantida.
- **Construções**: 4 prédios × estados de abandono/reforma/melhoria (galinheiro, depósito: sprite único; casa e celeiro: as 70–80 fatias de 3 px viram **um sprite composto** com a mesma âncora e ainda revelam o interior), vestimenta de cena por estado, ninho com ovos no interior e cocho em 3 níveis de ração.
- **Comunidade e IA**: ver `COMUNIDADE_IA_M08.md`. **Menu e áudio**: ver `AUDIO_E_MENU_M08.md`.
- **Ciclo rural**: processamento e conservação (3 receitas, despensa = depósito reformado, C/N conservados, mais duração e preço), meta "Despensa cheia", seção "Despensa" no menu.
- **CI**: novos testes (`acoes`, `ia`, `estados`, `cutscene`), etapas `paisagem_props/paisagem_ground`, ZIP editável com `tools/` e `REBUILD_GODOT.md`, publicação do release com repetição.

## Testes (locais, ambiente reconstruído do zero)
`run_tests`, `gait`, `hero`, `appearance` (1.392 quadros de chapéu, 464 de cabelo), `acoes` (288 quadros), `progress`, `cutscene`, `ia`, `estados`, `campaign` (+ processamento), `smoke`, `smoke --campaign`: ver `CHECKPOINT_CONTINUIDADE.md` (CP-57) e CI. **Teste automatizado aprovado não é aprovação artística.**

## Evidências
`qa/m08/evidencias/` : ferramentas (3 painéis), paisagem (estações em cena, validações), construções (estados do anexo, casa e celeiro), estados em cena, moradores (conversa e inspetor), menu, vídeos (`demo_m08.mp4`: menu → ferramentas → conversa; `cutscene_chegada_m07.mp4`).

## Limites e pendências reais
Nada foi aprovado pelo usuário; nenhum teste em Android físico; áudio provisório sem revisão; 2 tilesets de pasto reprovados; cercas, portões, pastagem, margens, interiores dos anexos, sono/pesca/nado/transporte, penteados femininos/barba, cinco animais antigos e arte própria dos moradores continuam pendentes; o release do CI falhou duas vezes com HTTP 403 intermitente (testes passaram; passo de publicação agora repete e não bloqueia o APK).

## Autoteste do fluxo real (`--campaign --fluxo`, com display) e defeitos que ele encontrou
Menu principal → Novo jogo → criador → confirmação → cena de chegada automática → controle devolvido → conversa com moradora → inspetor F9 → save/load (`M08_FLUXO_OK`, também no CI). Em seu primeiro uso achou **dois defeitos que os testes sem cena não pegavam**: (1) "Novo jogo" apagava a aparência e a migração de saves antigos a marcava como confirmada (o criador nunca abriria); (2) a campanha nova começa no **dia 100** do calendário, então as condições `dia ≤ 1` das cenas nunca disparariam no jogo real; as condições passaram a usar progresso (noites dormidas) e o teste de cutscene simula o calendário em 100+.

## Atualização M09.2 (CP-59)
Pecuária de vacas (`campaign.gd`: compra/feno/leite/ordenha/queijo/bem-estar; `fauna_eco.gd`: `spawn_cow`, `_milking`, flag `dairy` separada de `lactating`, que é recalculada todo dia), pesca (`fish_daily/fish_attempt`; livro aquático `carbonOut/nitrogenOut`), sono deitado, aba Aldeia, porteira. Lição técnica: `lactating` era zerado a cada dia (leite nunca sairia); testes de pecuária e pesca provam o efeito comparando mundos com e sem a intervenção. Detalhes e números em `PAINEL_PRODUCAO_E_CONCLUSAO.md` (CP-59).
