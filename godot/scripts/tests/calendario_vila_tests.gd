extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/sim/calendario_vila.gd")
const D = preload("res://scripts/sim/defs.gd")
var checks := 0
var falhas := 0
func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		push_error(msg)
		falhas += 1
func _init() -> void:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	check(C.absoluto(1,0,1)==1 and C.absoluto(1,3,28)==112 and C.absoluto(2,0,1)==113,"virada do ano")
	check(C.absoluto(0,0,1)==-1 and C.absoluto(1,4,1)==-1 and C.absoluto(1,0,29)==-1,"datas inválidas")
	var antes: Dictionary = s.para_dict().duplicate(true)
	for ano in [1,2]:
		for est in range(4):
			var feiras := 0
			for dia in range(1,29):
				var data := C.absoluto(ano,est,dia)
				var d := C.info(s,data)
				check(d.ano==ano and d.estacao==est and d.dia==dia,"data calculada")
				if not d.feira.is_empty():
					feiras += 1
					check(d.feira==D.feira_em(est,dia),"mesma feira do simulador")
			check(feiras==1,"uma feira por estação existente")
	check(C.info(s,C.absoluto(1,1,12)).aniversarios.has("Teo"),"aniversário de Teo")
	check(C.info(s,C.absoluto(2,2,8)).aniversarios.has("Ria"),"Ria no calendário de carreira")
	check(C.info(F.new(),C.absoluto(1,2,8)).aniversarios.is_empty(),"legado sem Ria")
	check(C.info(s,1).seguras.has("Nabo"),"plantio inicial")
	check(C.info(s,28).seguras.has("Nabo"),"nabo atravessa primavera e verão")
	check(C.info(s,56).seguras.has("Nabo"),"nabo atravessa verão e outono")
	check(not C.info(s,56).seguras.has("Milho"),"milho não atravessa verão e outono")
	check(not C.info(s,84).seguras.has("Nabo"),"nabo não atravessa outono e inverno")
	check(C.info(s,80).seguras.has("Nabo") and not C.info(s,81).seguras.has("Nabo"),"último plantio seguro de quatro noites")
	check(C.info(s,1).hoje and not C.info(s,2).hoje,"marcador de hoje")
	check(C.hora(450)=="07:30","horário")
	check(s.para_dict()==antes,"consultar não muta save")
	s.pedido = {"item":"nabo","qtd":2,"morador":"lucia","dia":1,"prazo":7,"feito":false}
	s.prog.servicos["enxada"]={"nivel":1,"pronto":7}
	var d := C.info(s,7)
	check(C.marcas(d).contains("P") and C.marcas(d).contains("O"),"prazos simultâneos")
	check(d.prazo.contains("Lúcia") and d.oficina.size()==1,"detalhes reais")
	s.pedido.feito=true
	check(not C.marcas(C.info(s,7)).contains("P"),"pedido concluído não aparece")
	s.prog.servicos.erase("enxada")
	check(C.marcas(C.info(s,7)).is_empty(),"retirada não aparece mais")
	print("CALENDARIO_VILA checks=",checks," falhas=",falhas)
	if falhas==0:
		print("CALENDARIO_VILA_OK")
	quit(int(falhas>0))
