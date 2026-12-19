extends RefCounted
## Acessos à lagoa da fazenda. Nenhuma alteração de colisões, solo ou save.
const Art = preload("res://scripts/art.gd")
const Luzes = preload("res://scripts/world/luzes_locais.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const SUL := Vector2i(26,16)
const AGUA := Vector2i(27,15)
var claros: Array[PointLight2D] = []
var tufos: Array[Node2D] = []
var taboa: Node2D
var _ultimo: Array = []

# O rastro do pomar termina entre as duas estacas do trapiche.
# A volta junto à lavoura continua sob a regra de expansão do lote.
func trilha(terra:Dictionary,lay:Object):
	for c in [Vector2i(28,8),Vector2i(29,8),Vector2i(30,8),Vector2i(30,9),
			Vector2i(31,9),Vector2i(31,10),Vector2i(34,17),Vector2i(35,16)]:
		if lay.terreno(c)=="g" and not lay.bloqueada(c): terra[c]=true
	# Sob a cerca volta a crescer relva nas curvas menos pisadas.
	# Conservar a faixa contínua da estrada (y=20), as passagens norte-sul
	# e o canteiro ampliado. Os caminhos de pedra têm prioridade na montagem.
	for c in [Vector2i(7,21),Vector2i(8,21),Vector2i(11,19),Vector2i(12,19),
			Vector2i(13,19),Vector2i(17,21),Vector2i(18,21),Vector2i(23,19),
			Vector2i(27,21),Vector2i(28,21),Vector2i(30,19),Vector2i(31,19)]:
		if lay.terreno(c)=="p" and lay.gatilho(c).is_empty(): terra.erase(c)

func montar(mundo: Node2D, lay: Object, objetos: Dictionary, folhas: Material) -> void:
	if lay.terreno(AGUA)!="w" or not objetos.has("taboa3"):
		return
	taboa=objetos.taboa3
	# Deslocar corpo e sombra para o lado da linha de pesca. A base do
	# grupo continua no limite da célula, inclusive após remontar o lote.
	taboa.position.x=6.0
	trapiche(mundo,folhas)
	# Na grama, junto da raiz de uma taboa existente. Manter a entrada
	# oeste livre, os dois acessos pelo sul e as pedras recolhíveis.
	for dado in [[Vector2i(27,12),6,1],[Vector2i(32,17),-6,-3]]:
		var c: Vector2i=dado[0]
		if lay.terreno(c)!="g" or lay.bloqueada(c):
			continue
		var tufo:=Node2D.new()
		tufo.position=Vector2((c.x*16)+8+dado[1],(c.y+1)*16+dado[2])
		var sp:=Sprite2D.new()
		sp.texture=Art.tex("sprites/junco_b")
		sp.centered=false
		sp.position=Vector2(-floorf(sp.texture.get_width()*0.5),-sp.texture.get_height())
		sp.flip_h=dado[1]<0
		sp.material=folhas
		tufo.add_child(Sombra.new(7,2,0.11))
		tufo.add_child(sp)
		mundo.add_child(tufo)
		tufos.append(tufo)
	# Aberturas da copa na curva e na chegada. A luz fria atinge as
	# texturas do chão, a água e o corpo sem tingir a tela inteira.
	var perfil:=Luzes.textura()
	for raio in [54,40]:
		var luz:=PointLight2D.new()
		luz.texture=perfil
		luz.texture_scale=raio/64.0
		luz.color=Color(0.78,0.89,1.0)
		luz.enabled=false
		luz.shadow_enabled=false
		mundo.add_child(luz)
		claros.append(luz)

func atualizar(s: Object, exterior: bool) -> void:
	if claros.is_empty():
		return
	var sul: bool=s.lay.terreno(SUL)=="f"
	# A taboa da ponta do caminho fica em primeiro plano. Atenuar o
	# corpo e a sombra juntos quando os pés passam pelo acesso inicial.
	var perto: bool=exterior and not sul and s.pos.distance_to(Vector2(424,260))<24.0
	taboa.modulate.a=0.12 if perto else 1.0
	var minuto:=int(s.minute)
	if _ultimo==[minuto,s.clima,sul,exterior]:
		return
	_ultimo=[minuto,s.clima,sul,exterior]
	for tufo in tufos:
		tufo.visible=exterior
	var noite:=Luzes.intensidade(minuto)
	var energia:=0.29*noite+(0.11 if s.clima=="chuva" else 0.0)
	claros[0].position=s._centro(SUL if sul else Vector2i(26,15))
	claros[1].position=s._centro(Vector2i(21,17 if sul else 15))
	for luz in claros:
		luz.enabled=exterior and energia>0.001
		luz.energy=energia

var cardume:Sprite2D
var nenufar:Sprite2D

func trapiche(mundo:Node2D,folhas:Material):
	for v in [["trapiche",504,183],["seixos",476,187],["seixos",565,253],["canico",458,161],["papiro",553,187],["nenufar",537,232],["truta",492,203]]:
		var no:=Node2D.new()
		no.position=Vector2(v[1],v[2])
		var sp:=Sprite2D.new()
		sp.centered=false
		sp.texture=Art.tex("sprites/oficio_pesqueiro_"+v[0])
		sp.offset=Vector2(-floorf(sp.texture.get_width()*0.5),-sp.texture.get_height())
		no.add_child(sp)
		if v[0]=="papiro": sp.material=folhas
		if v[0]=="seixos" and v[1]==565: sp.flip_h=true
		if v[0] in ["trapiche","seixos","nenufar","truta"]: no.z_index=-1
		if v[0]=="trapiche":
			for x in [-17,17]:
				var contato:=Sombra.new(6,2,0.36)
				contato.position=Vector2(x,-1)
				no.add_child(contato)
				no.move_child(contato,0)
		if v[0]=="truta": cardume=sp
		if v[0]=="nenufar": nenufar=sp
		mundo.add_child(no)
		tufos.append(no)

func nadar(s:Object,tempo:float):
	if not is_instance_valid(cardume): return
	nenufar.visible=s.estacao()!=3
	cardume.visible=nenufar.visible and s.lagoa_peixes("truta")>0
	var fase:=tempo*0.83
	cardume.position=Vector2(roundf(24*sin(fase)),roundf(6*cos(fase)))
	cardume.flip_h=cos(fase)<0
	cardume.modulate.a=0.28+0.22*sin(fase*2)
