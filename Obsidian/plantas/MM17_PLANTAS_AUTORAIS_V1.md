# MM17 | Plantas autorais e compartimentação

Nove estudos originais de geometria, não ativos PixelLab nem layouts de produção. Coordenadas em tiles de 16 px, retângulos inclusivos. Projeção de parede e arte serão produzidas separadamente. Dimensões/implantação precisam ser conciliadas com fachada, corpo, rotinas, saves e orçamento. As baias são planejamento, não bovinos implementados; portinhola requer medição; permissões são propostas ainda inativas. Não forçar mansões. Legenda: `#` parede física, `+` porta interna, `E` entrada/saída, `X` móvel, letras = cômodos, espaço = vazio.

## Casa inicial (16×12)
Moradia modesta, cozinha integrada e quarto resguardado; preservar funções existentes.

```text
##########      
#XXaaaaXa#      
#aaaaaaXa#######
#aaaaaaaa#bbbbb#
#aXXaaaaa#bbXXb#
#aXXaaaaa#bbXXb#
#aaaaaaaa+bbXXb#
#aaaaaaaa+bbbbb#
#aaaaaaaa#bbbbb#
#aaaaaaaa#bbbbb#
####E###########
                
```

a = sala_cozinha (livre); b = quarto (morador).

Portas: sala_cozinha ↔ quarto [9,6; 9,7]. Móveis: fogao, mesa, caixa, cama. Cal envelhecida, madeira modesta, cozinha simples e quarto privado. Evitar mobília luxuosa.

Verificação estática: 96/96 células transitáveis alcançáveis; 2 cômodos, 1 portas internas, 65 células de visitante. Sem teste de corpo/renderer.

## Casa reformada (22×16)
Reforma posterior, sala, quarto, cozinha e despensa com paredes reais.

```text
######################
#XXXbbbbbbb#XXXcccccc#
#bbbbbbbbbb#cccccXXXc#
#bbbXXbbbbb#cccccXXXc#
#bbbXXbbbbb#cccccXXXc#
#bbbbbbbbbb#ccccccccc#
#######++###ccccccccc#
#aaaaaaaaaa#ccccccccc#
#aXXXaaaaaa+ccccccccc#
#aaaaaaaaaa+ccccccccc#
#aaaaaXXaaa###########
#aaaaaXXaaa#dXXXXdd#  
#aaaaaaaaaa+ddddddd#  
#aaaaaaaaaa+ddddddd#  
#aaaaaaaaaa#ddddddd#  
#####EE#############  
```

a = sala (livre); b = cozinha (livre); c = quarto (morador); d = despensa (morador).

Portas: sala ↔ cozinha [7,6; 8,6]; sala ↔ quarto [11,8; 11,9]; sala ↔ despensa [11,12; 11,13]. Móveis: sofa, mesa_sala, fogao, mesa_cozinha, cama, armario, baus. Piso de cozinha lavável, sala de convivência, quarto próprio e armazenamento; futuras ampliações familiares.

Verificação estática: 217/217 células transitáveis alcançáveis; 4 cômodos, 3 portas internas, 120 células de visitante. Sem teste de corpo/renderer.

## Mercearia da Lúcia (23×18)
Exposição de produtos, corredor atrás do balcão, estoque e escritório separados.

```text
 ###########           
 #XXXXbbbXb#           
 #bbbbbbbXb#           
 #bbbbbbbbb#           
########++#####        
#aaaaaaaaaaaaa#        
#aaXXXXXXXXaaa#        
#aaaaaaaaaaaaa#########
#aaaaaaaaaaaaa#ccXXXcc#
#aaXXaaaXXaaaa#ccXXXcc#
#aaXXaaaXXaaaa#ccccccc#
#aaXXaaaXXaaaa+ccccccc#
#aaXXaaaXXaaaa+ccccccc#
#aaXXaaaXXaaaa#ccccccc#
#aaaaaaaaaaXaa#########
#aaaaaaaaaaXaa#        
#aaaaaaaaaaaaa#        
######EE#######        
```

a = loja (livre); b = estoque (equipe); c = escritorio (equipe).

Portas: loja ↔ estoque [8,4; 9,4]; loja ↔ escritorio [14,11; 14,12]. Móveis: balcao, prateleira_a, prateleira_b, caixas, estantes, sacos, mesa_escritorio. Pisos distintos, mercadorias sazonais, área de trabalho real atrás do balcão. Não presumir que Lúcia resida na loja.

Verificação estática: 189/189 células transitáveis alcançáveis; 3 cômodos, 2 portas internas, 128 células de visitante. Sem teste de corpo/renderer.

## Oficina do Bento (22×15)
Recepção de pedidos, oficina, depósito de madeira e escritório.

```text
###############       
#XXXaaaaaaaaaa########
#aaaaaaaaaXXXa#cXXXXc#
#aaaaaaaaaaaaa#cccccc#
#aaaaXXXXaaaaa+cccccc#
#aaaaXXXXaaaaa+cccccc#
#aaaaaaaaaaaaa#cccccc#
#aaaaaaaaaaaaa#cccccc#
#aaaaaaaaaaaaa########
####++############    
#bbbbbbbb#dXXXddd#    
#bXXXbbbb+ddddddd#    
#bbbbbbbb#ddddddd#    
#bbbbbbbb#ddddddd#    
####EE############    
```

a = trabalho (equipe); b = recepcao (livre); c = deposito (equipe); d = escritorio (equipe).

Portas: recepcao ↔ trabalho [4,9; 5,9]; trabalho ↔ deposito [14,4; 14,5]; recepcao ↔ escritorio [9,11]. Móveis: balcao, bancada, torno, ferramentas, madeira, mesa. Recepção limpa, oficina com ferramentas, bancada e luz de trabalho; piso resistente e circulação profissional.

Verificação estática: 183/183 células transitáveis alcançáveis; 4 cômodos, 3 portas internas, 31 células de visitante. Sem teste de corpo/renderer.

## Casa do Teo (15×13)
Casa compacta de pescador com trabalho úmido separado do repouso.

```text
########       
#XXXbXX#       
#bbbbbb#       
#bbbbbb#       
###++##########
#XXaaaaaa#ccXX#
#aaaaaaaa#ccXX#
#aaaaaaaa+ccXX#
#aaXXaaaa#cccc#
#aaXXaaaa#cccc#
#aaaaaaaa#cccc#
#aaaaaaaa######
####E#####     
```

a = sala_cozinha (livre); b = equipamento (equipe); c = quarto (morador).

Portas: sala_cozinha ↔ equipamento [3,4; 4,4]; sala_cozinha ↔ quarto [9,7]. Móveis: redes, mesa_peixe, fogao, mesa, cama. Madeira naval envelhecida e equipamentos próprios. Piso de trabalho lavável; remover ou ligar porta falsa.

Verificação estática: 85/85 células transitáveis alcançáveis; 3 cômodos, 2 portas internas, 51 células de visitante. Sem teste de corpo/renderer.

## Casa de Beneficiamento (22×16)
Recepção e pesagem, duas estações existentes, retirada e estoque.

```text
                      
       ###############
       #bbbbbbbbbbbbb#
       #bbXXXbbbXXXbb#
########bbXXXbbbXXXbb#
#aaaaaa#bbbbbbbbbbbbb#
#aXXXaa#bbbbbbbbbbbbb#
#aaaaaa+bbbbbbbbbbXXX#
#aaaaaa+bbbbbbbbbbbbb#
#aaaaaa#bbbbbbbbbbbbb#
#aaaaaa#########++####
#aaaaaa#     #ccccccc#
#aaaaaa#     #ccccccc#
###EE###     #ccccccc#
             #cXXXXcc#
             #########
```

a = recebimento (livre); b = processo (livre); c = estoque (equipe).

Portas: recebimento ↔ processo [7,7; 7,8]; processo ↔ estoque [16,10; 17,10]. Móveis: mesa, maquina_1, maquina_2, retirada, caixas. Materiais de serviço laváveis e fluxo lógico de insumos/produtos. Não adicionar máquinas além da capacidade implementada.

Verificação estática: 164/164 células transitáveis alcançáveis; 3 cômodos, 2 portas internas, 138 células de visitante. Sem teste de corpo/renderer.

## Estufa de mudas (14×12)
Seis vasos físicos em área de cultivo com pequeno nicho de manutenção.

```text
        ######
        #XXXb#
        #bbbb#
##########++##
#aaaaaaaaaaaa#
#aaXaaXaaXaaa#
#aaaaaaaaaaaa#
#aaaaaaaaaaaa#
#aaXaaXaaXaaa#
#aaaaaaaaaaaa#
#aaaaaaaaaaaa#
######EE######
```

a = cultivo (livre); b = manutencao (livre).

Portas: cultivo ↔ manutencao [10,3; 11,3]. Móveis: vaso_1, vaso_2, vaso_3, vaso_4, vaso_5, vaso_6, bancada. Vidro com volume, luz própria, vasos visíveis e acesso de manutenção. Preservar seis vasos e cultivo protegido até novo balanceamento.

Verificação estática: 87/87 células transitáveis alcançáveis; 2 cômodos, 1 portas internas, 87 células de visitante. Sem teste de corpo/renderer.

## Celeiro e silo (20×15)
Silo existente, corredor de manejo e baias futuras. Não declarar gado implementado.

```text
      ########      
#######cccXXX#      
#XXXbb#cccccc#      
#bbbbb#cccccc#      
#bbbbb#cccccc#      
#bbbbb#cccccc#      
###++####++#########
#aaaaaaaaaaaa#dXXXd#
#aaaaaaaaaaaa#dXXXd#
#aaaaaaaaaaaa+ddddd#
#aaaaaaaaaaaa+ddddd#
#aaaaaaaaaaaa#ddddd#
#aaaaaaaaaaaa#######
#aaaaaaaaaaaa#      
######EE######      
```

a = manejo (livre); b = baia_a (livre); c = baia_b (livre); d = silo (livre).

Portas: manejo ↔ baia_a [3,6; 4,6]; manejo ↔ baia_b [9,6; 10,6]; manejo ↔ silo [13,9; 13,10]. Móveis: comedouro_a, comedouro_b, silo. Piso resistente, divisões e portões de manejo; baias e animais só com escala/colisão/rotina testadas.

Verificação estática: 155/155 células transitáveis alcançáveis; 4 cômodos, 3 portas internas, 155 células de visitante. Sem teste de corpo/renderer.

## Galinheiro (15×12)
Manejo, ninhos e depósito. Medir portinhola para conexão real ao terreiro.

```text
############## 
#XXbbXXb#XXXc# 
#bbbbbbb#cccc# 
#bbbbbbb#cccc# 
###++#####+### 
#aaaaaaaaaaaa# 
#aXXXaaaaXXaa# 
#aaaaaaaaaaaa# 
#aaaaaaaaaaaa# 
#aaaaaaaaaaaa# 
#aaaaaaaaaaaa# 
######EE###### 
```

a = manejo (livre); b = ninhos (livre); c = deposito (livre).

Portas: manejo ↔ ninhos [3,4; 4,4]; manejo ↔ deposito [10,4]. Móveis: ninho_a, ninho_b, comedouro, bebedouro, sacos. Ninhos, poleiros, alimentação, ventilação e manutenção. Portinhola animal ainda requer levantamento de fachada.

Verificação estática: 98/98 células transitáveis alcançáveis; 3 cômodos, 2 portas internas, 98 células de visitante. Sem teste de corpo/renderer.
