extends SceneTree
const A = preload("res://scripts/world/ambiente_luz.gd")
const L = preload("res://scripts/world/luzes_locais.gd")
const Layout = preload("res://scripts/sim/layout.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	var d: Dictionary = A.carregar()
	check(not d.is_empty(), "catálogo disponível no pacote")
	if d.is_empty():
		quit(1)
		return
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(A.ARQUIVO))
	check(A.validar(raw), "perfis de todas as salas e climas")
	var ruim: Dictionary = raw.duplicate(true)
	ruim.exterior.curva[1].min = 0
	check(not A.validar(ruim), "recusa horários duplicados")
	ruim = raw.duplicate(true)
	ruim.exterior.curva[-1].rgb = [1,1,1]
	check(not A.validar(ruim), "recusa descontinuidade na meia-noite")
	ruim = raw.duplicate(true)
	ruim.interior.teo.dia = [0,1,1]
	check(not A.validar(ruim), "recusa ambiente escuro inválido")
	ruim = raw.duplicate(true)
	ruim.interior.erase("celeiro")
	check(not A.validar(ruim), "recusa sala sem perfil")
	check(A.exterior(d,720,"sol").is_equal_approx(Color.WHITE), "meio-dia claro")
	check(A.exterior(d,1440,"sol").is_equal_approx(A.exterior(d,0,"sol")), "meia-noite cíclica")
	check(A.exterior(d,1500,"sol").is_equal_approx(A.exterior(d,60,"sol")), "relógio até 26h")
	check(A.exterior(d,720,"chuva").r < A.exterior(d,720,"sol").r, "chuva reduz luz exterior")
	check(A.interior(d,"casa",720).r > A.exterior(d,720,"chuva").r, "luz interna independe do clima")
	check(not A.interior(d,"oficina",720).is_equal_approx(A.interior(d,"estufa",720)), "materiais e função com perfis distintos")
	check(not A.interior(d,"casa",720).is_equal_approx(A.interior(d,"casa",1380)), "sala responde à noite")
	check(A.interior(d,"desconhecida",720).is_equal_approx(A.interior(d,"padrao",720)), "fallback de nova sala")
	var maior: float = 0.0
	var anterior: Color = A.exterior(d,0,"sol")
	for m in range(1,1441):
		var c: Color = A.exterior(d,m,"sol")
		maior = maxf(maior, maxf(absf(c.r-anterior.r),maxf(absf(c.g-anterior.g),absf(c.b-anterior.b))))
		anterior = c
	check(maior < 0.02,"sem salto de cor no ciclo completo")
	var lay: Object = Layout.carregar()
	var local: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(L.ARQUIVO))
	check(L.validar(local,lay),"fontes locais existem no mapa")
	check(L.ancora(lay,"casa","fogao","fogao") == Vector2(208,80),"centro físico do fogão da casa")
	check(L.ancora(lay,"teo","fogao","fogao") == Vector2(72,64),"centro físico do fogão do Teo")
	var alterado: Dictionary = local.duplicate(true)
	alterado.fontes[0].objeto = "inexistente"
	check(not L.validar(alterado,lay),"recusa fonte sem objeto real")
	alterado = local.duplicate(true)
	alterado.fontes[0].raio = 200
	check(not L.validar(alterado,lay),"limite de raio")
	alterado = local.duplicate(true)
	alterado.fontes.append(alterado.fontes[0].duplicate(true))
	check(not L.validar(alterado,lay),"recusa fontes duplicadas")
	check(is_zero_approx(L.intensidade(720.0)) and is_equal_approx(L.intensidade(1380.0),1.0),"fontes locais variam com hora")
	check(is_equal_approx(L.intensidade(1500.0),L.intensidade(60.0)),"continuidade após meia-noite")
	print("AMBIENTE_LUZ checks=%d falhas=%d delta_max=%.5f" % [checks,falhas,maior])
	if falhas == 0:
		print("AMBIENTE_LUZ_OK")
	quit(0 if falhas == 0 else 1)
