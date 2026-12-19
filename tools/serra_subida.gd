extends "carreira_m10.gd"
## Da gruta à bifurcação pelos degraus do apiário e volta pelo lago.
## Repete na ordem inversa sem teletransporte e reabre sobre cada lance.
## Depois cruza a pinguela, passa por trás das copas a nordeste e retorna.
## XDG_DATA_HOME=$(mktemp -d) ROTA_AVATAR=feminino M10_OUT=/tmp/subida \
## godot --path godot --resolution 585x270 --fixed-fps 20 -s "$PWD/tools/serra_subida.gd"
const LACO := [Vector2i(107,5),Vector2i(105,5),Vector2i(103,5),Vector2i(102,6),
	Vector2i(102,8),Vector2i(102,10),Vector2i(102,11),Vector2i(104,11),
	Vector2i(106,11),Vector2i(107,10),Vector2i(107,8),Vector2i(107,6),Vector2i(107,5)]
const MARGEM := [Vector2i(107,5),Vector2i(112,5),Vector2i(116,5),
	Vector2i(116,3),Vector2i(115,3),Vector2i(115,0),Vector2i(117,0),Vector2i(118,0),
	Vector2i(122,0),Vector2i(126,0)]
const COPAS := {118:"mb_palmeira_rafia_044",122:"mb_palmeira_rafia_055"}
const JUNCOS := {115:"mb_taboa_251",117:"mb_taboa_268",122:"mb_taboa_254",126:"mb_junco_259"}
const GRUTA := Vector2i(107,4)

func ida_e_volta(via: Array) -> Array:
	var percurso := via.duplicate()
	var volta := via.duplicate()
	volta.reverse()
	percurso.append_array(volta.slice(1))
	percurso.append(GRUTA)
	return percurso

## A copa alta sempre projeta sombra sobre o corpo. Entre as duas moitas
## do pé, a roselha é mais baixa que a cabeça e não precisa apagar.
func conferir_margem(c: Vector2i, controle: String) -> bool:
	await passar(4)
	var pe := tela(c)
	if pe.x<=9 or pe.x>=576 or pe.y<32 or pe.y>=230:
		push_error("Corpo fora da janela útil em %s, pé %s" % [c,pe])
		return false
	if c.x==115:
		var face: Sprite2D = m.world.mundo.get_node("EscarpaLeste")
		if face.global_position.x+face.get_rect().end.x>c.x*16:
			push_error("Paredão invade a curva à direita da queda")
			return false
	if JUNCOS.has(c.x):
		var grupo: Node2D = m.world.objetos_nodes[JUNCOS[c.x]]
		var haste: Sprite2D = grupo.get_child(-1)
		if grupo.position.y!=16 or (haste.global_position.y+haste.texture.get_height())>s.pos.y-20:
			push_error("Junco à frente do corpo em %s" % c)
			return false
	if COPAS.has(c.x):
		var ancora: Node2D = m.world.objetos_nodes[COPAS[c.x]]
		var corpo := Rect2(s.pos-Vector2(6,26),Vector2(12,17))
		var sobrepostas := 0
		for sp in ancora.get_children():
			if sp is Sprite2D and Rect2(sp.global_position,sp.texture.get_size()).intersects(corpo):
				if sp.self_modulate.a>0.35:
					push_error("Copa em %s cobre o corpo, alfa %s" % [c,sp.self_modulate.a])
					return false
				sobrepostas+=1
		if sobrepostas==0:
			push_error("Faltou a copa em %s" % c)
			return false
	await registrar("crista_%s_%s_%d" % [avatar,controle,c.x])
	return true

func rodar() -> void:
	assert(avatar in ["feminino","masculino"] and filme.is_empty())
	root.size = Vector2i(585,270)
	slot = "user://cume_%d.json" % OS.get_process_id()
	s = Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true))
	s.avatar = avatar
	s.loc = "fazenda"
	s.pos = Farm._centro(GRUTA)
	s.facing = "cima"
	s.tool_idx = Farm.Defs.TOOLS.find("mao")
	s.day = 11
	s.minute = 610
	s.clima = "sol"
	s.clima_forcado = "sol"
	assert(s._pe_livre(s.pos) and not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s = m.sim
	await passar(16)
	assert(s.celula()==GRUTA and s.loc=="fazenda")
	if not saida.is_empty():
		assert(DisplayServer.get_name()!="headless")
		assert(DirAccess.make_dir_recursive_absolute(saida)==OK)
	for controle in ["toque","analogico"]:
		for via in [LACO,MARGEM]:
			var percurso := ida_e_volta(via)
			for i in percurso.size():
				var c: Vector2i = percurso[i]
				if controle == "toque":
					await andar(c,"fazenda",c)
				else:
					await ate(c)
				assert(s.celula()==c and s._pe_livre(s.pos) and s.loc=="fazenda" and not m.pausado)
				print("SUBIDA ",avatar," ",controle," ",c," ",s.hora_texto())
				if i>=via.size(): continue
				if c.y==8:
					assert(m.world.camera.zoom==Vector2.ONE and m.hud.visible and m.touch.visible)
					await registrar("escada_%s_%s_%d" % [avatar,controle,c.x])
					await recarregar(false)
					assert(s.celula()==c and s._pe_livre(s.pos))
				elif c.y==0 and not await conferir_margem(c,controle):
					quit(1)
					return
	assert(recargas==4 and s.celula()==GRUTA)
	await preload("encerrar_m08.gd").liberar(m)
	print("SUBIDA_OK ",avatar," ",modo," recargas=",recargas)
	quit()
