extends "padaria_exclusiva.gd"
## Montagens somente para ensaios. A chave do arquivo inclui o ambiente.
func _init(id:String):
	ambiente=id

func prova(sd:Dictionary)->Image:
	return montar(ambiente,sd)

func instalar(m,s):
	var w=m.world
	var sala:Node=w._salas_nodes[ambiente]
	if sala.has_meta("exclusiva"): return
	var sp:Sprite2D=sala.get_child(1)
	var f=w.fornada
	var sd:Dictionary=s.lay.sala_dados(ambiente)
	var nova:=prova(sd)
	assert(nova.get_size()==Vector2i(sd.w*16,sd.h*16))
	if ambiente=="oficina" and not sd.has("alas") and sp.texture.resource_path.ends_with("interior_oficina_f1.png"):
		# O PNG antigo perde a última linha no recorte alfa. O mundo tem 15 × 10 células.
		assert(sp.texture.get_size()==Vector2(240,159) and nova.get_size()==Vector2i(240,160))
	else:
		assert(nova.get_size()==Vector2i(sp.texture.get_size()))
	sp.texture=ImageTexture.create_from_image(nova)
	if not sp.material:
		var mat:=ShaderMaterial.new()
		mat.shader=f.LUZ
		sp.material=mat
		f.materiais[ambiente]=mat
	var pontos:Array=ABERTURAS[ambiente]
	if ambiente=="mercearia": pontos=[[128,61],[336,30]]
	if ambiente=="secagem": pontos=[[72,44],[184,44]]
	for i in 3:
		var v:=Vector4(-500,-500,1,50)
		if i<pontos.size(): v=Vector4(pontos[i][0],pontos[i][1]-14,15,72)
		sp.material.set_shader_parameter(["abertura_a","abertura_b","abertura_c"][i],v)
	sp.material.set_shader_parameter("posto",POSTO[ambiente])
	if ambiente=="moinho":
		f.moega.texture=maquina()
		f.saco.texture=ImageTexture.create_from_image(carregar("sacos"))
		f.saco.position=Vector2(312,88)
		f.grao.texture=ImageTexture.create_from_image(carregar("medida"))
		f.grao.position=Vector2(24,-46)
	else:
		for n in sala.get_children().slice(2): n.modulate.a=0
		for n in w._moveis_nodes.get(ambiente,[]): n.modulate.a=0
		if ambiente=="secagem":
			for estado in ["seca","umida"]:
				var rack:Sprite2D=w.fibras.seco if estado=="seca" else w.fibras.umido
				rack.texture=ImageTexture.create_from_image(carregar(estado))
				rack.position=Vector2(168-rack.texture.get_width()/2,72)
				rack.modulate.a=1
		if ambiente=="trancado":
			var faixa:Sprite2D=w.fibras.faixa
			faixa.texture=ImageTexture.create_from_image(carregar("faixa"))
			faixa.position=Vector2(56-faixa.texture.get_width()/2,91-faixa.texture.get_height())
			faixa.modulate.a=1
	sala.set_meta("exclusiva",true)
	print("NOVA_ALA ",ambiente," ",fontes_novas.keys())
