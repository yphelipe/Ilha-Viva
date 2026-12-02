extends SceneTree
## M14 preferências de controle: layout escalável e espelhável sem sobreposição, limites, persistência e hit-test coerente.
const Prefs=preload("res://scripts/prefs.gd")
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)
func _init() -> void:
	var s: Vector2=Vector2(640,360)
	Prefs.set_pref("escala",1.0)
	Prefs.set_pref("canhoto",false)
	var a: Dictionary=Prefs.layout(s)
	check(a.stick.x<s.x*0.5 and a.run.x>s.x*0.5 and a.act.x>s.x*0.5,"destro: direcional à esquerda, ações à direita")
	check(a.stick.distance_to(a.run)>a.radius+a.run_r,"direcional não sobrepõe corrida")
	check(a.run.distance_to(a.act)>a.run_r+a.act_r,"corrida não sobrepõe ação")
	Prefs.set_pref("canhoto",true)
	var b: Dictionary=Prefs.layout(s)
	check(b.stick.x>s.x*0.5 and b.run.x<s.x*0.5 and b.act.x<s.x*0.5,"canhoto espelha")
	check(absf(b.stick.x-(s.x-a.stick.x))<0.01,"espelho exato")
	for sc in [0.85,1.0,1.25,1.5]:
		Prefs.set_pref("escala",sc)
		Prefs.set_pref("canhoto",false)
		var l: Dictionary=Prefs.layout(s)
		check(l.run.distance_to(l.act)>l.run_r+l.act_r-2.0,"sem sobreposição na escala %.2f" % sc)
		check(l.stick.x-l.radius>=0.0 and l.stick.y+l.radius<=s.y and l.run.x+l.run_r<=s.x and l.act.y-l.act_r>=0.0,"tudo dentro da tela na escala %.2f" % sc)
		check(l.radius>=42.0*sc-0.01,"alvo de toque cresce com a escala")
	Prefs.set_pref("escala",9.0)
	check(Prefs.control_scale()<=1.6,"escala limitada")
	Prefs.set_pref("texto",1.4)
	Prefs.reload()
	check(absf(Prefs.text_scale()-1.4)<0.01,"persistência (recarregada do arquivo)")
	Prefs.set_pref("escala",1.0)
	Prefs.set_pref("canhoto",false)
	Prefs.set_pref("texto",1.0)
	Prefs.set_pref("contraste",false)
	print("M14_PREFS ",JSON.stringify({"failures":fails.size()}))
	if fails.is_empty():
		print("M14_PREFS_OK")
	quit(0 if fails.is_empty() else 1)
