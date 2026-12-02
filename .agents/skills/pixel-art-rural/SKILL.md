---
name: pixel-art-rural
description: Produzir e revisar pixel art autoral de cenário rural, arquitetura, flora, fauna e objetos, coerente com o protagonista aprovado.
---

# pixel-art-rural

Status: procedimento inicial v1; validar e refinar com evidência de cada missão.

1. Leia ARTE, PROTAGONISTA, QA_SPRITES e AMBIENTACAO_EUA; localize atlas real e compare em escala de runtime. Nunca redesenhe protagonista sem autorização.
2. Pesquise fotografias e anatomia/arquitetura regionais como referência, sem copiar assets. Escolha silhueta, proporções métricas relativas, paleta, direção de luz e material. Pixel art desenhada, volumes claros, clusters de pixels intencionais, sem ruído fotográfico, plástico, contorno inconsistente ou visual genérico.
3. Use perspectiva top-down oblíqua fixa, bases no chão, altura projetada distinta da pegada, oclusão por profundidade, caminhos orgânicos e transições naturais. Não confunda grade lógica com geometria visível.
4. Produza PNG com transparência real quando necessário, resolução nativa consistente, atlas e manifesto com dimensões, pivôs, origem, hash e status. Evite reescalar com filtro borrado; nearest-neighbor na exibição apropriada.
5. Compare lado a lado com protagonista, terreno, árvores, portas e animais; verificar silhueta no tamanho real em tela móvel, luz, colisão e profundidade. Arte gerada ou desenhada é candidata até inspeção visual humana. Se rejeitada, registrar motivo e preservar versão aprovada.
Saída: asset original, fonte editável quando disponível, manifesto, prova visual em HTML e resultado de aprovação. Não afirmar qualidade artística com teste automático.

## Adendo obrigatório: MCP artístico e inteligência auxiliar de desenvolvimento
Usar MCPs e ferramentas gratuitas disponíveis quando houver ganho demonstrável em desenho pixel art autoral, pesquisa visual, anatomia, animação, paleta, perspectiva, escala, atlas, alfa, pivôs, oclusão, costuras e QA visual. Verificar compatibilidade, licenças, custo e permissões; não instalar serviços pagos nem pedir segredos. Produzir elementos úteis em lotes sem sacrificar acabamento; preservar protagonista aprovado. Revisar no tamanho de jogo e registrar evidência visual. A IA de mundo aprende localmente no save por experiências e memória limitada; agentes adaptam decisões, sem alterar leis naturais ou agência do jogador. Separadamente, desenvolver ferramentas de diagnóstico da simulação, análise de eventos causais, detecção de desequilíbrios, relatórios e sugestões de melhorias para Codex e skills. Nenhuma alteração autônoma irrestrita de código ou regras científicas; propostas passam por validação, testes e versionamento. Não confundir aprendizado persistente com treinamento global do modelo. Priorizar primeiro um comportamento adaptativo demonstrável e um diagnóstico reproduzível. Atualizar skills com resultados reais e economia observada.

## Inspeção de PNG por leitura independente

No CP-06 o cruzamento entre `inspect_file` do servidor MCP local e Pillow detectou 2.442 pixels semitransparentes em um único quadro aprovado do protagonista. Para decidir se um PNG admite reexportação com paleta indexada, executar `tools/inspect_sprite_mcp.py` sobre uma cópia. Conferir o hash, as dimensões, as contagens de alfa e a paleta. Preservar o original RGBA quando a conversão reduz a cobertura. Usar o manifesto da arte para pivôs e recortes. O verificador informa propriedades de pixels. Aprovação de silhueta, movimento e perspectiva continua visual.

Procedimento, revisão fixada, instalação temporária e evidências em [Ferramentas continentais](../../../Ilha_Viva_Obsidian/docs/FERRAMENTAS_CONTINENTAIS.md). Localizar o commit de introdução com `git log -1 --diff-filter=A --format=%H -- tools/inspect_sprite_mcp.py`.

## Aprendizado CP-13: curadoria de prancha gerada externamente
Preferir PNG original transparente; screenshots JPEG introduzem contaminação de chroma key, reamostragem e sobreposição de UI. Quando só houver captura, selecionar objetos completos e tratar recorte como candidato, não arte final. Não eliminar verdes legítimos; ajustar alfa e spill com inspeção visual. Conservar atlas anterior e oferecer comparação no render real, preservar pivôs e proporções; estação não deve trocar identidade da árvore. Registrar a origem e os bloqueios de sincronização. Não declarar sprites decorativos como indivíduos simulados.

## Aprendizado CP-14
Usar imagem integral enviada em vez de screenshot. Recortar na resolução fonte, conservar proporções, determinar escala pela altura do protagonista e elementos arquitetônicos, alinhar base e colisão à geometria projetada. Redimensionar uma vez na escala lógica e testar zoom inteiro. Preservar identidade sazonal e distinguir decoração de simulação. Registrar limitações de perspectiva, compressão e QA visual. Não promover arte candidata sem revisão.

## Fauna lote 02 | Curadoria e qualidade das próximas gerações
Fontes integrais Gemini 691743.jpg (esquilo), 691744.jpg (coelho), 691745.jpg (insetos), todas WebP 1536×857. Preparados 70 quadros RGBA em células 256×240 sem redimensionamento: esquilo 24, coelho 22 (excluídos quadros 2/3 de comer por vegetação sobreposta), borboleta 6, abelha 12 em duas sequências alternativas, libélula 6. 12 sequências candidatas; pivôs terrestres 128×230, voo provisório 128×150. 152 verificações de arquivos/organização e 6 de visualizador HTML offline Chromium 144.0.7559.96. Sem integração ao Campo 07, escala final, validação biomecânica ou Android físico. ZIP Ilha_Viva_Fauna_Lote_02_Assets.zip e visualizador Ilha_Viva_Fauna_Lote_02.html entregues no chat, binários ainda locais. Regra do usuário: melhorar contornos, aumentar resolução útil por sprite, evitar serrilhado grosseiro e blur; pedir menos quadros por prancha, máxima resolução nativa, fundo transparente ou magenta puro, mesma identidade e perspectiva, sem ampliação artificial. Preservar pixel art e revisar em escala real de gameplay; não usar suavização global. Adiar polimento dos sprites anteriores para avançar catálogo. Próximos: cardeal e vistas direcionais/poses faltantes, flora e estados de crescimento; integrar posteriormente em simulação causal, não decoração estática.

## 2026-11-30 | Lote ecológico Gemini, após CP-21
Dez originais WebP 692768, 692767, 692766, 692763, 692764, 692765, 692762, 692761, 692760, 692758; resoluções 1536×1536, 1536×1147, 1536×857 e 1536×838. 169 recortes RGBA sem ampliação: 133 candidatos, 20 em revisão de borda, 16 em revisão de asas. Árvores 29, flora 29, insetos/invertebrados terrestres 65, fauna aquática 23, decomposição/solo 11, manejo 12. 676 verificações técnicas de arquivos e 24 testes Chromium 144.0.7559.96 offline, sem erro JS ou requisição externa. ZIP Ilha_Viva_Ecologia_Gemini_Assets.zip (16.656.570 bytes), catálogo Ilha_Viva_Ecologia_Gemini.html, manifesto, fontes e scripts locais. Catálogo não é jogo e não equivale a aprovação artística/biomecânica. Contornos e asas podem reter magenta; pivôs provisórios. Não usar copas brancas como inverno de caducifólias, pinheiro alaranjado como outono normal, brotos com frutos, falsa samambaia adulta ou semente alada sem broto como estágios botânicos. Comedouro e bebedouro vazios de modelos distintos não equivalem aos estados parcial/cheio. Fauna aquática com cenário, água, brilho, blur ou agrupamentos mantida como referência original. Não contar recortes duplicados de lotes anteriores como novos assets únicos. Pendentes: suínos, aves domésticas, predadores e fauna selvagem restante, rã adulta, correção da raposa-cinzenta (alimentação, caça, presas e dieta oportunista), integração de recursos florestais e habitats aquáticos ao Campo 13. Priorizar Gemini em lotes, sem textos e cenários incorporados; uma espécie por prancha de comportamento. Não sincronizado binariamente nem integrado ao jogo.


## CP-25: lotes guiados pelo mapa
Aprovar sprites por função, comparar com runtime no catálogo e no mapa; não multiplicar objetos sem papel ou coerência de escala. runtime/campo-continental/art/review.py gera três candidatos e audita PNGs existentes. O MCP Davidkim9 já foi testado no CP-06; seguir FERRAMENTAS_CONTINENTAIS e usar cópias, commits fixados, aprovação e regressão. Não declarar que Codex cloud instalou o MCP.

## Campo 19 | CP-27

Derivar os acessos da silhueta e da posição do chão no atlas aprovado. Manter a silhueta da construção em ambos os modos de arte quando uma porta já estiver alinhada à geometria. Conferir dimensões e alfa com o MCP local, preservar os originais, e separar candidatos da margem e objetos internos no manifesto.

## Campo 20 | CP-28

Derive a profundidade horizontal da fachada pelos segmentos frontais da planta. Faça o corte em colunas do atlas em runtime, preservando a imagem Gemini e seus pivôs.


## Aprendizado CP-36 (Godot M04)
- Antes de gerar arte, recuperar o que já existe no atlas aprovado: estações das copas, repousos e adereços.
- Conferir a organização do mapa em captura real: canteiros sobre a estrada e árvores dentro de recinto cercado são defeitos.
- Caminhos devem usar a paleta da estrada, bordas irregulares e junções sem faixa escura.


## Aprendizado CP-37 (Godot M05)
- Desenho procedural em Pillow com máscara supersampleada (8×) e limiar 118/255 dá formas limpas; contorno de 1 px por vizinhança-4.
- Elementos finos (gramíneas, pernas) devem ser grossos o bastante (≥ 2 px) ou sem contorno; contorno de 1 px engole lâminas de 1 px.
- Terra arada: torrões irregulares, não faixas lisas (liam como tábuas).
- Auditar o acervo antes de produzir: `ART.json` (127 imagens) já estava inteiro no runtime; as 35 pranchas Gemini não estão no repositório.
- (M11) UI: componentes reutilizáveis (`ui_kit.gd`) com ícones desenhados por código; em Container, Label com autowrap precisa de largura mínima (senão quebra letra por letra) e separadores de título não podem impor largura mínima. Capturas devem desligar tweens (`animate_open(..., instant)`) para não fotografar o meio da animação.
- (M12) Efeitos de estado por shader sobre a arte final (não substituem os ativos): classificar grama/terra/água pela cor, ruído de valor em coordenadas de mundo (estável), poças em manchas de baixa frequência com cobertura máxima ~45%, bordas escurecidas; CPUParticles2D sem textura não renderizou no gl_compatibility (use `_draw` com arrays de partículas e `tick(delta)` para adiantar em capturas); CanvasModulate noturno escurece efeitos: compense com o inverso da cor ou eles somem.
- (M15 escala, regra permanente) Antes de gerar qualquer ativo, cadastre-o em `godot/design/escala_ativos_m15.json` (metros, exagero com motivo, alvo em px) e use o canvas de `python3 tools/escala_m15.py plan`. Não use tamanho de placeholder antigo. Resolução de geração, área opaca e tamanho no mundo são coisas distintas; fator k = alvo/opaco nunca acima de 1,10 (não amplie pixel art: regenere com canvas maior). Corrija por redimensionamento (BOX) e pivô; regenere só por anatomia/perspectiva/proporção errada ou k acima do limite. Meça com `escala_m15.py audit --strict` e compare na `plate` com protagonista e referências. Entre ativos já integrados, audite em toda rodada.
- (M16 paisagem e nitidez) Em tela larga (19.5:9) mantenha altura lógica 360 e escala inteira (3×): nunca interpole entre múltiplos; texturas do mundo com filtro NEAREST; HUD ancorado a bordas com margem de segurança, painéis de design centralizados. Região nova do mundo: componha o chão pelo mesmo compositor (`paisagem_ground.py` com prefixo e máscaras por cor) para manter as quatro estações e a paleta; construções ao norte da rua com pé recuado (`LOT_SETBACK`) e porta voltada para ela; ramais de rua até cada porta, sem becos soltos.
