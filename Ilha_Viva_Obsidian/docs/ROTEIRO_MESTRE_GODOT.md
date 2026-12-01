# Roteiro mestre | Ilha Viva em Godot
**Vigência CP-36 | Godot M04 implementado e validado localmente.** Godot 4.6.3 é a engine principal; Campo 20 é oráculo imutável de regressão. M04: relógio global, calendário, estações, dia/noite, clima determinístico, solo/flora/horta/inventário com paridade exata ao Campo 20, água no tick diário, fauna ligada aos estoques, saves versionados, correção medida da piscada. Relatório [[GODOT_M04_RELATORIO]]. Push M04 concluído e CI 46661034918 aprovado; release godot-m04-c8d5a960 com APK, vídeo e capturas. Android físico e avaliação visual pendentes. Vale do Amieiro, Apalaches fictícios. Não reiniciar o projeto.

## Evidências verificadas
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .

## Backlog de produção e paridade
N = nativo testado no escopo indicado; P = parcial; H = existe no HTML, falta portar; F = falta criar. Os testes não substituem aprovação artística.
| Frente | Estado | Entrega restante |
|---|---|---|
| Engine e CI | N | Testar APK no S23, FPS, memória, bateria, assinatura de desenvolvimento persistente segura |
| Protagonista | P | Polir caminhada/corrida, ferramentas, sono, nado e transições da água, pivôs e colisões |
| Fauna visual | P | M04: controlador anti-piscada medido, sono/comer/bote/repouso recuperados do atlas. Falta: confirmação visual no S23, beber, filhotes com arte própria, carcaça |
| Mapa | P | M04: horta fora da estrada, caminhos integrados, chão/copas das 4 estações. Falta: TileMapLayer, chunks, navegação, biomas |
| Interiores | P | Casa, celeiro, galinheiro e depósito já acessíveis; polir móveis e interações, cama e armazenamento; demais edifícios |
| Tempo e clima | N | M04 feito: relógio, calendário, dia/noite, estações, chuva/neve, tick global. Falta: eventos extremos, previsão no HUD |
| Água doce | N/P | M04: no tick diário com clima real, balde para cisterna. Falta: acoplar escoamento terrestre ao córrego, lago, peixes e pesca |
| Solo, flora e microbiologia | N/P | M04: solo, microbiologia, fertilidade, hidrologia, gramíneas/leguminosas e fixação com paridade exata. Falta: fenologia, decomposição detalhada, reprodução vegetal, frutos/mastro |
| Agricultura | N/P | M04: horta cercada, plantar/regar/colher/cobrir, cisterna, inventário. Falta: culturas e sementes adicionais, ferramentas, armazenamento |
| Fauna científica | N/P | M04: metabolismo, pastejo real, predação com carcaça, reprodução, lactação, dispersão, fronteiras; extinção investigada; 5 anos estáveis. Falta: calibração, mais espécies, filhotes visuais dedicados |
| IA do mundo | P/F | Estados por espécie, percepção, memória, aprendizagem local limitada, autonomia sem jogador, LOD |
| Persistência | N/P | M04: save versionado com SHA-256, atômico, backup, validação e round-trip exato. Falta: importar save do Campo 20, slots |
| Arte | P | Recuperar acervo Gemini; curadoria, sprites individuais transparentes, mesma perspectiva e escala; MCP opcional, sem trocar aprovados |
| Vila e NPCs | F | Moradores com horários, casas, profissões, relações, comércio e eventos |
| Economia e progressão | F | Inventário, fabricação, compras/vendas, construção, ferramentas, habilidades |
| História e pós-jogo | F | Arco principal original, escolhas, mundo persistente após final |
| Expansão regional | F | Ecorregiões fictícias dos EUA, conectividade, flora/fauna específicas, sem expandir antes de estabilizar piloto |
| Interface e áudio | P/F | HUD mobile, menus, acessibilidade, sons ambientes, efeitos e música original/licenciada |
| Lançamento | F | Regressão integrada, revisão de arte, Android físico, saves, desempenho, licença e release assinado |

## Ordem das missões (identificadores propostos)
1. M04 (feito localmente, CP-36): relógio global, clima, persistência, água no tick, solo/horta, fauna ligada a estoques, piscada medida. Publicar e rodar CI quando o acesso voltar.
2. M05: solo/flora/decomposição, paridade JS, agricultura e inventário; primeiros ciclos jogáveis.
3. M06: fisiologia e ciclos vitais de fauna, acoplamento aos estados comportamentais, cadeias alimentares e equilíbrio plurianual. Revisar extinção sem respawn mágico.
4. M07: polimento visual, mapa por regiões/chunks, colisões, interiores, ferramentas e lotes de sprites em paralelo desde M04. Revisar imagens reais e vídeos, não só contagem de testes.
5. M08+: vila, NPCs, relações, comércio, economia, história, progressão, expansão por ecorregiões, QA e Android. Desdobrar em marcos menores conforme dependências sem perder profundidade.
Sequência de integração é proposta técnica, ajustável mediante decisão registrada. Manter progressão alta, várias frentes coerentes por marco e não prometer data de lançamento.

## Gate obrigatório de cada entrega
- Conferir HEAD e alterações concorrentes; preservar baseline Campo 20 e artes aprovadas.
- Atualizar GDD, ROADMAP, DECISOES quando houver decisão, DIARIO, QA_SPRITES, ESTADO_ATUAL e checkpoint; este roteiro recebe status e próximo passo. Skills/AGENTS atualizados quando necessário.
- Registrar commit, escopo, arquivos, decisões, fontes, limitações, testes reais e falhas. Distinguir nativo, legado e planejado. VERSION histórico Campo 20 preservado; GODOT_VERSION registra versão nativa validada.
- Executar regressão direcionada e CI integrada; publicar ZIP, APK de teste se aprovado e capturas do jogo real. Não afirmar teste físico sem evidência. Guardar links e hash quando disponível.
- Não usar WebView como migração. Offline, Android prioritário, pixel art autoral top-down oblíqua, continuidade de escala, vida autônoma e história concluível com pós-jogo.


## CP-37 | Plano de gameplay integrado (proposta)
Consultar [[PLANO_GAMEPLAY_INTEGRADO]] e `godot/design/layout_m05.json`. A fatia inicial une chegada, recuperação da propriedade, agricultura, comércio, compra de animais, proteção, produção/venda, reforma e estados persistentes. Posições existentes vêm do M04; reservas novas requerem validação de colisão, navegação e habitat. Cada lote de arte inclui integração funcional e captura, sem declarar candidatos aprovados. Próxima prioridade: biomecânica, recuperação vegetal, primeiro ciclo de pecuária/comércio, ambientes e móveis. CI M04 46661034918 aprovado; teste físico e revisão visual pendentes. Proposta documental, sem alteração de runtime. 
