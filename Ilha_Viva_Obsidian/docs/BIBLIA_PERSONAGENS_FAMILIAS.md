# Bíblia de personagens, famílias e continuidade social | CP-59c
Data 2026-12-02. Pedido do usuário: organizar idades, famílias, referências e características individuais enquanto Claude executa M09.2. Não interromper a execução nem gerar arte nova. Auditoria no HEAD 3b6a3521a341c24a221cfe3a1550833d4ef9a91e; consultados godot/design/moradores_m07.json, tools/pixellab_moradores_m09.py, CHECKPOINT_CONTINUIDADE.md e sprites south.png dos três moradores. Corpos próprios gerados com 15 créditos (2 base + 3 caminhada por morador), candidatos sem aceite final. Catálogo ainda descreve arte provisória; corrigir metadados no próximo checkpoint, sem sobrescrever alterações concorrentes.

## Cânone existente e propostas
| ID estável | Nome | Cânone existente | Idade inicial proposta | Família proposta |
|---|---|---|---:|---|
| helena | Helena Duarte | Comerciante; comunicativa, acolhedora, bem-humorada; mulher de meia idade, coque escuro, avental e saia | 46 | marido e filha jovem adulta |
| tobias | Tobias Wren | Carpinteiro; reservado, cauteloso, experiente; homem robusto mais velho, barba grisalha, chapéu de feltro | 58 | filho adulto que deixou o vale |
| clara | Clara Whitfield | Veterinária itinerante; curiosa, dedicada, observadora; jovem ruiva, chapéu de palha, colete e bolsa | 29 | pais em outra região |

Helena: comércio familiar, preocupação com pequenos produtores. Tobias: conhecimento das construções do vale e lembranças do imóvel do protagonista, desejo de transmitir conhecimento. Clara: ligação com animais e natureza, dilemas profissionais e planos próprios. Idades, histórias e famílias são propostas apresentadas ao usuário; não implementadas. Não inventar nomes ou idades definitivas dos parentes. Compartilhar nó de entrada leste NÃO significa morar na mesma casa ou ser parente. Não deduzir idade exata pelo sprite.

## Registro único antes de ampliar elenco
Dados por ID estável: nome, data de nascimento no calendário (ano/mês/dia), idade derivada, etapa de vida, residência/household_id, profissão, horários, IDs de arte, traços, competências, valores, objetivos, interesses, hábitos, biografia, vínculos familiares, relações sociais, fatos conhecidos e eventos pessoais. Distinguir identidade canônica (dados autorados) de estado mutável (save). Não duplicar idade e data de nascimento como valores independentes.
Famílias: IDs de pessoas e domicílios, vínculos tipados e recíprocos (parental, conjugal, irmãos derivados), integridade referencial, diferença de idade plausível, ausência de ciclos de ancestralidade, membros fora do mapa registrados sem simular sprites. Moradia compartilhada é independente de parentesco. Relacionamentos evoluem por acontecimentos reais; afeto, confiança e conflito não são uma única barra.
Calendário: usar o relógio já existente, não o calendário real do aparelho; aniversários, festivais e eventos opcionais. Política de envelhecimento, crescimento, romance, casamento, filhos, sucessão e morte a decidir com usuário antes de implementação. Preservar sandbox permanente; não impor tragédias nem descendência ao jogador.
Diálogos e narrativa: evitar onisciência, parentescos contraditórios, exposição artificial, falas infantis/adultas inadequadas à idade. Eventos podem envolver família, vizinhos, conflitos de interesse, apoio e reconciliação, sem forçar trama. Usar memória situada existente, não LLM online.
Arte: idade e personalidade reconhecíveis por silhueta, postura, roupa, gestos, rotina e voz textual; manter régua de escala e perspectiva. Não regenerar os três moradores por causa de propostas de idade. Expandir elenco conforme bairros, casas e profissões funcionais, não por quantidade de sprites.

## Referências verificadas
- Stardew Valley Wiki, Villagers e Calendar: rotinas por hora/clima, aniversários e relações. https://stardewvalleywiki.com/Villagers ; https://stardewvalleywiki.com/Calendar
- Marvelous, Story of Seasons: A Wonderful Life: crescimento dos filhos e narrativa entre gerações. https://marvelousgames.com/games/story-of-seasons-a-wonderful-life/ ; https://www.storyofseasons.com/awl//memories/
- Xbox Wire, apresentação do remake (2023): interesses e crescimento dos filhos, memórias e atividades familiares. https://news.xbox.com/en-us/2023/06/27/story-of-seasons-a-wonderful-life-remake/amp/
Usar mecanismos como referência, sem copiar personagens, diálogos, cenas, arte ou história. Não impor salto temporal por capítulos do jogo de referência; a política temporal precisa respeitar o sandbox.

## Integração futura
Consolidar catálogo atual, campos de identidade e relações com IDs estáveis, validar árvore familiar e coerência cronológica; migrar saves de modo aditivo. Depois, aprovar os novos membros e seus papéis, residências e histórias antes de autorizar arte. Testar aniversário na virada de ano, consistência de parentesco, save/load, ausência de parentes fora do mapa, fatos conhecidos e eventos únicos. Não abrir outra missão enquanto Claude executa M09.2. Nenhum gasto, código de jogo ou teste nesta revisão.