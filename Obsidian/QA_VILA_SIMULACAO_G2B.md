# Vila | Verificação cruzada de simulação

Combinação local dos scripts farm_sim.gd e quadra.gd da #24 fc9ad17 com a planta, diário e testes desta branch em 4f6bb31. Godot 4.7.2 sem janela. Passaram qa_touch_bento, qa_corredor_bento, qa_horta_primeiro_ovo e qa_primeiro_ovo_sem_saldo. Oito verificações adicionais conferiram aviso e porta da mercearia e oficina um minuto antes e no instante de abrir e fechar. Sem integração de renderização, HUD, APK ou validação em aparelho.

Salvar o bloco em tools/qa_horarios_quadra.gd somente em revisão com G2-B.

```gdscript
extends SceneTree
# Executar sobre a simulação G2-B com godot --headless --path godot --script ../tools/qa_horarios_quadra.gd
const Sim = preload("res://scripts/sim/farm_sim.gd")
func _init() -> void:
	var sim = Sim.nova_carreira_configurada(Sim.Perfis.criar("historia","classico"))
	var erros := 0
	for linha in [["mercearia",Vector2i(52,13),480,1200],["oficina",Vector2i(74,12),420,1080]]:
		for minuto in [linha[2]-1,linha[2],linha[3]-1,linha[3]]:
			sim.minute = minuto
			var aviso: Dictionary = Sim.Quadra.consultar(sim,linha[1])
			var aberto: bool = minuto >= linha[2] and minuto < linha[3]
			var estado := "Aberto" if aberto else "Fechado"
			if aviso.get("rota_quadra") != linha[0] or not str(aviso.get("texto","")).contains(estado) or sim.lay.sala_aberta(linha[0],minuto) != aberto:
				erros += 1
				push_error(str([linha[0],minuto,aviso]))
	print("Horários vila: 8 cenários, falhas=",erros)
	quit(1 if erros else 0)
```
