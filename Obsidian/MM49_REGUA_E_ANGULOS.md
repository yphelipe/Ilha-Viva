# MM49 | Régua, ângulos e famílias

## Fontes e limites

A leitura de composição parte do [catálogo MM40B](MM40B_83_REFERENCIAS.md). O inventário do estudo registra 83 imagens (80 JPEG e 3 PNG), 81 únicas, com 20 repetindo 14 e 36 repetindo 10. O SHA-256 histórico de `imagens stardew.zip` é `9e7d6d985c6c85cd2803a1b30b57f2ed0a178d9c1cfc24584b173b6adfb45ab3`. Na busca local em `/workspace` e `/tmp` não encontrei o pacote original nem APKS da referência. O ZIP em `/tmp/mm28/g.zip` contém o executável Godot. Assim, as medidas abaixo são do Ilha Viva. Nenhuma imagem externa foi enviada ao gerador.

| Área | Leitura do catálogo | Critério em jogo |
|---|---|---|
| Terreiro | 03 distingue porta humana e passagem de aves. 07, 52/67 e 83 mostram degrau, quintal e volume de beiral. | Tratar obra e ampliação sobre a mesma base. Entrada clara, cocho legível atrás do chapéu e saída livre. |
| Pomar | 24 organiza a produção entre copas. 30, 46/50 e 77 orientam a passagem sob folhas e as bifurcações gastas. | O pé fixa o tronco. Atenuar a copa ou o capim que cobre o jogador. A disponibilidade muda nos frutos e no cesto. |
| Praça | 26 e 59 separam atendimento e corredor. 12 e 74 concentram a luz na atividade. | Exposição ligada ao estoque. A cobertura deixa ver o balcão e diferencia os produtores sem interromper a passagem. |

## Prova em cena

[Captura Godot](../tools/vistas_fazenda_mm49.gd) no dia 68 às 11h15, sol, 576 × 324 a 1× e 1152 × 648 a 2×. Repetir a câmera por par. A grade usa 16 px por célula e a régua corporal usa 12–22 × 26–30 px úteis. Comparar a caixa alfa e o apoio no chão, evitando escalar pelo canvas. Manter frente ortogonal sul em 3/4, ripas horizontais, pilares verticais e sombra curta separada do corpo.

* [Terreiro](evidencias/mm49/primeira/abrigo_1x.png) com câmera em (304,162) e pés em (19,10). A casa tem porta em (7,7) e (8,7). A frente G8 tem 90 × 69 px de referência perante 106 × 87 úteis da casa. Ovos em (18,7), cocho em (19,7) e (20,7), portinhola em (21,7) e saída em (21,8). Conferir obra, seis e oito vagas. Sombra de apoio com raios 36 × 3 no abrigo e 50 × 3 na casa, opacidade 14%.
* [Pomar](evidencias/mm49/antes/pomar_1x.png) com câmera em (432,162) e pés em (26,6). A bancada se apoia em (416,80). Tampo de 36 × 18 para base sólida de 32 × 16 em (25,4) e (26,4). Acionar pelo sul em y=5. Conferir cesto de 19 × 14, frutas de 5 × 5 e sombra 19 × 4 a 25%. Preservar os doze troncos e a leitura do chão na interação. A nova base ocupa duas células, de 851 a 853 sólidos e de 4693 a 4691 células alcançáveis, mantendo os 28 destinos.
* [Praça](evidencias/mm49/primeira/feira_1x.png) com câmera em (816,288) e pés em (53,20). Conferir de y=19 a venda, a leitura e o pedido de Lúcia nas colunas 53–55 de y=18. Manter as portas da mercearia em (49–50,17) e da oficina em (69–70,18). A barraca montada ocupa 42 × 40 px, a cobertura usa 46 × 14 de fibra em recortes nativos. Sombra de raio horizontal 23. Distinguir a composição da peça avulsa `mesa_feira_f1`.

## Controle de famílias

Conferência em [ativos de referência](../tools/ativos_referencia.json). A paleta de arquitetura `arquitetura_autoral_v1.png` tem SHA-256 `ec1509508880b5cec1fdace149b1f6fe6c320c58d9e145dd0e87a8e21508491c`. Para objetos, colheitas e vegetação, `objetos_vegetacao_proposta_v1.png` tem SHA-256 `cb7439e612c454cf3b992a7202168e3cc0c1466481c11efa4643372cefd1ab2f`. Ambas em `tools/paletas/`, uso restrito a `color_image` conforme a categoria. A exceção de interior da casa vale apenas para a família de construção de prefixo `fachada_casad_` em H1–H4, paleta PixFlux ou Bitforge e estilo Bitforge. Não enviar sprites do acervo, candidatas ou rejeições como modelo.

| Família | Rampa de controle para leitura em tela pequena | Validação à escala nativa |
|---|---|---|
| Arquitetura | Telhas de `#4c2026` a `#de9d7c`, meio-tom `#964a3c` | Distinguir beiral e abertura sem repetir o vermelho vivo recusado. |
| Objeto de uso | Madeira de `#452821` a `#d6b17c`, fibra de `#8f6336` a `#f0da95` | Separar cocho vazio, ração e borda mesmo de chapéu. Na mesa, ler o conteúdo acima da borda. |
| Colheita | Laranja `#ed932c` e reflexo `#ffcd77` locais | O número visível acompanha o estoque. Conferir duas, uma e zero unidades. |
| Vegetação | Sombra `#2c4747`, meio-tom `#588048` e luz `#d4d198` | Em (25,5) o capim cede a 26% e volta ao sair. Não colocar reflexo de fruto sobre copa colhida. |

As rampas são metas de leitura das propostas [arquitetura](paleta_arquitetura_proposta.json) e [objetos e vegetação](paleta_objetos_vegetacao_proposta.json). Preservar as cores dos originais e aplicar iluminação local na cena.

Arquitetura e mobiliário pedem frente sul, sem isometria. Conferir horizontalidade e apoios antes de repetir uma família. O dossel e a mesa de ripas diagonais ficaram de fora. Em colheitas, manter o laranja restrito ao que é colhível. Vegetação deve deixar o caminho e o ponto de toque legíveis. PixFlux requer área mínima de 1024 px. Uma amostra por família, validação grátis, conciliação individual e inspeção em cena antes de variantes. Limite MM49 cumulativo de 30 créditos incluindo falhas cobradas e pendências, respeitando categorias e reserva de 300. Jarbas decide o aceite visual delegado por Yan.

## Medidas e procedência

Conferência local por SHA-256, largura e altura contra [MANIFEST](../godot/art/MANIFEST.json). Alfa mede o retângulo mínimo com opacidade maior que zero. O estado é o do registro de origem. A aprovação de cofo e fibra na MM48 é específica daquela cena. A autorização de teste da copa deriva da revisão composta. Nenhum hash concede permissão adicional.

| Peça | Canvas | Alfa | Registro | SHA-256 |
|---|---:|---:|---|---|
| `casa_d` | 128×104 | 106×87 | candidato | `23f62bef9149feab3b053170e0604a9eb7bb93e7b6ab1c313caa85963ef36074` |
| `interior_casa_d` | 256×192 | 256×192 | candidato | `64bc2b94b449d0502f5dcc1d21575128d8c117ab874e7c3057045ee62ac717f1` |
| `galinheiro_g8` | 90×69 | 90×69 | candidato | `75ddfda9ee3c05840192d57c7dbeaa75bd97838213871818aa96306effc1ca9a` |
| `arvore_fruta_f1` | 42×54 | 42×54 | candidato | `2d468f1eb8187a52c84f059a51ec86087b2f11d9ff4789a7be8fb4d1cdce009c` |
| `pomar1_mm45_f1` | 46×55 | 46×55 | autorizado_teste | `60b6eb519d8687f8780a10224701db34c46b4ef9581900ec597cd84b9eb88f0b` |
| `pomar1_mm45_f2` | 46×55 | 46×55 | autorizado_teste | `1792206b61ae2486304e8a2eeedfa26f75ecba0f428efcd76ccf435975330202` |
| `teo_int_cesto` | 19×19 | 19×19 | candidato | `b442ff7b3a0b243d64ae7e62afbb7f6c367cbd9083325858d9b139592b7e205d` |
| `caixa_a` | 26×23 | 26×23 | candidato | `11173693bf7f2ddb3c3cd6232715dcb5312ae8c14e8df98a0b5233b620f73344` |
| `mesa_feira_f1` | 42×39 | 42×39 | candidato | `fc0655ea3cb2506240d8b4185295937372574d879315e84984fd1ceb979c7069` |
| `cofo_redes_mm48` | 28×28 | 28×28 | aprovado_em_cena | `5dc7a0a5d30cde66e9a830f7d74986c9dc429975d40832303f9395d4496575ae` |
| `fibra_redes_mm48` | 92×14 | 86×14 | aprovado_em_cena | `f5bec7adacb6c6f30b9b6a10f19e4262388a19b0ea5b0ac0d8c98b514cba8d9f` |
| `banco_f1` | 37×27 | 37×27 | candidato | `cbe1915306fa68121f531e6e61433aefe374519572f09dcceea7e86119f46de7` |
| `oficina_f1` | 122×89 | 122×89 | candidato | `174bbb21807048360d563b3fa23d6c80fc9664d90e98ce7414ca12e1d75ba771` |
| `mercearia_f5` | 126×113 | 126×113 | candidato | `16b77ada8fcee18b5291e57b9a8408b252e89b6e560da10791f96f3f573c271d` |
| `interior_mercearia_f1` | 256×192 | 256×192 | candidato | `e637c3b8ced268e499ea677ccf246437b57694bed1c3c8e21fac348b2f3d8661` |
| `teo_int_mesa` | 33×27 | 33×27 | candidato | `56a2facc954d9f5aa6772461a78e03e7bf6db86d75dcdae9b9040835af6ca665` |
| `cultura_nabo_3` | 19×20 | 19×20 | candidato | `8939132f1ff99f4b327494cfa355708e5b1bae6580d92a3f851e7e11dfb5c34c` |
| `cultura_milho_3` | 21×27 | 21×27 | candidato | `c52f833a8680da4f8ca4d455585c6e45b70d478c92cbe3d1e36d81519152c6d7` |
| `cultura_abobora_3` | 27×25 | 27×25 | candidato | `0b57a6629b948c80a53c5c82166487cfea98d6f6dda68cdd4b48ca1b5b041d7b` |
