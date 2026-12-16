# A mente do jogo | Como decidir o que criar

Decisão permanente de Yan, 16/12/2026. Vale para cada novidade e revisão das 32 missões, inclusive conteúdo antigo. Serve para qualquer pessoa que continue o projeto.

## Antes de criar

1. **Observar.** Como Stardew Valley resolve a mesma situação? Anotar fonte, plataforma e contexto. Descrever o que o jogador faz, o que percebe e o que o motiva a voltar. Se não houver equivalente, buscar a situação mais próxima e explicar a diferença.
2. **Entender.** Qual é o acerto a preservar? Qual dificuldade observamos no Ilha Viva? Separar crítica documentada, hipótese e falha reproduzida. Conferir o que já existe antes de gastar créditos ou refazer código.
3. **Propor.** Qual é a solução original da ilha? Que benefício concreto ela traz e o que pode piorar? Preservar a identidade da ilha fictícia, arte original PixelLab e liberdade de jogar sem combate.
4. **Testar.** Escolher antes da implementação um cenário, uma medida e uma condição de sucesso. Registrar o ponto de partida no Ilha Viva. Repetir com a mudança nas mesmas condições e conferir efeitos colaterais. Só afirmar superioridade sobre outro jogo se houver comparação direta equivalente.
5. **Decidir.** Preservar o ganho demonstrado. Se não houver ganho, rever a solução ou manter a versão anterior. Registrar OK apenas com os critérios completos e prova. Se faltar algo, registrar PARCIAL, guardar a pendência e seguir.

## Aplicação na M04 | Entrar e sair de uma loja

**Referência.** [Controles móveis de Stardew Valley](https://stardewvalleywiki.com/Mobile_Controls) oferecem deslocamento por toque e joystick virtual. O valor a preservar é poder escolher como se deslocar.

**Observação local.** A imagem da mercearia da Lúcia mostra sacos sobre a porta. O teste de portais sinalizou desalinhamentos. Nenhum dos dois, isoladamente, prova que a entrada esteja bloqueada.

**Proposta.** Tornar a soleira visível e permitir que o jogador interrompa a caminhada automática pelo analógico sem perder o controle nem entrar por engano. Se a função já existir, testá-la antes de alterar.

**Prova.** Da praça, tocar na entrada, cancelar antes da soleira, voltar a pé, entrar, sair e retomar a rota. Repetir com morador ao lado e no caminho. Medir toques corretivos, entradas involuntárias e travamentos antes e depois. Exigir controle devolvido, nenhuma entrada após cancelar e nenhuma passagem através de pessoas. Separar toque simulado de teste físico.

## Como a regra muda outras decisões

- **Compra de animais.** Estudar a escolha de abrigo na referência. Conferir se a encomenda local informa vaga, alimentação, preço e prazo antes da confirmação. Testar lotação e recarga sem cobrança duplicada.
- **Interiores.** Usar a referência 05 para estudar áreas de uso. Verificar se o jogador reconhece a profissão do morador sem placa e encontra a saída sem esbarrar nos móveis.
- **História.** Usar o estudo [História e escolhas](HISTORIA_E_ESCOLHAS.md). Testar se o jogador distingue custos de duas obras e percebe quem mudou de rotina uma semana depois.

## Registro

No início de cada tarefa, preencher o modelo mostrado por `python3 tools/missoes.py` em uma nota do diário. Ao fechar, usar os campos A e B para as provas e registrar o resultado comparado. Uma nota não avança a fila. Nenhuma hipótese acima é uma entrega concluída.
