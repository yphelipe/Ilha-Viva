# MM34-J2 | Reformas residenciais: leitura integral e requisitos de segurança

12/12/2026. Fonte direta: APKS 1.6.15.3 fornecido pelo usuário. Nesta sessão o arquivo externo tinha 271.187.968 bytes e o split_content.apk recuperado tinha 226.452.477 bytes, ambos parciais. O scanner de cabeçalhos locais encontrou 3.554 membros completos (3.550 XNB), parando no arquivo de música truncado. Não é uma validação do APKS inteiro. HomeRenovations.xnb foi lido integralmente: CRC e tamanho ZIP conferidos, payload XNB LZ4 com 6.049 bytes, 12 leitores, raiz de 18 entradas, zero chaves duplicadas e cursor final 6.049/6.049. A leitura foi executada em Python neste ambiente; o script de reprodução foi preparado para o repositório, ainda não executado aqui como arquivo publicado.

| Medida | Resultado |
|---|---:|
| Registros integralmente percorridos | 18 |
| Animação de construir | 8 |
| Animação de remover | 10 |
| Verificação de obstrução ativa | 16 |
| Requisitos | 24 |
| Ações | 20 |
| Grupos de áreas | 16 |
| Retângulos de intervenção com dimensões positivas | 22 |
| Áreas dinâmicas | 2 |

Dos requisitos, 22 são do tipo Mail e 2 Value; das ações, 18 Mail e 2 Value. Há oito inteiros positivos, oito negativos e dois nulos no campo numérico; não presumir significado econômico sem documentação da versão. Não foram publicados nomes de reformas, textos, preços, retângulos, ativos ou código comercial. Pets.xnb e FarmAnimals.xnb: apenas tabelas de 31 e 24 leitores e contagens raiz, respectivamente, não deserialização integral. A documentação pública consultada (https://wiki.stardewvalley.net/Modding%3AMigrate_to_Stardew_Valley_1.5 e https://stardewvalleywiki.com/Modding%3APets) descreve requisitos, ações, áreas e verificação de obstruções, além de estados, transições e animações de pets. Não atribuir algoritmos proprietários a estruturas de dados.

## Aplicação à direção do Ilha Viva

O planejador de decoração atual já verifica ocupação e caminho até a saída. A próxima reforma jogável deve separar condições, custo, escolha de área, máscara de intervenção, ocupação por atores e objetos, execução atômica e migração de estado. Recusar alteração que prenda alguém, bloquear o débito se a área não estiver livre, preservar o acesso aos móveis e à porta. Não confundir essa diretriz com reforma já implementada. Preservar a trava de interiores, identidade casa_d e aprovação de Yan. A nova missão Codex se concentra em tornar os personagens e animais fisicamente presentes, ampliar a variedade visual e materializar atividades. Jarbas permanece na simulação e auditoria de paridade.
