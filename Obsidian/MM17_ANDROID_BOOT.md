# MM17 | Inicialização Android (tela preta)


## MM17 | Bloqueio de inicialização Android: tela preta reportada por Yan (10/12/2026)
APK de 28b083d (CI 48569499438) instalado no aparelho do Yan apresenta tela preta. CI anterior testava fonte no Linux e assinatura/orientação do APK, não sua abertura. Causa técnica candidata identificada por inspeção: main.gd pré-carregava qa_play.gd e qa_captura.gd, mesmo sem flags, enquanto export_presets.cfg exclui scripts/tests/*. Remover preloads, carregar QA dinamicamente apenas quando solicitado e fora do Android; adicionar marcadores de boot/frame, explicitar JSON aninhados usados em cenas. Preservar GL Compatibility, orientação paisagem, saves, package, arte e ledger. Gate do APK real inspeciona assets e executa os mesmos bytes exportados em ambiente isolado (não checkout) com prova PNG; workflow Android adicional tenta abrir APK ARM64 em emulador API 35 com tradução ABI se disponível. Diagnóstico do pacote antigo opcional. Não declarar correção no S23 antes de prova. Sem dados apagados, sem novos gastos, sem regressão intencional. Ver Obsidian/MM17_ANDROID_BOOT.md. Branch novo-rpg/mm17-android-boot; CI própria pendente.

## Critérios de liberação
- APK ARM64 assinado, paisagem e pacote correto. Arquivos necessários presentes, QA excluído sem referências preload.
- Executar ZIP derivado dos assets do APK fora da árvore fonte. Ver marcadores de boot e frame, nenhuma falha de script, PNG não uniforme em paisagem. Isso demonstra carregamento da exportação, não o driver Android.
- Emulador Android API 35 x86_64 com Google APIs: tentativa de instalar o APK ARM64 exato. A tradução ARM depende da imagem; se a ABI não for suportada, registrar impedimento, não chamar o teste aprovado. Captura, logcat e estado da Activity. Não desinstalar ou limpar dados do celular de Yan.
- S23 continua a prova física final. Não prometer solução definitiva sem confirmação. Se o problema persistir, obter logcat real; investigar renderer/driver, surface e ciclo de vida, não trocar engine no escuro.

Fontes: https://docs.godotengine.org/en/4.6/tutorials/export/exporting_projects.html ; https://docs.godotengine.org/pt-br/4.x/tutorials/scripting/resources.html ; https://docs.godotengine.org/en/stable/engine_details/development/compiling/compiling_for_android.html .

## Integração após estudo do pacote Android
O hotfix de c79aa97 foi reunido sobre ce0de85 preservando o gado e o gate estrito de culturas. Ambos os runs de CI geral 48574189441 e 48574343607 passaram; o APK antigo apresentou os dois preloads ausentes, e o pacote corrigido renderizou em Linux. Os runs dedicados Android falharam por indisponibilidade KVM. A validação em aparelho continua pendente. Não declarar que o APK combinado foi validado antes da sua CI.
