extends RefCounted
## M17-B migração de save da reimplantação da propriedade (puro, sem nós). O galinheiro foi afastado do vão casa/celeiro para o pasto leste
## (tools/reimplantacao_m17.py, mesmo DELTA). A migração é ADITIVA e IDEMPOTENTE: marca camp.layout_v=2, guarda o registro do que mudou
## (camp.layout_backup: posição antiga do galinheiro e indivíduos movidos, para auditoria/reversão) e reposiciona só o que dependia do prédio antigo:
## coordenadas do galinheiro na campanha e animais cujo ponto lembrado caía dentro da pegada antiga (posição segura: dentro do novo quintal).
## Inventário, cultivos, animais (ids, idade, dono), reformas, relações e estados NÃO são tocados.
const DELTA=Vector2(330.0,10.0)
const OLD_COOP=Vector2(915.0,315.0)
const OLD_RECT=Rect2(860.0,262.0,115.0,70.0)      ## pegada antiga do galinheiro + margem (px)
## M18: o depósito também saiu de trás do celeiro (tools/reimplantacao_m17.py, DELTA_DEP) para o quintal leste; layout_v=3.
const DELTA_DEP=Vector2(395.0,155.0)
const OLD_DEP_RECT=Rect2(930.0,185.0,125.0,75.0)      ## pegada antiga do depósito + margem (px)
const LAYOUT_V=3

static func migrate(state: Dictionary) -> bool:
	if not state.has("farm") or not state.farm.has("campaign"):
		return false
	var camp: Dictionary=state.farm.campaign
	var v0: int=int(camp.get("layout_v",1))
	if v0>=LAYOUT_V:
		return false
	if v0>=2:
		_migrar_deposito(state,camp)
		camp.layout_v=LAYOUT_V
		return true
	var bk: Dictionary={"coop_antes":{"x":float(camp.get("coop",{"x":OLD_COOP.x}).get("x",OLD_COOP.x)),"y":float(camp.get("coop",{"y":OLD_COOP.y}).get("y",OLD_COOP.y))},"movidos":[]}
	var c: Dictionary=camp.get("coop",{"x":OLD_COOP.x,"y":OLD_COOP.y})
	if Vector2(float(c.x),float(c.y)).distance_to(OLD_COOP)<40.0:
		camp.coop={"x":float(c.x)+DELTA.x,"y":float(c.y)+DELTA.y}
	if state.has("fauna") and state.fauna is Dictionary and state.fauna.has("animals"):
		for a in state.fauna.animals:
			var moved: bool=false
			if OLD_RECT.has_point(Vector2(float(a.x),float(a.y))):
				a.x=float(a.x)+DELTA.x
				a.y=float(a.y)+DELTA.y
				moved=true
			if a.has("home") and a.home is Array and a.home.size()==2 and OLD_RECT.has_point(Vector2(float(a.home[0]),float(a.home[1]))):
				a.home=[float(a.home[0])+DELTA.x,float(a.home[1])+DELTA.y]
				moved=true
			if moved:
				bk.movidos.append(int(a.id))
	_migrar_deposito(state,camp)
	camp.layout_v=LAYOUT_V
	var bk2: Dictionary=camp.get("layout_backup",{})
	for k in bk:
		bk2[k]=bk[k]
	camp.layout_backup=bk2
	return true

## Animais cujo ponto (ou lar) caía na pegada antiga do depósito vão para o novo quintal; o registro (ids) fica em layout_backup.dep_movidos.
static func _migrar_deposito(state: Dictionary,camp: Dictionary) -> void:
	var moved_ids: Array=[]
	if state.has("fauna") and state.fauna is Dictionary and state.fauna.has("animals"):
		for a in state.fauna.animals:
			var moved: bool=false
			if OLD_DEP_RECT.has_point(Vector2(float(a.x),float(a.y))):
				a.x=float(a.x)+DELTA_DEP.x
				a.y=float(a.y)+DELTA_DEP.y
				moved=true
			if a.has("home") and a.home is Array and a.home.size()==2 and OLD_DEP_RECT.has_point(Vector2(float(a.home[0]),float(a.home[1]))):
				a.home=[float(a.home[0])+DELTA_DEP.x,float(a.home[1])+DELTA_DEP.y]
				moved=true
			if moved:
				moved_ids.append(int(a.id))
	var bk: Dictionary=camp.get("layout_backup",{})
	bk["dep_movidos"]=moved_ids
	camp.layout_backup=bk
