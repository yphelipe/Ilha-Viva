# Ilha Viva | Diário de bordo

**Próxima na fila: M04 · Circulação e comandos**

[A mente do jogo](MENTE_DO_JOGO.md) · Antes de cada tarefa, registre no diário com `--nota` e `--revisao` o plano abaixo. Ao encerrar, registre o resultado observado.

Referência e fonte | Acerto a preservar | Problema ou oportunidade local | Solução original | Teste antes/depois e critério de sucesso

[Missões e critérios](00_MISSOES.md) · [GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Produção](../STATUS_PRODUCAO.md) · [Revisão visual](REVISAO_VISUAL_EM_CENA.md)

## Retomada em outro chat ou por outra pessoa

Repositório [yphelipe/Ilha-Viva](https://github.com/yphelipe/Ilha-Viva/tree/claude/producao-ilha-viva), branch `claude/producao-ilha-viva`, [PR 40](https://github.com/yphelipe/Ilha-Viva/pull/40). Conferir alterações locais e remotas e o CI do mesmo commit antes de começar. Preservar trabalho paralelo. A fila indica prioridade, não quem está executando agora.

> Retome Ilha Viva pelo diário e pelo painel da branch de produção. Confira o que foi publicado depois da última nota e quem atua na missão. Trabalhe na próxima pendência disponível sem refazer entregas validadas. Ao terminar, registre versão, provas, resultado e próximos passos.

Ilha fictícia, história e arte originais, sem combate. Godot para Android offline em paisagem. Arte PixelLab, paleta por material e estação, revisão de áreas antigas e novas. [História e escolhas](HISTORIA_E_ESCOLHAS.md) contém propostas, sem destinos definitivos.

## Parciais em aberto

- M02 · Liberar a soleira de Lúcia, verificar a escada de Teo e a cobertura de Bento, comparar interiores e fachadas em condições iguais e provar ida e volta e testes por peça.
- M03 · Conferir [CI 49808021027](https://github.com/yphelipe/Ilha-Viva/actions/runs/49808021027), em especial o passo 6 da MM49 com ambos os avatares e a recarga. Registrar OK somente com evidências completas.

## Notas de trabalho, mais recentes primeiro

### 2026-12-16T16:16-03:00 · jarbas/revisao-vila-wiki

Vila em revisão. Teo térreo, reserva no pátio do Bento, divisa no varal da Lúcia. SOLEIRA_TEO_OK. Godot 4.8 headless M04_CURTO=1 nos dois avatares com toque e analógico. Falta conferir composição em movimento e Android. Regra da Wiki estendida ao acervo e às 32 missões.

### 2026-12-16T16:14-03:00 · a3d3635

Revisão da vila. Wiki Fish Shop e Farmhouse, leitura do acesso. Verificar base de Teo e lenha de Bento na captura de Yan, preservar portas e testar rotas com ambos.

### 2026-12-16T12:53-03:00 · 7f36ed66+correção CI

Claude, Missão 03B (M02/M03 seguem parciais; M04 é a próxima): praça com borda irregular por processamento do praca_f1 (tilesets praca_f2/f3 rejeitados, 2,0 créditos), saia de terra no estrado do Teo, sombras de contato, 12 plantas decorativas, rota por avatar (feminino e masculino ARQUITETURA_OK, 564 quadros), antes/depois 1x e 0,5x dia e noite, croma reavaliado (Teo 0,34x abaixo do p10). CI do MM49 falhou em base_costa_mm39 por contagem fixada de objetos, corrigida e provada local; espelho ganhou --render. Sem aceite de Yan, sem aparelho físico.

### 2026-12-16T10:32-03:00 · 84ae2197 · direção da M04

Yan e Jarbas · Regra permanente em [A mente do jogo](MENTE_DO_JOGO.md). M04: Stardew Valley mobile oferece toque e analógico. Preservar a liberdade de controle. Na loja da Lúcia, verificar soleira e transição entre comandos. Testar antes e depois com morador no caminho. Medir toques corretivos e exigir zero entrada involuntária após cancelar. Proposta em avaliação.

### 2026-12-16T10:30-03:00 · 211b87f5

Jarbas · Conferência de integração. O merge 211b87f5 preservou v21_arv2 em (28,6). Não duplicar a correção. Conferir o CI após a integração e manter as mudanças paralelas do lote 21.

### 2026-12-16T10:30-03:00 · 2824840a · circulação

Jarbas · M04 iniciada em cópia isolada. Godot 4.8 sem janela. circulacao_vila_tests passou 205 verificações, 46 travessias e 7 portas. colisoes_atores_tests passou 9, percurso_mm33_tests passou e portal_tests passou 156. O diagnóstico sinaliza largura de soleira e grade desalinhada na casa, mercearia e casa de Teo. As três e a oficina têm interiores maiores que o envelope externo. Isso não comprova bloqueio. Próximo passo: validar entrada e saída com moradores, cancelar e retomar toque e analógico, revisar alinhamento no zoom de jogo. Conferir costa e ruína. Repetir em partida normal e separar simulação de teste físico. Para repetir o pátio, na raiz, executar godot --headless --path godot -s "$PWD/tools/patio_mm45.gd" e procurar SCRIPT ERROR mesmo quando aparece PATIO_MM45_OK.

### 2026-12-16T10:30-03:00 · 447dceba → 2824840a

Jarbas · Produção paralela. Claude trabalhava nas fachadas e interiores do lote 21 na última conferência. Consultar o PR 40 antes de editar e preservar as alterações de ambos. Não reaplicar plantas antigas. A história A Última Travessia permanece em estudo. O último saldo no checkpoint P3a era 183,6 créditos, consultar o saldo real antes de gerar. Nenhum APK desta correção foi validado em aparelho.

## Histórico de entregas, mais recentes primeiro

### 2026-12-16 · M03 · Estabilidade da partida · PARCIAL

Revisão 2824840a · Godot 4.8 sem janela

- A. Reproduzi seis falhas em (27,4) na base 447dceba. Mover v21_arv2 de (27,6) para (28,6) liberou a trilha. Mesmo teste patio_mm45 sem erros nos três níveis de expansão e nas duas posições da porteira. Mapa regenerado idêntico.
- B. Carreira 164, salvamento 211 e simulação longa 94 verificações sem falha. A execução completa com imagem no Godot 4.6.3 ainda não foi confirmada.
- Faltou na entrega: Conferir [CI 49808021027](https://github.com/yphelipe/Ilha-Viva/actions/runs/49808021027), em especial o passo 6 da MM49 com ambos os avatares e a recarga. Registrar OK somente com evidências completas.

### 2026-12-16 · M02 · Vila de Lúcia, Bento e Teo · PARCIAL

Revisão Lote 21 em avaliação, revisão 4d11b8ab

- A. grade3.png mostra três fachadas distintas. lucia_antes e lucia_depois têm enquadramentos diferentes. int3.png ainda apresenta madeira predominante.
- B. A sobreposição dos sacos exige teste. Falta comprovar o conjunto dos seis testes individuais.
- Faltou na entrega: Liberar a soleira de Lúcia, verificar a escada de Teo e a cobertura de Bento, comparar interiores e fachadas em condições iguais e provar ida e volta e testes por peça.

### 2026-12-16 · M01 · Direção da ilha e paleta · OK

Revisão 4d11b8ab

- A. GDD_FAZENDA.md e REVISAO_VISUAL_EM_CENA.md registram a ilha fictícia e a direção de arte.
- B. PALETA_STARDEW_MEDIDA.md e AUDITORIA_PALETA_JOGO.md registram a amostra de 28 das 83 referências e as limitações. A aplicação global está em M26.

## Como manter o diário

Arquivo gerado. Para uma nota intermediária, sem avançar a fila, execute na raiz do repositório.

```sh
python3 tools/missoes.py --nota "<autor, missão, mudança, prova, bloqueio e próximo passo>" --revisao "<commit ou versão>"
python3 tools/missoes.py --check
```

Para encerrar uma rodada, use OK ou PARCIAL conforme o painel. O comando atualiza o diário e o painel juntos. Salve as mudanças com os históricos [de notas](diario_notas.jsonl) e [de missões](missoes.jsonl) no Git. O diário reflete registros publicados, sem consultar o CI em tempo real.
