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
	# Roupa de cama ao ar, luz na ombreira e água-furtada sobre a ala leste.
	_instalar(pai,"casa",1,"oficio_padaria_linho",12,52)
	_instalar(pai,"casa",2,"oficio_rua_luzeiro",73,55)
	_instalar(pai,"casa",3,"oficio_rota_claraboia",78,10)
	_instalar(pai,"cozinha",1,"oficio_rua_manjerona",13,67,Rect2(),11)
	_instalar(pai,"cozinha",2,"oficio_rota_muda",98,65,Rect2(),6)

func sala(pai: Node2D) -> void:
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
