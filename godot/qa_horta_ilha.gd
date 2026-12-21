extends SceneTree
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
func _initialize():
	var man = JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	var vistos := {}
	var ciclos := 0
	for tipo in Defs.CROPS:
		var dias: int = Defs.CROPS[tipo].dias
		var fases := {}
		for dia in range(dias+2):
			var fase := Defs.estagio_visual(dia,dias)
			assert((fase==3)==(dia>=dias))
			assert((fase==0)==(dia==0))
			var key := Defs.arte_estagio(tipo,fase)
			var tx := Art.tex(key)
			assert(tx!=null and tx==Art.tex(key))
			var hash_png := FileAccess.get_sha256("res://art/"+key+".png")
			assert(hash_png==man[key].sha256)
			assert(tx.get_image().detect_alpha()==Image.ALPHA_BIT)
			var rect := tx.get_image().get_used_rect()
			assert(rect.size.x>1 and rect.size.y>1)
			assert(abs(rect.get_center().x-tx.get_width()/2.0)<=2.0)
			vistos[hash_png]=true
			fases[fase]=true
			ciclos+=1
		assert(fases.size()==4)
	assert(vistos.size()==24 and Art.faltando.is_empty())
	print("HORTA_OK artes=",vistos.size()," idades=",ciclos)
	quit()
