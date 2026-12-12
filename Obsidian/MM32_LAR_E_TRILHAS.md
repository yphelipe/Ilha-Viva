# MM32 | Casa habitada, viveiro e caminhos

Base 82322f6. [CI da direção individual](https://github.com/yphelipe/Ilha-Viva/actions/runs/49017177020) conferida antes de incorporar fcd01a2. Arte e procedência em 7f4424d. Jogo e testes em 268b1d3.

## Roteiro de jogo

1. Após os votos com Teo e a primeira melhoria da casa, abra Diário → Hoje → Vila → Casa e família. Confirme o convite e durma. Compare [antes](evidencias/mm32/antes.png) e [depois](evidencias/mm32/juntos.png). Procure-o cedo, antes da pesca, ou à noite. [Conversa em casa](evidencias/mm32/fala.png). A agenda do cais continua. É possível voltar a morar separado mantendo os votos.
2. Com Teo em casa, use a mão na mesa da esquerda. Uma laranja recupera até 20 de energia uma vez por dia. Uma semana após o convite surge a escolha de adoção. Pode-se retirar o pedido durante os sete dias de espera. Separação cancela um pedido pendente e preserva uma filha que já chegou.
3. Na mesa, [cante](evidencias/mm32/familia0.png) para Mialy, [brinque](evidencias/mm32/familia1.png) com barcos de folha a partir do dia 14 de vida e [regue](evidencias/mm32/familia2.png) uma muda seca a partir do dia 28. Uma atividade por dia. A filha aparece em texto e ações. Faltam presença física, quarto e cerimônia encenada.
4. Após o relatório dos três habitats de Ria, abra [Trilhas de Ria](evidencias/mm32/trilhas.png) em Vila. Visite [clareira](evidencias/mm32/clareira.png) e pomar com dois de madeira e um adubo por local. A vegetação permanece e acompanha a estação. Compare [pomar inicial](evidencias/mm32/pomar_antes.png) e [restaurado](evidencias/mm32/pomar.png). As duas restaurações reduzem de quatro para três dias o intervalo de laranjas. Consulte as pistas de horário e clima das espécies. São observações, ainda sem sprites novos de fauna.
5. Depois da colheita do tomate, aproveite [a estaca](evidencias/mm32/estaca.png) até o dia seguinte na estufa habilitada. Uma vez por semana, [novo ciclo](evidencias/mm32/broto.png) de seis dias sem semente. O tomateiro adulto com frutos após a colheita continua bloqueado.
6. Na [Casa de Beneficiamento](evidencias/mm32/bancadas.png), recolha quatro unidades da mesma farinha ou de fubá. A técnica de Vola permite fazer dois lotes do produto com cinco grãos em vez de seis. A prévia e o consumo usam a mesma regra.

## Revisão conjunta no Godot

![Sem etiquetas no zoom do jogo](evidencias/mm32/elenco_south.png)

[Costas](evidencias/mm32/elenco_north.png) · [direita](evidencias/mm32/elenco_east.png) · [esquerda](evidencias/mm32/elenco_west.png) · caminhada [frente](evidencias/mm32/passo_south.png), [costas](evidencias/mm32/passo_north.png), [direita](evidencias/mm32/passo_east.png), [esquerda](evidencias/mm32/passo_west.png). Ensaio externo tools/elenco_mm32.gd na praça, quadro lógico 480×270 a 2×. Ria e Soa continuam fora da população física. A [prancha técnica](evidencias/mm32/auditoria.png) complementa a inspeção. tools/check_identidade_elenco.py sinalizou sete lacunas. Conferir a assimetria de acessórios ao espelhar o passo de Teo e a pose de Bento. Faltam expressões nos cinco moradores.

## Próximos lotes, sujeitos a aceite

Cruzar as [fichas](../tools/identidade_elenco.json) com a [diretriz](DIRETRIZ_PERMANENTE_IDENTIDADE_PERSONAGENS.md). Primeiro aprovar rosto e silhueta em grupo. Depois confrontar perfil e costas com retrato neutro e expressões de trabalho e encontro. Só então animar marcha, gesto e contato da ferramenta. Conferir pés, escala, direção e leitura no celular em cada troca de roupa. Estas propostas ainda não são trajes ativos.

|Pessoa e gesto|Trabalho e lazer|Frio e ocasião|
|---|---|---|
|Fazendeiro, franja e ombro reconhecíveis ao erguer a enxada|camisa enrolada e colete aberto|jaqueta curta e faixa de festa|
|Fazendeira, trança lateral visível ao inclinar|bolso de ferramentas e bata solta|gola baixa e fita na trança|
|Teo, gorro e mãos próximas ao corpo ao dar nó|capa leve e calça dobrada|malha fechada e broche de concha|
|Bento, bigode, pausa para medir com braços largos|avental de couro e camisa sem avental|casaco de lã e prendedor de madeira|
|Lúcia, óculos e coque ao conferir o balcão|avental cruzado e lenço de ombro|cardigã e gola bordada|
|Ria, cabelo arredondado e passo curto para anotar|bolsa lateral e blusa sem mangas|capa aberta e flor prensada|
|Soa, lenço baixo e palma aberta ao separar sementes|proteção de apiário e túnica|xale e colar de sementes|

Vola e Tovo são irmãos apresentados por cartas. Proposta para o moinho com depósito seco e moradia superior de Vola, que fala em medidas e ensina a moer. Para Tovo, varanda aberta na borda do pomar com banco para reparar passarelas. Ele descreve rastros e orienta a recuperação das trilhas. Faltam suas artes, residências e agendas físicas. Manter portas separadas com transição breve. Oficina, cozinha e demais famílias arquitetônicas aguardam liberação própria.

## Produção PixelLab

Sete pedidos, seis síncronos e um assíncrono concluído (3ce8e21d-76b2-4cef-b650-9a1f43519915). Saldo de 864,6 para 856,6. Reserva 300. Tetos acumulados de personagens H2 36,2/40, H3 31/40, H4 1/30. Arquitetura H2 6/45. Ver [ledger](../ledger/pixellab_ledger.json) e [manifesto](../godot/art/MANIFEST.json). Não repetir os pedidos.

Yan pode comparar [Lúcia em uso](evidencias/mm32/lucia_atual.png) e [riso em estudo](evidencias/mm32/lucia_estudo.png), sobretudo armação e altura do coque. [Mialy na fase da horta](evidencias/mm32/mialy_estudo.png) é proposta para a fase maior apenas. Ambas aguardam avaliação. Doze imagens rejeitadas, inclusive outro sorriso sem mudança legível, três fachadas em perspectiva incompatível ([local atual](evidencias/mm32/cabana.png), [ensaio rejeitado](evidencias/mm32/prensa.png)) e oito vistas de Soa com 96–100% de contorno escuro ante o limite de 35%. Interromper a série antes de comprar animações. Nenhuma imagem nova promovida.

## Aprendizado aplicado e verificação

Sem APK original disponível para nova extração. Revisão cruzada do estudo de Jarbas sobre variantes com os [fluxos de residência](../referencias/stardew_valley/biblioteca_mm17/39_FLUXO_IL_RESIDENCIAS.md) e catálogos de tipos da MM17. A existência de campos de dados não estabelece regras de tempo, recompensa ou consentimento. Os valores acima são decisões de design do Ilha Viva.

- Separar agenda, endereço e situação afetiva evita duplicar um morador. Testar a ocupação em casa, na antiga residência e no exterior, inclusive após recarga. O aniversário de uma etapa depende do dia registrado, sem acumular tempo ao abrir menus.
- Variantes visuais podem esconder acessórios em uma só direção. A auditoria estática passou a ser acompanhada por oito cenas em escala real com ciclos de comprimentos diferentes. O diálogo conserva o retrato da própria pessoa quando falta expressão.
- Cruzar [calendário](MM31_CALENDARIO_E_ESTUDO.md), [memórias](MM31_MEMORIAS_LUGARES.md) e [cooperativa](MM31_COOPERATIVA.md) levou a três testes concretos de progressão. São eles a janela curta da estaca, o efeito persistente de duas intervenções na paisagem e o desconto baseado no produto recolhido. Sem novos calendários ou duplicação de gostos.

Godot 4.6.3, scripts/tests/mm32_tests.gd, 268 verificações locais sem falha, incluindo criação, save em disco, calendário doméstico e recursos. Reproduzir com os comandos da etapa gráfica da CI. Consultar CI e boot associados ao commit deste checkpoint para o pacote final. Permanecem pendentes novos movimentos individuais, áudio, gelo e solos sazonais, expansão física da pecuária e aprovação das famílias visuais.
