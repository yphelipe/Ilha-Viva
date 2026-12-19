# Três portas da ilha · revisão de 18/12/2026

PR #42 em rascunho. Jogo `88fcf41c`, sobre [a revisão de efda7445](REVISAO_TRILHAS_ILHA.md). [Vídeo das três visitas em paralelo, antes à esquerda](producao/fachadas1812/portas.mp4) · [dados de QA](producao/fachadas1812/qa). Rodada de substituição, sem aceite visual atribuído a Yan.

## Na partida

A fachada amarela ao sul da Praça do Poço é a padaria. A chaminé lateral termina abaixo da cumeeira para deixar espaço entre o forno e o banco onde Teo almoça. O toldo azul distingue os pães da base de pedra. O postigo acompanha a hora de fechar. O fogo e o cesto indicam a fornada.

Na Nascente, o moinho tem embasamento de granito, frontão de madeira ventilado, porta de arco e roda à esquerda. A posição do eixo no canal continua a mesma. A medida e a saca indicam a moagem. Na Mata, procure a casa de mel atrás das caixas. Os potes ficam abrigados sob o telhado verde, o lanternim tem duas fiadas de aberturas e a luz da janela segue os alvéolos. Cada porta leva ao seu próprio interior existente.

### Mesmo ponto e luz no Godot

Godot 4.6.3 em janela, 585 × 270 nativos com HUD. À esquerda efda7445, à direita a revisão. A primeira linha é a casa do jogador na mesma luz. Abra as imagens em tamanho original para examinar cada pixel. Os roteiros fixam a posição de início das vistas. O vídeo acompanha toques de entrada e saída, com cortes nas reaberturas e entre locais. 183 quadros, 20 fps de simulação, sem aceleração. Sem medição em aparelho físico.

![Casa do jogador](producao/fachadas1812/dia/casa.png)

![Praça e padaria](producao/fachadas1812/dia/praca.png)
![Padaria](producao/fachadas1812/dia/padaria.png)
![Moinho](producao/fachadas1812/dia/moinho.png)
![Apiário](producao/fachadas1812/dia/apiario.png)

| Local | Chuva 10h10 | Sol 18h20 | Noite 20h50 | Em uso |
|---|---|---|---|---|
| Casa | [Chuva](producao/fachadas1812/chuva/casa.png) | [Poente](producao/fachadas1812/poente/casa.png) | [Noite](producao/fachadas1812/noite/casa.png) | Régua |
| Praça | [Chuva](producao/fachadas1812/chuva/padaria.png) | [Poente](producao/fachadas1812/poente/padaria.png) | [Noite](producao/fachadas1812/noite/padaria.png) | [Forno](producao/fachadas1812/uso/assando.png) · [Cesto](producao/fachadas1812/uso/fornada.png) · [Fechada](producao/fachadas1812/uso/postigo.png) |
| Nascente | [Chuva](producao/fachadas1812/chuva/moinho.png) | [Poente](producao/fachadas1812/poente/moinho.png) | [Noite](producao/fachadas1812/noite/moinho.png) | [Giro](producao/fachadas1812/uso/giro.png) · [Saída](producao/fachadas1812/uso/descarga.png) |
| Mata | [Chuva](producao/fachadas1812/chuva/apiario.png) | [Poente](producao/fachadas1812/poente/apiario.png) | [Noite](producao/fachadas1812/noite/apiario.png) | [Passagem](producao/fachadas1812/uso/apiario_costas_f.png) · [Retorno](producao/fachadas1812/uso/apiario_volta_m.png) |

[Costas e retorno dos dois avatares](producao/fachadas1812/uso). Os 26 registros de câmera por avatar coincidem entre versões, incluídos interior e retorno. [História](producao/fachadas1812/qa/camera_f.csv) · [Vida livre](producao/fachadas1812/qa/camera_m.csv).

## Procedência e custo

Referências de implantação de 2da1896c, em especial vila, nascente e mata. Catálogo MM40B, 03/52 para acessos e escala, 12 para noite, 24 para produção, 62/70 para água. Só a [casa do jogador](../godot/art/sprites/casa_d.png) foi enviada como guia de estilo. Pro Flash com conferência de hash, consulta de preço, validação gratuita e débito serial. Três IDs liquidados. Sem compra ou recarga. Saldo da API e ledger coincidiram após cada chamada e ao final, sem pendências. Os 1,6 restantes ficam abaixo da cotação de 5–6 por fachada.

| Original e cópia de jogo | ID PixelLab | Créditos | Saldo | Área opaca do PNG | Porta |
|---|---|---:|---:|---:|---|
| [Padaria](../godot/art/sprites/padaria_1812.png) | [078f14f7-1c20-4b07-a2b2-6e456592a673](../godot/art/_respostas/H4_padaria_1812.json) | 6 | 11,6 | 114×82 | 58,27 |
| [Moinho](../godot/art/sprites/moinho_1812.png) | [4f346fc4-b605-4d27-85a4-e5883974d1e8](../godot/art/_respostas/H4_moinho_1812.json) | 5 | 6,6 | 88×92 | 75,7 |
| [Apiário](../godot/art/sprites/apiario_1812.png) | [72695e3e-c5b2-4184-ac6d-278ed8a86221](../godot/art/_respostas/H4_apiario_1812.json) | 5 | 1,6 | 92×72 | 98,9 |

[Originais](../art_candidatos/fachadas1812) · [ledger](../ledger/pixellab_ledger.json) · [manifesto](../godot/art/MANIFEST.json) · [arquivo das quatro peças anteriores](../art_arquivados/oficios_exclusivos). Um pedido por edifício. As mesmas imagens no manifesto de origem e de uso contam uma vez. Foram retirados o pano de telhas e três fachadas só depois dos ensaios de funcionamento nos dois avatares. Nenhum dos 265 recibos históricos de ofícios foi apagado.

O [perfil bruto](producao/fachadas1812/qa/contorno_png.txt) detectou duas aproximações excessivas. Na montagem, 14×18 px da própria chaminé descem 10 px e 28×8 px do respiradouro sobem 4 px. Sem escala nem cor aplicada. A distância do perfil padaria/loja passou de 0,054 para 0,066. Apiário e galinheiro ainda têm cumes parecidos, mas a diferença de proporção passou de 0,095 para 0,163. [Medição em cena](producao/fachadas1812/qa/check_contorno.txt) com os mesmos limites. O ensaio independente de RGBA exige correspondência de cada pixel com a importação, exceto nos dois recortes, conferidos com a respectiva fonte.

## Validação

- Portas e sombras no mesmo plano da base física, 24 + 18 + 18 células sólidas. O avatar segue visível atrás das três coberturas. Conferência da luz de serviço e do fechamento, eixo e água, forno, cesta e descarga. Seis visitas com reabertura dentro e volta pelo toque. As quatro carreiras de M05 passaram do milho à feira por toque e analógico. 148 transições de soleira, 6 recusas previstas e 18 recargas dos anexos.
- [Dez ligações](producao/fachadas1812/qa/rotas.txt), 80 percursos, 6.160 células, 32 recargas e duas voltas pelo sul. [Regressões](producao/fachadas1812/qa/regredir.txt) com 120 travessias, 214 verificações de pistas, 292 do Vale e 2.318 de safra e HUD.
- [APK de depuração local](producao/fachadas1812/qa/texturas_local.json), ARM64 assinado, f97adef9 local 41.882.676 → 41.911.676 bytes (+0,029000 MB). Três CTEX em 16.724 bytes comprimidos, ganho líquido de 11.622 após retirar quatro. 50 destinos, 17 interiores, 49 pedidos e demais identificadores preservados. Sem música nova. A verificação local do pacote não mede abertura no emulador.
- Na etapa anterior, efda7445, a CI identificou a copa antiga no piloto de colheita. Corrigida em 3f0542ab. No emulador o ensaio não viu a parada do analógico. A coleta em 7b5de4ad isola o processo, exige um único evento novo e registra demora. O sinal continua obrigatório. Resultados remotos da revisão e artefatos no [PR #42](https://github.com/yphelipe/Ilha-Viva/pull/42).
- Na subida da Serra, f97adef9 → efda7445, três pares de 633 quadros em janela com llvmpipe. Mediana/p95 do quadro completo 17,733/34,531 → 16,287/29,942 ms. Só na curva da gruta 17,744/35,727 → 14,337/25,659 ms. Medição anterior à correção de safra e às três fachadas. O custo de renderização ainda domina. [Registros](producao/fachadas1812/qa/serra.txt).

## Fila artística

[Triagem do traço](producao/fachadas1812/qa/check_traco.txt) ainda marca nove exteriores para revisão em cena, incluindo a composição de várias camadas da tinturaria. Rever primeiro Entreposto, Casa de Cura e estufim. Restam também secagem, trançado, cabana, ruína e estufa particular. Não há outra fachada integral validada e livre que sirva ao mesmo uso sem repetir prédio, voltar a um descarte ou quebrar prévias de obra. Os nove alertas de interiores incluem bases antigas de salas compostas. Conferir a cena efetivamente exibida antes de decidir substituição. Preservados os testes físicos e os aceites anteriores ainda abertos. Sem merge.

### Regressão de luz de serviço

A CI de fb2e80cb parou em MM40B. O ensaio antigo exigia seis pontos mesmo depois de registrar o sétimo no apiário. A reprodução em janela 1152×648 falhou uma vez em 41 verificações. A prova agora exige os sete IDs exatos, inclui a janela e a luz do apiário no expediente e no fechamento e passou em 43/43. Preservados os testes de transição para o interior, galinheiro ampliado, amanhecer e pixels iluminados. Somente teste e documentação mudaram após a exportação. O jogo é o mesmo de 88fcf41c.
