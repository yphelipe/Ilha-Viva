extends SceneTree
## Ensaio de estado, com posição dirigida para isolar cada contrato.
## A caminhada e a pesca com HUD são verificadas no roteiro de percurso.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=F.Mares
const V=F.Viveiro
const LIMITE=F.EstoqueTx.MAX_PILHA
var s:=F.new()

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i):
	s.loc="fazenda"
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.alvo()==c and s._pe_livre(s.pos))

func agir(c:Vector2i,tipo:String):
	mirar(c)
	var ctx:=s.contexto()
	assert(ctx.tipo==tipo and ctx.ok,str(ctx))
	assert(s.usar().ok)
	if tipo.begins_with("mares_"):
		assert(not M.usar(s,ctx).ok)

func reabrir():
	var d:Dictionary=JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true))
	var copia:=F.new()
	var erro:=copia.de_dict(d)
	assert(erro=="",erro)
	assert(copia.prog.stats==s.prog.stats and copia.inv==s.inv)
	assert(M.estado(copia)==M.estado(s) and M.escolha(copia)==M.escolha(s))
	s=copia

func invalido(valores:Dictionary):
	var d:=s.para_dict().duplicate(true)
	d.progresso.stats.merge(valores,true)
	var anterior:=s.para_dict().duplicate(true)
	assert(s.de_dict(d)!="" and s.para_dict()==anterior,str(valores))

func sem_espaco(c:Vector2i,item:String):
	mirar(c)
	var estoque:=s.inv.duplicate()
	s.inv[item]=LIMITE
	var antes:=s.para_dict().duplicate(true)
	var r:=s.usar()
	assert(not r.ok and r.motivo=="limite_quantidade" and s.para_dict()==antes)
	s.inv=estoque

func sem_vara():
	var partida:=s
	for modo in ["historia","vida_livre"]:
		s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		agir(M.BAIXIO,"mares_abrir")
		assert(M.estado(s)=="pesca" and not s.pesca_liberada())
		assert(s.contexto().rotulo.contains("Teo"))
		s.minute=720
		assert(not s.usar().ok and s.pescas_hoje==0 and M.estado(s)=="pesca")
		reabrir()
	s=partida

func pescar():
	s.minute=719
	agir(M.BAIXIO,"mares_abrir")
	assert(not s.usar().ok and M.estado(s)=="pesca")
	s.minute=720
	assert(M.alta(s) and s.contexto().tipo=="pescar")
	agir(M.BAIXIO,"pescar")
	assert(not s.pescar_resolver(false).ok and M.estado(s)=="pesca")
	assert(not s.pescar_resolver(true).ok)
	agir(M.BAIXIO,"pescar")
	var estoque:=s.inv.duplicate()
	s.inv[s.peixe_da_linha()]=LIMITE
	var antes:=s.para_dict().duplicate(true)
	assert(s.pescar_resolver(true).motivo=="limite_quantidade")
	assert(s.para_dict()==antes and M.estado(s)=="pesca")
	s.inv=estoque
	agir(M.BAIXIO,"pescar")
	var peixe:=s.peixe_da_linha()
	var anterior:int=s.inv.get(peixe,0)
	var habitat:=s.previsao_pesca(s.lay.habitat(M.BAIXIO))
	assert(s.pescar_resolver(true).ok and int(s.inv[peixe])==anterior+1)
	assert(not s.pescar_resolver(true).ok and int(s.inv[peixe])==anterior+1)
	assert(s.previsao_pesca(s.lay.habitat(M.BAIXIO)).hoje==habitat.hoje-1)

func correio():
	var partida:=s
	for modo in ["historia","vida_livre"]:
		s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		assert(not s.ler_carta("teo_baixio").ok)
		agir(V.TRAVESSIA,"viveiro_abrir")
		s.dormir(false)
		assert(s.ler_carta("teo_baixio").ok and not s.ler_carta("lucia_cais").ok)
		reabrir()
		assert(s.prog.stats["correio_lida_teo_baixio"]==2)
		s.day=3
		s.prog.stats.merge({M.TOTAL:1,M.PRIMEIRO:3,M.ULTIMO:3,M.MEMORIA:1})
		s.dormir(false)
		assert(s.ler_carta("lucia_cais").ok)
		reabrir()
		s.dormir(false)
		assert(s.prog.stats["correio_chegou_lucia_cais"]==4)
	s=partida

func rodar():
	correio()
	sem_vara()
	s.day=28
	s.clima="sol"
	assert(s.inv.ovo==0 and M.estado(s)=="inicio" and M.ciclos(s)==0)
	reabrir()
	invalido({M.ESCOLHA:1})
	invalido({M.ABERTURA:29})
	invalido({M.PESCA:28})
	invalido({M.TOTAL:1})
	for hora in [360,719,720,1079,1080,1439,1440,1559]:
		s.minute=hora
		assert(M.alta(s)==(hora in [720,1079,1440,1559]))
		assert(not s.lay.bloqueada(M.BAIXIO+Vector2i.DOWN))
	pescar()
	assert(M.estado(s)=="mudas")
	reabrir()
	agir(V.TRAVESSIA,"viveiro_abrir")
	agir(V.CANTEIRO,"viveiro_plantar")
	assert(s.racao_pendente_aves()==0)
	s.dormir(false)
	assert(s.day==29 and M.estado(s)=="cozinha")
	mirar(M.MESA)
	assert(not s.usar().ok)
	agir(Vector2i(18,7),"ovos")
	sem_espaco(M.MESA,"caldo_peixe")
	agir(M.MESA,"mares_cozinhar")
	assert(s.inv.caldo_peixe==1 and M.estado(s)=="escolha")
	s.dormir(false)
	reabrir()
	assert(M.estado(s)=="escolha")
	# Guardar o caldo em casa e trazer de volta não consome o lote.
	assert(s._gastar("caldo_peixe") and M.estado(s)=="cozinha")
	assert(V.estado(s)=="pronto" and s._receber("caldo_peixe",1) and M.estado(s)=="escolha")
	var sementes:int=s.inv.semente_nabo
	sem_espaco(M.MESA,"semente_nabo")
	agir(M.MESA,"mares_reservar")
	assert(s.inv.semente_nabo==sementes+2 and s.inv.caldo_peixe==0)
	assert(M.estado(s)=="espera" and M.escolha(s)=="casa" and V.estado(s)=="aberto")
	mirar(M.BANCA)
	assert(not s.usar().ok)
	reabrir()
	invalido({M.DECISAO:27})
	invalido({M.ESCOLHA:3})
	agir(V.CANTEIRO,"viveiro_plantar")
	s.dormir(false)
	sem_espaco(M.BANCA,"racao")
	var racao:int=s.inv.racao
	agir(M.BANCA,"mares_premio")
	assert(s.inv.racao==racao+3 and M.ciclos(s)==1 and not s.usar().ok)
	reabrir()
	assert(M.estado(s)=="fim" and M.escolha(s)=="casa")
	invalido({M.ULTIMO:0})
	invalido({M.TOTAL:2})
	invalido({M.PRIMEIRO:29})
	invalido({M.MEMORIA:2})
	s.dormir(false)
	assert(M.estado(s)=="inicio" and V.estado(s)=="pronto")
	pescar()
	assert(M.estado(s)=="cozinha")
	agir(M.MESA,"mares_cozinhar")
	sem_espaco(M.BANCA,"adubo")
	agir(M.BANCA,"mares_abastecer")
	assert(s.inv.adubo==1 and V.entregas(s)==1 and V.estado(s)=="aberto")
	assert(M.escolha(s)=="feira" and not s.usar().ok)
	s.dormir(false)
	reabrir()
	agir(M.BANCA,"mares_premio")
	assert(M.ciclos(s)==2 and s.inv.racao==racao+4)
	reabrir()
	assert(M.escolha(s)=="feira" and not s.usar().ok)
	print("MARES_ESTADO_MM47_OK")
	quit()
