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


## Gate obrigatório de implantação espacial
Cada objeto deve ter propósito, posição lógica, pegada física, silhueta, acesso e vizinhança coerentes. Inspecionar toda a cena, inclusive objetos antigos, no zoom efetivo; comparar antes/depois em mesmo enquadramento. Caixas, composteiras e reservatórios fora da rota e dos canteiros, acessos livres. Testar sobreposição de sólidos, estados condicionais, circulação de jogador/NPC/fauna e recuperação de saves quando uma pegada muda. Executar `tools/check_implantacao.py` e testes Godot; gate estático não substitui revisão visual. Não gerar arte antes de definir escala, posição, orientação e função. Obrigatório para todos os agentes.


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores distintos com continuidade espacial. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.
