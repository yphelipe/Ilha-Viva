# PF38: preparação dos workflows

[Validação estática e hashes](resultado_workflows.json) dos workflows [integrado](../../../../.github/workflows/godot-native.yml) e [diagnóstico](../../../../.github/workflows/godot-pf37-resources.yml). YAML parseado, 25 blocos shell verificados com `bash -n` e cinco heredocs Python compilados. As 50 suítes anteriores e suas linhas de gate foram preservadas no integrado; as quatro suítes anteriores do diagnóstico também permanecem.

A preparação acrescenta HUD, rota física e manejo, além de seis capturas de manejo em cada largura. O diagnóstico cataloga 36 PNGs: 24 das regressões preservadas e 12 de PF38. Os gates exigem 37/0 renderizado, seis imagens por largura, quatro fases, ausência de reposicionamento/alvo imposto às aves e concessão de recursos, rotas físicas livres e resíduos C/N menores que 1e-6. O JSON headless de referência tem 31/0 e não é prova de renderização.

A fixture de recursos reutiliza o APK PF37 verificado da fonte `3ff8d3c8e9f5c9dfe662cb63074be16295a1e719`, com hash no manifesto. O nome do arquivo de diagnóstico permanece para evitar duplicação de workflow. Os nomes legados de release, ZIP e APK M05 foram preservados.

Esta pasta conserva a análise estática anterior à execução. O CI nativo final `47610398565` foi aprovado para `23f6ac57`; APK, projeto, capturas e logs distribuídos foram verificados separadamente em [ci-final](../ci-final/README.md). Nenhum cache, XDG ou log de outra frente foi misturado a essa evidência histórica.
