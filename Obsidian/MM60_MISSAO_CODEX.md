# MM60 | Costa Viva, produção jogável e direção visual
**Missão para Codex.** Começar desta branch documental `novo-rpg/mm60-missao-costa-viva`, descendente da MM58 final `df61f19`. Trabalhar nela ou criar subbranch de implementação; não alterar `main` e não sobrescrever `novo-rpg/mm59b-qa-final-mm58` (QA paralelo Jarbas). Registrar cada checkpoint no GitHub.

## Situação verificada após MM58 (13/12/2026)
- 7 PNGs pagos via PixelLab (7 créditos); 5 reprovados, 2 candidatos externos (banco do mirante e taboa de água doce), **nenhum promovido ao jogo**.
- Saldo confirmado no relatório MM58: **776,6**, reserva protegida **300**. Confirmar saldo de novo antes de POST. Não repetir os mesmos 7 IDs/recibos.
- A MM58 melhorou o HUD de leitura e provou os percursos com avatar masculino e feminino, 3 memórias, encontro com Teo e volta. Boot em emulador Android API 35 aprovado, mas CI geral ainda vermelha e novo APK com as 7 artes ativas não existe.
- Gate da MM58: `Obsidian/MM58_REVISAO_COSTA.md`, `Obsidian/evidencias/mm58/recibos.json`, `godot/art/MANIFEST.json`, `ledger/pixellab_ledger.json`. Auditoria visual adicional: issue #10.
- A frente Jarbas `novo-rpg/mm59b-qa-final-mm58` e PR #11 corrigem hidrografia MM56, rotas paginadas MM47/MM48; aguardar o teste/integração sem alterar os mesmos arquivos nesta missão.

## Objetivo real da MM60
Transformar a Ponta da Costa de uma área plana com grama, cruzamento rígido e objetos repetidos em **um trecho costeiro com identidade original** e um **ciclo jogável que motiva voltar à região**. A referência é a qualidade de leitura, organização, escala e coerência visual de Stardew Valley, mas todo conteúdo, arte, mapa, texto, arquitetura e código devem ser autorais e compatíveis com Ilha Viva/Madagascar.

## Requisito obrigatório de Yan | Vegetação e organização por ambiente

A diversidade ecológica deve ser percebida na câmera de gameplay, sem nomes nem legendas. **Não usar a mesma família de vegetação indiscriminadamente na costa, na mata, no quintal, na vila e na margem de água doce.** Reutilização pontual só quando espécie, solo e função justificarem.

**Matriz de composição ambiental:**
- Costa/praia e restinga: vegetação adaptada ao ambiente costeiro, mais baixa e espaçada perto do mar, areia, rochas e transição progressiva da mata para a orla; não apresentar gramado uniforme de fazenda até a linha d'água. Taboas de água doce não devem ser espalhadas pela costa salgada.
- Mata/bosque: grupos de vegetação em diferentes alturas e densidades, copa e sombra sobrepostas, sub-bosque, clareiras e trilhas com acesso legível; não plantar árvores em grade ou fechar entradas.
- Margem de lago/riacho: taboas, juncos e gramíneas úmidas em locais de água doce com solo molhado e bordas próprias; garantir pontos de pesca, circulação e leitura de profundidade.
- Fazenda e quintais: gramados mantidos e vegetação espontânea controlada; horta, árvores frutíferas, plantas ornamentais e árvores de sombra organizadas conforme quem mora e trabalha no lote.
- Vila e lotes residenciais: separar áreas públicas e particulares por cercas, jardins, muretas, diferenças discretas de piso e portões funcionais. Cada casa deve ter **quintal reconhecível**, com entrada, recuo, passagem lateral, serviço e vizinhança coerentes, sem bloquear as rotas dos NPCs.

**Hierarquia espacial:** ruas e trilhas principais devem ligar destinos úteis; caminhos menores chegam a portas, hortas, galinheiros, oficinas e locais de descanso. Divisórias entre casas e quintais precisam fazer sentido arquitetônico, com acessos reais, escala de personagem, ponto de apoio, colisão e oclusão corretos. Não repetir o mesmo quintal com apenas outra cor.

**Ordem obrigatória de produção:** (1) definir habitat e uso do terreno, (2) mapear lotes, entradas, divisórias, caminhos e transições de solo, (3) definir famílias botânicas dominantes e secundárias por habitat, (4) criar amostras PixelLab na escala nativa, (5) montar no Godot e testar gameplay, (6) só então multiplicar variantes aprovadas.

**Referências de Yan:** catálogo `Obsidian/MM40B_83_REFERENCIAS.md`, em especial paisagens #09/#30/#46/#49/#50/#77, organização de fazenda #03/#06/#24/#52/#65, e mapas #13/#19/#55/#72/#82. Aplicar linguagem visual e raciocínio de organização, sem copiar mapas, pixels ou plantas do Stardew.

**Gate de aceite:** entregar uma prancha lado a lado, com mesma iluminação e zoom, das cinco classes de ambiente e de dois lotes residenciais contíguos, incluindo diferença clara de terreno, vegetação e divisas; apresentar também percurso contínuo jogador/NPC atravessando a transição entre áreas e usando os portões. Reprovar cena com vegetação genérica repetida, plantas incompatíveis com o habitat, praia como gramado, quintal sem limite inteligível, caminhos sem função, colisões obstruindo passagens ou divergência de perspectiva/escala. Manter saves e saldo protegidos. O gate visual exige inspeção humana, além da CI.

## P0 | Planejar como jogador antes de gastar
1. Abrir `AGENTS.md`, `Obsidian/GDD_FAZENDA.md`, diretrizes de perspectiva/identidade cromática e `Obsidian/MM40B_83_REFERENCIAS.md`.
2. Comparar a **mesma câmera Godot**, em pixels nativos, com o catálogo: #49 (floresta/praia), #46/#50/#77 (bifurcação e trilhas), #30/#53 (profundidade), #28/#37/#78 (personagens/retratos), #62/#64/#70 (margem/água).
3. Desenhar plano espacial de transição física: mata e sombra → vegetação baixa → areia/solo batido/rocha → água. Preservar 128×72, 32 destinos existentes, ponte/acessos, colisões e regiões anteriores. Evitar praia geométrica, manchas repetidas de grama e rochas colocadas aleatoriamente.
4. Entregar antes/depois da Ponta com protagonista no caminho, margem, mirante, bosque e ponto de retorno, no mesmo enquadramento e zoom. Não mascarar problemas com recoloração/saturação/filtro ou imagens de referência copiadas.

## P1 | Conteúdo jogável que use o cenário
Criar **um arco opcional autoral de 3 a 5 dias** ligado à Ponta, Teo, Bento, coleta/peixes e Casa das Redes. Reusar o sistema de calendário, clima, diálogo presencial, obras, estoque, recursos renováveis, diário e saves. Sugestão de arco: investigar a maré na ponta, recuperar materiais em locais físicos, trabalhar com Bento em um banco/mirante de uso real, entregar ou preparar produto da costa e voltar para a conversa conclusiva com Teo. O usuário deve escolher quando fazer, sem teleporte ou bloqueio da agricultura. Os requisitos de avanço devem ser realizáveis em jogo a partir de uma carreira sem itens injetados.

Aceite mínimo:
- Três **ações distintas no mundo**, vinculadas a posições, horários/clima/recursos de forma coerente, com feedback observável.
- Uma **transformação persistente visível e funcional** (por exemplo melhoria no mirante e interação presencial), com estado antes/durante/depois e custo/prazo claro, sem recompensas duplicadas.
- Um motivo para **voltar à costa depois do primeiro encontro**, com consequência real (serviço, coleta renovável, encomenda ou interação social), não só outra placa.
- Diferenças de narrativa para protagonistas masculino/feminino além da troca de nome/pronomes, sem remover os prólogos ou introduzir combate.
- Pedidos, receitas e itens novos apenas se integrados a inventário, UI, sprites PixelLab rastreáveis, economia e save; não criar conteúdo fictício em menu. Manter os sistemas MM47-MM58.

## P2 | Produção artística com controle de qualidade
Trabalhar apenas com PixelLab e créditos dos **lotes e categorias vigentes**, sem transformar reserva de 300 em orçamento livre. Reconciliar ledger/saldo em conta antes e depois; nenhum novo token em chat/Git. Priorizar **famílias visuais de alto impacto na cena**, não sete peças isoladas:
- Transições de terreno costeiro na malha de 16 px (areia/terra/pedra/grama com bordas orgânicas, sem serrilhado incompatível).
- Silhuetas vegetais e sombreamento de base coerentes, sem solo embutido no sprite, troncos em perspectiva ortogonal 3/4.
- Um marco físico do mirante com utilidade, pegada/âncora/oclusão e roteiro jogável.
- Retrato de Lúcia apenas se houver garantia de **busto 64×64**, coque/óculos/avental e sem personagem novo disfarçado; caso contrário não gastar agora.
- Não reutilizar como modelo os 5 rejeitados da MM58: placa diagonal, pândano gigante, Lúcia de corpo inteiro, rocha fora da classe, rede sem malha. Não gerar interiores travados por diretriz.

**Método:** prévia sem custo → uma geração única com recibo e SHA → composição em jogo 1x e 2x com peça antiga lado a lado → rejeitar/corrigir antes de avançar. Uma arte aprovada em escala numérica mas indistinguível na cena permanece candidata. As duas candidatas MM58 (banco/taboa) não recebem promoção automática.

## P3 | Segurança técnica e entrega
- Testar caminhada real de ida/volta com ambos os avatares, por baixo/atrás/de frente de novos elementos; nenhum personagem ou animal atravessa sólidos. Testar entradas, passagem estreita, mudanças de estação, chuva, marés onde se aplicarem e dia/noite.
- Integridade total dos saves atuais e de versões anteriores, round-trip e recusa atômica; nunca perder uma carreira nem recompensar duas vezes. Migração explícita se o schema realmente mudar.
- Não reduzir a contagem de testes nem mudar asserções só para CI verde. Reusar PR #11 depois de verde, sem reescrever ou apagar seu histórico; resolver conflitos conscientemente.
- CI completa precisa passar e Android ARM64 debug em paisagem/offline abrir, com captura de caminhada, interação nova e saída do menu; nunca confundir boot inicial com playtest completo.
- Publicar GDD/Obsidian, mapa de recursos, manifestos e ledger, telas antes/depois, custos por imagem, checkpoint, commits e link do APK de teste. Medir conteúdo realmente acessível e delta em bytes; não inflar APK artificialmente para aproximar tamanho do Stardew.
- Se uma parte ficar incompleta, separar entregue vs pendente. Não alegar nível Stardew melhorado global sem aval artístico humano em cenas e gameplay.

## Critérios de rejeição imediata
Cores neon sem intenção, grama repetida como tapete, perspectiva isométrica divergente, personagem flutuando, madeira/pedra em escala errada, corte de fachada, sprite sem alpha adequado, trilha sem finalidade, objetos em grade arbitrária, isolamento de células acessíveis, menu sobreposto, arte copiada, jogo travando na splash, APK só com testes verdes sem gameplay real.

## Protocolo de paralelismo
**Codex MM60**: cenários costeiros, integração PixelLab e arco jogável. **Jarbas MM59B**: corrigir os testes regressivos MM21/MM47/MM48 e auditar PR #11; não alterar os mesmos arquivos simultaneamente. Verificar head remoto no início e antes de publicar. Não lançar nova geração de um mesmo ID já conciliado, e não sobrescrever commits concorrentes.
