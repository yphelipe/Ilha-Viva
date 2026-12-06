# PF40.A1 | Assinatura persistente das builds Android

**Estado: ABERTO, configuração segura ainda não verificada.** Auditoria em
06/12/2026. Nenhum workflow, secret, certificado ou save foi alterado.

## Causa comprovada

`.github/workflows/godot-native.yml` cria `$HOME/.android/debug.keystore` com
`keytool -genkeypair` quando o arquivo não existe e usa esse arquivo para
exportar o APK. O job roda em `ubuntu-latest`. Os runners hospedados recebem
uma VM nova por job, conforme a documentação oficial do GitHub [1]. A
comparação dos certificados públicos dos APKs PF39/PF40 confirmou assinaturas
diferentes, conforme `apk-signature-comparison.json`.

O preset mantém `package/unique_name="com.ynoviq.ilhaviva.m05"`,
`version/code=5` e `version/name="0.5-m05"`. Código de versão constante também
prejudica a identificação e ordenação das builds; a documentação Android
orienta incremento monotônico para novas versões [4].

## Correção mínima proposta para próximas builds

1. Definir uma chave de assinatura persistente e guardar o keystore em secret
   do repositório ou environment, por exemplo `IV_ANDROID_KEYSTORE_BASE64`,
   com alias/senhas em secrets separados. Uma chave já existente só deve ser
   reutilizada se for fornecida legitimamente e tiver a impressão pública
   correspondente. Se uma nova for necessária, gerá-la uma única vez e
   preservar backup privado sob controle do proprietário.
2. Restaurar o arquivo durante a exportação em um diretório temporário privado
   do runner, com `umask 077`; reutilizar as variáveis
   `GODOT_ANDROID_KEYSTORE_DEBUG_*` já empregadas. Apagar o temporário ao final.
   Nunca incluir keystore, Base64 ou senha em Git, logs ou artifacts.
3. Eliminar a geração automática de chave substituta para APKs distribuídos.
   Secret ausente deve deixar a publicação de APK claramente bloqueada,
   permitindo que testes e projeto editável continuem produzindo evidência.
4. Fixar a impressão SHA256 pública esperada e compará-la à saída pública de
   `apksigner verify --print-certs`, além de verificar pacote, código de versão,
   orientação e arquitetura. Isso detecta nova troca silenciosa de identidade.
5. Adotar código de versão monotônico no preset exportado e registrar commit
   e nome da build. A fórmula deve resistir à troca de workflow e às execuções
   concorrentes; não usar SHA como número de versão nem apenas `run_attempt`.
6. Validar duas builds sucessivas com a mesma assinatura e atualização com
   save sentinela em ambiente Android; instalação no S23 continua um gate
   separado. Correspondência de certificado sozinha não prova migração de dados.

A documentação GitHub permite guardar pequenos binários como secrets usando
Base64; Base64 é apenas codificação, não proteção criptográfica [3]. O segredo
deve ficar no armazenamento protegido do GitHub, sem imprimir seu conteúdo.

## Alcance e bloqueio atual

O conector GitHub disponível não expõe criação/administração de secrets; sua
operação `fetch` exclui endpoints dessa família. `gh` está instalado, mas
credencial com permissão de administrar secrets não foi verificada. Logo,
editar o YAML é possível, porém não basta para ativar assinatura persistente.
Não criar dependência obrigatória no pipeline antes de preparar essa
configuração, nem alegar que ela já existe.

A configuração correta exige um ponto seguro de persistência da chave. Não
usar cache público, artifact, release ou arquivo versionado como substituto.
Uma chave nova resolve a continuidade das builds futuras, não recupera a chave
antiga. O Android documenta que o certificado público não contém a chave
privada e que uma chave perdida não pode ser regenerada [2].

## Instalações existentes

PF39 e PF40 usam o mesmo pacote e certificados distintos. Não orientar a
desinstalação para resolver esse conflito, não inferir o certificado da versão
que o usuário tem no S23 e não prometer atualização preservando saves.

Se a chave original da instalação não estiver disponível, a alternativa
reversível é um canal de teste com outro identificador de pacote, mantendo o
aplicativo antigo instalado. Isso cria dados separados e **não migra o save**.
Continuidade do save precisaria de exportação/importação ou de um mecanismo
de backup autorizado e efetivamente testado. O canal separado só deve ser
adotado como decisão explícita de distribuição, sem mudar o pacote atual de
forma silenciosa.

## Fontes primárias

1. [GitHub: hosted runners](https://docs.github.com/en/actions/concepts/runners/github-hosted-runners).
2. [Android: app signing](https://developer.android.com/studio/publish/app-signing).
3. [GitHub: secrets e binários Base64](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets#storing-base64-binary-blobs-as-secrets).
4. [Android: app versioning](https://developer.android.com/studio/publish/versioning).
