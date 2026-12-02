# Painel de produção vigente | CP-63 (M13)

Pesos e metodologia IGUAIS aos do CP-61 e CP-62 (comparável): nota 0–100 × peso fixo (soma 100). Notas só sobem com evidência. **Não é aprovação artística nem teste físico.** Histórico: seções abaixo e `PAINEL_PRODUCAO_E_CONCLUSAO.md` (outra metodologia).

| Departamento | Peso | Nota | CP-62 | Contribuição | Evidência / lacuna |
|---|---:|---:|---:|---:|---|
| Simulação e ecologia | 15 | 78 | 76 | 11.70 | fogão e lenha com carbono contabilizado, oportunidades com consequência real, valeta de drenagem; solo vivo estendido |
| IA e moradores | 12 | 68 | 67 | 8.16 | oportunidades e memória de decisões, ofícios dos moradores em jogo; 8 propostas ainda pendentes |
| Arte de personagens e fauna | 10 | 68 | 63 | 6.80 | natação PixelLab (2 corpos, 3 direções), comer/descansar das aves e coelho, pintinhos, ofícios de 3 moradores; coelho/cardeal ainda pouco definidos |
| Arte de cenário e props | 10 | 60 | 58 | 6.00 | poças e lama em pixel art, mapa a partir do chão real; pastagens, margens e equipamentos ainda sem arte |
| Construções e interiores | 8 | 71 | 71 | 5.68 | sem mudança |
| Economia e jogabilidade | 8 | 65 | 62 | 5.20 | oportunidades (ovos, leite, canteiro), lenha, valeta; sem grind |
| Interface | 10 | 75 | 71 | 7.50 | placa do título, inventário com nomes e ícones de ferramentas, mapa artístico, dica contextual; faltam configurações completas e controles Android redesenhados |
| Áudio e música | 6 | 53 | 53 | 3.18 | sem mudança |
| Narrativa e cutscenes | 8 | 50 | 50 | 4.00 | sem mudança |
| QA, build e entrega | 13 | 55 | 53 | 7.15 | 4 suítes novas (fogo, oportunidades, ambiente, audio) no CI; sem S23 |
| **Total** | 100 | | 63,35 | **65.37%** | |

Saldo real PixelLab: 1.758 (ver `ORCAMENTO_PIXELLAB_CONCILIADO_M13.md`). Restante autorizado: fauna 11, moradores 5, ações 1, paisagem 21, construções 0 = 38; reserva 300; lote de 400 fechado; lote de 260 pendente.

---
## Histórico: CP-62 (M12)
Metodologia e pesos IGUAIS aos do CP-61 (comparável): nota 0–100 por departamento × peso fixo (soma 100). Notas só sobem com evidência (teste, captura ou commit). **Não é aprovação artística nem teste físico.** Histórico anterior em `PAINEL_PRODUCAO_E_CONCLUSAO.md` (outra metodologia) e CP-61 abaixo.

| Departamento | Peso | Nota | CP-61 | Contribuição | Evidência / lacuna |
|---|---:|---:|---:|---:|---|
| Simulação e ecologia | 15 | 76 | 72 | 11.40 | solo vivo (substrato, compactação, erosão com C/N conservados) lido pela mesma simulação; 400 dias, solo e longa verdes |
| IA e moradores | 12 | 67 | 66 | 8.04 | catálogo, vida social, encomendas; 8 propostas pendentes de decisão |
| Arte de personagens e fauna | 10 | 63 | 63 | 6.30 | inalterada nesta rodada; coelho/cardeal pouco definidos |
| Arte de cenário e props | 10 | 58 | 55 | 5.80 | shader do solo (seco/úmido/chuva/pisoteio), caminhos e poças; pasto/margens/equipamentos ainda faltam |
| Construções e interiores | 8 | 71 | 70 | 5.68 | interiores com escala pela régua e teste; abrigo do galinheiro com efeito |
| Economia e jogabilidade | 8 | 62 | 62 | 4.96 | encomendas regionais, vacas, pesca, processamento |
| Interface | 10 | 71 | 63 | 7.10 | UI kit, inventário e mapa dedicados, título com resumo, HUD limpo, microanimações; faltam configurações completas e controles Android redesenhados |
| Áudio e música | 6 | 53 | 45 | 3.18 | 6 temas (estações, festa, noite, título) e 14 efeitos originais procedurais; revisão humana pendente |
| Narrativa e cutscenes | 8 | 50 | 50 | 4.00 | 5 cutscenes; histórias pessoais pendentes |
| QA, build e entrega | 13 | 53 | 48 | 6.89 | 15 suítes no CI (solo, ambiente, áudio, longa, escala...); APK sem teste físico no S23 |
| **Total** | 100 | | 60,32 | **63.35%** | |

Saldo real PixelLab: 1.778; reserva 300 intacta; lote de 400 fechado. Autorizado restante: fauna 21, paisagem 21, moradores 9, ações 7, construções 0 = 58. Propostas pendentes: `PROPOSTA_LOTE_ARTE_M11.md` (260) e `PROPOSTAS_FAMILIAS_E_MORADORES_M11.md`.

---
## Histórico: CP-61 (M11)
Metodologia: nota 0–100 por departamento × peso fixo (soma 100). Notas só sobem com evidência (teste, captura ou commit). **Não é aprovação artística nem teste físico.** Histórico anterior, com outra metodologia: `PAINEL_PRODUCAO_E_CONCLUSAO.md`.

| Departamento | Peso | Nota | Contribuição | Evidência / lacuna |
|---|---:|---:|---:|---|
| Simulação e ecologia | 15 | 72 | 10.80 | balanços C/N, reprodução das galinhas, água do herói, encomendas |
| IA e moradores | 12 | 66 | 7.92 | catálogo, vida social em 3 dimensões, 8 propostas pendentes |
| Arte de personagens e fauna | 10 | 63 | 6.30 | 3 moradores, 7 espécies; coelho/cardeal pouco definidos |
| Arte de cenário e props | 10 | 55 | 5.50 | interiores com 7 peças; pasto/margens/equipamentos ainda faltam |
| Construções e interiores | 8 | 70 | 5.60 | estados, porteira, interiores de celeiro/galinheiro/depósito |
| Economia e jogabilidade | 8 | 62 | 4.96 | encomendas regionais, vacas, pesca, processamento |
| Interface | 10 | 63 | 6.30 | UI kit rural em status/loja/venda/diário/aldeia; faltam mapa, inventário dedicado, título, configurações |
| Áudio e música | 6 | 45 | 2.70 | áudio procedural provisório |
| Narrativa e cutscenes | 8 | 50 | 4.00 | 5 cutscenes; histórias pessoais pendentes |
| QA, build e entrega | 13 | 48 | 6.24 | testes ligados ao CI; APK sem teste físico no S23 |
| **Total** | 100 | | **60.32%** | |

Saldo real PixelLab: 1.778; reserva 300 intacta; lote de 400 fechado. Orçamento restante autorizado: fauna 21, paisagem 21, moradores 9, construções 0, ações 7 = 58 (construções esgotadas neste CP: 7 peças de interior). Proposta de lote maior: `PROPOSTA_LOTE_ARTE_M11.md`.
