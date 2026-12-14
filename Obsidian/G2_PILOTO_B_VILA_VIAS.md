# G2 | Piloto B da vila: vias e acessos em escala nativa

**Data:** 14/12/2026 (BRT). **Natureza:** candidato de gameplay e composição visual em branch `novo-rpg/g2-piloto-b-vila-piso`, derivada da revisão isolada de G1 `c020823`. **Não integrar nem liberar como piloto B concluído antes da aprovação artística do G1.**

## Problema observado

As capturas `Obsidian/evidencias/g1/depois/vila_1x.png` e `antes/vila_1x.png` são idênticas porque o Codex usou a vila como controle. Em 1x a rua próxima à praça e ao mercado tem bordas retilíneas e alargamentos quadrados. A região tem bons ativos individuais, porém a malha visual de caminhos precisa parecer usada pelos moradores e corresponder a portas, serviços e propriedades. A imagem não demonstra interiores ou a planta de lote já concluídos.

## Alteração autoral já realizada

1. `godot/scripts/world/vila_acostamento.gd`: novo compositador *estático* de acabamento das vias de terra `caminho`, área x40..78/y8..23. Nas células de caminho adjacentes a gramado coloca até três pixels de franja verde com amostragem determinística do próprio atlas **PixelLab** `grass_dirt/llll`. O miolo do caminho (8,8) permanece intacto e os pixels só são compostos na inicialização de terreno.
2. `world_view.gd` chama a composição depois dos materiais existentes. **Não edita** `farm_layout.json`, `make_layout.py`, posição/ID de NPC, animações, colisão, portões, gatilhos, agricultura, salvos, costas nem materiais das praças.
3. Exclui `praca`, `servico` e lotes com piso específico `Quintais.piso`; mantém soleiras e caminho público transitáveis. **O efeito não aumenta nem diminui tiles passáveis**, apenas muda alguns pixels de borda.
4. `tools/vila_acostamento_g2.gd` confere efetividade da composição, preservação do centro do tile e não intervenção na praça; faz capturas na câmera real do jogo.
5. `.github/workflows/qa-vila-g2.yml`: instala Godot 4.6.3, executa o teste visual e publica 8 PNGs (`vila`, `mercado`, `oficina`, `acesso`, em 1× e 2×) mais logs. CI geral continua independente.

Não foi gerada nem adquirida arte nova. Custo PixelLab zero, reserva de 300 intacta. Não se usa a contagem de MB do APK como medida de qualidade.

## Gate visual e técnico para seguir

- [ ] Suíte de G2 no HEAD aprovada, com oito PNGs reais legíveis e sem erros de importação.
- [ ] CI geral verde no mesmo HEAD; APK Android recompilado e boot sem regressão.
- [ ] Revisão comparável de quatro quadras antes/depois com câmera, hora, avatar e escala idênticos; verificar que as franjas diminuem as bordas artificiais sem introduzir manchas de grama exageradas ou esconder pedra.
- [ ] Caminhada de jogador e NPC até **mercearia, Teo, oficina e poço** em carreira normal, verificando portões, colisões, horário, texto, entrada e saída.
- [ ] Mapear lotes adjacentes com limites/recúos, calçada pública, área de serviço e iluminação; só então mexer nas fachadas e quintais como *segunda entrega* do piloto B.
- [ ] Aprovação do piloto A costa e revisão humana específica do B. Não é autorização automática para piloto C de interiores.

## Retomada

Fonte canônica: roadmap [#15](https://github.com/yphelipe/Ilha-Viva/issues/15), piloto costeiro [#18](https://github.com/yphelipe/Ilha-Viva/issues/18), PR #20 (Codex), PR #21 (polimento G1), PR #19 (diagnóstico interior). Esta branch **depende** da G1 polida mas **não deve ser mesclada enquanto G1 não estiver aprovada**. Próximo ciclo depois das evidências: comparar efetivamente PNGs, corrigir composição de rua e escolher duas residências/lotes para o próximo trabalho de arquitetura; jamais marcar aprovação com CI isolada.
