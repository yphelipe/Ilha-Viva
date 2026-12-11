# MM18 | Integração, rig masculino e abrigo de pecuária (11/12/2026)

## P0 Consolidação
- Fast-forward de `origin/novo-rpg/mm18-cozinha` (4a99741) sobre o trabalho local (MM17-H1: batata-doce, zebus, CI verde ce0de85). Nada local foi perdido. Estudo de Jarbas (`27_ARQUITETURA_INTEGRADA_PERSONALIZACAO.md`) consultado: serviu de guia (avatar antes de camadas, abrigo físico sem teleporte), nenhuma pesquisa refeita.
- Profissões **não** foram integradas (CI correspondente não verificada nesta rodada).

## P1 Personagem masculino `fazendeiro_b` (candidato, sem aprovação artística)
Inventário: nenhum ativo masculino aprovável existia (só candidatos masculinos reprovados em `art_pixellab/hero/_candidatos_rejeitados_m18` do projeto antigo; não reutilizados).
Geração (PixelLab, todas as chamadas registradas no ledger/manifesto):
| Etapa | Rota | Créditos | Resultado |
|---|---|---|---|
| Personagem do zero (H2_char_fazendeiro_b) | create-character-v3 | 2,0 | **reprovado** pelo verificador: contorno 100% preto (mesma falha já documentada com `C_char_teo_c`; erro meu de repetir método catalogado como "não repetir") |
| Estado a partir da protagonista (H1_char_fazendeiro_b) | create-character-state (custo observado 10) | 10,0 | 8 giros aprovados pelo verificador, contorno tingido, mesma régua |
| Caminhada x4 direções | v3 template walking | 4,0 | 32 quadros |
| Enxada, regador, colheita, machado, picareta, foice (x4 direções) | v3 + enhance (`_v2`) | 6 x 4,2 = 25,2 | 36 quadros por ação |
Total desta frente: 41,2 créditos (H1 personagens 10 + H2 personagens 31,2). Saldo registrado 921,6; reserva de 300 intacta; trava de interiores ativa.
Correção de causa: `tools/pl_fluxo.py` não tinha texto de ação para chop/mine/scythe (KeyError antes de qualquer cobrança, zero custo); acrescentados `ACOES["chop"|"mine"|"scythe"]`.
Integração: giros promovidos de `candidatos/` ao rig jogável (mesmos bytes, sha conferido), catálogo regenerado (`CATALOGO_ANIMACOES_OK atores=6 arquivos=647`), `regua_escala.json` (fazendeiro_b = protagonista), validação do catálogo exige agora os dois rigs. `Avatares.disponivel("masculino")` passou a ser verdadeiro, logo o botão masculino da criação habilita; save v13 já persistia o avatar.
Testes: `animacoes_tests` 498/0 (antes 368; agora o masculino é obrigatório, 4 direções x 6 ações no rig próprio, apoio dos pés em todos os quadros de repouso/caminhada, save masculino v13). `ui_tests` 319/0, `check_escala` OK, `check_personagens` OK, `check_art` OK.
Evidência em cena real: `evidencias/mm18/avatares_feminino_vs_masculino_*.png`.
Observação honesta (IV-21): em escala e família é comparável; o rosto é muito parecido com o da protagonista (mesma base) e as cabeças das ferramentas do masculino são claras enquanto as da protagonista são de aço cinza (inconsistência de acabamento entre rigs). Candidato; aprovação é do Yan. Não declarado superior ao Stardew.

## P2 Abrigo físico (fatia demonstrável)
Diagnóstico: o pasto dos zebus é uma faixa isolada a leste (x 60–78, y 21–23); o celeiro fica a sudoeste (portão em 8–9,32). Não existia nenhuma ligação física, e a estrada de terra corta o caminho (zebus só andavam em campina).
Solução: `Rebanho.definir_abrigo()` calcula, por BFS sobre o mapa real, um corredor de manejo (pegada de 3 células livres, campina ou estrada, sem bloqueios) do pasto até as duas células ao lado do portão do celeiro (nunca as células do portão humano). Somente zebus **comprados** usam o corredor; o rebanho ambiente não mudou (rebanho_tests 51/0). À noite o zebu comprado caminha até o abrigo; de manhã volta ao pasto, também caminhando. Sem celeiro pronto ou sem corredor alcançável não há abrigo (e nada some). Zebu para quando o jogador está a < 28 px (escovar/ordenhar).
Testes (`gado_tests` 51/0): maior passo 3,5 px por tick (sem teleporte), animal sempre ativo, chega ao abrigo (81 s de jogo, corredor de 91 células), volta ao pasto, save/carga restaura. Captura em cena: `evidencias/mm18/zebu_*_celeiro*.png` (21:30, zebu ao lado do portão livre).
Limitações: corredor calculado sobre o layout estático (canteiros plantados e NPCs entram só como ocupação dinâmica); sem sala interna para animais (o animal fica na porta, não entra); galinheiro sem sala animal; arte de portão animal/baia não gerada (interiores bloqueados).

## Pendências cumulativas
Aprovação artística do Yan (masculino, batata-doce, zebu); fachadas (H1 arquitetura) sem método aprovado; ícone `leite`; bezerro/cria; sala animal e baias interiores (trava); profissões (aguardam CI); S23 não testado; MCP interativo; Context7 (Jarbas).
