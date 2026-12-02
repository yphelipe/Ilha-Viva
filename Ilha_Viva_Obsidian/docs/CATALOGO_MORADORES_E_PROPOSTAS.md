# Catálogo de moradores e propostas | M10
Fonte única: `godot/design/catalogo_moradores_m10.json` (módulo `sim/catalogo.gd`, validação em `social_tests.gd`). Incorpora `BIBLIA_PERSONAGENS_FAMILIAS.md` e `PORTOES_QUALIDADE_PROFISSIONAL.md` (trazidos da branch de planejamento). Identidade é canônica e autorada; estado mutável (memória, relações) fica no save. **Idade é derivada** do nascimento e do relógio do jogo (dia 0 = 1 jan ano 1; a campanha começa no dia 100 = 11 abril).

| Morador | Idade inicial | Aniversário (proposta) | Profissão | Residência | Arte |
|---|---:|---|---|---|---|
| Helena Duarte | 46 | 9 jul | comerciante (venda do cruzamento) | dom_venda, nó leste | corpo próprio, andar/repouso (candidato sem aceite) |
| Tobias Wren | 58 | 21 fev | carpinteiro | dom_oficina, nó leste | idem |
| Clara Whitfield | 29 | 3 out | veterinária itinerante | dom_itinerante (ponto de apoio no cruzamento) | idem |

Cada ficha traz personalidade (resumo, valores, defeitos), história, objetivos, interesses, relações iniciais em três dimensões (afinidade, confiança, conflito), características físicas, arte e animações pendentes e voz textual. **Datas de aniversário e idades são propostas** (status `proposta`), usadas só para o calendário social; mudam sem migração de arte.

## Vida social implementada (`sim/social.gd`)
Pares direcionais (a vê b): afinidade, confiança e conflito separados (0..1), retorno decrescente e regressão lenta à linha de base. Fontes de eventos: tarefas conjuntas (obra do Tobias na venda, feira) aumentam confiança; aniversários viram fatos que quem tem afinidade ≥ 0,4 lembra e a vizinhança aprende por fofoca; desentendimentos nascem de pouca confiança e temperamentos opostos (nunca forçados: intervalo mínimo de 12 dias) e terminam em reconciliação conforme o bom humor. Dezesseis novas falas contextuais usam esses fatos ("Ouvi de ..."), sem onisciência. Teste de controle: confiança 0,05 gera 53 desentendimentos em 900 dias; confiança 1,0 gera 0.

## Propostas AGUARDANDO DECISÃO (nada implementado, sem arte)
- **Parentes** (sem nomes nem idades): marido e filha adulta de Helena; filho adulto de Tobias que deixou o vale; pais de Clara em outra região. Entrariam como parentes fora do mapa (cartas/visitas) antes de qualquer sprite.
- **Novos moradores funcionais**: moleiro/padeiro (farinha e pão), pescador ribeirinho (liga pesca ao comércio), carteiro/tropeiro (cartas e encomendas).
- **Políticas**: envelhecimento (sem; lento sem morte; ciclo completo), romance/casamento (nenhum; amizades profundas; opcional), filhos/sucessão (nenhum; crianças visitantes; gerações). Recomendação: opções que preservam o sandbox.
Responder a essas propostas libera dados e, só depois, arte (restam 9 gerações de moradores autorizadas, sem uso automático).
