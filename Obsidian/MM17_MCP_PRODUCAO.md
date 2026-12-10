# MCP Ilha Viva Production | MM17

Objetivo: complementar o PixelLab com a engenharia e direção do nosso próprio projeto, sem depender de servidor externo de edição do Godot ou de novo serviço pago. Yan pediu MCPs que ajudem a produção além do PixelLab. Base Claude 66db70f; acervo Stardew 3a27f4a (CI 48562197784 success) reunido no candidato. Não modifica mecânicas, assets, ledger, saves, trava ou permissões PixelLab. Nenhuma chamada paga.

## Instalar na sessão de desenvolvimento
Python 3.10+ (preferir 3.12), dependências já usadas no projeto mais SDK oficial MCP v1. `python3 -m pip install -r tools/requirements-mcp.txt`. O `.mcp.json` do projeto registra `ilha-viva` em stdio; a configuração usa o diretório do projeto. Se o cliente não carregar a configuração na sessão atual, reiniciar a sessão depois de salvar o trabalho, aprovar somente esse servidor e confirmar `/mcp` ou `claude mcp get ilha-viva`. Não sobrescrever MCPs/credenciais locais do PixelLab. Não aprovar servidor antes de revisar seu código. Para instalação individual quando necessário: `claude mcp add --scope local ilha-viva -- python3 tools/mcp_ilha_viva.py`. O cliente precisa iniciar no checkout. Para Godot: usar executável da versão 4.6.3 instalada (variável GODOT no ambiente ou PATH), importar o projeto, e usar Xvfb/Mesa se Linux sem display. Se cloud impedir stdio/dependências, executar os mesmos scripts pelo terminal. Não instalar plugin terceiro só para duplicar ferramenta existente.

## Oito ferramentas
| Ferramenta | Valor para a produção |
| --- | --- |
| resumo_projeto | mapa, manifesto, saldo registrado e exposição H |
| buscar_referencias | consulta curta à biblioteca de 84 referências temáticas + 36 galerias + 2 mídias; fonte/ID/objetivo |
| medir_sprite | dimensões nativas, caixa útil, régua, cores, hash e status |
| comparar_sprites | prancha PNG no mesmo zoom inteiro, sem modificar ativos |
| ver_evidencia | abrir capturas PNG próprias do repositório |
| auditar | executar gates existentes offline com logs resumidos |
| testar_godot | rodar teste específico do Godot, XDG isolado |
| capturar_cena | render real da fazenda via QA existente, coords/zoom/hora, sem save real |

Uso: antes de gastar, buscar 1–3 referências e medir o candidato; comparar ativos, capturar no jogo, executar gate e teste, corrigir inferioridade com hipótese clara. Não confundir prancha de sprites com cena real, posicionamento de diagnóstico com teste de caminhada, ou CI com aceite artístico. Cada tool retorna saída limitada para economizar contexto. A captura usa o harness existente, não controla livremente um jogador nem modifica a cena.

## Segurança e limites
Sem rede no servidor, sem chamadas PixelLab, sem acesso arbitrário a arquivos ou shell, sem MCP HTTP público. IDs de arte exatos do manifesto, evidências limitadas a Obsidian/evidencias e qa_out, caminhos resolvidos e travessia recusada, PNGs limitados. Gate/teste por allowlist fixa, timeout, stdout separado do protocolo, processo filho com ambiente sem chaves de serviços. Captura e testes usam HOME/XDG temporários. Ferramentas executam scripts do checkout confiável: revisar mudanças como em qualquer código local. Não colocar mídia comercial em produção. O servidor não instala dependências automaticamente. Nenhuma aprovação automática de arte.

## Validação
`python tools/test_mcp_ilha_viva.py` inicia servidor e cliente SDK real, verifica handshake, lista, consultas, medição/hash, imagem, gate e recusas. `--captura` acrescenta screenshot real e teste modular com Godot importado. Workflow independente mcp-smoke testa ambos. CI candidata pendente no momento da publicação; ambiente Claude ainda precisa ativação, não declarar instalado ou conectado antes de verificar. O gate de culturas ainda está em outra branch; caso ausente retorna indisponível.

## MCPs complementares
- Context7: documentação versionada (Godot/API/SDKs), já disponível em ChatGPT. No Claude Code, instalação oficial mediante autorização/autenticação do usuário: https://context7.com/docs/clients/claude-code. Não enviar código privado ou segredos nas buscas. Não precisa de uma integração separada para cada biblioteca.
- Godot MCP de terceiros: úteis com editor aberto e inspeção/entrada em tempo real, mas requerem revisão de permissões, versão compatível e instalação/bridge. Ex.: https://github.com/OREBRON/godot-mcp ou https://github.com/beckettlab/beckett-godot-mcp (Lite; Full pago). Não instalados nesta rodada, não prometer custo/compatibilidade além do anunciado. Primeiro testar o nosso MCP headless; adicionar live editor só se ganho demonstrado. Não alterar engine.
- GitHub: já conectado para Jarbas e fonte de verdade; preservar branches e CI.

Fontes técnicas consultadas: https://code.claude.com/docs/en/mcp ; https://pypi.org/project/mcp/1.28.1/ ; https://github.com/modelcontextprotocol/python-sdk ; https://context7.com/docs/clients/claude-code . SDK v1 fixado porque a API FastMCP mudou em v2. Nenhuma nova assinatura de serviço.
