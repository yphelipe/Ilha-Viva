# Padaria da Praça · revisão da prova de 5b6153a7

[Primeiro piloto](OFICIOS_EXCLUSIVOS.md) · [Comparação do HUD e das saídas](HUD_SEIS_INTERIORES.md) · [Passagem pela moega](REVISAO_SEIS_INTERIORES.md)

## Onde se perdeu o detalhe

A resposta original e o PNG depois do corte transparente têm valores RGBA idênticos na região útil. A vitrine tinha nove valores RGBA distintos, contando a transparência, e o forno tinha 16. [Medição em Godot](../tools/medir_textura_oficio.gd) com [sete comparações de ida e volta](padaria_moinho/correcao/pixels.txt). O ensaio lê o PNG diretamente, antes do importador Android, e mede o retorno da textura da GPU. O filtro é de vizinho mais próximo e a escala local é 1. A simplificação já se via no original. A luz modifica os valores depois dessa etapa. O controle de dia e de noite conserva as juntas.

Reduzi a influência das formas geométricas na geração da abóbada e da vitrine. A boca fica atrás do arco de tijolos. Seu próprio fundo sombreado cobre o trecho com aparência de pão na textura fria. Brasa e broa usam dois sprites distintos, escolhidos pela simulação. A sombra sob os pés dos móveis usa a máscara alfa das peças sobre o piso. Batentes, vigas e arremates vêm do poste exclusivo da sala. Lajotas em fiadas desencontradas substituem as células quadradas com reflexo repetido. O expositor tem três grupos de pães, com intervalo entre os contornos. A abertura da janela controla a queda de luz em passos de pixel. A régua é a planta atual e o corpo do jogador, com as referências 02, 11, 26 e 33 do ZIP das 17h12.

## Comparação da sala completa

Godot 4.6.3 no desktop com HUD. Primavera, mesmo sol, mesma câmera, mesma posição. As duas primeiras linhas de cada personagem mostram 12h e 21h. As últimas mostram estados da produção durante a rota. Os candidatos vivem fora do APK.

### Feminino

| Cena | 5b6153a7 · 1× | Correção · 1× | 2× |
|---|---|---|---|
| 12h | ![antes](padaria_moinho/exclusivos/feminino/padaria_dia_1x.png) | ![depois](padaria_moinho/correcao/feminino/padaria_dia_1x.png) | [Abrir](padaria_moinho/correcao/feminino/padaria_dia_2x.png) |
| 21h | ![antes](padaria_moinho/exclusivos/feminino/padaria_noite_1x.png) | ![depois](padaria_moinho/correcao/feminino/padaria_noite_1x.png) | [Abrir](padaria_moinho/correcao/feminino/padaria_noite_2x.png) |
| Entrada | ![antes](padaria_moinho/exclusivos/feminino/padaria_entrada_1x.png) | ![depois](padaria_moinho/correcao/feminino/padaria_entrada_1x.png) | [Abrir](padaria_moinho/correcao/feminino/padaria_entrada_2x.png) |
| Balcão | ![antes](padaria_moinho/exclusivos/feminino/padaria_balcao_1x.png) | ![depois](padaria_moinho/correcao/feminino/padaria_balcao_1x.png) | [Abrir](padaria_moinho/correcao/feminino/padaria_balcao_2x.png) |
| Brasa | — | ![depois](padaria_moinho/correcao/feminino/aceso_1x.png) | [Abrir](padaria_moinho/correcao/feminino/aceso_2x.png) |
| Broa pronta | — | ![depois](padaria_moinho/correcao/feminino/pronto_1x.png) | [Abrir](padaria_moinho/correcao/feminino/pronto_2x.png) |

[Percurso](padaria_moinho/correcao/feminino/rota.txt) · [Poses e hashes](padaria_moinho/correcao/feminino/luz.txt)

### Masculino

| Cena | 5b6153a7 · 1× | Correção · 1× | 2× |
|---|---|---|---|
| 12h | ![antes](padaria_moinho/exclusivos/masculino/padaria_dia_1x.png) | ![depois](padaria_moinho/correcao/masculino/padaria_dia_1x.png) | [Abrir](padaria_moinho/correcao/masculino/padaria_dia_2x.png) |
| 21h | ![antes](padaria_moinho/exclusivos/masculino/padaria_noite_1x.png) | ![depois](padaria_moinho/correcao/masculino/padaria_noite_1x.png) | [Abrir](padaria_moinho/correcao/masculino/padaria_noite_2x.png) |
| Entrada | ![antes](padaria_moinho/exclusivos/masculino/padaria_entrada_1x.png) | ![depois](padaria_moinho/correcao/masculino/padaria_entrada_1x.png) | [Abrir](padaria_moinho/correcao/masculino/padaria_entrada_2x.png) |
| Balcão | ![antes](padaria_moinho/exclusivos/masculino/padaria_balcao_1x.png) | ![depois](padaria_moinho/correcao/masculino/padaria_balcao_1x.png) | [Abrir](padaria_moinho/correcao/masculino/padaria_balcao_2x.png) |
| Brasa | — | ![depois](padaria_moinho/correcao/masculino/aceso_1x.png) | [Abrir](padaria_moinho/correcao/masculino/aceso_2x.png) |
| Broa pronta | — | ![depois](padaria_moinho/correcao/masculino/pronto_1x.png) | [Abrir](padaria_moinho/correcao/masculino/pronto_2x.png) |

[Percurso](padaria_moinho/correcao/masculino/rota.txt) · [Poses e hashes](padaria_moinho/correcao/masculino/luz.txt)

## Alcance e custos

O [percurso com candidatos](../tools/rota_exclusiva.gd) herda as verificações da rota da broa. Passaram a carreira livre feminina e a história masculina, 679 passos cada, plantação preparada, colheita, moagem, entrada, saída, limite do forno, mochila cheia, duas ações rápidas, reabertura, retirada sem duplicação, venda por 360 e retorno com 610 moedas. O [controle de luz](../tools/sala_exclusiva.gd) fixa a pose separadamente. A oclusão na moega da rota ainda usa a máquina do jogo. A substituição experimental da padaria acontece só em memória.

Saldo de 720,6 para 703,6 na padaria, 17 créditos. Dos 17 PNGs, 11 estão na nova prova e seis ficaram fora. O lote do moinho começa depois desse saldo. A resposta síncrona recebe o identificador local do ledger terminado em `:sync`. Os recortes do manifesto são os únicos usados. Sem aprovação artística final e sem alteração dos kits bloqueados.

| ID local | Dimensões úteis | Crédito | Uso |
|---|---|---|---|
| [H2_oficio_padaria_forno:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_forno.png) | 60 × 71 | 1 | Face plana |
| [H2_oficio_padaria_piso:sync](../art_rejeitados/oficios_exclusivos/oficio_padaria_piso.png) | 96 × 64 | 1 | Diorama recusado |
| [H2_oficio_padaria_vitrine:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_vitrine.png) | 78 × 36 | 1 | Pães indistintos |
| [H2_oficio_padaria_janela:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_janela.png) | 40 × 38 | 1 | Na prova |
| [H2_oficio_padaria_ladrilho:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_ladrilho.png) | 96 × 64 | 1 | Reflexo e grade repetidos |
| [H2_oficio_padaria_parede:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_parede.png) | 96 × 48 | 1 | Na prova |
| [H2_oficio_padaria_preparo:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_preparo.png) | 46 × 37 | 1 | Na prova |
| [H2_oficio_padaria_reserva:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_reserva.png) | 34 × 35 | 1 | Na prova |
| [H2_oficio_padaria_retorno:sync](../art_rejeitados/oficios_exclusivos/oficio_padaria_retorno.png) | 28 × 33 | 1 | Caixa diagonal recusada |
| [H2_oficio_padaria_papeleira:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_papeleira.png) | 30 × 39 | 1 | Na prova |
| [H2_oficio_padaria_brasa:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_brasa.png) | 25 × 19 | 1 | Na prova |
| [H2_oficio_padaria_broa:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_broa.png) | 29 × 14 | 1 | Na prova |
| [H2_oficio_padaria_batente:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_batente.png) | 16 × 61 | 1 | Na prova |
| [H2_oficio_padaria_abobada:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_abobada.png) | 59 × 68 | 1 | Na prova |
| [H2_oficio_padaria_expositor:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_expositor.png) | 76 × 26 | 1 | Na prova |
| [H2_oficio_padaria_terracota:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_terracota.png) | 96 × 64 | 1 | Granulação excessiva |
| [H2_oficio_padaria_lajota:sync](../art_candidatos/oficios_exclusivos/oficio_padaria_lajota.png) | 112 × 64 | 1 | Na prova |
