extends RefCounted
## M17-B migração de save da reimplantação da propriedade (puro, sem nós). O galinheiro foi afastado do vão casa/celeiro para o pasto leste
## (tools/reimplantacao_m17.py, mesmo DELTA). A migração é ADITIVA e IDEMPOTENTE: marca camp.layout_v=2, guarda o registro do que mudou
## (camp.layout_backup: posição antiga do galinheiro e indivíduos movidos, para auditoria/reversão) e reposiciona só o que dependia do prédio antigo:
## coordenadas do galinheiro na campanha e animais cujo ponto lembrado caía dentro da pegada antiga (posição segura: dentro do novo quintal).
## Inventário, cultivos, animais (ids, idade, dono), reformas, relações e estados NÃO são tocados.
const DELTA=Vector2(330.0,10.0)
const OLD_COOP=Vector2(915.0,315.0)
const OLD_RECT=Rect2(860.0,262.0,115.0,70.0)      ## pegada antiga do galinheiro + margem (px)
const LAYOUT_V=2

static func migrate(state: Dictionary) -> bool:
	if not state.has("farm") or not state.farm.has("campaign"):
		return false
	var camp: Dictionary=state.farm.campaign
	if int(camp.get("layout_v",1))>=LAYOUT_V:
		return false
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
	camp.layout_v=LAYOUT_V
	camp.layout_backup=bk
	return true
