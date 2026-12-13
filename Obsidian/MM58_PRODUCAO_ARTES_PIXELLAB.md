# MM58 | Produção de arte original PixelLab

**Situação em 13/12/2026 • fila encerrada.** Sete PNGs PixelLab pagos e conciliados. Saldo confirmado de 783,6 para 776,6. Dois pilotos seguem candidatos e cinco foram reprovados. Nenhuma promoção automática. [Painel comparativo, custos e percurso](MM58_REVISAO_COSTA.md). Não reenviar pedidos. As instruções de produção e os diagnósticos anteriores abaixo são históricos.

O cliente mantém o vínculo HTTP exclusivo do domínio api.pixellab.ai. A sessão autenticada preexistente foi vinculada ao nome esperado pelo cliente apenas para cada processo autorizado. Não há segredo gravado, nova configuração ou fallback no cliente.

Após o ensaio da placa, o usuário autorizou ensaios independentes para as seis subfamílias seguintes, mantendo a reprovação da placa e a exigência de aceite antes de integrar. A opção `--ensaio-independente` preserva a sequência de recibos íntegros sem atribuir aceite artístico. O modo normal continua exigindo aprovação do anterior. O [auditor](../tools/auditar_mm58.py) bloqueia reexecução dos sete IDs nos dois modos e compara cada recorte ao PNG original. Para consultar a fila sem despesa, usar `python3 -B tools/mm58_pixellab_produzir.py --validar`.

## Planejamento inicial preservado para auditoria

**Base:** `novo-rpg/mm57-ponta-viva`. **Candidata:** `novo-rpg/mm58-pixellab-arte-costa`. Não misturar a ramificação antiga de Serões ou substituir `main`, que tem histórico Git diferente.

## Diagnóstico que define a fila

O manifesto `godot/art/MANIFEST.json` contabiliza 1.889 entradas, das quais 1.357 estão marcadas candidatas e apenas 14 como `aprovado_em_cena`. Essa classificação não significa 1.357 sprites ausentes: muitos são quadros, arte de referência, revisões e itens não promovidos. Gerar tudo novamente seria desperdício. O mapa MM56 possui 322 células novas e 18 objetos, mas sua identidade visual ainda reutiliza peças da costa anterior. A MM57 adicionou um encontro com Teo que ganha valor com arte de mirante, vegetação costeira e retratos.

O último **saldo registrado** no ledger foi **783,6 créditos**, verificado em 13/12/2026 16:39 UTC. Reserva: 300. Não confundir essa leitura histórica com consulta à conta ao vivo. O ledger tem 518 entradas, sendo 498 liquidadas, 20 falhas e 0 pendências locais no snapshot. Tetos já autorizados: H3, H4, com categorias individuais não fungíveis.

## Produção P0, um piloto por subfamília

| Ordem | ID | Uso planejado | Dimensões | Lote/categoria |
| --- | --- | --- | --- | --- |
| 1 | `placa_ponta_mm58` | Placa própria na entrada da Ponta, onde já há leitura física | 48×64 | H3 / objetos_ui |
| 2 | `pandano_ponta_mm58` | Vegetação distintiva do bosque costeiro | 64×80 | H3 / vegetacao_terreno |
| 3 | `retrato_lucia_sorriso_mm58` | Retrato expressivo e fiel à identidade de Lúcia | 96×96 | H4 / personagens |

Três candidatos dependentes das amostras anteriores: banco de Teo no mirante, rochas da maré e suporte com redes e boias, além de uma taboa costeira. IDs, prompts, gastos, ângulos, usos e bloqueios estão em `tools/mm58_pixellab_fila.json`.

O Bitforge usa a paleta autorizada de Lúcia via **color_image**. O sprite 32×32 não serve como **style_image** para 96×96. Não redimensionar. É proibido usar ativos, capturas ou pixels de Stardew como entrada no serviço. O padrão global de acabamento é a linguagem gráfica de `interior_casa_d.png`, avaliada comparativamente, não usada indiscriminadamente como imagem de entrada.

## Executar no ambiente PixelLab autenticado

1. Obter a branch candidata e conferir `AGENTS.md`, `.claude/skills/stardew-visual/SKILL.md`, a régua, `tools/ativos_referencia.json`, os arquivos do ledger e `tools/bloqueio_interiores.json`.
2. Conferir offline: `python tools/mm58_pixellab_produzir.py --validar`.
3. Consultar saldo gratuitamente: `python tools/pixellab_saldo.py`. Se saldo divergir, houver job pendente, lock ou erro HTTP 401/403, **parar** e reconciliar. Nunca repetir POST para tentar recuperar uma resposta perdida.
4. Prévia sem gasto de cada piloto: `python tools/mm58_pixellab_produzir.py --id placa_ponta_mm58`. O processo invoca o fluxo já existente que valida contrato e procedência.
5. Somente com saldo consistente e mesma conta PixelLab: `python tools/mm58_pixellab_produzir.py --id placa_ponta_mm58 --executar`. **Uma geração por vez.** Antes de repetir com `pandano_ponta_mm58` ou `retrato_lucia_sorriso_mm58`, inspecionar o resultado anterior no jogo.
6. Após cada geração, publicar o ledger reconciliado, o PNG candidato sem sobrescrever ativo existente, o manifesto e a captura da câmera do Godot. Comparar com antes, verificar 16px/tile, transparência, paleta, volume, contorno, âncora, oclusão, colisão e legibilidade no S23. Se reprovado, preservar evidência e barrar a subfamília.

## Regras de proteção

Apenas a arte criada pelo PixelLab pode ser definitiva. Não usar `image_gen` ou outros motores para substituir o PixelLab. Não gerar interiores `kit_*`, `moveis_*` ou `interior_*`: a trava por desvio de acabamento continua ativa até decisão explícita de Yan. Teo e galinheiro continuam em auditoria antes de servirem como modelo visual. Não ampliar a série de um piloto falho. Não promover um candidato por CI verde; nenhum sprite entra automaticamente em cena.

**P1 após o piloto:** corrigir visualmente Teo e galinheiro por comparação com a régua; retratos de Bento/Teo após garantir identidade; estágios corretos de culturas como tomate pós-colheita; novas famílias de fauna com comportamento real, e UI. **P2:** interiores compartimentados após desbloqueio de linguagem, tilesets de costa e estações, construção própria e cenas. Sempre arte vinculada a mecânica e com controle de tamanho físico do APK.

## Critérios de entrega

- Arquivos PNG realmente obtidos via PixelLab e registrados, com custos reais por chamada.
- Capturas de cena Godot na escala efetiva, testes de acesso/oclusão e teste Android antes de integrar.
- Atualização do GDD, manifesto, ledger e checkpoint.
- Comparação do APK ARM64 físico anterior e atual, sem inflar tamanho com dados artificiais.
- Revisão visual de Yan para aprovação final das famílias.

Referências técnicas consultadas 13/12/2026: [PixelLab MCP](https://www.pixellab.ai/mcp) e [PixelLab API](https://www.pixellab.ai/pixellab-api). O pipeline usa ferramentas do próprio repositório e conserva a regra de geração original com reserva.

## Checkpoint técnico de 13/12/2026 sobre 340fef8

O proxy recusou CONNECT para api.pixellab.ai com HTTP 403 antes da autenticação. Falta liberar o domínio e verificar o saldo da mesma conta. A variável disponível tem nome PIXELLAB_API_TOKEN, enquanto o cliente espera PIXELLAB_HTTP_TOKEN. Usar o vínculo seguro do ambiente sem imprimir o valor. Nenhum POST, custo ou novo PNG. Saldo atual desconhecido. Manifesto e ledger intactos. Próximo piloto ainda é placa_ponta_mm58.

A validação estrutural passou mesmo quando o método recusava os prompts. O teste `python tools/test_mm58_pixellab.py` agora executa as três prévias sem gasto. Removida a menção negativa à isometria. A seta aponta a leste para a bifurcação da trilha na linha 60. O texto de Lúcia especifica coque, óculos e avental. Comparar o eventual resultado com retrato_lucia_b e o candidato rindo da MM32 antes de decidir.

O executor só desconta da fila futura um piloto com lançamento settled, manifesto aprovado_em_cena e PNG correspondente ao SHA-256. O custo anterior continua no lote. Não aprovar automaticamente. Os quatro testes da MM58 passaram, assim como test_pixellab_auth, test_metodo, check_escala e check_personagens.

Godot 4.7.2, perfil temporário, importação e testes headless da base passaram em ponta_costa, memorias_lugar, regioes_visuais, sala_save, flow_touch e estacoes_mundo. Sem arte nova para comparar em cena. Versão inalterada. APK ARM64, diferença física e Android pendentes.
