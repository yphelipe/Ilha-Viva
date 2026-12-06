# PF40: diagnóstico do commit c8a4e2fa

O diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) terminou com sucesso sobre o commit `c8a4e2fac8f6b9e9ed3922f5010c3428980c5e38`. Esta pasta preserva a conferência independente do artifact, os relatórios e logs originais e as 12 imagens novas de tempo e moradores.

## Integridade e origem

- Artifact `16001080817`, `Ilha-Viva-PF40-continuidade`, baixado pelo conector GitHub.
- ZIP com 21.710.911 bytes e 156 entradas, sem falha de CRC.
- SHA256 `efb52d85441f323642278734ea0278608593af7fdd99a0f35c8858ebce46b154`, igual ao digest informado pelo GitHub.
- Os 7.441 hashes de arquivos rastreados no manifesto de fontes do CI correspondem aos hashes dos blobs Git do commit imutável `c8a4e2fa`; a comparação não depende do HEAD posterior de documentação. O ZIP diagnóstico distribui esse manifesto, não os 7.441 arquivos de fonte completos.
- Godot `4.6.3.stable.official.7d41c59c4`. Dados e imports vieram do APK PF39, SHA256 `cea1db8dfe788d89296f51717044e30b6a9c4faa65606d7cb9e8c5b5bd7fbbd5`; o código é o PF40 atual.
- As 22 variantes têm exit 0, marcador esperado presente e nenhuma linha inválida no conjunto de erros verificado. Os logs maiores foram comprimidos com gzip; a igualdade dos bytes descomprimidos foi conferida.

Os metadados públicos estão em `github_metadata.json`; nenhuma URL assinada de download foi preservada. `archive-verification.json`, `source-verification.json`, `logs-verification.json` e `evidence-files.json` registram as verificações.

## Capturas reais

| Cenário | 640×360 | 780×360 | Verificação principal |
|---|---:|---:|---|
| Pedidos | 5 | 5 | Imagens, dimensão, conteúdo e marcador |
| Primeiro dia | 7 | 7 | Falhas 0, porta aberta/fechada e primeiro dia real |
| Manejo | 6 | 6 | 37 verificações por largura, falhas 0 |
| Tempo do mundo | 3 | 3 | 42 verificações por largura, falhas 0 |
| Moradores após carga | 3 | 3 | 59 verificações por largura, falhas 0 |
| Total | 24 | 24 | 48 capturas reais |

`captures-verification.json` registra tamanho, SHA256, dimensão e conteúdo das 48 imagens e confere os dados com o manifesto produzido no CI. Os 11 PNG sintéticos do gate de oclusão aparecem em uma lista separada e não entram nessa contagem.

Somente as 12 imagens de `tempo-mundo` e `resident-load` foram acrescentadas à evidência Git. As demais 36 permanecem no artifact verificado e estão catalogadas. `selected-images.json` lista a seleção. Os JSONs e logs originais estão em `artifact/`; `scene-results.json` reúne os resultados renderizados.

## Tempo e HUD

Em ambas as larguras, os três casos usam taxas 1, 10 e 60, selecionadas pelo sinal real `speed_button.pressed`, com limite de três acionamentos. Os rótulos são `1×`, `10×`, `60×`; cada caso começa em `06:00` e termina em `06:16`. O controle negativo permanece desativado. A inspeção dos seis PNG originais confirmou esses rótulos e horários visíveis.

As verificações PF39 de movimento, consumo, reservas, inventário, dinheiro e save continuam presentes. A equivalência física depende desses testes e relatórios, não apenas das fotografias.

## Moradores e limite visual

Os relatórios confirmam o relógio restaurado, o uso dos sinais reais do menu, ausência de posição/rota/atividade impostas e 59 verificações aprovadas por largura. Há carga de trabalho e cargas de uma rota a partir de estados anteriores e posteriores ao checkpoint.

Helena está discernível no interior da venda nas duas capturas de trabalho. Nas quatro capturas de rota, a ação contextual de conversar com Clara aparece, mas Clara não fica claramente distinguível junto à fachada. Esses quadros não aprovam visualmente a travessia, a oclusão ou a naturalidade da rota. Essa limitação não demonstra defeito de carregamento; os asserts e snapshots JSON verificam a restauração do modelo e a continuação da rota.

`visual-inspection.json` registra a inspeção dos 12 arquivos originais e seus limites. O assistente coordenador fez uma segunda inspeção dos mesmos originais e confirmou esses achados, sem aprovação artística. Nenhum pixel, fonte ou posicionamento de NPC foi alterado durante a conferência. Este diagnóstico dirigido em Linux não equivale ao pipeline nativo completo, a um novo APK, à aprovação artística IV21 ou a um teste em S23.
