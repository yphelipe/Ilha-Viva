# Oito ofícios · revisão do acabamento da Padaria da Praça

A direção liberou revisão autônoma em cena, com arte exclusiva PixelLab e o ZIP das 17h12 apenas para comparação. A seleção é da execução Codex. Não representa inspeção individual de Yan. [Piloto anterior](CORRECAO_PADARIA.md) · [Régua e categorias do ZIP](REGUA_VISUAL_83.md) · [Pedidos e valores](RECIBOS_OFICIOS.md).

## Padaria no jogo

Godot 4.6.3, desktop. Cada quadro a 1× tem 576 × 270 pixels. Primavera com sol, câmera, posição, HUD, relógio e avatar iguais por par. As imagens maiores também vêm da janela do jogo. As referências 02 e 11 orientaram recuos, encontros de parede, espessura do vão e janelas. A 26 orientou o contraste do piso, o agrupamento de utensílios e a faixa de circulação.

- Arenito em fiadas desencontradas, com 18% de textura do grés exclusivo. A primeira prova mudou o tom mas ainda deixou a junta muito escura. O acabamento incorpora 45% da luz das duas faces vizinhas apenas na argamassa. No salão, a diferença média de luminância entre a junta e as duas faces caiu de 32,57 para 17,98 de dia e de 22,59 para 12,19 à noite em 192 pontos de cada captura. Medição em RGB da tela, escalas de 0 a 255. Conferir com `tools/medir_juntas_padaria.py`.
- Lambril verde, rodapé com sombra fria, cantos, vergas e peitoris feitos do batente exclusivo da padaria. O retorno alto do salão fica à direita do acesso à cozinha.
- Duas pás suspensas, linho cru na mesa de preparo, cesto sobre o retorno e potes na prateleira. Preservados a abóbada, os pães, o visor de produção, os móveis sólidos, os caminhos e os controles. Nenhuma nova célula bloqueada.
- O jogo monta 16 originais na padaria, sete deles novos nesta correção. As provas da sala comparam o fundo e os três estados carregados pelo jogo com a composição de origem. A câmera de produção mantém os avisos na margem esquerda.

### Avatar feminino

| Posição | Antes · 1× | Agora · 1× | Jogo |
|---|---|---|---|
| 12h | ![Antes](padaria_moinho/correcao/feminino/padaria_dia_1x.png) | ![Depois](padaria_moinho/oficios/feminino/padaria_dia_1x.png) | [2×](padaria_moinho/oficios/feminino/padaria_dia_2x.png) |
| 21h | ![Antes](padaria_moinho/correcao/feminino/padaria_noite_1x.png) | ![Depois](padaria_moinho/oficios/feminino/padaria_noite_1x.png) | [2×](padaria_moinho/oficios/feminino/padaria_noite_2x.png) |
| Entrada | ![Antes](padaria_moinho/correcao/feminino/padaria_entrada_1x.png) | ![Depois](padaria_moinho/oficios/feminino/padaria_entrada_1x.png) | [2×](padaria_moinho/oficios/feminino/padaria_entrada_2x.png) |
| Balcão | ![Antes](padaria_moinho/correcao/feminino/padaria_balcao_1x.png) | ![Depois](padaria_moinho/oficios/feminino/padaria_balcao_1x.png) | [2×](padaria_moinho/oficios/feminino/padaria_balcao_2x.png) |

[Registro da sala](padaria_moinho/oficios/feminino/sala.txt) · [Rota e recargas](padaria_moinho/oficios/feminino/percurso.txt)

[moega](padaria_moinho/oficios/feminino/moega_1x.png) · [moendo](padaria_moinho/oficios/feminino/moendo_1x.png) · [sacos](padaria_moinho/oficios/feminino/sacos_1x.png) · [atras_moega](padaria_moinho/oficios/feminino/atras_moega_1x.png) · [sala](padaria_moinho/oficios/feminino/sala_1x.png) · [aceso](padaria_moinho/oficios/feminino/aceso_1x.png) · [pronto](padaria_moinho/oficios/feminino/pronto_1x.png) · [venda](padaria_moinho/oficios/feminino/venda_1x.png)

### Avatar masculino

| Posição | Antes · 1× | Agora · 1× | Jogo |
|---|---|---|---|
| 12h | ![Antes](padaria_moinho/correcao/masculino/padaria_dia_1x.png) | ![Depois](padaria_moinho/oficios/masculino/padaria_dia_1x.png) | [2×](padaria_moinho/oficios/masculino/padaria_dia_2x.png) |
| 21h | ![Antes](padaria_moinho/correcao/masculino/padaria_noite_1x.png) | ![Depois](padaria_moinho/oficios/masculino/padaria_noite_1x.png) | [2×](padaria_moinho/oficios/masculino/padaria_noite_2x.png) |
| Entrada | ![Antes](padaria_moinho/correcao/masculino/padaria_entrada_1x.png) | ![Depois](padaria_moinho/oficios/masculino/padaria_entrada_1x.png) | [2×](padaria_moinho/oficios/masculino/padaria_entrada_2x.png) |
| Balcão | ![Antes](padaria_moinho/correcao/masculino/padaria_balcao_1x.png) | ![Depois](padaria_moinho/oficios/masculino/padaria_balcao_1x.png) | [2×](padaria_moinho/oficios/masculino/padaria_balcao_2x.png) |

[Registro da sala](padaria_moinho/oficios/masculino/sala.txt) · [Rota e recargas](padaria_moinho/oficios/masculino/percurso.txt)

[moega](padaria_moinho/oficios/masculino/moega_1x.png) · [moendo](padaria_moinho/oficios/masculino/moendo_1x.png) · [sacos](padaria_moinho/oficios/masculino/sacos_1x.png) · [atras_moega](padaria_moinho/oficios/masculino/atras_moega_1x.png) · [sala](padaria_moinho/oficios/masculino/sala_1x.png) · [aceso](padaria_moinho/oficios/masculino/aceso_1x.png) · [pronto](padaria_moinho/oficios/masculino/pronto_1x.png) · [venda](padaria_moinho/oficios/masculino/venda_1x.png)

## Outras sete salas

A comparação usa a planta desta branch, inclusive os espaços compactos de Bento, Teo e Lúcia. A cópia paralela fcb8451a tem alas residenciais maiores. As peças específicas dessas alas foram testadas separadamente, sem transportar suas alterações para esta branch. O conserto de redes ocorre no galpão contíguo à sala de cartas. Cada linha abaixo confere a hora, a posição e o centro da câmera dos dois quadros. O fundo em uso é confrontado pixel a pixel com a composição em Godot.

### Feminino

| Ambiente | Antes · 1× | Agora · 1× | 2× |
|---|---|---|---|
| moinho · dia | ![Antes](padaria_moinho/oficios/feminino/moinho_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/moinho_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/moinho_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/moinho_nova_dia_2x.png) |
| moinho · noite | ![Antes](padaria_moinho/oficios/feminino/moinho_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/moinho_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/moinho_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/moinho_nova_noite_2x.png) |
| teo · dia | ![Antes](padaria_moinho/oficios/feminino/teo_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/teo_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/teo_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/teo_nova_dia_2x.png) |
| teo · noite | ![Antes](padaria_moinho/oficios/feminino/teo_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/teo_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/teo_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/teo_nova_noite_2x.png) |
| remendos · dia | ![Antes](padaria_moinho/oficios/feminino/remendos_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/remendos_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/remendos_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/remendos_nova_dia_2x.png) |
| remendos · noite | ![Antes](padaria_moinho/oficios/feminino/remendos_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/remendos_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/remendos_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/remendos_nova_noite_2x.png) |
| mercearia · dia | ![Antes](padaria_moinho/oficios/feminino/mercearia_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/mercearia_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/mercearia_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/mercearia_nova_dia_2x.png) |
| mercearia · noite | ![Antes](padaria_moinho/oficios/feminino/mercearia_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/mercearia_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/mercearia_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/mercearia_nova_noite_2x.png) |
| oficina · dia | ![Antes](padaria_moinho/oficios/feminino/oficina_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/oficina_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/oficina_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/oficina_nova_dia_2x.png) |
| oficina · noite | ![Antes](padaria_moinho/oficios/feminino/oficina_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/oficina_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/oficina_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/oficina_nova_noite_2x.png) |
| trancado · dia | ![Antes](padaria_moinho/oficios/feminino/trancado_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/trancado_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/trancado_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/trancado_nova_dia_2x.png) |
| trancado · noite | ![Antes](padaria_moinho/oficios/feminino/trancado_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/trancado_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/trancado_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/trancado_nova_noite_2x.png) |
| secagem · dia | ![Antes](padaria_moinho/oficios/feminino/secagem_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/feminino/secagem_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/feminino/secagem_base_dia_2x.png) · [Depois](padaria_moinho/oficios/feminino/secagem_nova_dia_2x.png) |
| secagem · noite | ![Antes](padaria_moinho/oficios/feminino/secagem_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/feminino/secagem_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/feminino/secagem_base_noite_2x.png) · [Depois](padaria_moinho/oficios/feminino/secagem_nova_noite_2x.png) |

### Masculino

| Ambiente | Antes · 1× | Agora · 1× | 2× |
|---|---|---|---|
| moinho · dia | ![Antes](padaria_moinho/oficios/masculino/moinho_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/moinho_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/moinho_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/moinho_nova_dia_2x.png) |
| moinho · noite | ![Antes](padaria_moinho/oficios/masculino/moinho_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/moinho_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/moinho_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/moinho_nova_noite_2x.png) |
| teo · dia | ![Antes](padaria_moinho/oficios/masculino/teo_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/teo_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/teo_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/teo_nova_dia_2x.png) |
| teo · noite | ![Antes](padaria_moinho/oficios/masculino/teo_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/teo_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/teo_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/teo_nova_noite_2x.png) |
| remendos · dia | ![Antes](padaria_moinho/oficios/masculino/remendos_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/remendos_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/remendos_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/remendos_nova_dia_2x.png) |
| remendos · noite | ![Antes](padaria_moinho/oficios/masculino/remendos_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/remendos_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/remendos_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/remendos_nova_noite_2x.png) |
| mercearia · dia | ![Antes](padaria_moinho/oficios/masculino/mercearia_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/mercearia_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/mercearia_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/mercearia_nova_dia_2x.png) |
| mercearia · noite | ![Antes](padaria_moinho/oficios/masculino/mercearia_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/mercearia_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/mercearia_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/mercearia_nova_noite_2x.png) |
| oficina · dia | ![Antes](padaria_moinho/oficios/masculino/oficina_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/oficina_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/oficina_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/oficina_nova_dia_2x.png) |
| oficina · noite | ![Antes](padaria_moinho/oficios/masculino/oficina_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/oficina_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/oficina_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/oficina_nova_noite_2x.png) |
| trancado · dia | ![Antes](padaria_moinho/oficios/masculino/trancado_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/trancado_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/trancado_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/trancado_nova_dia_2x.png) |
| trancado · noite | ![Antes](padaria_moinho/oficios/masculino/trancado_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/trancado_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/trancado_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/trancado_nova_noite_2x.png) |
| secagem · dia | ![Antes](padaria_moinho/oficios/masculino/secagem_base_dia_1x.png) | ![Agora](padaria_moinho/oficios/masculino/secagem_nova_dia_1x.png) | [Antes](padaria_moinho/oficios/masculino/secagem_base_dia_2x.png) · [Depois](padaria_moinho/oficios/masculino/secagem_nova_dia_2x.png) |
| secagem · noite | ![Antes](padaria_moinho/oficios/masculino/secagem_base_noite_1x.png) | ![Agora](padaria_moinho/oficios/masculino/secagem_nova_noite_1x.png) | [Antes](padaria_moinho/oficios/masculino/secagem_base_noite_2x.png) · [Depois](padaria_moinho/oficios/masculino/secagem_nova_noite_2x.png) |

## Ensaios e limites

As duas rotas jogáveis do milho passaram no Godot. A protagonista jogou em vida livre e o protagonista em história. Cada percurso teve 679 passos e terminou com 610 moedas. Foram testados a moagem de três milhos, dois fubás, espera, broa, retirada, venda, inventário no limite, persistência, passagem atrás da moega, saída e retorno. A prova de circulação fez 1.696 movimentos e 172 migrações da planta antiga sem falhas. As duas carreiras atravessaram a virada até o dia 113 e a receita foi de 360. O ensaio do HUD nos formatos 16:9 e 19,5:9 passou em 1.294 verificações. A imagem histórica da oficina mede 240 × 159 após o corte do alfa. A comparação passou a comprovar separadamente essa altura e a malha de 240 × 160, sem esticar o original. A câmera continua no mesmo centro.

Os PNGs de referência comercial não foram enviados ao gerador nem incluídos. A sala de Teo, os dois setores da Enseada, o galpão e os dois serviços da vila usam superfícies e peças de seus próprios ambientes. A planta jogável mantém os 40 destinos. A integração de anexos maiores continua separada. As capturas deste documento são de desktop.
