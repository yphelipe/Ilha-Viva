extends SceneTree
## Limites e falhas isoladas. A progressão real é exercitada em lar_m12.
const F=preload("res://scripts/sim/farm_sim.gd")
const Aviario=preload("res://scripts/world/aviario_view.gd")
const Art=preload("res://scripts/art.gd")
var checks:=0
var falhas:=0

func conferir(ok:bool,caso:String):
	checks+=1
	if not ok:
		falhas+=1
		push_error(caso)

func carreira(modo:String):
	var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	var antes=s.para_dict().duplicate(true)
	var p=s.previa_reforma("mel_casa")
	conferir(p.preco==700 and p.saldo==250 and not p.ok,"saldo inicial")
	conferir(not s.pagar_reforma(p,"geral",Callable()).ok and s.para_dict()==antes,"sem saldo")
	s.gold=25000
	p=s.previa_reforma("mel_cozinha")
	conferir(not p.ok and p.nivel==2 and not s.pagar_reforma(p,"geral",Callable()).ok,"perícia")
	p=s.previa_reforma("mel_casa")
	conferir(not s.pagar_reforma(p,"oficina",Callable()).ok and s.gold==25000,"longe do balcão")
	antes=s.para_dict().duplicate(true)
	conferir(s.pagar_reforma(p,"geral",func():return false).motivo=="falha_save","disco cheio")
	conferir(s.para_dict()==antes,"reversão integral")
	s.ganha_xp("agricultura",320)
	s.ganha_xp("culinaria",220)
	var saldo:int=s.gold
	for i in 3:
		var id:="mel_casa"
		p=s.previa_reforma(id)
		var trocado:Dictionary=p.duplicate()
		trocado.preco=1
		conferir(not s.pagar_reforma(trocado,"geral",Callable()).ok,"valor adulterado")
		conferir(s.pagar_reforma(p,"geral",func():return true).ok,"pagar")
		conferir(s.gold==saldo-p.preco and s.entregas[id]==1,"valor")
		conferir(not s.pagar_reforma(p,"geral",Callable()).ok and s.previa_reforma(id).is_empty(),"duplo")
		if i<2:
			var q=s.previa_reforma("mel_cozinha")
			conferir(s.pagar_reforma(q,"geral",Callable()).ok and s.entregas.size()==2,"independentes")
		var d=s.para_dict().duplicate(true)
		d.entregas[id]=2
		conferir(F.new().de_dict(d)!="","duas obras no mesmo degrau")
		s.dormir(true)
		conferir(s.energy==[50,70,85][i] and s.entregas.is_empty(),"primeira noite usa cama anterior")
		conferir(s.prog.nivel_mel("casa")==i+1 and s.prog.nivel_mel("cozinha")==mini(i+1,2),"níveis")
		conferir(not s.pagar_reforma(p,"geral",Callable()).ok,"cotação vencida")
		saldo=s.gold
		s.dormir(true)
		conferir(s.energy==[70,85,100][i] and s.gold==saldo,"segunda noite, sem nova cobrança")
	for id in F.REFORMAS:conferir(not s.comprar(id).ok and s.previa_reforma(id).is_empty(),"nível máximo")
	s.loc="casa"
	s.inv.ovo=2
	s.inv.omelete=F.EstoqueTx.MAX_PILHA
	conferir(not s.cozinhar("omelete").ok and s.inv.ovo==2,"pilha cheia")
	s.inv.omelete=0
	s.inv.flor=2
	conferir(s.cozinhar("adubo").ok and s.inv.adubo==3 and s.inv.ovo==1,"unidade extra")
	s.energy=0
	s.inv.omelete=1
	conferir(s.comer("omelete").ok and s.energy==51 and s.inv.get("omelete",0)==0,"prato completo")

func apoio():
	var anim:=Aviario.new()
	var g:={"sp":Sprite2D.new(),"patas":Sprite2D.new(),"no":Node2D.new(),"anterior":Vector2.ZERO,"andou":0.0}
	var ave:={"id":0,"pos":Vector2.ZERO,"estado":"andando"}
	g.sp.texture=Art.tex("sprites/galinha_b")
	for x in [0,1,2,3,4,4]:
		ave.pos=Vector2(x,0)
		g.no.position=ave.pos
		g.sp.position=Vector2(-6,-12)
		anim.animar(g,ave,false,0.0)
		if x==3:conferir(g.patas.visible and g.patas.position.y==-2,"pata no piso")
		if x==4 and g.patas.visible:conferir(g.patas.position.x+4==0,"apoio fixo")
	conferir(not g.patas.visible and not g.sp.region_enabled,"pouso ao parar")
	for k in ["sp","patas","no"]:g[k].free()

# A prévia animada da loja também consome o mesmo contrato de apoio.
# Deixar a vitrine rodar sem cliques rápidos que pulem a primeira passada.
func vitrine():
	var painel:=preload("res://scripts/ui/previa_animal.gd").new()
	painel.montar("galinha",6)
	var passos:=[0,0]
	var paradas:=0
	for i in 160:
		painel._process(0.05)
		var p:Sprite2D=painel._passada.patas
		if p.visible:
			passos[int(p.flip_h)]+=1
			assert(p.position.y+p.region_rect.size.y==0)
		elif not painel._corpo.region_enabled:
			paradas+=1
	assert(passos.min()>0 and paradas>0)
	assert(painel._pe.position==Vector2(56,102))
	print("M12_VITRINE_OK 160 apoios=",passos," paradas=",paradas)
	painel.free()

func _init():
	for modo in ["historia","vida_livre"]:carreira(modo)
	apoio()
	vitrine()
	print("LIMITES_M12 ",checks," falhas=",falhas)
	quit(int(falhas>0))
