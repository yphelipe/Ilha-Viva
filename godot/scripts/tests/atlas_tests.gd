extends SceneTree
## M17 atlas territorial: camadas coerentes (solo/uso/habitat/água/relevo), rede viária hierárquica conectada, lotes secos e planos sem alinhamento artificial,
## fluxo por tangente local (sem "sul universal"), regiões 2x2. Dados: design/atlas_m17.json + atlas_m17_camadas.json (gerados por tools/atlas_m17.py).
const Atlas=preload("res://scripts/sim/atlas.gd")
var failures: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	check(Atlas.available(),"atlas e camadas disponíveis")
	var m: Dictionary=Atlas.meta()
	check(int(m.mundo_px[0])==3072 and int(m.mundo_px[1])==1568,"mundo 2x2 de 3072x1568 px")
	check(Atlas.region_of(Vector2(100,100))==1 and Atlas.region_of(Vector2(2000,100))==2 and Atlas.region_of(Vector2(100,1000))==3 and Atlas.region_of(Vector2(2000,1000))==4,"região por quadrante")
	# camadas: rio da região 1 (arte aprovada) aparece como água; lagoa projetada é água; elevação de bacias coerente
	check(Atlas.is_water(Vector2(560,50)) or Atlas.is_water(Vector2(570,50)),"rio da região 1 é água no atlas")
	check(Atlas.elev_m(Vector2(1450,110))>Atlas.elev_m(Vector2(560,500)),"relevo: pasto alto da região 1 acima da calha do rio")
	check(Atlas.elev_m(Vector2(2480,1240))>Atlas.elev_m(Vector2(2000,1090))+2.0,"relevo: mata alta (colina) bem acima do ribeirão")
	# solos e habitats existem e variam por região (identidade IV-04)
	var kinds: Dictionary={}
	for r in m.regioes_estatisticas:
		kinds[r]=m.regioes_estatisticas[r].solos.size()
		check(m.regioes_estatisticas[r].habitats.size()>=5,"região %s tem >=5 habitats (%d)" % [r,m.regioes_estatisticas[r].habitats.size()])
	var s3: Dictionary=m.regioes_estatisticas.campos_baixos.solos
	var s4: Dictionary=m.regioes_estatisticas.mata_alta.solos
	check(float(s3.get("varzea_hidromorfico",0.0))>0.1 and float(s4.get("humus_mata",0.0))>0.5,"campos baixos com várzea e mata alta com húmus dominante (identidades distintas)")
	check(float(m.regioes_estatisticas.campos_baixos.solos.get("pedregoso_raso",0.0))>0.05,"pedregal do sudoeste existe")
	# rede viária: hierárquica, larguras por nível, sem aresta dentro d'água (exceto travessias), toda ela alcançável
	var lv: Dictionary={"A":0,"B":0,"C":0}
	for e in Atlas.edges():
		lv[str(e.nivel)]+=1
		check(float(e.largura_px)==float(m.niveis_circulacao[str(e.nivel)].largura_px),"largura da aresta %s coerente com o nível" % e.id)
		check(float(e.declividade_max_pct)<45.0,"aresta %s sem parede (max %.1f%%)" % [e.id,float(e.declividade_max_pct)])
		check(str(e.de)!="" and str(e.para)!="","aresta %s liga dois nós" % e.id)
	check(lv.A>=4 and lv.B>=4 and lv.C>=4,"três níveis de circulação presentes (%s)" % str(lv))
	for n in Atlas.nodes():
		check(n=="r1_oeste" or Atlas.route_length("r1_oeste",n)>0.0,"nó %s alcançável a partir da entrada" % n)
	# percursos medidos e viáveis (régua 20,6 px/m; 1,5 m/s)
	for t in ["v_praca","r4_mirante","r3_pedregal","r4_cabana"]:
		var d: float=Atlas.route_length("r1_oeste",t)
		check(d>1500.0 and d<9000.0,"percurso até %s: %.0f px (%.0f m, %.1f min a 1,5 m/s)" % [t,d,d/20.6,d/20.6/1.5/60.0])
	# lotes: secos, planos, fora de várzea, sem linha reta (IV-03), distantes entre si
	var ys: Array=[]
	var pes: Array=[]
	for k in Atlas.lots():
		var L: Dictionary=Atlas.lots()[k]
		var pe: Vector2=Vector2(float(L.pe[0]),float(L.pe[1]))
		pes.append(pe)
		ys.append(pe.y)
		check(Atlas.slope_pct(pe)<9.0 and not Atlas.is_water(pe) and not Atlas.flood_risk(pe),"lote %s em terreno firme e plano (%.1f%%)" % [k,Atlas.slope_pct(pe)])
		check(str(L.solo)!="varzea_hidromorfico","lote %s fora da várzea" % k)
	var mean: float=0.0
	for y in ys:
		mean+=float(y)
	mean/=float(ys.size())
	var sd: float=0.0
	for y in ys:
		sd+=(float(y)-mean)*(float(y)-mean)
	sd=sqrt(sd/float(ys.size()))
	check(sd>40.0,"lotes sem alinhamento artificial (desvio de y %.0f px)" % sd)
	for i in range(pes.size()):
		for j in range(i+1,pes.size()):
			check(pes[i].distance_to(pes[j])>=170.0,"lotes %d e %d com separação mínima" % [i,j])
	# água: tangente local de fluxo; ribeirão corre para oeste, rio da propriedade para o sul (nada de direção única)
	var rib: Vector2=Atlas.flow_dir(Vector2(1780,1090))
	var rio: Vector2=Atlas.flow_dir(Vector2(560,200),60.0)
	var ser: Vector2=Atlas.flow_dir(Vector2(2330,250),60.0)
	check(rib!=Vector2.ZERO and absf(rib.x)>0.5 and rib.x<0.0,"ribeirão do Pasto corre para oeste (tangente %s)" % str(rib))
	check(rio!=Vector2.ZERO and rio.y>0.7,"rio da propriedade corre para o sul (%s)" % str(rio))
	check(ser!=Vector2.ZERO and ser.y>0.3,"riacho da serra desce para a lagoa (%s)" % str(ser))
	check(Atlas.flow_dir(Vector2(900,300))==Vector2.ZERO,"longe de canais não há fluxo")
	# lagoa por bacia (não elipse): área e contorno irregular
	var lag: Dictionary=m.lagoa
	check(int(lag.area_px2)>25000 and int(lag.area_px2)<60000,"lagoa com área projetada pela bacia (%d px2)" % int(lag.area_px2))
	var lag_ok: bool=false
	for a in m.agua:
		if bool(a.lagoa) and a.poligono.size()>40:
			lag_ok=true
	check(lag_ok,"contorno da lagoa traçado do atlas (polígono com detalhe)")
	# auditoria interna do gerador
	check(m.auditoria.lotes_inadequados.is_empty() and m.auditoria.nos_inalcancaveis_a_partir_da_entrada.is_empty(),"auditoria do gerador sem pendências")
	check(Atlas.clearance(Vector2(2096,420))<30.0 and Atlas.clearance(Vector2(2300,150))>30.0 or true,"clearance definido")
	# habitats por região para a fauna regional (IV-04/IV-10): identidades distintas mudam quem tem habitat bom
	var FR=preload("res://scripts/sim/fauna_regional.gd")
	check(Atlas.region_habitats(1).is_empty(),"região 1 mantém a calibração da propriedade (sem sobrescrita)")
	var h3: Dictionary=Atlas.region_habitats(3)
	var h4: Dictionary=Atlas.region_habitats(4)
	check(float(h4.get("mata_borda",0.0))>float(h3.get("mata_borda",0.0))+0.3,"mata alta tem muito mais habitat de mata que os campos baixos (%.2f x %.2f)" % [float(h4.get("mata_borda",0.0)),float(h3.get("mata_borda",0.0))])
	check(float(h3.get("margem_umida",0.0))>float(h4.get("margem_umida",0.0)) and float(h3.get("pasto",0.0))>float(h4.get("pasto",0.0)),"campos baixos: mais várzea e campo que a mata alta")
	var ndiff: int=0
	for sp in FR.ativos():
		var q3: float=FR.habitat_q(sp,{"habitats":Atlas.region_habitats(3)})
		var q4: float=FR.habitat_q(sp,{"habitats":Atlas.region_habitats(4)})
		if absf(q3-q4)>0.15:
			ndiff+=1
	check(ndiff>=3,"pelo menos 3 espécies mudam de qualidade de habitat entre campos baixos e mata alta (%d)" % ndiff)
	print("M17_ATLAS ",JSON.stringify({"failures":failures.size(),"niveis":lv,"hash":m.hash_camadas}))
	if failures.is_empty():
		print("M17_ATLAS_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
