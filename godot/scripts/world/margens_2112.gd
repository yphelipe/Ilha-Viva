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
	implantar(terreno,mundo)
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
	ciclo_local(s,t)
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

# Cortes de estação no pé das plantas. Folhagem rasteira não recebe colisão.
const CANTEIROS := {
	"pomar": Vector2(275,316), "vila": Vector2(1010,342),
	"moinho": Vector2(1013,110), "mata": Vector2(1520,209),
	"serra": Vector2(1850,86), "vale": Vector2(494,619),
	"mangue": Vector2(312,979), "litoral": Vector2(1817,955)
}
const CICLO := ["spring","summer","fall","winter"]
const VOOS := {
	"libelula":Vector2(1062,88), "nectarinia":Vector2(1633,122),
	"mariposa":Vector2(1009,310), "andorinha":Vector2(1868,963)
}
var floradas:Dictionary={}
var visitantes:Dictionary={}
var epoca:=-1

func implantar(chao:Node2D,fora:Node2D):
	epoca=-1
	floradas.clear()
	visitantes.clear()
	for nome in CANTEIROS:
		var mato:=Sprite2D.new()
		mato.position=CANTEIROS[nome]
		mato.offset.y=-12
		chao.add_child(mato)
		floradas[nome]=mato
	for nome in VOOS:
		var ave:=Sprite2D.new()
		ave.visible=false
		ave.texture=Art.tex("sprites/r92_"+nome)
		ave.hframes=4
		fora.add_child(ave)
		visitantes[nome]=ave

func ciclo_local(s:Object,t:float):
	var rua:bool=s.loc=="fazenda"
	if rua and epoca!=s.estacao():
		epoca=s.estacao()
		for nome in floradas:
			floradas[nome].texture=Art.tex("sprites/r92_"+nome+"_"+CICLO[epoca])
	var sol:bool=s.minute>=360 and s.minute<1090
	for nome in visitantes:
		var ave:Sprite2D=visitantes[nome]
		var origem:Vector2=VOOS[nome]
		var noturna:bool=nome=="mariposa"
		ave.visible=rua and sol!=noturna and epoca!=3 and s.clima in ["sol","nublado"] and origem.distance_squared_to(s.pos)<168100
		if not ave.visible:continue
		var rapido:bool=nome=="andorinha"
		var curva:=t*(1.3 if rapido else 2.4)
		var raio:=68.0 if rapido else (9.0 if noturna else 17.0)
		var voo:=origem+Vector2(raio*sin(curva),7.0*cos(curva*2.0))
		# Afastar-se do avatar, sem esconder pés ou o alvo da mão.
		# Manter o voo acima do chapéu no cruzamento. A aproximação
		# gradual evita que a asa volte a passar pelo rosto após a curva.
		var dx:=absf(voo.x-float(s.pos.x))
		var dy:=voo.y-float(s.pos.y)
		if dx<60.0 and dy<72.0:
			var peso:float=(1.0-smoothstep(22.0,60.0,dx))*(1.0-smoothstep(14.0,72.0,dy))
			voo.y-=maxf(0.0,dy+43.0)*peso
		ave.position=voo.round()
		ave.flip_h=cos(curva)<0
		ave.frame=posmod(int(t*(9.0 if rapido else 14.0)),4)
