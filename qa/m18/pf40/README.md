# PF40 | Carga dos moradores, relógio visual e critérios de QA

## Estado da implementação

**VALIDADO_TECNICAMENTE_COM_PENDENCIAS.** Fonte PF40 publicada: [`c8a4e2fa`](https://github.com/yphelipe/Ilha-Viva/commit/c8a4e2fac8f6b9e9ed3922f5010c3428980c5e38),
árvore idêntica ao commit local, conforme [registro de publicação](publication.json).
Continuação da fonte PF39
`5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, sobre o fechamento publicado
`e02a72f8ca214b8e29f44cdf82debae0d1521849`, na branch
`claude/chatgpt-m18-continuidade`. Os resultados abaixo são locais no Godot
**4.6.3.stable.official.7d41c59c4**, Linux, sem renderização de viewport.
O fechamento remoto abaixo confere as capturas, o projeto e o APK dessa fonte;
as matrizes locais originais continuam identificadas pelo seu escopo.

## Reprodução, correção e contraste

| ID | Defeito confirmado e correção | Prova local | Limite |
|---|---|---|---|
| PF40.1 / PF39.V2 | Resíduo de ponto flutuante fazia `375.999999999985` aparecer como 06:15. `ui_clock.gd` aplica tolerância absoluta de `1e-7` minuto apenas à formatação do HUD. | Mesmas 86 verificações: seis falhas antes, zero depois. Frações reais, hora, meia-noite, estado, calendário e serialização preservados. | Não altera o relógio nem o calendário consumidos pela simulação. |
| PF40.2 / PF39.V1 | A captura mudava o índice de velocidade sem passar pelo botão. A seleção agora emite o sinal real do botão e verifica taxa, rótulo e hora. | Cena positiva 39/0; negativo de rótulo obsoleto 39/2, saída 23. | Prova dirigida com a mesma ave e outras espécies pausadas; capturas gráficas confirmadas no fechamento CI abaixo. |
| PF40.3 | `_load` reutilizava o relógio e a apresentação anteriores dos moradores. Em uma carga futura, reaplicava 1.500 minutos ao estado já salvo. Carga, início e novo jogo agora reconciliam esse runtime. | Fixture com SaveStore e callback reais: baseline 61/20, final 61/0, negativo 61/18. Cena com botões reais: 56/0, negativo 56/19. Regressão temporal NPC/visitante 43/0. | Não muda schema; frações não serializadas não são inventadas. Não comprova todas as colisões, portas e jornadas da aldeia. |
| PF40.4 | O QA arquitetônico aceitava seleção sem pontos e não propagava os defeitos no retorno; também deixava estados dirigidos alterados. Agora exige evidência válida, ao menos um ponto, escrita bem-sucedida e zero defeitos, restaurando os estados registrados. | Baseline vazio reprovou duas asserções. Matriz final: 16 cenários, 124 verificações, zero falhas, incluindo oclusão conhecida e erros de aquisição/escrita. | Imagens injetadas são sintéticas e identificadas. O gate real continua dependendo de viewport e cobre fachadas, com outros atores ocultos. |

As contagens são asserções, não quantidades de bugs. Não somar matrizes com
escopos diferentes como uma única prova de qualidade do jogo.

## Índice das evidências

- [HUD e precisão do relógio](clock/README.md).
- [Moradores e cargas](residents/README.md).
- [Contrato de oclusão arquitetônica](occlusion/README.md).
- [Sintaxe dos workflows](workflows/syntax.json): dois YAMLs, 34 blocos Bash e
  cinco blocos Python, sem falhas na validação estática.
- [Compatibilidade dos metadados do APK PF39](workflows/apk-metadata-compatibility.json):
  3.491 metadados rastreados conferidos; os UIDs e parâmetros do checkout são
  preservados na recuperação de recursos. Isso não substitui a importação limpa
  do CI nativo.

O CI nativo anterior **já rejeitava contagem de defeitos por grep no log** de
oclusão. PF40 corrige o contrato de retorno e casos de evidência vazia/inválida;
não afirma que o CI anterior aceitava contagens positivas.

## Preservação e pendências

Nenhuma arte foi gerada ou substituída. Zero gasto PixelLab. Saves mantêm o
schema; Campo 20, escala, conteúdo aprovado e ausência de combate do jogador
permanecem. Os workflows mantêm os gates anteriores e acrescentam as provas
PF40, rejeitando erros e vazamentos nos logs das novas execuções.

Continuam abertos PF39.L1 (sincronização coletiva e predação), PF39.L2
(população ampliada, renderização e aparelho), percurso completo dos moradores,
oclusão de árvores/copas, marcha do cardeal e aprovação visual humana/IV-21.
Não foi instalado APK no Galaxy S23 nesta etapa local.

## Fechamento remoto

[CI nativo, APK e projeto conferidos](ci-final/README.md) para `c8a4e2fa`; [diagnóstico gráfico](diagnostico/README.md) preservado separadamente. O limite de assinatura Android, a visibilidade de Clara e os demais itens abertos constam nesses índices.
