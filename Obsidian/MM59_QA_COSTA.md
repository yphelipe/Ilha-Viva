# MM59 | QA da costa sem interferir na producao PixelLab

## Origem
Branch `novo-rpg/mm59-qa-costa-integracao`, derivada da MM58 em `38cfe7e`. Nao altera a branch de producao da PixelLab e nao consome creditos.

## Falhas concretas da CI MM58
- `mata_baobas_tests.gd`: quatro falhas de hidrografia porque o teste comparava numeros da MM45-48 sem retirar as 322 celulas de agua convertidas em solo pela MM56. A agua de lagoa/fonte/riacho nao deve mudar, as pontes continuam seis, e as contagens historicas precisam continuar verificadas.
- `guia_mm47.gd:85`: tentativa de acessar `rota_secador.disabled` quando o botao nao existia na pagina atual da lista de rotas. A MM56 adicionou paginacao; o teste agora percorre botoes reais anterior/proxima ate localizar a rota e falha explicitamente se estiver ausente.

## Correcao de teste, nao relaxamento de regra
O mapa nao e alterado. Os 16 intervalos de terreno MM56 sao explicitamente medidos e inspecionados: 62 celulas ao norte de y=56 e 260 ao sul, total 322, todas em grama/caminho e sem corpo d'agua. Para comparar o conjunto com MM45-48, os testes reconstruem as contagens antigas adicionando exatamente as celulas que foram convertidas. Continuam sendo exigidos os totais historicos 2159, 3843, 3612 e 3495, os 4 corpos, a geometria das passagens e todos os testes de movimentacao original.

Na lista, a rota so e aceita se o `Button` real existir e estiver habilitado; nao ha retorno de sucesso falso nem exclusao de teste.

## Aceite
Novo workflow isolado `.github/workflows/mm59-qa-costa.yml`: importa Godot, roda toda a suite da Mata (inclui caminhada real sem teleporte), depois abre a UI do mapa com xvfb, navega pelas paginas e verifica guia, cozinha e imagens. Conferir o CI antes de integrar. A CI geral e o APK ainda precisam passar. Nao publicar APK como validado apenas por esse workflow.

## Pendencias nao tratadas
- Qualidade das artes PixelLab da MM58, saldo real e autentificacao no ambiente Codex.
- QA visual das novas 322 celulas e ambiente Android.
- Outros testes da CI que falharem depois de superar a suite da Mata.
