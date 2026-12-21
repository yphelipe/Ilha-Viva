extends RefCounted
## Silhuetas locais sobre o chão, sempre sob os pés. Não são obstáculos nem itens.
const Art = preload("res://scripts/art.gd")
const GRUPOS := {
	"aloes": Vector2(272,184), "arco_poco":Vector2(885,312),
	"espigas":Vector2(1047,119), "orquideas":Vector2(1627,143),
	"liquens":Vector2(1671,45), "capim":Vector2(427,604),
	"raizes":Vector2(76,911), "conchas":Vector2(1837,977)
}
var grupos: Array[Sprite2D]=[]
const BANCO_AREIA := Vector2(225,907)
var chama: Sprite2D
var raizes: Sprite2D

func montar(terreno: Node2D, mundo: Node2D, folhas: Material) -> void:
	for id in GRUPOS:
		var p:=Sprite2D.new()
		p.centered=false
		p.texture=Art.tex("sprites/r21_"+id)
		p.position=GRUPOS[id]
		if id in ["aloes","espigas","orquideas","capim"]:
			p.material=folhas
		if id=="raizes":raizes=p
		if id in ["orquideas","liquens","capim","aloes"]:
			# Ancorar no pé para não perder tufos inteiros sob o dossel.
			p.offset.y=-p.texture.get_height()
			p.position.y+=p.texture.get_height()
			mundo.add_child(p)
			grupos.append(p)
		else:
			terreno.add_child(p)
	chama=Sprite2D.new()
	chama.texture=Art.tex("sprites/r21_chama_mare")
	chama.hframes=4
	chama.visible=false
	mundo.add_child(chama)

func atualizar(s:Object,t:float) -> void:
	if not is_instance_valid(chama):return
	if s.loc!="fazenda":
		chama.visible=false
		return
	var baixa:bool=not s.Mares.alta(s)
	raizes.visible=baixa
	chama.visible=baixa and s.minute<1110
	if not chama.visible or s.pos.distance_squared_to(BANCO_AREIA)>210000:return
	# Faixa descoberta a leste da prancha. Mais ao sul, a copa oculta as pinças.
	# Passos laterais na ida e na volta. Acenar somente parado.
	var fase:=fmod(t,6.0)
	var dx:=clampf(1.5-absf(fase-3.0),-1.0,1.0)
	chama.position=BANCO_AREIA+Vector2(roundf(dx*6.0),0)
	chama.flip_h=fase>3
	chama.frame=(1 if fase<3 else 3) if absf(dx)==1.0 else 2*posmod(int(t*8),2)
