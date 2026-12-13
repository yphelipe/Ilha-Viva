# MM58 | Leitura na Ponta

**Uso reprovado.** O painel subiu em direção ao lado direito e a seta a leste desapareceu na textura. A 1× a madeira quase se confunde com o caminho. A sombra, a transparência e a interação passaram. A placa ativa continua intacta. Não gerar outra com a mesma configuração.

| Placa em uso | Piloto PixelLab |
|---|---|
| [![](evidencias/mm58/feminino_base_sol_1x.png)](evidencias/mm58/feminino_base_sol_2x.png) | [![](evidencias/mm58/feminino_piloto_sol_1x.png)](evidencias/mm58/feminino_piloto_sol_2x.png) |
| [![](evidencias/mm58/masculino_base_passar_1x.png)](evidencias/mm58/masculino_base_passar_2x.png) | [![](evidencias/mm58/masculino_piloto_passar_1x.png)](evidencias/mm58/masculino_piloto_passar_2x.png) |

[Quarenta vistas](evidencias/mm58) no Godot 4.6.3 Linux OpenGL. Duas pessoas, câmera em (1664,960), dois desenhos, cinco condições e dois níveis de zoom. Pés em posições controladas para comparar leitura, passagem por trás, vista lateral, chuva e noite. O [ensaio](../tools/vistas_ponta_mm58.gd) usa o mundo e a simulação reais. A placa foi lida pelos quatro lados com a mão. A nota persiste uma vez. A colisão em (103,61) e as placas no mirante e no bosque continuam no lugar. A referência de composição é o encontro de mata e areia no item 49 do [catálogo MM40B](MM40B_83_REFERENCIAS.md). Nenhuma imagem comercial foi usada no pedido.

| Medida | Resultado |
|---|---|
| Régua da placa em tiles de 16 px | 14–24 de largura e 20–30 de altura |
| Atual → piloto, área útil | 22 × 28 → 18 × 30 |
| Ponto de apoio e sombra | (1656,992) nos dois casos |
| Transparência do recorte | 256 pixels opacos, 284 transparentes, nenhum semitransparente |
| Lote e recibo | H3 / objetos_ui, H3_placa_ponta_mm58:sync |
| Saldo em 13/12/2026 | 783,6 antes → 782,6 depois, 1 crédito. Reserva de 300 preservada. |
| [Resposta com PNG original](../godot/art/_respostas/H3_placa_ponta_mm58.json) | SHA-256 dos bytes do PNG 48 × 64 igual a b4a9095e31ad0dd7bcef3ec79b2e29d7e6f8a6e31b3eceb972607a7a2acf49ee |
| [PNG com margem transparente retirada](../art_rejeitados/mm58/placa_ponta_mm58.png) | SHA-256 794355737dd20fff90b10cc387fa767c0040bbf18c0d7f2d96a58cc7c9f5bcc8 |

PixFlux com visão lateral, direção sul, eixo frontal e [gabarito geométrico](../tools/guia_placa_mm58.py) de 22 × 27 dentro de 48 × 64. Sem redimensionar. O gabarito é uma entrada de geometria e não vai ao jogo. O piloto usa só uma cópia de textura em memória, fora do APK. Saldo confirmado via cliente oficial usando o vínculo HTTP preexistente desta sessão, restrito ao processo, sem gravar segredo, alterar configuração ou acrescentar fallback ao cliente.
