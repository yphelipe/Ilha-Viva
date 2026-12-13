# MM47 | Evolução consecutiva do Android

A [MM45 final](https://github.com/yphelipe/Ilha-Viva/actions/runs/49117574436) ocupou **34,561808 MB**. A [MM46](https://github.com/yphelipe/Ilha-Viva/actions/runs/49117796171) chegou a **40,604885 MB**. Diferença de **+6,043077 MB**. Os valores são dos APKs ARM64 assinados, exportados e medidos antes do ensaio de abertura. Nos dois casos o ensaio falhou no emulador. Os binários não foram publicados como validados.

| Código | Bytes | Até 40 MB | Até 400 MB | Mapa / guia | Áudio no APK |
|---|---:|---:|---:|---:|---:|
| MM45 7641f92 | 34.561.808 | 5.438.192 | 365.438.192 | 24 / 26 | 4.257.089 |
| MM46 655a92b | 40.604.885 | 0 | 359.395.115 | 24 / 26 | 10.285.193 |

O volume de áudio cresceu 6.028.104 bytes com as seis canções. Ambos os APKs tiveram 531.741 bytes de arte e 44.760 de dados e não pedem INTERNET. O primeiro marco de tamanho foi atingido na exportação. A validação da jogabilidade no emulador é uma exigência separada.

As anotações **APK atual** registram os seguintes SHA-256.

- [MM45, job 151091276897](https://github.com/yphelipe/Ilha-Viva/actions/runs/49117574436/job/151091276897) · `02204d864fdc4344e4222d1b3f7438686be11041a76ec9e4c90995648b951344`
- [MM46, job 151091964765](https://github.com/yphelipe/Ilha-Viva/actions/runs/49117796171/job/151091964765) · `fc13abf6be6687bbac976632b8558e40df7a2b227e702db53ca65086aff4aebd`

## Repetibilidade do ensaio

A MM45 e a MM46 abriram no emulador, mas o gesto de 1.050 ms parou antes da terra. A [MM46-ROCA](https://github.com/yphelipe/Ilha-Viva/actions/runs/49118588191) de Jarbas, 3aeb960, manteve 40.604.885 → 40.604.885 bytes (+0,000000 MB) e 24 → 24 destinos. Com 1.450 ms o avatar ainda parou em y=175,123. Os caminhos eram [73,72,72,72,72,72] e o solo estava vazio. A [leitura isolada do artefato](https://github.com/yphelipe/Ilha-Viva/actions/runs/49119475802) usou apenas dados do emulador, sem repetir a exportação.

Na MM47 a versão debug informa o alvo quando o movimento para. O ensaio mantém o gesto de 1.450 ms e só completa o trajeto pelo analógico se o alvo ainda estiver antes da linha 12. Exige nova parada, coluna 7, linhas 12–17, um único nabo regado, caminhos, modo e protagonista. Falha se ultrapassar a roça ou não houver confirmação. O jogo não recebe comandos de teste nem alterações de save.

## Medição consecutiva

O workflow mede os arquivos assinados e verifica hash, permissões e tamanho físico. Lê as medidas históricas dos ensaios interrompidos e tenta baixar o [APK de CI da MM46](https://github.com/yphelipe/Ilha-Viva/actions/runs/49117796175) para comparar os catálogos e os bytes se o tamanho corresponder. Cada assinatura pode ter hash diferente. O aviso de comparação identifica o uso de medidas históricas se o binário estiver ausente. Os resultados da MM47 ficam nas anotações do job e no relatório de conteúdo, sem incluir o binário histórico no artefato.

A proteção da identidade vem de `tools/conteudo_mm45j.json`. Preserva 24 destinos anteriores, três novos destinos da feira, 40 pedidos, 15 técnicas, os demais identificadores da linha de base e os do pacote imediatamente anterior. Confere também os nomes das seis canções da MM46 nas partituras, os remapeamentos a recursos não vazios e seis hashes físicos distintos. A falta ou substituição de um identificador por outro impede a publicação do APK mesmo com a mesma contagem. O teste de abertura continua em emulador Android API 35 no modo avião.

## Validação antes da exportação

- `python -B tools/test_auditar_conteudo_mm38.py` passou nos oito testes, inclusive diferença de um byte positiva e negativa, delta zero, áudio ausente ou repetido e perda de identificador entre pacotes.
- `python -B tools/progressao_mm45j.py` encontrou 27 destinos, 40 pedidos e 15 técnicas na fonte da MM47, sem perda da base.
- A leitura direta dos recursos já importados pelo Godot confirmou 14 músicas no total. As seis canções da MM46 somam 648,024 segundos declarados e tiveram os hashes dos originais comparados às partituras.
- YAML e `bash -n` passaram nas etapas do workflow e no leitor histórico. A auditoria local não exporta nem instala o jogo.

Para reproduzir com os arquivos assinados das duas entregas, na revisão MM47 correspondente ao APK atual, executar

```bash
python3 -B tools/auditar_conteudo_mm38.py MM47.apk --anterior MM46-655a92b.apk --codigo HEAD --sem-recibos
```

## Primeira prova da MM47

[Exportação de 8ba331e](https://github.com/yphelipe/Ilha-Viva/actions/runs/49119811793). MM46 → MM47 assinadas, **40.604.885 → 40.626.033 bytes (+0,021148 MB)**. São 21.148 bytes adicionais. Primeiro marco de 40 MB atingido, faltam **359.373.967 bytes** até 400 MB. Mapa 24 → 27, guia 26 → 29, 40 pedidos, 15 técnicas e seis canções. As mídias mantiveram os hashes. Dados 44.760 → 45.509 bytes, scripts 811.340 → 830.417. A diferença física inclui também a estrutura do APK.

O [slot emulado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49120577770) contém um nabo regado em (7,12), água 15, energia 93 e caminhos intactos. O analógico atingiu y=181,020 em 1.450 ms. A etapa dos prólogos falhou. Ao importar o módulo de percurso, a variável de pacote ficava vazia. Reproduzido localmente. O ensaio de prólogos agora lê o argumento próprio, preservando a restrição ao emulador e a lista de pacotes de teste. Cinco testes locais protegem o deslocamento, o pacote correto e a rejeição de pacote alheio. Retestar a entrega completa sem mudar o jogo.
