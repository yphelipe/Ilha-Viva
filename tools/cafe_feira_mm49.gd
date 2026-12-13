extends "estado_frutos_mm49.gd"
## Mesma simulação, JSON real e pontos de uso da rota original.
## Posições dirigidas. A caminhada e o toque no Android têm provas próprias.
var rotas:=0
var cenarios:=0

func fechar(lucia:bool):
	s.inv.laranja=2
	agir(R.TRIAGEM,"frutos_triar")
	agir(R.CESTA,"frutos_levar")
	agir(R.BANCA,"frutos_expor")
	if lucia:
		agir(R.PEDIDO,"frutos_entregar")
	else:
		agir(R.BANCA,"frutos_vender")
		agir(R.BANCA,"frutos_vender")
	assert(not R.cafe_aberto(s) and not s.prog.stats.has(R.CAFE) and not s.prog.stats.has(R.BILHETE))
	recusar(R.PEDIDO)

func iniciar(ator:String,perfil:String,lucia:bool):
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre",perfil,true))
	s.avatar=ator
	s.day=84
	s.minute=660
	fechar(lucia)
	var saldo:=s.gold
	s.dormir(false)
	assert(s.day==85 and s.estacao()==3 and s.gold==saldo and R.cafe_aberto(s))
	assert(R.encomenda(s)==lucia)
	s.minute=550
	s.clima="chuva"
	reabrir()
	assert(s.avatar==ator and s.energy==s.energia_max() and R.cafe_aberto(s))
	recusar(R.BANCA)
	assert(s.contexto().rotulo.contains("direita"))
	mirar(Vector2i(54,18))
	assert(s.contexto().tipo=="mesa_praca")
	mirar(R.PEDIDO)
	s.facing="baixo"
	assert(not s.contexto().tipo.begins_with("frutos_"))
	s.facing="cima"
	s.tool_idx=0
	assert(not s.contexto().tipo.begins_with("frutos_"))
	mirar(R.PEDIDO)
	rotas+=1

func provar_geleia(perda:int):
	var ouro:=s.gold
	var mochila:Dictionary=s.inv.duplicate(true)
	recusar(R.PEDIDO)
	assert(not s.prog.stats.has(R.CAFE))
	s.energy-=perda
	s.minute=719
	var oferta:=s.contexto()
	assert(oferta.tipo=="frutos_geleia")
	s.energy-=1
	assert(not R.usar(s,oferta).ok and not s.prog.stats.has(R.CAFE))
	s.energy+=1
	var ganho:int=agir(R.PEDIDO,"frutos_geleia").ganho
	assert(ganho==mini(perda,R.ENERGIA) and s.energy==s.energia_max()-perda+ganho)
	assert(not R.cafe_aberto(s) and s.gold==ouro and s.inv==mochila)
	assert(R.reacao(s,"lucia").contains("migalha"))
	s.energy-=2
	var antes:=s.energy
	reabrir()
	recusar(R.PEDIDO)
	assert(s.energy==antes and not R.cafe_aberto(s))
	cenarios+=1

func vender_ovos():
	var ouro:=s.gold
	s.inv.ovo=1
	assert(R.reacao(s,"bento").contains("dois ovos"))
	agir(R.PEDIDO,"frutos_bilhete")
	assert(s.gold==ouro and s.inv.ovo==1)
	reabrir()
	recusar(R.PEDIDO)
	s.inv.ovo=2
	var ctx:=s.contexto()
	s.mercado.ovo=17
	assert(not R.usar(s,ctx).ok and s.inv.ovo==2)
	var preco:=s.valor_item("ovo",2)+R.EXTRA_OVOS
	assert(preco<ctx.ouro)
	s.gold=F.MAX_OURO-preco+1
	recusar(R.PEDIDO)
	s.gold=ouro
	var anterior:int=s.prog.stats.ouro_vendido
	for chave in ["ouro_vendido","receita_animal"]:
		var valor=s.prog.stats.get(chave)
		s.prog.stats[chave]=F.MAX_OURO-preco+1
		recusar(R.PEDIDO)
		if valor==null:
			s.prog.stats.erase(chave)
		else:
			s.prog.stats[chave]=valor
	assert(s.inv.ovo==2 and s.gold==ouro and s.prog.stats.has(R.BILHETE))
	var receita:int=s.prog.stats.receita_coleta
	assert(agir(R.PEDIDO,"frutos_ovos").ouro==preco)
	assert(s.inv.ovo==0 and s.gold==ouro+preco and s.mercado.ovo==19)
	assert(s.prog.stats.receita_animal==preco and s.prog.stats.ouro_vendido==anterior+preco)
	assert(s.prog.stats.receita_coleta==receita and not s.prog.stats.has(R.BILHETE))
	assert(R.reacao(s,"bento").contains("frigideira"))
	s.inv.ovo=3
	reabrir()
	recusar(R.PEDIDO)
	assert(s.inv.ovo==3 and s.gold==ouro+preco)
	cenarios+=1

func bordas():
	s=F.new()
	invalido({R.CAFE:1})
	invalido({R.BILHETE:1})
	iniciar("masculino","classico",true)
	invalido({R.CAFE:84})
	invalido({R.CAFE:85.5})
	invalido({R.CAFE:true})
	invalido({R.CAFE:86})
	invalido({R.BILHETE:85})
	s.energy-=8
	var antiga:=s.contexto()
	s.minute=720
	assert(not R.cafe_aberto(s) and not R.usar(s,antiga).ok)
	recusar(R.PEDIDO)
	s.dormir(false)
	recusar(R.PEDIDO)
	assert(not R.cafe_aberto(s))
	iniciar("feminino","classico",false)
	invalido({R.CAFE:85,R.BILHETE:85})
	agir(R.PEDIDO,"frutos_bilhete")
	s.inv.ovo=2
	var oferta:=s.contexto()
	s.minute=720
	assert(not R.usar(s,oferta).ok and s.inv.ovo==2)
	recusar(R.PEDIDO)
	s.dormir(false)
	reabrir()
	recusar(R.PEDIDO)
	assert(not R.cafe_aberto(s))
	fechar(false)
	s.dormir(false)
	s.inv.ovo=2
	agir(R.PEDIDO,"frutos_bilhete")
	assert(not R.usar(s,oferta).ok and s.inv.ovo==2)
	s.inv.laranja=2
	agir(R.TRIAGEM,"frutos_triar")
	agir(R.CESTA,"frutos_levar")
	assert(R.cafe_aberto(s))
	agir(R.BANCA,"frutos_expor")
	assert(not R.cafe_aberto(s))
	mirar(R.PEDIDO)
	assert(s.contexto().tipo=="frutos_entregar")
	agir(R.PEDIDO,"frutos_entregar")
	s.dormir(false)
	assert(R.cafe_aberto(s) and R.encomenda(s))
	reabrir()
	provar_geleia(9)

func rodar():
	bordas()
	for ator in ["feminino","masculino"]:
		for perfil in ["tranquilo","classico","desafio"]:
			iniciar(ator,perfil,true)
			provar_geleia(3 if perfil=="classico" else 35)
			iniciar(ator,perfil,false)
			vender_ovos()
			fechar(true)
			s.dormir(false)
			assert(R.cafe_aberto(s) and R.encomenda(s))
	assert(rotas==14 and cenarios==13)
	print("CAFE_FEIRA_MM49_OK rotas=",rotas," consumos=",cenarios," recusas=",recusas," recargas=",recargas)
	quit()
