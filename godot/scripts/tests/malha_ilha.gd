extends RefCounted
## Prova isolada da malha 7faef1dc. O delta inverso restaura apenas os
## trechos modificados. Nunca abrir um save real nem alterar o layout ativo.
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const ANTES := "51ceda560d1600cfc94385cd8c1e306d3544b48a26eadfda2aaf214a162b2bd7"
const DEPOIS := "0046ca88089147ad9d18e8f066c18fda5a8bac7f30241731ab000561c64023a1"

static func reverter(s:Object) -> void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://scripts/tests/base_7faef1dc.json"))
	var l:Object=s.lay
	assert(l.salas.erase("farol"))
	for campo in ["rows","agua","zonas"]:
		var linhas:Array=l.rows if campo=="rows" else l.mundo[campo]
		for t in d[campo]:
			var y:=int(t[0])
			var x:=int(t[1])
			var linha:String=linhas[y]
			assert(linha.substr(x,len(t[2]))==t[2], str([campo,y,x]))
			linhas[y]=linha.left(x)+t[3]+linha.substr(x+len(t[2]))
	l._rows_base=l.rows.duplicate()
	for t in d.objetos:
		var i:=int(t[0])
		for id in t[1]:
			assert(l.objects[i].id==id,str([i,id,l.objects[i].id]))
			l.objects.remove_at(i)
		for j in t[2].size():
			l.objects.insert(i+j,t[2][j])
	l._indexar()

static func _mascara(l:Object, mapa:Dictionary) -> String:
	var linhas:=""
	for y in l.h:
		for x in l.w:
			linhas+="1" if mapa.has(Vector2i(x,y)) else "0"
	return linhas.sha256_text()

static func conferir(s:Object, distancias:Dictionary) -> void:
	# Mesmas condições de carreira e de abertura, em uma cópia independente.
	var atual:Object=s.lay
	var anterior:Object=Layout.carregar()
	anterior.cond_fn=atual.cond_fn
	s.lay=anterior
	reverter(s)
	var base:=Guia.new()
	base.marcar(s,Vector2i(7,9))
	s.lay=atual
	assert(base.distancias.size()==5434 and _mascara(anterior,base.distancias)==ANTES)
	var perdidas:=0
	var ganhas:=0
	for c in base.distancias:
		if distancias.has(c): continue
		assert(atual.bloqueada(c) or atual.gatilho(c).get("tipo","")=="sala:farol",str(c))
		perdidas+=1
	for c in distancias:
		if base.distancias.has(c): continue
		assert(anterior.bloqueada(c),str(c))
		ganhas+=1
	assert(perdidas==100 and ganhas==56, str([perdidas,ganhas]))
	assert(distancias.size()==5390 and _mascara(atual,distancias)==DEPOIS)
	print("MALHA_ILHA 5434 - ",perdidas," + ",ganhas," = ",distancias.size())
