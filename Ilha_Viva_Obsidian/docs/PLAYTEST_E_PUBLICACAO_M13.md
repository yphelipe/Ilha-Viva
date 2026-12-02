# Critérios de playtest e requisitos técnicos de publicação | M13
Nada aqui autoriza publicar, contratar publicidade nem definir monetização; tudo depende de decisão do usuário.

## Playtest (humano, aparelho físico; não realizado até agora)
Perguntas por sessão: (1) nos primeiros 5 minutos o jogador sabe o que fazer sem ler muito? (2) a primeira ação rural é satisfatória? (3) ele volta ao menu por vontade (inventário, mapa, diário) ou por confusão? (4) o mundo reage de forma perceptível (chuva, poças, fumaça, animais)? (5) o primeiro encontro com Helena/Tobias/Clara tem personalidade? (6) a dificuldade parece justa (fome, sede, energia, dinheiro)? (7) o jogador conta uma história sobre a sessão ("hoje choveu e eu...")?
Medidas: tempo até o primeiro plantio, até a primeira venda, número de menus abertos, mortes de plantas/animais evitáveis, FPS e temperatura no S23, travamentos, toques perdidos, retorno no dia seguinte (D1) após sessão de 30 min. Faixa de alerta: primeiro plantio > 10 min, > 3 toques perdidos por minuto, FPS < 45 em cena movimentada.
Roteiro: instalar o APK de teste, jogar sem orientação por 30 min, registrar vídeo da tela e comentários falados, depois entrevista curta. Registrar falhas com severidade (bloqueante, grave, média, leve).

## Requisitos técnicos Google Play (checklist para decisão futura)
- AAB assinado (o APK de desenvolvimento do CI não serve para a loja); chave de upload e Play App Signing; nível de API alvo atual exigido pela loja; arm64-v8a incluído.
- Política de privacidade (o jogo é offline, sem coleta), formulário de segurança de dados, classificação de conteúdo (IARC), declaração de anúncios (nenhum), ficha da loja (descrição, ícone 512x512, imagem de destaque 1024x500, capturas de telefone), conta de desenvolvedor.
- Teste fechado obrigatório para contas novas (grupo de testadores por período mínimo definido pela loja) antes da produção.
- Qualidade: sem ANR/crash em sessões longas, retomada após interrupção, salvamento seguro (backup antes de novo jogo já existe), tamanho do pacote, desempenho no S23 e em aparelho de entrada.
- Licenças: arte PixelLab (termos de uso comerciais a conferir), áudio original, nenhuma fonte de terceiros.
Pendências: teste físico no S23, AAB, política de privacidade, material de loja, decisão de preço/monetização.
