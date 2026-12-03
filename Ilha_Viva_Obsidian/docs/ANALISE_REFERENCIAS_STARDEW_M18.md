# Análise das referências de Stardew Valley | régua mínima M18 (03/12/2026)
Fontes: `referencias/stardew_valley/` (150 imagens; manifesto com origem e hash). Uso: **piso mínimo de qualidade, sem cópia de assets**. Observações abaixo foram feitas olhando as imagens coletadas e medindo os arquivos; o que não pôde ser medido está marcado como hipótese.

## 1. O que cada grupo ensina
| Grupo | Escala | Perspectiva | Legibilidade | Composição / organização | Materiais | Densidade |
|---|---|---|---|---|---|---|
| Fachadas (casa, celeiro, galinheiro, galpão) | porta e janela grandes e simples em relação ao personagem (a porta cabe o personagem com folga); poucos elementos grandes em vez de muitos pequenos | frente quase frontal com telhado em volume dominante, base/varanda e degraus; sem fuga excessiva | silhueta reconhecível a distância: telhado, porta, chaminé/cocho identificam o uso | assimetria controlada: anexo lateral (lenha, feno, cerca) quebra a caixa; porta fora do centro | madeira em tábuas verticais, telhado em fileiras de telhas com realce na cumeeira; metal/pedra só em detalhe | fachada limpa; detalhe concentrado em porta, janela, telhado |
| Interiores da casa | móveis em proporção constante entre si e com o personagem (cama ≈ 2x3 tiles, mesa ≈ 2x1); a sala tem poucos metros úteis | corte de sala: faixa de parede de fundo + piso visto de cima; sem parede frontal | zonas claras: dormir, comer, cozinhar; objeto sempre sobre o piso com sombra de contato | móveis encostados no fundo e nas laterais; **centro livre para circular**; tapete como foco; entrada marcada por recorte na borda | piso em tábuas longas com emendas visíveis; parede em madeira/papel; contorno quente | densidade média; cada peça legível sem sobrepor outra |
| Lojas e serviços | balcão como barreira funcional; prateleiras no fundo | corte de sala, mesma regra | identidade pelo ofício: cores e objetos do ofício (ferro, remédios, balcão) | circulação do cliente entre balcão e fundo; sala maior que a casa | materiais por ofício | maior densidade nas paredes, piso livre |
| Galpão/celeiro/galinheiro | espaços amplos, baias e cocho como módulos repetidos | corte de sala | função óbvia: feno, comedouro, ferramenta | módulos alinhados à grade; corredor central | madeira, palha, metal | baixa a média |
| Móveis e decoração | 70 peças coletadas: contorno escuro e quente (matiz do material, não preto), 3-4 tons por material, realce no canto superior | vista de cima oblíqua constante | silhueta antes do detalhe | peças desenhadas já na grade para encaixar | por material: madeira, tecido, ferro | detalhe pouco, silhueta forte |
| Terreno e caminhos | trilhas com largura constante e bordas orgânicas | vista de cima | caminho liga porta a destino sem ambiguidade | acessos nascem da porta/degrau | terra, cascalho, madeira | trilha limpa, props nas bordas |
| Imprensa oficial (cenas) | personagem pequeno em relação ao prédio, objetos agrupados em clusters, não espalhados | oblíqua constante | contraste de valor entre solo, objeto e prédio | clusters funcionais (horta, cerca, poço, caminho) | paleta quente, saturação controlada | densidade alta mas organizada em zonas |

## 2. Comparação com o estado atual do Ilha Viva (observado nas capturas do jogo real)
| Item | Observação | Régua | Veredito (não é aprovação) |
|---|---|---|---|
| Interior da casa | corte oblíquo legível como ambiente; móveis do fundo se sobrepõem; pouco centro livre; herói e móveis competem | móveis no fundo sem sobreposição, centro livre | abaixo da régua |
| Móveis | detalhados, mas contorno e paleta variam entre peças | família coerente por material | abaixo da régua |
| Fachadas | arte PixelLab com volume correto, mas porta/janela e telhado menos legíveis que a régua | poucos elementos grandes e legíveis | abaixo da régua (a avaliar na cena) |
| Personagem | rosto e cabelo rústicos no tamanho nativo; recolor limpo (PF-02) | rosto legível, contorno consistente | rosto abaixo da régua; recolor corrigido |
| Opções do criador | 4 de 6 modelos eram o mesmo corpo com outras cores | opção só com arte própria | corrigido na interface (PF-09) |
| Animais x construções | animais entravam nos prédios | impossível | corrigido e testado (PF-07) |

## 3. Consequências para a produção (a executar sob o lote qualidade 800, piloto até 80)
1. Personagem: manter o corpo-base; piloto de refino de rosto/cabelo no tamanho nativo e comparação lado a lado com recolor.
2. Casa completa (fachada + interior) na mesma cena como piloto; só depois replicar para celeiro, galinheiro, depósito e comércio.
3. Interiores: reorganizar plantas pelo princípio "móveis no fundo, centro livre, entrada marcada"; família de móveis com contorno e paleta por material.
4. Nada disso é declarado aprovado sem avaliação humana e sem teste no S23.
