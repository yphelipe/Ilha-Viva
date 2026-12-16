# Diretrizes do Yan | arquitetura, interiores e geografia (15/12/2026)

Registro vigente para **todos os agentes** (Claude, Codex, Jarbas). Complementa `GUIA_TRACO_CASA_D.md`: a casa do jogador continua sendo a referência de traço; estas diretrizes mandam na **estrutura**.

## A. A identidade de cada lugar começa pela arquitetura e pela geografia
1. **Cada construção tem projeto próprio** (casas, comércios, oficinas e estruturas rurais): silhueta, volumes, alturas, formato e inclinação do telhado, vãos, materiais, varandas, anexos e implantação no terreno conforme função e morador.
2. **Fachada corresponde à planta, aos andares e à entrada jogável.** Não se desenha andar superior sem escada e piso acessíveis dentro; não se move a porta sem mover o portal.
3. **Rejeitar** fachada que repete a mesma estrutura com outra cor, placa ou enfeite. Critério medido: `tools/check_contorno.py` (perfil da linha de telhado em 48 colunas + proporção; vizinho com perfil < 0,06 **e** proporção < 0,10 = repetida). Inspeção humana do contorno continua obrigatória.
4. **Interiores reconhecíveis mesmo sem móveis**: quantidade e distribuição de cômodos, recortes, paredes, passagens e circulação variam por morador e função. Incluir casas térreas compactas, casas divididas e **sobrados com escada funcional**, andar superior acessível e fachada compatível.
5. **Mundo**: regiões distintas (planícies abertas, terra exposta, gramado/rochoso, encostas, desníveis, montanhas) e áreas sem montanhas ou rios. **Rio segue o relevo**, margens naturais, cachoeira onde houver queda, poço na base e continuidade da água. Vegetação e transições de solo por habitat. Distinguir sempre **solo cultivável × trilha × barreira**.
6. Arte 100% PixelLab, sem moldes de código; preservar saves; testar no Godot ida e volta, escadas, portas, NPCs, rampas, travessias, margens, colisões e plantio; capturas comparáveis (mesmo zoom, personagem, mapa, plantas) distinguindo **integrado × planejado**.

## B. Auditoria feita em 15/12/2026 (o que a diretriz encontrou)
| Achado | Evidência | Situação |
|---|---|---|
| Padaria usa a arte da mercearia; moinho usa a do celeiro | `farm_layout.json` `salas.padaria.arte = sprites/interior_mercearia_f1`; `salas.moinho.arte = sprites/interior_celeiro_f1` (a sala é composta por `fornada.sala()` a partir de recortes dessas artes) | **PENDENTE** (bases próprias PixelLab + plantas) |
| Interiores do lote 20 mantêm a planta antiga | `interior_mercearia/teo/oficina_f1` foram redesenhados no traço da casa_d **com o mesmo layout**; não cumprem "planta própria" | **PENDENTE** (reabrir plantas; ver C) |
| Fachadas do lote 20, 1ª rodada, repetiam a silhueta antiga | perfis de telhado: mercearia×oficina 0,069; Teo×moinho 0,043 | **REJEITADAS** (5 candidatos no MANIFEST) e refeitas |
| Casa do jogador e padaria quase idênticas por contorno | `check_contorno.py`: perfil 0,048, proporção 0,01 | **PENDENTE** (nova fachada da padaria) |
| Anexos domésticos repetidos (cama de retalhos, abajur, fogão de pedra da casa_d na oficina e na mercearia) | `STATUS_PRODUCAO.md` §1 | **PENDENTE** |
| Plantas já feitas em outras branches | `novo-rpg/arquitetura-vila-3` (4a8b5877: três plantas e toque nas alas; 541cf385 matriz histórica), `jarbas/plantas-vila-dez14` (14440468: alcova, galeria, sala de montagem; `Obsidian/PLANTAS_VILA.md`) | **NÃO integradas**; conferir conflitos em `farm_layout.json`/`make_layout.py` antes de refazer plantas |

## C. Plano de execução (ordem)
1. Integrar `arquitetura-vila-3` e `plantas-vila-dez14` seletivamente (cherry-pick + conflitos), rodar a cadeia de guardas (planta_88, check_mundo_mm24, base_costa_mm39, legado_mudas, rota_cabo).
2. Plantas distintas por morador: térrea compacta (Teo), dividida (Lúcia/mercearia com sala de trás), **sobrado com escada** (casa de vila a definir, fachada de dois pavimentos); interiores só com paredes/passagens reconhecíveis sem móveis.
3. Bases PixelLab próprias para padaria e moinho; fachada nova da padaria (hoje ≈ casa_d).
4. Mundo: atlas de relevo (`regioes`/`superficies` em `farm_layout.json`), rio com cachoeira e poço na base, áreas sem rio/montanha, transições por habitat; PixelLab para os tiles; testes de travessia e plantio.

## D. Integrado × planejado (neste commit)
- **Integrado**: 3 fachadas com contorno próprio (mercearia de quatro águas e chaminé de tijolo; casa do Teo em palafita com telhado saltbox; oficina com telhado de uma água, porta de correr e baia de lenha). Defeito F-L20-1 (pedra `vruped` sobre o cume do telhado da mercearia) **resolvido**: pedra movida para 42,10, acesso à ruína preservado (`ruina_acesso_tests.gd`, ida e volta físicas), hashes históricos mantidos (o deslocamento é desfeito explicitamente nos verificadores).
- **Planejado, não feito**: tudo em B marcado PENDENTE e todo o item C.
