# Checklist do pente-fino (por lote)

**Obrigatório antes da aprovação:** aplicar [skill stardew-visual](../.claude/skills/stardew-visual/SKILL.md). Stardew Valley melhorado é a direção central definida por Yan, não uma inspiração opcional. Escala de personagens e coerência visual são eliminatórias. Teo e galinheiro do piloto B estão sob reavaliação solicitada por Yan.

- [ ] Pixels: tamanho, paleta, contorno, fundo transparente, nitidez (zoom 1:1 e 4×)
- [ ] Família de arte coerente (mesma grama/paleta entre tilesets; escala char≈porta)
- [ ] Cena antes/depois, mesma câmera, vs referência concreta (estudo, sem cópia)
- [ ] Gameplay: andar, usar ferramenta, cultivar, dormir, salvar/reabrir, interação; toque (joystick/A/B); interrupção (pause/quit)
- [ ] Engenharia: testes positivos+negativos, CI verde, `check_art.py`, ledger conciliado (custo = delta de saldo)
- [ ] APK ARM64 exportado; boot/memória/frametime; evidência S23 separada da evidência Linux
- [ ] Manifesto por ativo: job, fonte, dimensões, hash, custo, estado (candidato→integrado→testado→aprovado|bloqueado)
- [ ] Nenhuma nota de qualidade baseada em contagem de arquivos ou CI verde

- [ ] Todos os repousos/caminhadas passam `tools/check_personagens.py`; ações com ferramentas inspecionadas quadro a quadro, corpo separado do envelope da ferramenta.
- [ ] Lado a lado no mesmo plano, zoom e câmera: protagonista, NPC, portas, animais e construções. Comparar proporções, âncoras e movimento, não só tamanho do canvas.
- [ ] Referência Stardew específica, amostra PixelLab original e evidência de revisão. Aprovação artística não inferida de CI ou relatório do produtor.


## Gate global (obrigatório em todo lote)
- [ ] Aplicar [diretriz global e matriz de qualidade](DIRETRIZ_GLOBAL_QUALIDADE.md), inclusive em tarefas sem arte.
- [ ] Comparar referência específica do sistema, lacuna anterior, experiência em jogo, integração com outros sistemas e profundidade real.
- [ ] Provar regressões positivas e negativas, save, uso real e validação qualitativa; identificar lacunas ainda impeditivas.
- [ ] Atualizar GDD, checkpoint, matriz de qualidade e evidências. Não declarar equivalente/superior, diversão ou aprovação do Yan com base apenas em CI.


## Gate Stardew Game Director
- [ ] Ler skill global, ficha de feature e corpus atual; comparar experiência desejada, regras, incentivos e resultado real.
- [ ] Investigar estratégias dominantes, grind, economia, causalidade, feedback e integração; validar alternativas, não apenas sucesso do fluxo ideal.
- [ ] Registrar fonte, evidência, hipótese/teste, limites e aprendizado no registro cumulativo. Manter requisitos de Yan e testes técnicos/visuais/humanos separados.


## Gate obrigatório: implantação e microdetalhes (correção solicitada por Yan)
A arte e a função isoladas não bastam. Antes de colocar ou mover qualquer objeto, desenhar/inspecionar o mapa real com a sua função, vizinhança, orientação, acesso, pegada, sombra e uso. Uma caixa de remessa pertence a uma área de serviço junto à casa/rota de retirada, jamais ao meio da trilha; composteira separada do percurso e próxima do manejo animal; reservatório coerente com captação e canteiros; portas, cercas e caminhos precisam de destinos. Não ocupar rota, soleira, cultivo, margem ou ponto de ação inadvertidamente. Avaliar todos os objetos de cada cena, inclusive os antigos: reconhecer pela silhueta sem legenda, proporção, propósito, posição, acesso do jogador, trânsito de NPCs/animais, luz e oclusão, interação e feedback. Verificar em captura do mesmo enquadramento/zoom antes/depois e em fluxo real, não apenas PNG ou CI. Para cada objeto novo/modificado documentar motivo espacial, células, teste de acesso/colisão, capturas e pendências. Gate técnico complementa, não substitui, a revisão humana. Se não houver arte autorizada, corrigir o que for possível sem gerar e declarar o restante. Ao mover sólidos, testar recuperação de saves que estavam na nova pegada. Esta obrigação vale para Claude, Jarbas e qualquer agente.
