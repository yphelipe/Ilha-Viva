# Personalização do protagonista — o que existe (M06)

Base: `PERSONALIZACAO_PROTAGONISTA.md` (branch de planejamento). **Não há seis personagens aprovados**: há o sistema e um corpo-base com arte; os outros cinco corpos usam o corpo-base como substituto reversível até haver arte.

## Implementado e testado (`appearance_tests.gd`, `M06_APPEARANCE_OK`)
- **Perfil versionado** (`AppearanceProfile` v1): `preset_id`, `body_id`, `presentation_id`, `skin_palette_id`, `hair_id`, `hair_palette_id`, `facial_hair_id`, roupas (`upper/lower/shoes` + cores), `accessory_ids`, `confirmed`. IDs estáveis; validação com queda para o valor do preset; migração de saves sem a chave (recebem o padrão M2, esquema do save inalterado, 3).
- **Catálogo por dados** `godot/design/appearance_catalog.json`: 3 corpos masculinos + 3 femininos (esguio/médio/robusto), 6 presets (M1–M3, F1–F3) com combinações distintas, paletas (6 peles, 8 cabelos, jaquetas, camisas, calças, botas), estilos de cabelo, barba, roupas e acessórios com `status` (`gerado` ou `pendente_arte`).
- **Recolorização por máscara de material** sobre a arte PixelLab (pele, cabelo, jaqueta, camisa, calça, botas), preservando o sombreamento: `tools/appearance_masks.py` gera uma máscara por quadro; `appearance.gd` recolore em tempo de execução; só pixels de material mudam (alfa e contorno intocados, testado). O preset M2 é a arte original (cores-base medidas alimentam o catálogo).
- **Editor Android em PT-BR** (aba "Aparência" do menu): prévia nas quatro direções, presets, troca de pele/cabelo/jaqueta/camisa/calça/botas, confirmar, voltar. Aparência é só visual: não altera habilidade, atributos, resistência nem preço (teste: a simulação é idêntica com e sem perfil).
- Persistência no save e fallback; alternância reversível de arte (tecla F8 / menu Ações).

## Pendente (depende de arte e aprovação)
- Corpos esguio/robusto e os três femininos (proporções já registradas no catálogo para a API; custo estimado 7 gerações por corpo com oeste espelhado).
- Estilos de cabelo, barba, chapéu, óculos, saia e galochas (camadas por quadro sincronizadas por direção/pivô/oclusão ainda a investigar; não prometidas).
- Ações de ferramenta, pesca, sono e nado com o novo corpo; NPCs; narrativa personalizada (nome/tratamento/história opcional).
- Verificação humana em vídeo antes de qualquer promoção.

## Atualização rodada 3 (após auditoria 6485d09)
- Protagonista v2 reprovado; **duas bases estáticas** (masculina e feminina) geradas com `create-character-v3` do zero + esqueleto `mannequin`, vista alta, 48 px, reduzidas a 38 px. Não animadas (aguardam aprovação visual).
- O catálogo aponta `masc_medio` → `base_masc_a` e `fem_media` → `base_fem_a` (status `base_estatica_aguardando_aprovacao`); esguio/robusto de cada sexo seguem `pendente_arte` com o corpo médio do mesmo sexo como substituto reversível: **os seis modelos ainda não têm diferenças físicas reais** — a meta é um corpo próprio por modelo (proporções já registradas no catálogo), com custo medido antes.
- **Manchas de recoloração eliminadas** nas bases novas: máscara de material por **cor** (cada cor da paleta pertence a um material, por votação em todas as vistas) + regra de pés/cabeça + filtro de vizinhança; testes (`appearance_tests.gd`) provam que só pixels de material mudam (alfa e contorno intocados) nas duas bases e quatro direções. Prévia do editor e presets usam as bases novas (`bases_presets_zoom.png`).
- A aparência confirmada só altera o personagem do jogo quando a base for aprovada e animada.
