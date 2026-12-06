# PF38: auditoria independente dos modelos

Esta é a fotografia da revisão **antes da correção do complemento alimentar diário**. `auditoria.json` conserva o status de correção atribuída e verificação posterior pendente naquele ensaio. Não o trate como resultado final dessa correção.

A reprodução `daily-loop-probe.gd` chamou `Fauna.daily` em uma fixture espacial explícita: estrutura reparada definida pela fixture, ave criada com entrada de matéria contabilizada e ração comprada, retirada e abastecida pelas APIs reais. O cocho perdeu **0,04 kg C** (0,378 para 0,338) sem avanço do relógio, equivalentes a duas doses de 100 minutos. O estado permaneceu válido; C/N continuaram conservados. Isso prova um atalho temporal no fechamento diário, sem alegar jornada autônoma ou compra jogável da ave. `daily-loop-before-fauna.gd` preserva a fonte anterior.

A revisão não encontrou outro defeito material comprovado em metabolismo, save, fila runtime, transferência C/N ou fallback. A equivalência temporal observado/LOD foi limitada a **1×**: 10× e 60× aceleram o relógio sem acelerar igualmente os corpos. Essa discrepância anterior permanece como pendência de contrato para relógio, corpos e animações, sem promessa de paridade irrestrita.

Os quatro resultados limpos e o M04 inconclusivo citados pela auditoria estão em `../regression/`. O caminho após ameaça foi confirmado pela raiz aos 16,4 minutos; o roteiro anterior de 15 minutos tinha limite curto e não estabeleceu defeito de cache.

Arquivos originais são cópias literais. Caminhos absolutos internos identificam a sessão histórica; `manifest.json` fornece as referências relativas ao repositório e os hashes das cópias. Nenhum diretório XDG foi persistido. Esta revisão não substitui CI final, captura real ou aprovação humana.
