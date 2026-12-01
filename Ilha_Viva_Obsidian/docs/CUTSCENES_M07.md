# Sistema de cutscenes in-engine | M07
Implementação: `godot/scripts/sim/cutscenes.gd` (dados, condições, persistência, recompensa), `godot/scripts/cutscene_runner.gd` (executor), dados em `godot/design/cutscenes_m07.json`. Sem vídeo pré-renderizado e **sem créditos PixelLab**.

## Contrato
- **Orientada a dados**: cada cutscene é uma lista de passos + condições; tipos de passo validados (`validate_defs`, teste e CI recusam passo/campo/ponto/expressão desconhecidos e cutscene não pulável).
- **Passos**: `fade`, `espera`, `camera` (ponto/zoom/duração), `dialogo` (legenda com avanço por tempo de leitura ou toque/Enter/Espaço), `mover` (herói com animação real de caminhada/corrida), `olhar`, `expressao` (!, ?, …, ♥, ~), `som` (arquivo `res://audio/<id>.wav`; ausente vira "pendente", nunca erro), `luz` (sobreposição contextual), `flag`, `evento` (gancho do jogo), `nota`.
- **Condições de ativação**: `flag`, `dia`, `hora`, `estacao`, `estrutura`, `cutscene_vista` (sequências), `habilidade`, `dinheiro`; `auto` + `prioridade` para disparo automático (uma por vez), `repetivel`.
- **Pulável a qualquer momento** (botão "Pular ▶▶", Esc; toque/Enter avança). Ao pular, o desfecho é aplicado (posição final do herói, flags, recompensa) e nada fica pendente.
- **Persistida no save** (`state.cutscenes`: `played{id:{day,skipped,reward}}`, `flags`), criada sob demanda (saves antigos migram sem alteração; save com dia > 1 não dispara a chegada).
- **Recompensa idempotente**: paga no máximo uma vez, assistindo, pulando ou repetindo; *rever* (replay pelo Diário) não altera estado nem paga.
- **Nunca deixa o jogador sem controle**: saída única `_finish()` restaura câmera do herói, UI, `frozen`/`cinematic`/`acting`; *watchdog* de 150 s força o pulo; duas cutscenes simultâneas são recusadas.
- Rever cenas: aba Diário (▶ por cena, com status não vista/vista/pulada).

## Cutscene piloto: "Chegada à propriedade abandonada"
~40 s: fade de preto com luz quente de manhã e vento/pássaros; panorâmica casa → galinheiro → horta com legendas ("Vale do Amieiro"); o herói olha para a casa, expressão "!" e caminha até a porta; fala final; devolve controle com dica do menu. Dispara após o criador de personagem em partida nova (dia ≤ 1). Fecha com flags `chegada_assistida` e `propriedade_conhecida`.

## Evidências e testes
- `cutscene_tests.gd` (headless): dados válidos, duração da piloto (39,8 s), condições, persistência por serialização do estado, recompensa idempotente (assistir/pular/repetir/replay), ordem por prioridade e sequência A→B. `M07_CUTSCENES_OK`.
- `smoke_m06.gd` seção 5c (cena real): execução completa (câmera/diálogo/expressão/luz/evento executados, herói na porta, controle e câmera devolvidos, som carregado), uma por vez, replay+pular sem alterar estado, pular no início aplica desfecho sem prender câmera.
- Vídeo: `qa/m07/evidencias/cutscene/cutscene_chegada.mp4` (+ quadros). Gerado com `godot --write-movie … -- --campaign --video-cutscene`.
- Limitação: o áudio (`tools/audio_ambiente.py`) é procedural e simples (vento e 7 gorjeios), sem revisão humana; teste em aparelho físico pendente.

## Arquitetura para as próximas cutscenes (somente dados novos)
Primeira noite (`hora`+`flag`), reformas concluídas (`estrutura`), chegada de moradores (`cutscene_vista` + `dia`), clima/tempestade (`estacao`; ganchos `evento`), descobertas (flags de exploração), festivais (calendário), relações (flags + `habilidade`). Falta para moradores: passo `mover` para NPCs (ator ≠ herói) e `dialogo` com retrato; planejado em `ARQUITETURA_COMUNIDADE_FAUNA_M07`.
