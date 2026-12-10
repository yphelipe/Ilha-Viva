# MM17 | Estudo direto do pacote Stardew Valley Android 1.6.15.3

Fonte local fornecida por Yan em 10/12/2026: Stardew Valley_1.6.15.3_245.apks, 419.940.074 bytes. Inspeção estática de ZIP e cabeçalhos XNB, sem instalar ou executar o jogo, sem decompilar código e sem extrair mídia para o repositório. O manifesto do contêiner informa versão 1.6.15.3 (245); não se verificou assinatura oficial. Nenhum ativo comercial entra no PixelLab nem no Ilha Viva.

## Observações verificadas

- Três componentes APK: base 4,86 MB, bibliotecas ARM64 53,86 MB, conteúdo 361,16 MB. Nomes das bibliotecas confirmam MonoGame e runtime Mono/.NET; não é razão para trocar Godot.
- 3.550 XNB; 945 metadados de texturas verificados nas famílias visuais, com dimensões lógicas e físicas coerentes com o tamanho do buffer RGBA. 101 folhas de retratos, todas com largura/altura lógicas múltiplas de 64. Exemplos de dimensões agregadas mais frequentes: 128x128 (26), 128x192 (19), 128x320 (16), 128x384 (12). Isso sustenta um contrato modular de quadros 64px como hipótese consistente, não prova o mapeamento de cada expressão.
- 563 recursos na família Maps: 259 lidos como xTile.TideReader, 304 texturas; 41 TileSheets, 47 Buildings, 43 Animals, 38 TerrainFeatures. Contagens são arquivos, não número de lugares visitáveis ou espécies únicas.
- Characters inclui 624 recursos de diálogo; Data inclui 529 de eventos e 108 de festivais. Strings contém 360 recursos de horários, Characters/schedules 33. Há localização e versões repetidas; não contar arquivos como conteúdo único.
- Áudio XACT 269,61 MB dos recursos brutos, banco de música 258,57 MB. Priorizar áudio próprio com carregamento e compressão adequados, não inflar APK para imitar tamanho.
- Não executamos Stardew nem medimos desempenho, fidelidade, duração de cenas, geometria interna de mapas ou ciclos de animação. Próximos estudos devem registrar exatamente o que foi observado.

## Aplicação desta rodada
1. **Retratos e expressão**: catálogo autoral em `godot/data/retratos.json`, resolução centralizada, quadro nativo 64x64 sem esticar o PNG, fallback para o neutro do próprio personagem. Lúcia e Teo continuam com a arte PixelLab candidata existente. Cenas aceitam expressão opcional, presentes positivos/negativos solicitam expressão apropriada; se não há arte, usa-se neutro. Bento e jogador permanecem sem retrato. Nenhuma expressão fictícia ou cópia do Stardew.
2. **Android**: integrar o hotfix já testado em c79aa97 à entrega ce0de85 com batata-doce corrigida e zebus leiteiros. Não reintroduzir preloads de testes na cena principal. Manter o gate do pacote exportado com prova de frame. O Android emulator do runner não tem KVM; S23 não validado. Teste Linux do APK antigo confirmou dois preloads ausentes; correção anterior abriu e renderizou o menu de criação. CI combinada nova ainda pendente.
3. **Direção permanente**: adicionar dados por domínio (mapas, rotinas, diálogos, eventos, festivais, animais, construções e culturas) e arte por família. Usar estrutura modular e ampliar conteúdo real, não número de arquivos ou cópia de classes. Portais e regiões próprias, animações por estado, expressões sem deformar escalas.

Nenhum crédito gasto. Preservados Godot, arte PixelLab, save, identidade Madagascar, perspectiva e reserva. O estudo inteiro é referência diagnóstica, não licença de redistribuição.


Continuação verificada: a cópia reaberta na sessão seguinte está truncada no banco de música, mas os 3.550 XNB precedentes foram recuperados; as novas métricas de folhas visuais e a implementação autoral de animações constam em `Obsidian/MM17_ANIMACOES_CATALOGO.md`. O tamanho completo anterior não pôde ser reconfirmado nesta cópia.
