extends RefCounted
## Todo recorte usa pixels nativos. O contorno deriva dos mesmos vãos da colisão.
const CASA="interior_casa_d"
const LOJA="interior_mercearia_f1"
const MAR="abrigo_pescadores"
const SERRA="interior_oficina_f1"
const COPA="saleta_enseada_fibras"
const PISO={
	"cartas":[MAR,16,87,135,50],"redes":[MAR,16,87,135,50],
	"alcova":["kit_casad_pisoB",0,0,32,32],
	"vao":["mov_casad_bancada_pedra",2,3,28,20],
	"casa":["kit_casad_pisoA",0,0,32,32],"quarto":["kit_casad_pisoB",0,0,32,32],
	"loja":["terrain/loja_piso_p21/uuuu",0,0,16,16],"galeria":[COPA,16,68,160,59],
	"estoque":["terrain/loja_piso_p21/uuuu",0,0,16,16],"familia":["kit_casad_pisoA",0,0,32,32]}

static func revestir(f,a:Image,r:Rect2i,p:Array):
	for y in range(0,r.size.y,p[4]):
		for x in range(0,r.size.x,p[3]):
			f.colar(a,p[0],p[1],p[2],mini(p[3],r.size.x-x),mini(p[4],r.size.y-y),r.position.x+x,r.position.y+y)

static func compor(f,loc:String,sd:Dictionary,vazia:bool)->Image:
	var a:=Image.create(int(sd.w)*16,int(sd.h)*16,false,Image.FORMAT_RGBA8)
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var x:=int(z[0])*16
		var y:=int(z[1])*16
		var w:=int(z[2]+1)*16-x
		var h:=int(z[3]+1)*16-y
		var alt:int={"vao":64,"estoque":64,"loja":32,"familia":32,"galeria":28,"quarto":28,"redes":28}.get(setor,48)
		var parede:Array=[CASA,76,12,14,27]
		if setor in ["cartas","redes"]: parede=[MAR,76,14,71,44]
		if setor=="vao": parede=[SERRA,120,36,62,19]
		if setor in ["estoque","loja"]: parede=["terrain/loja_parede_p21/llll",0,0,16,16]
		if setor in ["galeria","familia"]: parede=[COPA,14,9,16,46]
		revestir(f,a,Rect2i(x,y-alt,w,alt),parede)
		revestir(f,a,Rect2i(x,y,w,h),PISO[setor])
		for lado in [x-7,x+w]:
			revestir(f,a,Rect2i(lado,y-alt,7,h+alt+6),[MAR,11,15,7,43])
		for nivel in [y-alt,y-6,y+h]:
			revestir(f,a,Rect2i(x-7,nivel,w+14,6),[MAR,75,6,44,6])
	match loc:
		"teo":
			f.colar(a,"interior_teo_f1",8,20,34,40,14,11)
			f.colar(a,"mov_casad_janela",0,0,41,35,208,7)
			if vazia: f.colar(a,"vigia_pescadores",0,0,42,36,88,5)
		"oficina":
			f.colar(a,SERRA,117,8,45,45,108,10)
			f.colar(a,"mov_casad_janela",0,0,41,35,307,6)
		"mercearia":
			f.colar(a,COPA,32,12,45,40,99,12)
			f.colar(a,COPA,32,12,45,24,346,5)
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells:
			var pos:=Vector2i(xy[0],xy[1])*16
			revestir(f,a,Rect2i(pos,Vector2i(16,16)),[LOJA,39,93,79,12])
	for xy in sd.saida:
		f.colar(a,"kit_casad_soleira",0,0,16,16,xy[0]*16,xy[1]*16)
	if vazia: return a
	match loc:
		"teo":
			f.colar(a,"malha_pendente_mm48",0,0,43,33,45,7)
			f.colar(a,"interior_teo_f1",46,70,53,35,46,77)
			f.colar(a,"flor_c",0,0,10,12,212,32)
			f.colar(a,"oficio_teo_leme",0,0,31,32,176,6)
			f.colar(a,"oficio_teo_candeia",0,0,14,24,209,48)
			f.colar(a,"malha_pendente_mm48",0,0,43,33,225,136)
			f.colar(a,"boias_pescadores",0,0,66,36,112,137)
		"oficina":
			f.colar(a,SERRA,17,9,94,44,17,9)
			f.colar(a,"icone32_flor",0,0,17,22,317,25)
			f.colar(a,SERRA,167,9,38,29,174,14)
			f.colar(a,"mov_casad_quadro",0,0,31,27,366,9)
			f.colar(a,"mov_casad_prateleira_potes",0,0,52,25,344,133)
		"mercearia":
			f.colar(a,LOJA,16,8,83,49,17,9)
			f.colar(a,LOJA,143,8,95,49,145,9)
			f.colar(a,LOJA,32,81,192,46,32,82)
			# Lote 21: frente dos dois balcoes em tabuas verde-sage (o piso e terracota) (tile PixelLab), mantendo o contorno e o tampo da peca original.
			for frente in [Rect2i(40,106,84,13),Rect2i(148,106,68,13)]:
				revestir(f,a,frente,["terrain/loja_parede_p21/llll",0,0,16,16])
			f.colar(a,LOJA,41,94,16,28,224,99)
			f.colar(a,"caixa_a",0,0,26,23,183,81)
			f.colar(a,"mov_casad_quadro",0,0,31,27,277,5)
	return a
