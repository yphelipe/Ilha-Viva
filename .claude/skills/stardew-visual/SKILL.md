---
name: stardew-visual
description: Direção artística obrigatória de Fazenda YNOVIQ. Aplicar antes de gerar, revisar ou integrar arte PixelLab, personagens, cenários, construções, interfaces, animações ou mudanças de câmera.
---

# Contrato artístico permanente de Yan

O objetivo é Stardew Valley melhorado: a mesma linguagem visual de RPG rural pixel art, reconhecível na cena inteira, com qualidade e acabamento superiores. Esta decisão não está aberta a pivôs. Referência de estilo não autoriza copiar sprites, personagens, mapas, retratos, textos, música, interface literal, marcas ou outros ativos do jogo comercial. Todos os ativos definitivos são originais e produzidos pelo PixelLab. Sem combate. Efeitos do motor são permitidos para iluminação, água, clima e movimento, não para mascarar arte ruim.

## Antes de começar qualquer tarefa de arte
1. Leia este arquivo, a régua e o checklist do Obsidian; consulte o GDD e os últimos screenshots.
2. Escolha referência concreta de Stardew Valley para a categoria: composição, fachada, NPC, animal, vegetação, água, interiores, retratos, UI, animação. Consulte primeiro as fontes oficiais https://www.stardewvalley.net/media/ e https://www.stardewvalley.net/press/ e o corpus já produzido no projeto anterior, se acessível. Anote fonte e categoria; use para estudo, não distribua/copiar ativos. Não procure referências de estilos divergentes.
3. Compare a família nova com os ativos bons e com a referência em escala equivalente. Não usar somente a cor como evidência de equivalência. Defina a altura útil, largura, âncora de contato, perspectiva, paleta, luz, espessura de contorno e pegada. Só então formular o prompt.
4. Cheque ledger/saldo/reserva, teto e escopo explicitamente autorizados por Yan. O presente documento não autoriza gasto; não liberar gerações adicionais automaticamente. Uma amostra por família antes de multiplicar.

## Padrão visual e critérios eliminatórios
- Pixel art top-down frontal 3/4 ortogonal. Volumes aparentes, bases e perspectiva iguais na cena inteira. Nada isométrico/diamante, proporções realistas de corpo fora da família chibi, arte vetorial, pintura ou outro estilo.
- Régua vigente: tile 16 px; protagonista 26–30 px úteis de altura e 12–22 px de largura; NPC adulto na mesma faixa salvo exceção documentada e autorizada (ex.: criança, diferenças intencionais de altura), sem inflar corpo para preencher o canvas. Tamanho do PNG não mede o tamanho do personagem.
- Medir pixels úteis (alpha), não canvas transparente. Verificar a altura/largura de cada repouso e caminhada, perfil e silhueta, tamanho de cabeça/tronco/pernas, roupa, mãos, consistência direcional. Para ação com ferramenta, distinguir corpo da ferramenta e da sombra: caixa total sozinha não certifica o corpo. Exigir prancha dos quadros e revisão da caixa do corpo. Sem esticar/escalar sprite no motor para disfarçar.
- Âncora dos pés, contato no mesmo plano, oclusão/Y-sort, sombra coerente, sem flutuar, deslizar ou atravessar. Comparar personagens lado a lado no mesmo plano e zoom, idle/andar e as quatro direções; capturar sequência em movimento, não só o melhor quadro.
- Arquitetura: fachada frontal e profundidade coerentes; porta, janela, telhado e materiais comparados com casa/protagonista. Rejeitar construção com estilo, contorno, luminosidade, escala ou perspectiva destoantes, ainda que a faixa numérica passe.
- Cenário: caminhos, água, margens, árvores, culturas, animais e interiores têm uma única família gráfica; diversidade natural, legibilidade, pixel nítido, evitar padrões repetitivos, mosaico de estilos ou grandes áreas vazias sem propósito. Interior fechado em área separada, com transição curta, conforme decisão do Yan de 09/12/2026; mudanças de arquitetura dependem de aprovação.
- UI: legibilidade real em paisagem no Android, ícones reconhecíveis no tamanho final, molduras e textos coerentes. Retratos e personagens devem preservar a identidade. Capturar tanto em zoom normal quanto de mapa e, quando possível, em S23.
- Fonte de engenharia: https://docs.godotengine.org/en/4.6/classes/class_sprite2d.html e https://docs.godotengine.org/en/stable/classes/class_canvasitem.html. Verificar offset, região, filtro nearest e transformações, além dos PNGs.

## Fluxo obrigatório de aprovação
Amostra -> medir -> prancha comparativa -> integrar em cena de teste -> capturas antes/depois -> revisar todos os quadros e interação -> confirmar escala, estilo e jogabilidade -> atualizar manifesto/ledger/Obsidian -> CI -> revisão independente de Jarbas/Yan.
Executar tools/check_escala.py e tools/check_personagens.py. O segundo é uma barreira de geometria para idle/walk; mede também o envelope das ações com ferramentas, mas **não** comprova proporção anatômica nem estilo. Inspeção humana continua eliminatória.
Não declarar aprovação artística a partir de CI verde, contagem de sprites ou aprovação do agente produtor. Estado permitido: candidato, integrado, teste técnico, aprovado visualmente por Yan, reprovado. Se Yan rejeitar, a rejeição prevalece. Não substituir arte boa sem comparação e não gastar novamente sem diagnóstico. Nunca baixar o rigor, esconder erro, desligar teste ou afrouxar a régua para passar.
Toda entrega deve indicar exatamente o que foi visto, o que foi medido, o que ainda falta e o que não foi testado no celular. Não alegar aprovação do usuário sem evidência explícita.

## Regressão atual que deve ser tratada antes de novos NPCs
Yan reprovou a escala/proporções do Teo e a divergência de linguagem do galinheiro no lote B. Reabrir as capturas da rodada6, inspecionar sprites fonte e renderização. Teo é candidato bloqueado para aprovação, não referência de novas gerações. Galinheiro requer nova avaliação frente à casa e à referência Stardew; não assumir aprovação anterior como aprovação de Yan. Corrigir com os ativos existentes quando viável, respeitando o orçamento restante explicitamente aprovado. Não fabricar aceite.

## Método de geração corrigido (MM06) — obrigatório antes de qualquer chamada paga
Ler `Obsidian/METODO_GERACAO_PIXELLAB.md`. Resumo: contorno só `selective outline` (enum exato; texto e parâmetro nunca divergem); personagem em 32×32 por referência/estado/do zero, nunca 48; paleta forçada da família; construção por `bitforge`, `isometric=false`, **só com referência/paleta APROVADA** (`tools/ativos_referencia.json`, nega por padrão: galinheiro, Teo, `art_rejeitados`, culturas e casa_d são reprovados como referência; hoje nenhuma construção está aprovada → `gen_sprite` BLOQUEADO até decisão do Yan); caminhada = `mode=v3` + `template_action=walking` (nunca `template_animation_id` não confirmado); publicação tudo-ou-nada em staging (`tools/pl_fluxo.py`, testada com API simulada em `tools/test_fluxo_api.py`): reprovou um quadro = conjunto inteiro em `art_rejeitados/`, pasta ativa intacta, direções seguintes não pagas, todo quadro no manifesto; altura útil/pé/canvas/paleta calibrados nos quadros aprovados da protagonista (sem exceção para caminhada); dry-run por padrão (`PL_GO=1` só com aceite do Yan); verificar saída (`tools/pl_metodo.py`) e comparar lado a lado no jogo antes de aprovar. Não repetir o mesmo método esperando resultado diferente. Pixels de Stardew nunca entram no gerador.


## Aprendizados comprovados do lote C (MM07) — ler antes de qualquer chamada paga
- **Personagem novo da família = `create-character-state` a partir da protagonista** (custo REAL 10,0; herda escala 28 px, contorno tingido e paleta). `create-character-v3` do zero ignora `outline` ("soft guidance") e não aceita `target_palette`: contorno preto e 31 px (Teo C, 2,0 perdidos). Não repetir.
- **Nunca levar custo `nao_verificado` como real ao aceite do Yan**: o `state` custou 5× a estimativa. Pedir autorização pelo pior caso ou calibrar antes com uma chamada que caiba no teto.
- O zip do `state` traz a linhagem da base: publicar só `<state_name>_rotations_*` (`pl_fluxo.so_estado`).
- Cor fora da paleta da protagonista (gorro teal) vira azul: é decisão de paleta, não de prompt.
- **Arquitetura**: nenhuma geração de construção sem paleta autoral VALIDADA pelo Yan (`paletas_autorais.arquitetura`, `python tools/paleta_arquitetura.py --validar-yan`). A proposta de 31 cores está em `Obsidian/paleta_arquitetura_proposta.json`. Não aprovar construção inferior para destravar.
- Teo D é **candidato** (parado 8 direções); caminhada pendente de nova autorização.

## Orçamento após o incidente MM07
Não confundir estimativa com teto remoto. Lotes encerrados e categorias sem autorização explícita não pagam. Custo desconhecido exige calibração única, reserva explícita no ledger e aceite de Yan para a exposição máxima; a API pode cobrar acima da estimativa. Incidente de cobrança ou job sem terminal interrompe novas chamadas até reconciliação. Nunca apagar lock/pendência para prosseguir. Aumentar orçamento não reduz o rigor artístico.


## Arquitetura (MM08-B, adendo do Jarbas) | aprendizados comprovados
- A `casa_d` é a referência interna: **fachada longitudinal frontal** (cumeeira/beiral horizontais, telhado como faixa de telhas, toras, contorno escuro único, sombreado detalhado). Ficha e receita em `Obsidian/FICHAS_FAMILIAS_VISUAIS.md`; método em `METODO_GERACAO_PIXELLAB.md` §MM08-B.
- **Não repetir (comprovadamente inadequado):** `view:"low top-down"` em construção; prompts de "proporção quadrada", "telhado alto/íngreme" ou "empena frontal" (viés de canto/isométrico); `init_image` com força 120+ (devolve o gabarito plano) ou 60 (perde o layout); gabarito sem detalhe; escalar/reamostrar para acertar o tamanho; `pixen` para a rota com paleta; pedir "tiny" para a abertura das aves (quebra a porta).
- **Usar:** `view=side` + `direction=south`, vocabulário da casa, canvas largo, gabarito autoral por escala (`tools/guia_galinheiro_v2.py <escala>`) com porta/abertura decididas antes, init ≈ 90, acabamento da casa, **medir a largura relativa à casa antes de integrar**, `arquitetura_tests.gd` (porta desenhada × gatilho × pegada por pixels × sombra × terreiro).
- Reprovação do Jarbas é **artística**; só o Yan aprova. Candidato nunca vira aprovado por CI verde.


## Escopo global obrigatório
Yan reiterou em 08/12/2026 (Brasília): Stardew Valley melhorado é meta mínima do **jogo completo**, não somente da arte. Ler `Obsidian/DIRETRIZ_GLOBAL_QUALIDADE.md` em toda retomada e aplicar seus gates inclusive à programação, conteúdo, simulação, progressão e experiência no Android. Esta skill complementa a matriz global; não substitui suas provas. Não copiar assets nem conteúdo literal, não relaxar orçamento, escopo offline ou ausência de combate.


## Aprendizados MM10 (comprovados, 09/12/2026)
- **Terreno:** `/create-tileset` com `lower_base_tile_id` não preserva a paleta do tileset-base: remapear por luminância para a família da grama, manter o original e reconciliar o hash no manifesto. Medir a máscara de manchas antes de capturar (1ª versão rendeu 0 células). Margem de lagoa mais densa lê como ecótono.
- **Ícones 32 px:** 1 amostra no slot real, depois lote; testar item a item (4/17 ambíguos). Prompt com um único objeto de silhueta distinta; peixe fino sai da régua (altura mín. 14). Itens sem ícone aprovado ficam em sigla até nova autorização; nunca integrar arte duvidosa.
- Família `objeto`: paleta EXPERIMENTAL autorizada pelo Yan em 09/12/2026 (não é aprovação de arte); usar `tools/paletas/objetos_vegetacao_proposta_v1.png`. Ver `Obsidian/MM11_RESULTADO_CLAUDE.md`.

## Aprendizados MM11 (comprovados, 10/12/2026)
- **Vegetação de água:** taboa/junco com `VIEW=side` (em pé), ninfeia com `VIEW="high top-down"`; taboas só em grama que toca a água, espaçadas, sem colisão; ninfeias só em água interior, esparsas por ruído. Uma variante baixa (junco) e uma variante de folhas quebram a repetição. Canvas mínimo 32x32 (pixflux recusa menos).
- **Mundo contínuo:** estender o mapa por post-step determinístico, sem portal e sem mexer no save; o morador mora no povoado e sai pela porta (nada de nascer na borda).
- **Desempenho:** camadas estáticas assadas numa textura (recomposta por hash do layout); medir sob xvfb (headless reporta 0 draw calls).
- **CI:** validar `ci.yml` com `yaml.safe_load` antes de empurrar (`: ` sem aspas em `name:` derruba o workflow sem jobs).
- **Fauna:** não renomear a categoria humana; o fluxo animal precisa de verificador próprio e custo observado antes de gastar (ver METODO).

- Família `objeto` segue bloqueada até paleta aprovada pelo Yan; ver `Obsidian/MM10_STARDEW_MELHORADO.md` (lote E).


## Gate obrigatório de implantação espacial
Cada objeto deve ter propósito, posição lógica, pegada física, silhueta, acesso e vizinhança coerentes. Inspecionar toda a cena, inclusive objetos antigos, no zoom efetivo; comparar antes/depois em mesmo enquadramento. Caixas, composteiras e reservatórios fora da rota e dos canteiros, acessos livres. Testar sobreposição de sólidos, estados condicionais, circulação de jogador/NPC/fauna e recuperação de saves quando uma pegada muda. Executar `tools/check_implantacao.py` e testes Godot; gate estático não substitui revisão visual. Não gerar arte antes de definir escala, posição, orientação e função. Obrigatório para todos os agentes.


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.


## Correção obrigatória | Interiores compartimentados (Yan, 09/12/2026)
Yan reiterou que interiores iguais sem paredes/ambientes são inaceitáveis. O estudo MM16 P11 foi corrigido: cômodo único não é regra geral. Referências e diagnóstico em Obsidian/MM17_REFERENCIAS_INTERIORES_CORRECAO.md. Nove gabaritos originais em Obsidian/plantas/MM17_PLANTAS_AUTORAIS_V1.json e .md: casa inicial, casa reformada, mercearia, oficina, Teo, beneficiamento, estufa, celeiro/silo e galinheiro; 28 cômodos e 19 ligações internas no conjunto de variantes (não são conteúdo ativo). Validação estática de geometria, todas as células de circulação, pontos de móveis e postos de NPC, acesso proposto de visitante e responsável; não constitui prova de movimento real ou de arte. Novo gate check_plantas_funcionais.py exige estrutura física: ao remover células das portas, a máscara de piso precisa separar os cômodos declarados. Contrato estrutura={comodos:[{id,uso,seed:[x,y]}],portas_internas:[{liga:[idA,idB],cells:[[x,y],...]}]}; piso e portas em f, divisórias em #; móveis nunca fazem papel de parede. Casa/instalação integrada só com justificativa concreta; mercearia, oficina, Teo e beneficiamento exigem divisão física. Legado inalterado permanece pendente. CI nova a validar. Produção padrão por componentes PixelLab (pisos, paredes, cantos, divisórias, portas, móveis por âncora), não PNG opaco de sala genérica. Não copiar planta/arte Stardew. Próximo trabalho deve materializar as plantas em jogo com fachada, escala, migração de save, oclusão, rotinas, UI e prova em movimento. Base 09b8133 e b19a75b, ambas CI verde. Novos gabaritos 5c2c420, branch novo-rpg/mm17-interiores-compartimentados; nenhum crédito consumido e nenhum mapa jogável alterado. As dimensões, permissões e programas de ambiente são propostas de Jarbas, revisar antes da ativação. Preservar todas as outras frentes e o orçamento vigente.
