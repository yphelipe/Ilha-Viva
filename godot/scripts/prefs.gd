extends RefCounted
## M14 preferências de controle e acessibilidade (user://config.cfg, seção "controles"): escala dos botões de toque, modo canhoto,
## escala do texto do HUD e alto contraste. Puro e testável; o toque lê o layout daqui a cada desenho/entrada (mudança vale na hora).
const CFG="user://config.cfg"
const SCALES=[["Pequeno",0.85],["Normal",1.0],["Grande",1.25],["Muito grande",1.5]]
const TEXTS=[["Normal",1.0],["Grande",1.2],["Muito grande",1.4]]
static var _c: Dictionary={}

static func _load() -> Dictionary:
	if _c.is_empty():
		var cf=ConfigFile.new()
		var ok: bool=cf.load(CFG)==OK
		_c={"escala":float(cf.get_value("controles","escala",1.0)) if ok else 1.0,
			"canhoto":bool(cf.get_value("controles","canhoto",false)) if ok else false,
			"texto":float(cf.get_value("controles","texto",1.0)) if ok else 1.0,
			"contraste":bool(cf.get_value("controles","contraste",false)) if ok else false}
	return _c

static func reload() -> void:
	_c={}

static func get_pref(k: String):
	return _load()[k]

static func set_pref(k: String,v) -> void:
	var c: Dictionary=_load()
	c[k]=v
	var cf=ConfigFile.new()
	cf.load(CFG)
	cf.set_value("controles",k,v)
	cf.save(CFG)

static func control_scale() -> float:
	return clampf(float(_load().escala),0.7,1.6)

static func text_scale() -> float:
	return clampf(float(_load().texto),1.0,1.5)

## Layout dos controles para o tamanho de tela s. Canhoto espelha: direcional à direita, botões à esquerda. Tudo escala com control_scale().
static func layout(s: Vector2) -> Dictionary:
	var k: float=control_scale()
	var m: float=18.0*k+30.0*k          # margem do centro à borda
	var left: bool=bool(_load().canhoto)
	var ins: Vector2=preload("res://scripts/ui_layout.gd").safe_insets(null)      # M16: recorte/câmera frontal em paisagem
	var stick: Vector2=Vector2(m+14.0*k+ins.x,s.y-m-14.0*k)
	var run: Vector2=Vector2(s.x-m-6.0*k-ins.y,s.y-m-4.0*k)
	var act: Vector2=Vector2(s.x-m-6.0*k-ins.y,s.y-m-4.0*k-76.0*k)
	var tool: Vector2=act+Vector2(-68.0*k,40.0*k)      # botao de ferramenta: ao lado do botao de acao, no alcance do polegar
	var tool_cycle: Vector2=tool+Vector2(0,-64.0*k)
	if left:
		stick.x=s.x-stick.x
		run.x=s.x-run.x
		act.x=s.x-act.x
		tool.x=s.x-tool.x
		tool_cycle.x=s.x-tool_cycle.x
	return {"stick":stick,"run":run,"act":act,"tool":tool,"tool_cycle":tool_cycle,"tool_cycle_r":21.0*k,"tool_r":28.0*k+4.0*k*(k-1.0),"radius":42.0*k,"run_r":30.0*k,"act_r":28.0*k+4.0*k*(k-1.0),"left":left,"k":k}
