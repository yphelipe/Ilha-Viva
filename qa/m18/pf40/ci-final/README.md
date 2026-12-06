# PF40: fechamento do CI nativo

**VALIDADO_TECNICAMENTE_COM_PENDENCIAS.** O workflow nativo
[47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493)
terminou com `success` para a fonte imutável
`c8a4e2fac8f6b9e9ed3922f5010c3428980c5e38`, árvore
`f64f8ceb510095be62539a2ba01f479da1571cd2`. A auditoria local executada por
`audit_native.py` terminou com saída **0**, sem falhas de verificação. Esta
pasta complementa o [diagnóstico já preservado](../diagnostico/README.md);
não modifica a fonte PF40 nem reclassifica testes físicos ou aprovação artística.

## Artefatos e integridade

Release correspondente:
[godot-m05-c8a4e2fa](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-c8a4e2fa).

| Arquivo | Bytes | SHA256 |
|---|---:|---|
| APK ARM64 `Ilha_Viva_M05.apk` | 76.124.225 | `1428fbe2d5d8b6ab8183498b84ef82fda8e7d2cf2d294965a1970e1f227732b4` |
| Projeto editável `Ilha_Viva_Godot_M05.zip` | 24.192.018 | `4ad54a2e3576ebbe162d3a287d72a8e0fdda0a96820df42cd7c1b6e642ab6e9f` |

Os dois artifacts externos foram baixados pelo conector GitHub. Tamanho,
digest da API e CRC dos ZIPs externos e internos foram conferidos. Artifact
do projeto: `16002095479`, 60.505.748 bytes; artifact do APK: `16001731595`,
70.206.288 bytes. As cópias da release têm tamanho e digest iguais aos arquivos
extraídos, incluindo os vídeos e as capturas publicados encontrados no pacote.

O projeto contém **443 fontes e configurações** das extensões `.gd`,
`.gdshader`, `.tscn`, `.tres`, `.json`, `.godot` e `.cfg` idênticas aos blobs
Git do commit PF40, sem faltantes nem divergências. Essa contagem é desse
recorte, não de todos os assets do repositório. A comparação usa o commit
imutável, independentemente de alterações posteriores na árvore de trabalho.

Evidências: `github_metadata.json`, `archive_verification.json`,
`source-verification.json`, `source-files.json.gz` e `audit-summary.json`.

## APK e limite de atualização

O manifesto binário é idêntico ao manifesto PF39 previamente interpretado,
incluindo o atributo `screenOrientation=userLandscape` (**11**). O APK contém
somente bibliotecas `arm64-v8a`; os 20 JSONs de dados foram decodificados. Os
bytecodes requeridos de runtime e QA estão presentes. O gate CI de exportação,
que executa `aapt2` e `apksigner`, terminou com sucesso. Não foi executado
`apksigner` localmente, e presença de bytecode não é uma comparação binária
entre código compilado e fonte textual.

**O certificado público de assinatura debug mudou em relação ao APK PF39.**
A comparação usou exclusivamente os certificados públicos PKCS7 dos APKs
conferidos, sem ler nem preservar chave privada. Portanto, esta entrega não
afirma que instalar por cima do PF39 funcionará nem que saves foram
preservados em uma atualização. Não foi executada instalação/desinstalação no
aparelho. Ver `apk-signature-comparison.json` antes de orientar uma atualização.

Evidências: `apk_manifest_verification.json` e
`apk-signature-comparison.json`.

## Logs, cenas e fachadas

- **43 logs distribuídos**, todos preservados, sem linhas que coincidam com o
  padrão de erros de script, recursos e vazamentos registrado em `logs.json`.
  Há 18 avisos sobre V-Sync indisponível no driver e nenhum outro aviso.
  O arquivo completo de logs do job não foi baixado; o escopo é o pacote.
- **62 PNGs de viewport** decodificados e catalogados, incluindo 14 capturas
  gerais e 48 de cenários dirigidos nas duas larguras. Onze PNGs de fixtures
  sintéticas estão classificados separadamente e não entram nesse total.
- Cena temporal: **42 verificações, zero falhas, três imagens por largura**.
  Ritmos 1×, 10× e 60× pelo sinal real do botão; rótulos corretos e 06:16.
- Cena de carga dos moradores: **59 verificações, zero falhas, três imagens
  por largura**. Botões reais; posições, rotas e atividades dos moradores não
  são impostas pela fixture; herói/câmera e relógio são dirigidos.
- Fachadas com viewport real: **309 pontos, quatro construções, zero
  defeitos**, visibilidade mínima 0,53 perante o limiar 0,5. Relatório válido,
  não vazio, com `image_provider=viewport` e `rendered=true`.
- Contrato sintético da oclusão: **16 cenários, 124 verificações, zero falhas**,
  incluindo controles negativos e restauração. Não é uma captura do jogo.

As contagens são asserções/capturas de ensaios com escopos distintos. Não
somá-las como quantidade de defeitos ou como prova integral de qualidade.

Evidências: `logs.json`, `logs/`, `captures.json`, `scene-results.json`,
`pf40-test-results.json`, `occlusion-verification.json` e `reports/`.

## Inspeção visual e pendências

Foram inspecionados os **12 PNGs originais nativos** de tempo e carga de
moradores preservados em `capturas/`. O HUD mostra as taxas e horários
esperados. Helena fica discernível na estação de trabalho da venda, nas duas
larguras. Nas quatro imagens de rota, a ação contextual de conversar com
Clara aparece, mas seu corpo não fica claramente distinguível junto à
fachada. Essa limitação não prova falha da carga; também não aprova percurso,
oclusão ou naturalidade da caminhada.

O gate de fachadas esconde outros atores e não cobre copas sobrepostas ou
oclusores mistos. Percurso completo dos moradores, PF39.L1/L2, marcha do
cardeal, população ampliada, aprovação artística IV-21 e S23 permanecem abertos.
Zero geração ou substituição de arte e zero gasto PixelLab nesta auditoria.

Evidência: `visual-inspection.json`. A inspeção do assistente não equivale a
aprovação artística humana. Não houve teste em aparelho físico.

## Reprodução da auditoria

`audit_native.py` recebe `--repo`, `--project-artifact`, `--apk-artifact`,
`--baseline-apk`, `--metadata`, `--output` e `--scratch`. Os artifacts de entrada
são os dois ZIPs identificados acima; o baseline é o APK PF39 com SHA256 já
registrado em `../../pf39/ci-final/apk_manifest_verification.json`, relativo
a esta pasta. Os metadados de entrada estão preservados em
`github_metadata.json`. Os binários grandes permanecem nos artifacts/release;
esta pasta contém os relatórios, logs compactados e capturas selecionadas.
