---
name: ilha-viva-playtest
description: Usar ao retomar Ilha Viva ou RPG Madagascar para testar jogabilidade, controles Android, colisões, interiores, orientação e missões, corrigir regressões ou avaliar se uma versão pode ser aprovada.
---

# Ilha Viva | Teste de jogador

Conferir AGENTS.md, checkpoint, branch e alterações paralelas antes de editar. Consultar o roteiro de experiência da issue 14 e os critérios da etapa atual. Preservar partidas e usar uma carreira de teste independente.

## Começar como jogador

- Fazer a primeira tentativa com apenas as pistas disponíveis na tela. Registrar o que o objetivo pede, o caminho escolhido, a primeira hesitação, tentativas e resultado. Se já conhecer a solução, declarar a limitação e reservar a validação de descoberta para jogador sem roteiro.
- Na Vigia, verificar se a indicação após marcar a baixa deixa claro quem procurar, onde e quando. Avaliar a recuperação pelo diário após fechar o aviso. Tratar confusão prevista como hipótese até observar o percurso.
- Repetir como veterano. Verificar se voltar ao local vale o esforço, se decisões mudam o resultado e se o trajeto repetido cansa. Registrar separadamente o que motiva continuar ou abandonar na primeira sessão.

## Isolar defeitos de circulação

1. Reproduzir nos dois sentidos com analógico, toque no chão e interação próxima. Repetir com o morador em posições distintas. Soltar, cancelar e retomar o toque. Verificar saída e recarga.
2. Conferir a arte na escala nativa, a base dos móveis e os pés. Verificar bloqueios, leituras, conversa, encomendas, rotina e portas. Uma imagem pode ter dimensão diferente da grade. Preservar a escala e investigar antes de atribuir a causa.
3. Quando presentes na revisão, executar na raiz:

```sh
node tools/inspecionar_rotas_salas.mjs --test
node tools/inspecionar_rotas_salas.mjs > /tmp/salas.html
godot --headless --path godot --script res://tests/qa_corredor_bento.gd
godot --headless --path godot --script res://tests/qa_touch_bento.gd
```

Antes de injetar eventos de toque no Godot sem janela, definir o tamanho do viewport, aguardar um quadro e confirmar que a área do controle corresponde à tela. Se o personagem não sair do lugar, verificar a captura do dedo e o vetor antes de culpar a colisão. Variar proporção da tela, intervalo dos quadros, posição do morador e soltura ou cancelamento. O intervalo simulado não mede o desempenho do aparelho.

4. No caso da oficina, conferir a borda direita da bancada e o alvo de leitura sobre piso livre. Verificar o gerador tools/make_layout.py e a planta godot/data/farm_layout.json juntos. Evitar sobrescrever alterações externas ao regenerar.
5. Demonstrar falha antes e êxito depois sob as mesmas condições. Guardar regressão executável. Repetir na carreira normal sem teleporte, itens injetados ou edição do save para validar a experiência.

## Registrar evidência

Anotar versão, plataforma, condições, ações, esperado, observado, prova e pendências. Separar inspeção de imagem, análise de grade, simulação Godot com entrada sintética, execução Android e experiência humana. Cada uma sustenta conclusões diferentes. Nunca declarar aprovação em aparelho a partir de testes isolados.

Atualizar o registro de aprendizado no Obsidian com fatos reproduzidos e hipóteses distintas. Incorporar procedimentos reutilizáveis à skill existente quando mudar a técnica. Manter medidas de uma versão específica no checkpoint. Evitar duplicar regras já documentadas.