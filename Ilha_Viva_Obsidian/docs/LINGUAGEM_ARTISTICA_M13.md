# Linguagem artística do Ilha Viva | M13
Tokens em `godot/design/linguagem_artistica_m13.json` (paleta, iluminação, contornos, perspectiva, escala, resolução de pixel, tipografia, materiais, animação, interface e áudio). **Regra**: toda tela, efeito e ativo novo consulta esses valores; pixel art nunca ganha escala própria (régua `escala_referencia_m06.json`, testada em `escala_tests`). Referência de beleza e harmonia: Stardew Valley, sem copiar conteúdo; identidade própria pela simulação ecológica visível (solo vivo, fogo real, causa nos efeitos).

**Validado em conjunto nesta missão (cena vertical da propriedade):** chão com poças e lama em pixel art (blocos 2x2, tons chapados), animais renovados na escala da régua, interiores com móveis na pegada real, título com placa de madeira, UI kit rural, natação e ofícios PixelLab, fumaça de fogo real. **Limitações declaradas:** tipografia ainda é a padrão do Godot; coelho e cardeal têm pouca definição pelo limite de 32 px do gerador; pastagens e margens ainda não têm arte própria; nenhuma avaliação humana de arte ocorreu.

## M14 | Cenário por estação (tokens `cenario.estacoes`)
- **Regra:** a cor do cenário é decidida por MATERIAL (grama, terra/caminho, água, folhagem) e por estação, nunca por um filtro global. Cada material tem uma rampa de 3 cores aplicada por luminância e misturada ao original (preserva a textura); manchas de pixel de borda dura e acentos sazonais quebram o campo chapado.
- **Estações:** primavera = mais diversa e florida; verão = verde profundo e luz quente; outono = dourado/cobre/ocre; inverno = poucas cores frias com acentos quentes de fogo e lampiões. Teto de saturação 0,85; leitura de alertas nunca depende só de cor.
- **Luz:** dia, crepúsculo e noite por estação em `luz`, `crepusculo`, `noite` (aplicados em `vale._update_light`).
- **Flora:** espécies por estação com densidade própria; props com base cortada por código e escala da régua.
- **Ferramentas:** `tools/paisagem_ground.py` e `tools/paisagem_props.py` leem os tokens; o motor lê os mesmos em `scripts/estacoes.gd` (fonte única da verdade).
