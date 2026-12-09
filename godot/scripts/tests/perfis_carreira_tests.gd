extends SceneTree
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, m: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	for modo in ["historia","vida_livre"]:
		for dif in ["tranquilo","classico","desafio"]:
			for pular in [false,true]:
				var cfg: Dictionary = Perfis.criar(modo,dif,pular)
				check(Perfis.valido(cfg),"perfil valido "+str(cfg))
				var r: Dictionary = Perfis.inicio(cfg)
				check(r.galinhas==0 and r.inv.racao==0 and r.dia==1 and r.minuto==360.0,"nova carreira sem animais gratuitos")
				check(Perfis.introducao(cfg)==(not pular),"preferencia de intro")
				check(Perfis.historia_guiada(cfg)==(modo=="historia"),"modos separados da dificuldade")
				var copia: Variant = JSON.parse_string(JSON.stringify(cfg))
				check(Perfis.valido(copia) and Perfis.inicio(copia)==r,"configuracao serializavel")
				r.inv.semente_nabo=999
				check(Perfis.inicio(cfg).inv.semente_nabo!=999,"estado inicial sem alias")
	var t: Dictionary = Perfis.criar("historia","tranquilo")
	var c: Dictionary = Perfis.criar("historia","classico")
	var d: Dictionary = Perfis.criar("historia","desafio")
	check(Perfis.inicio(t).ouro==350 and Perfis.inicio(c).ouro==250 and Perfis.inicio(d).ouro==150,"capitais candidatos")
	check(Perfis.minutos_por_segundo(t)<Perfis.minutos_por_segundo(c),"ritmo tranquilo")
	check(Perfis.custo_energia(t,4)==3 and Perfis.custo_energia(c,4)==4 and Perfis.custo_energia(d,4)==5,"esforco proporcional")
	check(Perfis.preco_venda(t,40)==44 and Perfis.preco_venda(c,40)==40 and Perfis.preco_venda(d,40)==34,"venda proporcional")
	check(Perfis.custo_energia(d,0)==0 and Perfis.preco_venda(d,0)==0 and Perfis.preco_venda(d,1)==1,"zero e preco minimo")
	check(Perfis.criar("criativo","classico").is_empty(),"modo criativo nao implementado nao e vendido como funcional")
	for ruim in [{},{"modo":"historia","dificuldade":"impossivel","pular_intro":false},{"modo":"historia","dificuldade":"classico","pular_intro":1},{"modo":"historia","dificuldade":"classico","pular_intro":false,"extra":1},null,7]:
		check(not Perfis.valido(ruim),"recusa configuracao invalida")
	check(Perfis.inicio({}).is_empty() and Perfis.preco_venda({},40)<0,"nao usar perfil invalido silenciosamente")
	print("PERFIS_CARREIRA checks=%d falhas=%d" % [checks,falhas])
	if falhas==0:
		print("PERFIS_CARREIRA_OK")
	quit(0 if falhas==0 else 1)
