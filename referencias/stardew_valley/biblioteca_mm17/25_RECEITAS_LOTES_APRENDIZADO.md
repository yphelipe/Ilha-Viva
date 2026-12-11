# MM18 | Cozinha, fabricação em lotes e aprendizado

## Evidência da engenharia reversa (11/12/2026)
Reaberto diretamente o arquivo local Stardew Valley_1.6.15.3_245.apks (419.940.074 bytes; SHA-256 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a). Diretório central com base.apk, split_config.arm64_v8a.apk, split_content.apk e manifest.json. Leitura do ZIP de conteúdo, descompressão XNB LZ4 e decodificação integral dos dicionários string-string Data/CookingRecipes.xnb (81) e Data/CraftingRecipes.xnb (150), sem bytes restantes. Não foi executado o jogo ou reconfirmada a autenticidade da assinatura.

| Métrica | Cozinha | Fabricação |
|---|---:|---:|
| Registros | 81 | 150 |
| Campos separados por / | 5 em todos | 6 em todos |
| 1 par de ingredientes | 12 | 37 |
| 2 pares | 25 | 42 |
| 3 pares | 36 | 56 |
| 4 pares | 8 | 14 |
| 5 pares | 0 | 1 |
| Referência de categoria negativa nos ingredientes | 21 | 2 |
| Prefixos literais de desbloqueio | f:36; l:34; s:9; default:1; null:1 | s:71; null:53; l:14; default:11; f:1 |

Essas contagens são sintáticas. Não atribuir significado comportamental aos prefixos l/null somente por inspeção. A documentação comunitária https://stardewvalleywiki.com/Modding:Recipe_data (consultada 11/12/2026) explica a separação dos ingredientes, rendimento e condições de desbloqueio, inclusive amizade/carta e perícia. https://stardewvalleywiki.com/Cooking descreve a utilização de ingredientes da mochila e geladeira. A aplicação é autoral, não reproduz receitas, texto ou arte comercial.

## Base validada
05618ca: CI 48749079218, testes e APK success; CORREIO 27/0, QA_FIM 0, PERF_TESTES_OK. APK debug artefato 16503835419 (30.792.701 bytes), capturas 16503103595, evidências boot 16502514980. Sem prova S23. Claude permanece ce0de85.

## Aplicação e escolhas
- receitas.gd: planejador de consumo puro, máximo 20 lotes por comando, quantidades integrais, ingredientes e saídas existentes, teto de pilha, autorização explícita para despensa. A mochila é consumida primeiro. Remessa não participa. Todos os insumos são reservados antes de alterar estado; lote incompleto falha sem consumo. XP/eventos por lote, bônus existente de bancada por lote. Recompensas de objetivos intermediárias não entram no plano fechado. A consulta de uma receita normal permanece disponível; lotes >1, uso da despensa ou técnica alternativa exigem estar em casa junto ao fogão, com pegada livre. Chamadas antigas de uma receita normal mantêm o contrato anterior para compatibilidade. A UI abre com 1 lote e despensa desligada.
- Cotação por quantidade usa FarmSim.valor_item, incluindo saturação e feira, como comparação independente de uma remessa hipotética; não é promessa de preço marginal sobre uma remessa já acumulada. Energia exibida por unidade do produto.
- receitas_variantes.json: quatro técnicas opcionais nas carreiras configuradas, sem retirar as 10 receitas existentes. Caldo de peixe com bagre (2 bagres + nabo, saída caldo_peixe), aprendido lendo a carta de Teo sobre a lagoa; salada com laranja (3 flores + laranja, saída salada), culinária 2; ração de milho (1 milho, saída 16 rações antes do bônus de bancada), agricultura 3; adubo vegetal (2 flores + nabo, saída 2 adubos antes do bônus), agricultura 2. Usam os mesmos IDs e ícones autorais dos produtos existentes, sem adicionar itens ou sprites fictícios. Conhecimento derivado de perícia ou marcador persistido de leitura; condições transitórias rejeitadas. Registro de utilização por técnica em stats. Aba Técnicas no fogão, requisitos visíveis, sem nova arte.
- As alternativas culinárias têm custo nominal de insumos 76 e 84 moedas, contra saída 60 e 70, respectivamente; ração de milho equivale a 64 moedas de ração comprada (milho 70), antes de bônus de cozinha. São escolhas candidatas para flexibilidade de insumos e autonomia, não equivalência nutricional real nem balanceamento completo. A suíte testa margens das duas alternativas em 112 dias e usa estoque real para produção; não é playtest humano.
- Saves permanecem no formato atual: inventário, despensa, perícia, leitura e stats já persistidos. Não foi criado schema novo. APK exige JSON. Não há novo sprite, gasto PixelLab, mudança de mapa, casamento, nova espécie ou profissão nesta fatia.

## Gate
receitas_lotes_tests.gd verifica planejamento puro, consumo exato, remessa isolada, entradas inválidas, localização, cap, XP, rendimento, roundtrip, aprendizagem, controles e calendário. CI nova pendente. Godot local indisponível; não declarar testes executados até resultado de CI. A interface deve ser inspecionada no renderer real e S23, especialmente textos compridos e painel de 260 px de altura. Próxima prioridade: progressão de profissões, cadeias produtivas e regiões conectadas; avançar sem deixar de consolidar o trabalho com Claude.
