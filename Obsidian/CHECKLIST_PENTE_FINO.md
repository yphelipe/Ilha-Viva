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

## Gate de comparação MM08-C
- [ ] Ficha visual da família e três referências concretas (catálogo MM08-C).
- [ ] Cena completa antes/depois, mesmo zoom e plano; hierarquia de silhuetas e materiais.
- [ ] Porta/pegada/base e oclusão comprovadas em caminhada e contato reais.
- [ ] Melhorias perceptíveis sem descaracterização, não somente contagem, saturação ou CI.
- [ ] Atualizar GDD, Obsidian, skill, manifesto, ledger e checkpoint; separar validação técnica e visual.
