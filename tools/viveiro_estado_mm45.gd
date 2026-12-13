extends SceneTree
## Regras e compatibilidade. O percurso contínuo é exercitado em costa_mm45.
const F=preload("res://scripts/sim/farm_sim.gd")
const V=F.Viveiro
const MAXIMO=F.EstoqueTx.MAX_PILHA
var s:=F.new()

func _init() -> void:
	call_deferred("rodar")

func apontar(c:Vector2i) -> void:
	s.loc="fazenda"
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s._pe_livre(s.pos) and s.alvo()==c)

func recarregar() -> void:
	var d:Dictionary=JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true))
	var copia:=F.new()
	assert(copia.de_dict(d)=="")
	assert(copia.prog.stats==s.prog.stats and copia.inv==s.inv and copia.day==s.day)
	assert(V.estado(copia)==V.estado(s))
	s=copia

func recusar(alteracoes:Dictionary) -> void:
	var d:Dictionary=s.para_dict().duplicate(true)
	var antes:Dictionary=s.prog.stats.duplicate()
	d.progresso.stats.merge(alteracoes,true)
	assert(s.de_dict(d)!="" and antes==s.prog.stats)

func cheio(item:String,quantidade:int) -> void:
	var antes:Dictionary=s.prog.stats.duplicate()
	var estoque:Dictionary=s.inv.duplicate()
	s.inv[item]=quantidade
	var r:=s.usar()
	assert(not r.ok and r.motivo=="limite_quantidade" and s.inv[item]==quantidade)
	assert(s.prog.stats==antes and V.estado(s)=="pronto")
	s.inv=estoque

func rodar() -> void:
	# Partida sem as chaves novas. Repetir na transição para o verão.
	s.day=28
	recarregar()
	assert(V.estado(s)=="fechado")
	recusar({V.PLANTIO:s.day})
	recusar({V.ABERTURA:0})
	recusar({V.ABERTURA:s.day+1})
	apontar(V.CANTEIRO)
	assert(not s.usar().ok)
	apontar(V.TRAVESSIA)
	s.tool_idx=F.Defs.TOOLS.find("regador")
	assert(not s.usar().ok and V.estado(s)=="fechado")
	apontar(V.TRAVESSIA)
	assert(s.usar().ok and not s.usar().ok)
	recarregar()
	assert(V.estado(s)=="aberto")
	apontar(V.CANTEIRO)
	assert(s.usar().ok and not s.usar().ok)
	assert(V.estado(s)=="plantado")
	recusar({V.PLANTIO:27})
	recusar({V.PLANTIO:29})
	recusar({V.PLANTIO:27.5})
	recarregar()
	s.dormir(false)
	assert(s.day==29 and V.estado(s)=="pronto")
	recarregar()
	apontar(V.CANTEIRO)
	cheio("semente_nabo",MAXIMO-1)
	var antes:int=s.inv.semente_nabo
	var ctx:=s.contexto()
	assert(s.usar().ok and s.inv.semente_nabo==antes+2)
	assert(not V.usar(s,ctx).ok and s.inv.semente_nabo==antes+2)
	assert(V.estado(s)=="aberto" and V.entregas(s)==0)
	recarregar()
	apontar(V.ENTREGAS)
	assert(not s.usar().ok)
	for i in 2:
		apontar(V.CANTEIRO)
		assert(s.usar().ok)
		s.dormir(false)
		s.dormir(false)
		recarregar()
		apontar(V.ENTREGAS)
		cheio("adubo",MAXIMO)
		antes=int(s.inv.get("adubo",0))
		assert(s.usar().ok and not s.usar().ok)
		assert(s.inv.adubo==antes+1 and V.entregas(s)==i+1)
		recarregar()
		assert(s.prog.stats[V.PRIMEIRA]==31 and s.prog.stats[V.ULTIMA]==s.day)
	recusar({V.TOTAL:1})
	recusar({V.TOTAL:4})
	recusar({V.PRIMEIRA:28})
	recusar({V.ULTIMA:34})
	recusar({V.PLANTIO:32})
	print("VIVEIRO_ESTADO_MM45_OK")
	quit()
