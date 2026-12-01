# Painel de produção e conclusão | revisão CP-56 (M07)
Data: 2026-12-01. Base: painel de planejamento CP-55 (commit 12ddd8b, **46,25%**), atualizado **somente por evidência verificável** nesta janela (commits 014ae5f, 92a7f60, 6662620, 6d4b575, 35ee6fe). Pesos fixos. Não é data prevista nem medição do mundo ilimitado. Estado = implementado / testado / **aprovação artística humana** / pronto para release (nenhuma frente tem aceite artístico do usuário nem teste físico Android; por isso nada passa de 80).

| Frente | Peso | CP-55 | CP-56 | Pontos | Implementado | Testado (headless/CI) | Aprovado pelo usuário | Pronto p/ release | Lacuna real |
|---|---:|---:|---:|---:|---|---|---|---|---|
| Engine e persistência | 10 | 75 | 80 | 8,00 | + camada de cutscenes (estado `state.cutscenes` aditivo, migração sem quebrar saves antigos) | sim (`cutscene_tests`, smoke) | n/a | não (aparelho físico, slots) | S23 físico, múltiplos slots |
| Ecologia, clima, água, solo | 12 | 75 | 75 | 9,00 | sem mudança | sim (regressão verde) | n/a | não | calibração, IA mais profunda |
| Agricultura, pecuária, sobrevivência | 12 | 50 | 50 | 6,00 | XP com retorno decrescente (anti-exploração), ação sincronizada ao contato | sim | não | não | canteiros múltiplos, criação diversificada, conservação/processamento |
| Economia e progressão | 8 | 50 | 50 | 4,00 | sem mudança de escopo | sim | não | não | balancear, mercado regional |
| Construções e interiores | 8 | 50 | 55 | 4,40 | **registro de estados visuais** (ruína/reformado/melhorada com vestimenta de cena própria, não só tintura), trilhos caídos nos vãos da cerca | sim (`estados_tests`, capturas antes/depois) | não | não | **0/9 estados com arte final PixelLab** (vestimenta usa texturas antigas como provisório explícito); ninho/cocho não integrados ao galinheiro |
| Protagonistas e ações | 10 | 50 | 65 | 6,50 | conjuntos rurais (fazendeiro/trabalhador/alternativo), tecidos xadrez e jeans por máscara, 3 chapéus equipáveis (palha, feltro, boné), 2 penteados masculinos (raspado, degradê) + original, paleta de cabelo/pele, criador antes da partida, perfil v2 com migração; passada por contato, corrida feminina norte reparada | sim (528 quadros de chapéu, 176 de cabelo, save/migração) | **não** | não | penteados femininos, barba/bigode, cacheado/comprido (pendentes de arte), costas do degradê de aparência discutível, ferramentas/sono/nado |
| Fauna e animação | 10 | 50 | 50 | 5,00 | sem mudança (congelada) | sim | não | não | cinco espécies ainda antigas; comportamentos/arte |
| Mapa e arte ambiental | 10 | 25 | 25 | 2,50 | sem mudança | — | não | não | paisagem 100% PixelLab, biomas/chunks |
| Moradores e comunidade | 7 | 0 | 5 | 0,35 | só infraestrutura narrativa (cutscenes/eventos) e arquitetura proposta (`ARQUITETURA_COMUNIDADE_FAUNA_M07`) | parcial | não | não | **nenhum NPC implementado** |
| Interface e áudio | 5 | 25 | 30 | 1,50 | criador de personagem, editor de penteado/chapéu, rever cenas no Diário, legendas/Pular, áudio ambiente procedural (vento + pássaros) | parcial | não | não | polimento, mais sons, acessibilidade |
| Exploração, pesca e água jogável | 4 | 25 | 25 | 1,00 | sem mudança | — | não | não | pesca/nado inativos |
| QA e distribuição | 4 | 25 | 30 | 1,20 | CI inclui cutscene/estados, `aparencia_camadas` encadeado em `animal_sets` (antes quebraria o CI), reconstrução limpa de `godot/data` verificada localmente | sim | n/a | não | CI/APK da janela, S23 físico, revisão visual |
| **TOTAL** | 100 | 46,25 | | **49,45** | | | | | |

Estágio: alfa em produção. Variação +3,20 pontos, concentrada em protagonistas (+1,50), engine (+0,50), construções (+0,40), comunidade-infra (+0,35), interface (+0,25), QA (+0,20), cutscenes/infra e estados visuais. **Não** subiu por imagens geradas: cada ponto acima tem teste ou captura em `qa/m07/evidencias/`.

## Orçamento (conciliado com `GET /v2/balance`)
Gasto do piloto **122/122** (teto acumulado autorizado); saldo real **1.878/2.000**; reserva de 300 intocada (utilizável fora da reserva: 1.578); lote de 400 **fechado**; fauna congelada. Nesta janela: 3 gerações de cabelo raspado, 3 + 1 retentativa de degradê (vista norte saiu de frente), 1 geração de tecido perdida por falha do leitor (registrada), chapéus e tecidos antes. Próximo lote: ver `PROPOSTA_PROXIMO_LOTE_M07.md` (não iniciado, exige autorização).

## Próximas entregas
1. Autorização do próximo lote de arte (estados de construção, cabelos femininos, ferramentas) com critérios em `PROPOSTA_PROXIMO_LOTE_M07.md`.
2. Moradores (arquitetura proposta; implementação sem arte nova é possível com silhuetas provisórias marcadas).
3. Gate de lançamento: S23 físico, revisão visual do usuário, ZIP limpo, APK do CI.
