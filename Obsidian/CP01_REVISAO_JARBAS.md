# CP01 | Revisão independente Jarbas (08/12/2026)

Base: 8f65e09432d58580fb6f183361c896904be7946d. Branch isolada: novo-rpg/qa-movimento-save; a produção Claude permanece intacta.

Implementação: FarmSim.mover passa a usar passos de até 1 px por eixo, contato por bisseção, intensidade analógica e interrupção na mudança de localização. Delta máximo de 0,25 s e velocidade máxima de 256 px/s são limites defensivos explícitos, não mudança do padrão 70 px/s. Corrige caminhada falsa quando um eixo não se move, e risco de atravessar colisores em quadros longos. Save verifica escrita temporária e publica por rename sem remover o arquivo anterior. Referência: https://docs.godotengine.org/en/4.6/classes/class_diraccess.html. Sem alegação de garantia contra toda falha de disco/energia.

Teste novo: continuity_tests.gd, incluído no CI; cobre obstáculo sintético, contato, analogia, diagonal, ida/volta real da casa e substituição/falha de publicação de save. Não substitui automação do toque ou teste no S23. Implementação nesta sessão por inspeção estática; CI precisa executar o candidato. Nenhum teste GDScript local alegado.

Base Claude: CI 48105567485 concluído com sucesso, APK e capturas existentes. Revisão das capturas: casa/protagonista/grama mais próximos da direção proposta; paisagem repetitiva, caminhos retos, lago muito azul, galinheiro em perspectiva diferente, interior em tela separada e UI tátil genérica continuam pendentes. Galinhas são movimento visual, não IA integrada. QA anterior teletransporta em vários passos. Não confundir isso com playtest integral. Nenhuma arte alterada.

Ledger: 91,6 créditos somados, saldo registrado 1267,4, reserva 300; saldo inicial 1357 menos saldo final = 89,6. Salto positivo de 2 créditos antes de A_pedra_a requer conciliação com a conta; não imputar causa sem evidência. Teto do lote A (150) ainda pendente de aceite conforme checkpoint, embora flag authorized esteja true. Não gerar nada novo nesta revisão.

Próximo: CI e inspeção dos testes; integrar seletivamente após validação. Retomar direção artística e decisões de interiores com Claude quando disponível. Não regenerar sprites indiscriminadamente.
