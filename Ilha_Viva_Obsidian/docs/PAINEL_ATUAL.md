# Painel de produção | Ilha Viva

## Vigência PF-37 | 05/12/2026

Continuar `claude/chatgpt-m18-continuidade`, fonte `3ff8d3c8e9f5c9dfe662cb63074be16295a1e719`, Godot 4.6.3 e marco M18-PF37. Modal/HUD/gestos, cancelamento de obra, ícone bovino, sono sem reentrada, virada dos moradores, contabilidade da madeira vendida e elegibilidade de cultivos foram corrigidos. A inspeção da primeira tentativa encontrou também a legenda invertida da porta; a fonte vigente corrige os dois sentidos e acrescenta a regressão.

Testes locais: modal 90/0, ícones 17/0, sono 5/0, modelos do primeiro dia 87/0 e cena dirigida final 23/0 sem imagens. O fluxo de título/criador usa o botão real. A cena usa recursos iniciais reais e comprova entrada física, cocho e save, com posições dirigidas e fauna pausada. Integrado `47594384495` e diagnóstico `47594384500` concluíram com sucesso; primeiro dia renderizado 30/0 por largura, APK ARM64 em paisagem e projeto com hashes conferidos. Evidências e downloads ficam no snapshot PF-37. A próxima prioridade é verificar a rota espontânea da galinha entregue até abrigo e alimento, incluindo a diferença entre cena observada e LOD. Corrigir também PF-37.V5: o aviso de sede encobre parte da informação do cocho, em composição preexistente. S23, aprovação artística humana e pendências históricas de oclusão permanecem abertas. Nenhuma nota qualitativa foi atribuída; zero gasto PixelLab.

Resultados e limites: [[checkpoints/CP-2026-12-05-PF37]]. Os percentuais históricos abaixo não foram recalculados.


## Registro histórico PF-36 | 05/12/2026

[[checkpoints/CP-2026-12-05-PF36]] concentra o estado verificável: fonte tecnicamente validada `93baa61f`, branch `claude/chatgpt-m18-continuidade`. A rodada entregou reserva real, entrega no prazo, retirada parcial, consistência de cotações/callbacks e encerramento de áudio verificado. Pedidos 98/0, UI 42/0 e áudio 9/0; integrado `47589050259` e diagnóstico `47589050280` concluídos com sucesso. APK/projeto e hashes conferidos.

PF-36.11 liberou os 15 playbacks próprios, preservou um stream compartilhado e passou no fluxo integrado. A falha intermediária e o gate PF-36.12 permanecem documentados. Dez capturas finais confirmam V1/V2; V3/V4 e primeiro dia completo são a próxima frente. IV-21 permanece **não verificado** na avaliação qualitativa; S23 e revisão artística humana pendentes. Nenhuma nota ou porcentagem recalculada. Zero gasto PixelLab; saldo registrado mais recente 1.437, sem consulta atual à API.

## Histórico CP-68 e anteriores

As notas, saldos e percentuais abaixo foram registrados nas versões indicadas e não constituem uma medição atual nem aprovação de lançamento.

Pesos e metodologia IGUAIS aos de CP-61 a CP-66 (comparável): nota 0–100 × peso fixo (soma 100). Notas só sobem com evidência. **Correção:** o CP-67 não tinha atualizado este painel (ficou em CP-66); abaixo o histórico completo CP-66 → CP-67 → CP-68 parcial.

| Departamento | Peso | CP-66 | CP-67 | CP-68 parcial | Contribuição CP-68 | Evidência / lacuna |
|---|---:|---:|---:|---:|---:|---|
| Simulação e ecologia | 15 | 83 | 85 | 85 | 12.75 | atlas, solo vivo regional; autonomia regional/IV-19 pendente |
| IA e moradores | 12 | 74 | 74 | 74 | 8.88 | sem mudança |
| Arte de personagens e fauna | 10 | 72 | 72 | 73 | 7.30 | recolor do protagonista sem ruído de tecido (IV-20, antes/depois em qa/m18); refino por nova geração PixelLab, animais e andar de 8 quadros NÃO feitos |
| Arte de cenário e props | 10 | 78 | 80 | 85 | 8.50 | margens, costuras, solos, mercado próprio, família de 4 arbustos e banco (lote 3); toras sem variação (teto de equipamentos), árvores/flores novas e clima/estações pendentes |
| Construções e interiores | 8 | 76 | 77 | 86 | 6.88 | colisões físicas auditadas (510 colisores, 0 falhas), entrada só pelo vão, depósito reimplantado, 4 interiores funcionais do povoado, fade de porta; folha de porta animada e reformas visuais pendentes |
| Economia e jogabilidade | 8 | 70 | 70 | 70 | 5.60 | sem mudança |
| Interface | 10 | 86 | 86 | 88 | 8.80 | HUD em um bloco, objetivo que esmaece, moedas sob a barra, Salvar/Carregar no menu; inventário/menus/controles Android não redesenhados; sem teste no S23 |
| Áudio e música | 6 | 55 | 55 | 55 | 3.30 | sem mudança |
| Narrativa e cutscenes | 8 | 54 | 54 | 54 | 4.32 | sem mudança |
| QA, build e entrega | 13 | 63 | 66 | 72 | 9.36 | auditoria de colisões/sobreposições/entradas no smoke e CI, vídeo real de portas e interiores (presos=0), inventário e orçamento M18; sem S23 |
| **Total** | 100 | 72,42 | 73,39 | | **75,69%** | |

Saldo e autorizações: ver `CHECKPOINT_CONTINUIDADE.md` (CP-68) e `ORCAMENTO_PIXELLAB_CONCILIADO_M17.md` e `ORCAMENTO_PIXELLAB_CONCILIADO_M18.md` (saldo 1558, reserva 300 intacta, 800 não autorizados). Inventário: `INVENTARIO_ARTE_M18.md`..

---
## Histórico: CP-66 (M16)
| Departamento | Peso | Nota | CP-65 | Contribuição | Evidência / lacuna |
|---|---:|---:|---:|---:|---|
| Simulação e ecologia | 15 | 83 | 82 | 12.45 | lagoa como habitat; mundo 2× maior; fauna das bordas da região 1 |
| IA e moradores | 12 | 74 | 71 | 8.88 | moradores no povoado, rotas físicas de 1374 px, vizinhança por distância, migração de save testada |
| Arte de personagens e fauna | 10 | 72 | 72 | 7.20 | sem arte nova; refinamento gráfico dos personagens pendente |
| Arte de cenário e props | 10 | 78 | 76 | 7.80 | região 2 composta nas 4 estações, mata, lagoa, estrada e praça; pastos/margens ainda por refinar |
| Construções e interiores | 8 | 76 | 75 | 6.08 | povoado com 4 construções na régua; horta cercada; casa/celeiro não foram reposicionados |
| Economia e jogabilidade | 8 | 70 | 70 | 5.60 | sem mudança (serviços agora exigem ir ao povoado) |
| Interface | 10 | 86 | 84 | 8.60 | paisagem obrigatória (orientation=4, aspect expand, margens de segurança), mapa com abas; falta tipografia própria |
| Áudio e música | 6 | 55 | 55 | 3.30 | sem mudança |
| Narrativa e cutscenes | 8 | 54 | 54 | 4.32 | sem mudança |
| QA, build e entrega | 13 | 63 | 60 | 8.19 | povoado_tests (migração, alcance), checagem do manifesto no CI, vídeo com velocidades medidas; sem S23 |
| **Total** | 100 | | 71,04 | **72.42%** | |

---
## Histórico: CP-65 (M15)
Painel anterior (71,04%): ver `CHECKPOINT_CONTINUIDADE.md` (CP-65).

---
## Histórico: CP-64 (M14)
Painel anterior (68,08%): ver `CHECKPOINT_CONTINUIDADE.md` (CP-64).

---
## Histórico: CP-63 (M13)
Painel anterior (65,37%): ver `CHECKPOINT_CONTINUIDADE.md` (CP-63).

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
