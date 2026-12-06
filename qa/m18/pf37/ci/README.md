# PF-37 | Integrado da fonte final

Fonte `3ff8d3c8e9f5c9dfe662cb63074be16295a1e719`, [run 47594384495](https://github.com/yphelipe/Ilha-Viva/actions/runs/47594384495), job `145907845866`, **completed/success**. O integrado reconstruiu os recursos antes de executar testes, capturas e exportação. A origem, os arquivos e seus hashes estão em [resultado_ci.json](../resultado_ci.json).

- [inspecao_integrado.json](inspecao_integrado.json): inspeção independente, 120 fontes coincidentes, 21 logs com marcadores reais, 24 PNGs de pedidos/primeiro dia íntegros e 12 capturas prioritárias inspecionadas visualmente. Oito também passaram por um segundo revisor.
- [github_metadata.json](github_metadata.json): estados dos runs, etapas do job, artefatos e assets da pré-release consultados pela raiz.
- [logs_manifest.json](logs_manifest.json): hashes e tamanhos dos 21 logs preservados. Três logs extensos estão em gzip com `mtime=0`; a descompressão reproduz exatamente os bytes originais. O log de importação permanece no artefato Actions.
- [apk_manifest_verification.json](../apk_manifest_verification.json): verificação separada do APK baixado, bibliotecas ARM64, dados JSON e configuração de paisagem.

| Teste | Resultado |
|---|---|
| Ícones de animais | 17 verificações, 0 falhas |
| Modal, gestos e cancelamento de obra | 90 verificações, 0 falhas |
| Reentrada no sono | 5 verificações, 0 falhas |
| Primeiro dia e ciclo rural dos modelos | 87 verificações, 0 falhas |
| Pedidos e UI de pedidos | 98/0 e 42/0 |
| Encerramento de áudio | 9/0 |
| Título, criador e chegada | Marcador real `M08_FLUXO_OK` |
| Primeiro dia renderizado | 30 verificações, 0 falhas e 7 PNGs em cada largura |

Os dois resumos renderizados estão em [640×360](capturas/pf37-640x360/pf37_first_day_scene.json) e [780×360](capturas/pf37-780x360/pf37_first_day_scene.json). O conjunto completo de imagens do integrado permanece no artefato de projeto; as 24 imagens do diagnóstico da mesma fonte estão versionadas no diretório vizinho `diagnostico/` e foram inspecionadas integralmente.

## PF-37.V5, pendência visual preexistente

Em [640×360](capturas/pf37-640x360/pf37_06_manejo_cocho.png) e [780×360](capturas/pf37-780x360/pf37_06_manejo_cocho.png), “com sede” encobre a quantidade do cocho. O relatório contém os trechos, coordenadas e hashes de `vale.gd` na base `c2834dc` e na fonte atual, sustentando a classificação como composição preexistente. Não foi renderizada novamente a base para esse achado. Corrigir em PF-38; não declarar aprovação integral do HUD.

As capturas são dirigidas: posicionam o herói, aceleram a obra e pausam a fauna. O percurso de modelos termina sem galinhas no dia 136 e não prova acesso autônomo à ração. Instalação, controles, áudio e desempenho no Galaxy S23, trajeto espontâneo da galinha e aprovação artística humana permanecem pendentes.
