# Ações do protagonista — M06 rodada 4

Registro: `godot/design/acoes_protagonista_m06.json` (lido pela cena da campanha). Cada ação tem clipe da arte nova (`clip_novo`), clipe da arte antiga (`clip_antigo`), habilidade, duração e o que falta. **Nunca se mistura estilo:** sem clipe na arte ativa, a ação acontece sem animação e entra no contador de pendências do Diário.

| Ação | Em uso hoje (corpos novos) | Pendente |
|---|---|---|
| Plantar | agachar/pegar (`picking-up`) | enxada (preparar canteiro) |
| Colher | agachar/pegar | foice |
| Recolher madeira | agachar/pegar | machado (derrubada, quando existir) |
| Coletar ovos, pôr ração | agachar/pegar | — |
| Regar | sem clipe | regador (texto) |
| Dormir | herói oculto sob a coberta | personagem deitado (texto; sono só existe como template de quadrúpede) |
| Pescar | inativa | mecânica ligada ao modelo aquático + clipe |
| Nadar | inativa | água com profundidade (hoje o rio bloqueia) + clipe; template de nado só existe para quadrúpedes |

Estimativa de geração dos clipes pendentes: 1 geração por direção por corpo, oeste espelhado (≈3 por clipe e por corpo; dormir 1). **Exige nova autorização**: o piloto (106) está esgotado e o lote de 400 está fechado.

Templates humanos confirmados pela API (esqueleto `mannequin`): `walking-8-frames`, `running-8-frames`, `picking-up`, `drinking`, `pushing`, `crouching`, `breathing-idle`, `getting-up`, `throw-object` (provável), entre outros; **não** existem `sleep-cycle` nem `swimming`.
Integração: `Player.play_action(clip, duração)` (duração encurtada pelo nível da habilidade); com a arte antiga ativa (F8) os clipes antigos `hoe`, `sickle`, `axe`, `water` passam a tocar.
