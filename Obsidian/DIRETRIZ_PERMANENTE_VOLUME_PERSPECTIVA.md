# Diretriz permanente | Volume, perspectiva e leitura espacial

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.

**Decisão de Yan, 09/12/2026.** O jogo inteiro deve parecer um mundo habitável visto em perspectiva top-down frontal 3/4 ortogonal, não uma coleção de figuras deitadas sobre um tapete. A referência continua sendo Stardew Valley melhorado, com arte final original PixelLab, sem copiar seus sprites. A exigência vale para toda cena, não apenas personagem ou construção nova. "Aerodinâmica", no contexto deste adendo, é interpretada como geometria, volumetria, perspectiva e coerência espacial, não como simulação de fluidos nem mudança de câmera.

## 1. Modelo espacial comum
- Um plano de chão coerente, eixos ortogonais consistentes, mesma relação aparente entre largura, profundidade e altura em toda a cena. Manter o top-down oblíquo frontal vigente; não misturar vistas zenitais, diagonais isométricas ou perfis incompatíveis. Não impor um ângulo numérico arbitrário.
- Diferenciar a base física no chão da altura projetada na imagem: parede, telhado, copa, personagem e móvel têm partes elevadas. Piso, sombra e pegada de contato não são a mesma coisa. Mesmo quando o terreno é plano, a cena precisa mostrar volumes verticais. Não inventar relevo ou aplicar inclinação global para esconder o problema.
- A escala permanece relativa à protagonista em pixels nativos, sem esticar, achatar, girar ou reamostrar sprites para forçar encaixe. A correção de uma perspectiva errada é na arte e no posicionamento, não no zoom.

## 2. Arquitetura, mobiliário e interiores
- Construções com base assentada, fachada vertical legível, parede e telhado com profundidade, beirais, portas e janelas orientadas de modo compatível. Variar planta, silhueta, materiais, anexos, pé-direito, quintal e interiores por função e morador; recolorir a mesma forma não é identidade.
- Portas, degraus e soleiras conectam o piso externo ao destino interno de forma coerente, ainda que sejam áreas separadas. Paredes, móveis, corredores e pontos de ação precisam expressar um espaço habitável. Casas, lojas e oficinas usam transição breve pela porta e enquadramento próprio, sem imposição de caber na projeção 1:1 da fachada. A continuidade de tela não é requisito para construções fechadas; preservar como possibilidade técnica para estruturas abertas, mediante decisão explícita do Yan.
- Separar pegada física de altura projetada: oclusão sob copa/beiral não equivale automaticamente a colisão de todo pixel opaco. Definir por família as partes sólidas reais, área acessível, ponto de contato e camada de sobreposição; reconciliar a régua/testes existentes com a geometria comprovada antes de mudar colisões, jamais abrir atravessamento de parede ou liberar por conveniência.
- Não usar telhado zenital colado ao piso, fachada ausente, mobiliário deitado, portas desenhadas sem acesso, sombras desconectadas ou planta genérica como entrega definitiva.

## 3. Personagens, fauna e movimento
- Personagem e animal em pé, pés/patas ancorados ao chão com postura, anatomia e altura compatíveis com a mesma projeção. Em caminhada nas quatro direções, o deslocamento da âncora corresponde ao contato real; não flutuar, escorregar, achatar ou parecer caminhar sobre uma imagem impressa.
- Oclusão ordenada pelo ponto de apoio no chão: em frente ao objeto aparece à frente, atrás de volume aparece parcialmente oculto quando aplicável. Testar aproximação, passagem lateral, retorno, entrada/saída e mudança de direção sem atravessar sólidos. Não modificar a câmera por direção do personagem.
- Sombra de contato e direção de iluminação coerentes entre famílias. Não resolver volume exclusivamente com sombra, contorno, cor, pós-processamento ou animação de escala.

## 4. Terreno e ambiente
- Geografia de verdade: caminhos chegam a destinos, terrenos respondem ao uso, margens de água, vegetação, muros, pedras, desníveis e transições pertencem à mesma perspectiva. Relevo quando previsto deve ter relação entre patamares, altura aparente, acesso e colisão; não simular profundidade com decoração aleatória ou recortes que pareçam papel.
- Camadas de solo podem ser naturalmente planas, mas árvores, cercas, casas, objetos e pessoas criam profundidade, escala e leitura de distância. Usar distribuição orgânica, zonas funcionais, silhuetas, espaços de respiro e massas visuais, sem padronização de quintais e ambientes.

## 5. Gate eliminatório de qualidade (todo lote e checkpoint)
Antes de pagar: definir finalidade, classe e dimensões de referência, perspectiva, base/pegada, altura, âncora, vizinhança, oclusão e posição no mapa. Fazer primeiro uma amostra representativa da família. Após integrar: comparar em tamanho nativo e zoom de jogo com referências locais de estudo de Stardew e réguas internas, em cena real, não apenas PNG.

Registrar evidências:
1. Capturas antes/depois no mesmo enquadramento da fazenda, povoado, lagoa, quintais e interiores alterados.
2. Prancha de escala com protagonista, fachada/porta, móvel, vegetação e fauna relevantes, todos assentados no mesmo plano; marcar base física, âncora, altura e contorno do volume.
3. Sequência de movimento/oclusão: quatro direções; frente/lateral/atrás de construção, árvore e móvel; pés/patas no chão; atravessar soleira quando prevista. Conferir que a parte visível e a colisão fazem sentido.
4. Verificar a geometria e circulação no layout real: acesso, sobreposição, sombra, coerência com objetos vizinhos, interiores distintos, save/reload se houver alteração espacial. Executar check_escala, check_personagens, check_implantacao e testes Godot aplicáveis; verificação de pixels não substitui avaliação visual.
5. Por cenário/família, registrar "passa", "candidato com pendência" ou "reprovado", com motivo e evidência. Não multiplicar uma família que ainda parece deitada, achatada, sem volume ou inconsistente. CI verde não é aceite artístico.

**Escopo e orçamento:** este adendo não autoriza créditos adicionais, troca de câmera, mudança do estilo ou substituição de assets aprovados sem revisão. Usar apenas as categorias e tetos autorizados no ledger. Aplicar também retrospectivamente às artes já integradas, priorizando os erros mais perceptíveis. GDD, skills, checkpoint e evidências devem acompanhar as correções. A meta é qualidade profissional e profundidade em todo o jogo.


## MM17 | Arquitetura espacial obrigatória (Yan, 09/12/2026)
Yan exigiu distribuição de casas, ambientes e interiores com rigor máximo. Nova diretriz `Obsidian/DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md`, cumulativa com progressão e volume/perspectiva. Base a0519ac: CI 48401557188 success, mapa 80×38, 463 objetos, obras v12; casa e mercearia compartilham máscara 16×12; balcão bloqueia 3 fileiras, Lúcia está em célula bloqueada; Teo e oficina são espaços únicos. Medição de piso estática e três capturas históricas inspecionadas. Priorizar mapa diretor, lote com uso/vizinhança, planta funcional antes de arte, circulação, espaços público/privado/trabalho, mobiliário, reformas e identidade. `tools/check_plantas_funcionais.py` e `godot/data/contratos_arquitetura.json` introduzem gate técnico para novas/alteradas plantas; legado explícito pendente, não aprovado. CI nova a validar. Sem alteração de runtime/layout/save, zero créditos. Branch `novo-rpg/mm17-arquitetura-implantacao` incorpora também adendo de melhorias 6d45971. Não sobrescrever Claude; conferir head real antes da integração.
