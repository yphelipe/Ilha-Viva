extends SceneTree
## M15 adendo de escala: régua universal para TODAS as categorias de arte (equipamentos, interiores, construções, fauna, flora, vegetação, cultivos, interface).
## Fonte: design/escala_ativos_m15.json (+ escala_referencia_m06.json: 20,6 px/m, protagonista 36 px). Resolução de geração, área opaca e tamanho efetivo no mundo são distintos.
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)

func bbox(path: String) -> Rect2i:
	var im: Image=Image.load_from_file(ProjectSettings.globalize_path(path))
	return Rect2i() if im==null else im.get_used_rect()

const GROUP={"equipamento":"equip","interior":"interior","construcao":"build","ui":"ui","flora":"flora","vegetacao":"flora","cultivo":"flora"}
## sprites de equipamento já integrados no mundo (nome no atlas -> id na régua)
const WORLD={"bucket_0":"balde","bucket_1":"balde","watering_can":"regador","crate":"caixote","barrel_0":"barril_cisterna","barrel_3":"barril_cisterna","scarecrow":"espantalho",
	"wheelbarrow":"carrinho_mao","tool_rack":"rack_ferramentas","lantern":"lampiao","log":"tronco_caido","woodpile":"lenha_pilha","haybale":"fardo_feno","bench":"banco_rural"}

func _init() -> void:
	var ref=JSON.parse_string(FileAccess.get_file_as_string("res://design/escala_referencia_m06.json"))
	var spec=JSON.parse_string(FileAccess.get_file_as_string("res://design/escala_ativos_m15.json"))
	var A: Dictionary=spec.ativos
	var pxm: float=float(spec.px_por_metro)
	check(absf(pxm-float(ref.px_por_metro))<0.001,"régua M15 usa os mesmos 20,6 px/m da referência M06")
	check(int(spec.protagonista_altura_px)==int(ref.referencias_medidas.protagonista_altura_px) and int(ref.referencias_medidas.protagonista_altura_px)==36,"protagonista aprovado preservado em 36 px")
	var n_art: int=0
	var n_world: int=0
	for id in A:
		var s: Dictionary=A[id]
		var cat: String=str(s.cat)
		var tgt: int=int(s.alvo_px)
		if cat!="ui":
			check(tgt==roundi(float(s.m)*pxm*float(s.exag)),"%s: alvo %d px = %.2f m x 20,6 x %.1f" % [id,tgt,float(s.m),float(s.exag)])
		check(float(s.exag)<=float(spec.exagero_max[cat])+1e-6,"%s: exagero %.1fx dentro do teto da categoria %s" % [id,float(s.exag),cat])
		check(float(s.exag)<=1.0 or str(s.motivo)!="","%s: exagero de legibilidade registrado com motivo" % id)
		# arte gerada: nunca ampliar a arte (k <= k_max), e o canvas de geração cobre o alvo
		if GROUP.has(cat):
			var p: String="res://art_pixellab/m15/%s/%s_v1.png" % [GROUP[cat],id]
			if FileAccess.file_exists(p):
				var r: Rect2i=bbox(p)
				var cur: int=maxi(r.size.x,r.size.y) if str(s.eixo)=="max" else (r.size.x if str(s.eixo)=="w" else r.size.y)
				var k: float=float(tgt)/float(maxi(cur,1))
				n_art+=1
				check(k<=float(spec.k_max)+1e-6,"%s: arte gerada %d px exigiria ampliar %.2fx (regenerar com canvas maior)" % [id,cur,k])
	# equipamentos integrados no atlas do mundo: eixo controlador no alvo (±10% largura, ±15% altura)
	var wa=JSON.parse_string(FileAccess.get_file_as_string("res://data/world_art.json")) if FileAccess.file_exists("res://data/world_art.json") else {}
	if wa is Dictionary and wa.has("sprites"):
		for nm in WORLD:
			if not wa.sprites.has(nm):
				continue
			var id2: String=WORLD[nm]
			var s2: Dictionary=A[id2]
			var sz=wa.sprites[nm].size
			var cur2: float=float(sz[0]) if str(s2.eixo)=="w" else float(sz[1])
			var tol: float=0.10 if str(s2.eixo)=="w" else 0.15
			n_world+=1
			check(absf(cur2-float(s2.alvo_px))<=float(s2.alvo_px)*tol+1.0,"%s (%s): %.0f px no mundo, alvo %d" % [nm,id2,cur2,int(s2.alvo_px)])
	# coerência entre categorias (mesma cena): proporções verossímeis ao lado do protagonista de 36 px
	var hp: float=36.0
	check(float(A.espantalho.alvo_px)>=hp*0.9 and float(A.espantalho.alvo_px)<=hp*1.3,"espantalho ~ altura do protagonista")
	check(float(A.barril_cisterna.alvo_px)<hp and float(A.balde.alvo_px)<float(A.barril_cisterna.alvo_px),"balde < barril < protagonista")
	check(float(A.cadeira.alvo_px)<hp*0.7 and float(A.guarda_roupa.alvo_px)>=hp,"cadeira abaixo da cintura; guarda-roupa mais alto que o protagonista")
	check(float(A.oficina_tobias.alvo_px)>float(A.deer.alvo_px)*3.0,"oficina muito maior que um cervo")
	check(float(A.estabulo.alvo_px)<float(ref.referencias_medidas.casa_largura_px)+60.0 and float(A.abrigo_pasto.alvo_px)<float(A.estabulo.alvo_px),"estábulo no porte do celeiro/casa; abrigo menor")
	check(float(A.deer.alvo_px)>=float(ref.alvos_px.vaca[0])*0.7 and float(A.deer.alvo_px)<=float(ref.alvos_px.vaca[0])*1.1,"cervo entre 0,7 e 1,1 do comprimento da vaca (42 px)")
	check(float(A.raccoon.alvo_px)>=float(ref.alvos_px.raposa[0])*0.7 and float(A.raccoon.alvo_px)<=float(ref.alvos_px.raposa[0])*1.1,"guaxinim um pouco menor que a raposa (25 px)")
	check(float(A.hummingbird.alvo_px)<float(A.frog.alvo_px)+3.0 and float(A.frog.alvo_px)<float(A.wood_duck.alvo_px),"beija-flor ~ rã < pato")
	check(float(A.girassol.alvo_px)>hp*0.8,"girassol de 1,6 m quase da altura do protagonista")
	check(float(A.nogueira.alvo_px)>float(ref.referencias_medidas.arvore_copa_px[1])*0.9,"nogueira do porte das árvores aprovadas")
	for u in ["ovo","enxada","moeda"]:
		check(int(A[u].alvo_px)==24,"ícone %s: 24 px fixos de interface" % u)
	# fauna regional com arte integrada: o corpo na caminhada leste mede o alvo da régua (união dos quadros), mesma razão em todas as ações
	var n_fauna: int=0
	for sp in ["deer","raccoon","turkey","wood_duck","frog","turtle","opossum","hummingbird","trout"]:
		var ap: String="res://data/fauna_m15/%s/atlas.json" % sp
		if not FileAccess.file_exists(ap):
			continue
		var at=JSON.parse_string(FileAccess.get_file_as_string(ap))
		var mv: String="walk"
		for cand in ["walk","hop","fly","swim"]:
			if at.acts.has(cand):
				mv=cand
				break
		var ux0: int=100000
		var ux1: int=-1
		for fn in at.acts[mv].east:
			var rr: Rect2i=bbox("res://data/fauna_m15/%s/%s" % [sp,fn])
			ux0=mini(ux0,rr.position.x)
			ux1=maxi(ux1,rr.position.x+rr.size.x)
		var wpx: int=ux1-ux0
		n_fauna+=1
		check(absf(float(wpx)-float(A[sp].alvo_px))<=float(A[sp].alvo_px)*0.12+1.0,"%s: corpo %d px no mundo, alvo %d (régua)" % [sp,wpx,int(A[sp].alvo_px)])
		check(float(at.k)<=float(spec.k_max),"%s: arte nunca ampliada (k=%.2f)" % [sp,float(at.k)])
	# ícones de interface existem como arte PixelLab para todas as espécies de ícone usadas (sem desenho por código na versão normal)
	var ui_ok: int=0
	for k in ["egg","leaf","seed","grain","milk","cheese","fish","wood","coin","jar","home","enxada","machado","foice","vara","balde","regador","animal"]:
		var ip: String="res://data/ui_icons/%s.png" % k
		if FileAccess.file_exists(ip):
			ui_ok+=1
			var r: Rect2i=bbox(ip)
			check(maxi(r.size.x,r.size.y)<=24 and maxi(r.size.x,r.size.y)>=12,"ícone %s em 12-24 px (%d)" % [k,maxi(r.size.x,r.size.y)])
	if FileAccess.file_exists("res://data/ui_icons/egg.png"):
		check(ui_ok>=16,"ícones de interface PixelLab presentes (%d)" % ui_ok)
	print("M15_ESCALA ativos=%d arte_gerada=%d no_mundo=%d fauna=%d falhas=%d" % [A.size(),n_art,n_world,n_fauna,fails.size()])
	if fails.is_empty():
		print("M15_ESCALA_OK")
	else:
		for f in fails:
			print("  - ",f)
	quit(0 if fails.is_empty() else 1)
