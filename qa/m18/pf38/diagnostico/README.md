# PF38: diagnóstico renderizado da fonte a6fc4406

O diagnóstico [47608720120](https://github.com/yphelipe/Ilha-Viva/actions/runs/47608720120) terminou com sucesso para a fonte `a6fc4406f2856d78cb9eb97ffdff1819c673788c`. O artefato `15970447231` tem 14.498.434 bytes e SHA-256 `73ff44b7394fd1853795e334cbc905a024544086b115fac00a0ddecc917d7c20`. ZIP, CRC, metadados e conteúdo extraído foram conferidos independentemente.

O [manifesto desta verificação](manifesto.json) registra hashes, tamanhos, fonte, contratos e arquivos preservados. Os **126 hashes de fonte** em [imports-and-source.json](imports-and-source.json) coincidem com a fonte publicada `a6fc4406` usada pelo diagnóstico. Na revisão final `23f6ac57`, 125 desses 126 arquivos continuam idênticos; somente `progress_tests.gd` mudou, conforme [comparação entre fontes](../ci/source_transition.json). As **36 capturas** coincidem com [captures.json](captures.json), têm a resolução esperada e foram decodificadas sem erro.

| Manejo renderizado | Verificações | Falhas | Imagens | Rotas LOD verificadas |
| --- | ---: | ---: | ---: | ---: |
| [640x360](capturas/manejo-640x360/pf38_husbandry_scene.json) | 37 | 0 | 6 | 7 |
| [780x360](capturas/manejo-780x360/pf38_husbandry_scene.json) | 37 | 0 | 6 | 7 |

As quatro fases registradas são cocho observado, retomada após ameaça, espera diante da porta fechada e entrada no abrigo. Todos os segmentos LOD registrados passaram na sonda física; os quatro resíduos C/N estão abaixo de 1e-6. Os JSONs declaram herói/câmera dirigidos e aves sem posições ou alvos impostos, sem concessão de recursos e sem reposicionamento do relógio.

## Conteúdo preservado

Esta pasta contém os **12 PNGs PF38** e as duas imagens da regressão de HUD: [cocho 640](capturas/primeiro-dia-640x360/pf37_06_manejo_cocho.png) e [cocho 780](capturas/primeiro-dia-780x360/pf37_06_manejo_cocho.png). Também conserva os JSONs de manejo e de seu preparo, metadados, resultados e logs das 13 variantes do diagnóstico. Os demais 22 PNGs estão no artefato original; `captures.json` continua sendo o catálogo completo de 36.

Os logs grandes estão em gzip, sem perda de conteúdo. O manifesto traz SHA-256/tamanho do original e do comprimido e confirmação de descompressão idêntica. Os resultados menores permanecem no formato original.

A [inspeção visual independente](inspecao_independente.json) examinou os 36 PNGs e não confirmou defeito visual material. O HUD permanece separado nas duas larguras. Uma suspeita inicial de glifos incompletos foi retirada após ampliação e comparação dos pixels; a retratação está documentada. A raiz também abriu individualmente os 14 PNGs prioritários. A verificação de integridade e a inspeção técnica não equivalem a aprovação artística humana.

## Limites

O resultado desta pasta aprova somente o diagnóstico identificado. A aprovação do CI nativo e a conferência do APK da fonte final estão documentadas separadamente em [ci-final](../ci-final/README.md). A renderização usa Linux/Xvfb; não houve teste físico no Galaxy S23, aprovação humana de arte ou playtest humano integral. Nenhum arquivo de produção ou workflow foi alterado neste arquivamento.
