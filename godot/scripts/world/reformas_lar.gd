extends RefCounted
## A fachada é filha do mesmo sprite que recebe oclusão. Os acessórios da
## sala ficam no plano de fundo. Nenhuma obra ocupa os pés ou a soleira.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
var partes: Array = []
var ultimo := Vector2i(-1,-1)

func _instalar(pai: Node2D, area: String, nivel: int, nome: String, x: int, y: int, corte := Rect2(), apoio := 0) -> void:
	var p := Sprite2D.new()
	p.texture = Art.tex("sprites/"+nome)
	p.centered = false
	p.position = Vector2(x,y)
	if corte.has_area():
		p.region_enabled = true
		p.region_rect = corte
	if nome in ["oficio_rota_claraboia","oficio_serra_pote","oficio_padaria_linho","oficio_encosta_prateleira"]:
		p.self_modulate = Color(0.82,0.85,0.89)
	p.hide()
	pai.add_child(p)
	if apoio:
		var sombra := Sombra.new(apoio,2.0,0.18)
		sombra.position = Vector2(p.get_rect().size.x*0.5,p.get_rect().size.y-1)
		p.add_child(sombra)
	partes.append([p,area,nivel])
	ultimo = Vector2i(-1,-1)

func varanda(pai: Sprite2D) -> void:
	# Roupa de cama ao ar, luz na ombreira e frontão duplo da ampliação.
	_instalar(pai,"casa",1,"oficio_padaria_linho",14,55,Rect2(0,15,36,12))
	_instalar(pai,"casa",2,"oficio_rua_luzeiro",73,55)
	_instalar(pai,"casa",3,"lar_sotao_duplo",25,5)
	_instalar(pai,"cozinha",1,"oficio_rua_manjerona",13,67,Rect2(),11)
	_instalar(pai,"cozinha",2,"oficio_rota_muda",98,65,Rect2(),6)

func sala(pai: Node2D, luz: ShaderMaterial) -> void:
	# Vão entre a lareira e a caixa. A caixilharia, piso, tábuas de borda
	# e testas dos pilares vêm da própria sala, pixel a pixel, sem escala.
	var inicio := partes.size()
	luz.set_shader_parameter("camadas",true)
	luz.set_shader_parameter("abertura_b",Vector4(288,26,15,72))
	_instalar(pai,"casa",3,"interior_casa_d",254,0,Rect2(94,0,68,160))
	_instalar(pai,"casa",3,"interior_casa_d",254,160,Rect2(149,169,52,7))
	_instalar(pai,"casa",3,"interior_casa_d",306,160,Rect2(155,169,16,7))
	_instalar(pai,"casa",3,"interior_casa_d",238,0,Rect2(91,0,16,64))
	_instalar(pai,"casa",3,"interior_casa_d",238,64,Rect2(93,33,11,32))
	_instalar(pai,"casa",3,"interior_casa_d",238,96,Rect2(112,96,16,32))
	_instalar(pai,"casa",3,"interior_casa_d",238,128,Rect2(93,21,11,44))
	_instalar(pai,"casa",3,"interior_casa_d",322,0,Rect2(231,0,8,64))
	for y in [64,96,128]:
		_instalar(pai,"casa",3,"interior_casa_d",322,y,Rect2(231,93,8,32))
	_instalar(pai,"casa",3,"interior_casa_d",322,160,Rect2(231,169,8,7))
	_instalar(pai,"casa",3,"oficio_mercearia_estoque",257,54,Rect2(0,0,26,25),12)
	_instalar(pai,"casa",3,"oficio_mercearia_conservas",286,49,Rect2(),14)
	for i in range(inicio,partes.size()):
		partes[i][0].material = luz
	# Segundo travesseiro da própria cama. Não há troca de kit nem de escala.
	_instalar(pai,"casa",1,"interior_casa_d",38,46,Rect2(28,46,14,28))
	_instalar(pai,"casa",2,"oficio_rua_luzeiro",26,13)
	_instalar(pai,"casa",3,"mov_casad_janela",48,8)
	_instalar(pai,"cozinha",1,"oficio_encosta_prateleira",167,29)
	_instalar(pai,"cozinha",2,"oficio_serra_pote",210,114,Rect2(),8)

func atualizar(s: Object) -> void:
	var niveis := Vector2i(s.prog.nivel_mel("casa"),s.prog.nivel_mel("cozinha"))
	if ultimo == niveis:return
	ultimo = niveis
	for p in partes:
		p[0].visible = (niveis.x if p[1]=="casa" else niveis.y) >= p[2]
