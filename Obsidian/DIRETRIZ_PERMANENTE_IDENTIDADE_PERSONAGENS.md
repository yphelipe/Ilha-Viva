# Diretriz permanente de identidade dos personagens | Yan, MM32

12/12/2026. Complementa a identidade arquitetônica. Consistência de linguagem não significa personagens intercambiáveis. Cada pessoa é definida por rosto, cabelo, silhueta, proporções, idade percebida, figurino, objetos pessoais, postura, forma de andar, expressões, vocabulário, interesses, história, residência e função. A escala, perspectiva e acabamento permanecem comuns. Não impor estereótipos de etnia, idade, gênero ou profissão. A paleta sozinha nunca diferencia um personagem.

## Evidência atual do Ilha Viva

Inspecionadas as sete poses frontais originais do nosso manifesto e as capturas MM31 Soa, Ria, caminhada e fachadas no SHA d06ceb2. Protagonistas usam chapéus e roupas muito próximos, com diferença de trança/cabelo pouco perceptível frontalmente. Soa tem perfil próprio no retrato, mas o chapéu, macacão e proporções aproximam a figura do protagonista em zoom de gameplay. Ria tem afro curto reconhecível no retrato e na pose; conferir consistência de cabelo, lenço, roupa e rosto em giro e caminhada. Teo se distingue pelo gorro; Bento por cabeça/barba e roupa de trabalho; Lúcia por penteado e roupa de atendimento. São observações de amostras, não aprovação. O registro de retratos ativos contém apenas os neutros de Teo e Lúcia; Bento, Ria e Soa têm retratos candidatos externos. Os sete perfis em tools/identidade_elenco.json são propostas de direção, sem autorização de promoção ou alteração arbitrária do que Yan já aprovou.

## Nova leitura direta de Stardew Valley Android 1.6.15.3

Nesta rodada reabri localmente split_content.apk, 361.158.047 bytes, ZIP com 3561 membros, 3550 XNB. A cópia externa APKS disponível está truncada; não declaro hash completo do pacote. Foram lidos e descompactados os PNGs internos no formato Texture2D XNB, não exportados: CRC por ZIP, cabeçalho XNB, comprimento, LZ4, type readers, formatos, mips e fim do payload. Nesta versão Android algumas dimensões empacotam largura/altura armazenada nos 16 bits baixos e dimensão lógica nos 16 bits altos; o payload RGBA8 corresponde à área armazenada. Recorte da área lógica evita contar padding.

- 125 arquivos diretos em Characters e 101 em Portraits; 99 pares com o mesmo nome, todos decodificados nesta leitura sem erro. Destes, 50 nomes não terminam em _Beach/_Winter; incluem variantes especiais e personagens não humanos, não são 50 moradores. 30 nomes têm par de atlas inverno e 19 têm par praia. Isso mostra separação de identidade e vestuário.
- Amostra comparável de 39 atlas com largura lógica 64, altura múltipla de 32 e pelo menos 16 células de movimento, excluídas variantes Hospital/JojaMart/Trenchcoat e inverno/praia. A primeira célula 16×32 foi examinada com alpha >=128. Larguras opacas de 12 a 16 px, alturas de 23 a 32 px, área 238–420 pixels. 741 comparações de máscaras no mesmo canvas: nenhuma máscara exatamente igual, mediana IoU 0,7291, intervalo 0,5054–0,9472. Os limites não são metas para copiar. A amostra é de atlas, não exclusivamente moradores, nem garante reconhecimento de cada pessoa.
- Nos 39 atlas correspondentes de retrato, contamos células 64×64 com alpha >=128: de 1 a 14 células ocupadas. A contagem não identifica cada emoção ou seus gatilhos. Existem diferenças reais de volume, altura, proporção, acessórios e forma, mesmo mantendo pixels e perspectiva comuns.
- Documentação complementar: https://stardewvalleywiki.com/Modding:NPC_data (Appearance, sprite e portrait independentes, condições e variantes), https://www.pixellab.ai/docs/options/character e https://www.pixellab.ai/docs/tools/animation-to-animation (descrição, escala, direção, referências). Nenhuma arte, diálogo, coordenada ou código comercial foi incorporado ao jogo.

## Aplicação já publicada: fichas e QA de identidade

tools/identidade_elenco.json contém sete fichas individuais, rig, retrato e emoções desejadas. tools/check_identidade_elenco.py valida procedência/hash, cobertura de fichas dos rigs humanos ativos, compara quadros cardinais e retratos, detecta duplicatas visíveis exatas após alinhamento e relata proximidade de silhueta/cor. Registra poses, caminhada e retratos faltantes, inclusive candidatos. As lacunas são dívida registrada, não falso OK artístico. Produz prancha opcional de sprites próprios em quatro direções e retratos. Não altera PNG, não gera imagem de produção nem consome créditos. A montagem serve só ao QA.
Executar:
```bash
python tools/check_identidade_elenco.py --self-test
python tools/check_identidade_elenco.py --prancha qa_out/elenco_mm32.png
```
A CI executa a ferramenta; sua primeira execução ainda depende da candidata. O teste sintético verifica translação, recoloração e imagem vazia; não certifica anatomia, emoção, identidade ou diversidade cultural.

## Gate obrigatório para novas famílias

1. Criar ficha, identidade visual e personalidade antes da primeira geração paga. Aprovar conceito frontal em tamanho de gameplay junto aos demais moradores. Não gastar lote de animação para um conceito que ainda se parece com outro.
2. Usar uma base PixelLab autoral por pessoa. Manter sua identidade em todas as quatro direções, caminhada, ações, retratos e variantes sazonais; sem usar o sprite de outro personagem como corpo genérico. Distinguir aparência, caixa visual, âncora dos pés e colisão; proporções próprias dentro da régua, sem inflar atores ou confundir acessórios com o corpo. Não exigir exatamente o mesmo molde humano.
3. Vincular as ações de ofício à rotina: Teo pesca e cuida do barco; Bento trabalha com madeira; Lúcia atende e organiza; Ria observa/anota; Soa prepara sementes. A diversidade de gestos deve comunicar papel e personalidade. Criar retratos de expressões de acordo com o diálogo, não somente recolorir a pose neutra. Fallback sempre do próprio ator.
4. Testar no Godot, todos juntos no mesmo cenário, zoom real e sem nomes: distinguir pessoa pelo conjunto visual e identificar ações. Comparar frente/costas/laterais, retrato e roupa, contato dos pés, ciclos, oclusão e colisão. A prancha em zoom ampliado não substitui a cena. Uma métrica alta não basta para reprovar; clone exato exige correção; nenhum indicador automático aprova arte.
5. Respeitar escopos H1–H4, saldo, reserva 300, referências e aprovações; usar apenas PixelLab. Não reabrir trava de interiores ou promover Ria, Soa e novos retratos por esta diretriz. Priorizar integrar famílias aprovadas, com residência, rotina, profissão e gameplay. Atualizar AGENTS, GDD, Obsidian e skills. Manter todos os sistemas sociais já feitos.