# CP02 | Controle nativo e ciclo agrícola (08/12/2026)

Base 3826ddd645a9c25465af935f5de666429b5a80af; CI CP01 48108367392 concluído com sucesso, CONTINUIDADE 16/0, QA 0 e APK exportado. Branch de engenharia separada; não alterar a branch do Claude até validar o novo lote.

Correções: slots recebem toque nativo (emulação mouse por toque desativada); roteamento único de botões/joystick/slots, pressão por dedo, cancelamento e perda de foco, clique direito/roda ignorados, bloqueio de controles no título, hitbox do slot acompanha a seleção visual. A sessão só grava depois de nova partida/Continuar; erro de carga não apaga a partida nem prossegue automaticamente, carga atualiza solo e localização. Mensagem de save distingue falha. Documentação consultada: https://docs.godotengine.org/en/stable/classes/class_inputeventscreentouch.html e https://docs.godotengine.org/en/stable/classes/class_node.html.

Novo teste flow_touch_tests.gd: eventos ScreenTouch/ScreenDrag enviados ao controlador, efeitos passam pelos sinais e ações reais; BFS encontra caminhos e FarmSim.mover executa cada passo, sem atribuição de posição/localização. Entra/sai da casa, lavra/planta/rega quatro dias, colhe, coleta ovos, despacha, recebe venda e reabre o save. Testa proteção no menu e propriedade do dedo. É teste de integração lógico/scene tree, não emulador de Android ou medição de FPS, não comprova fidelidade visual. CI executará o candidato; nenhum teste local GDScript alegado.

Sem alterações ou consumo de arte PixelLab. Mantém o saldo histórico 1267,4 e as pendências de conciliação/aceite do orçamento da CP01.
