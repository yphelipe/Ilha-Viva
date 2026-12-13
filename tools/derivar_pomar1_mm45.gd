extends "revisao_mm44.gd"
## Na raiz, depois do import, executar com Godot 4.6.3:
## godot --headless --path godot -s "$PWD/tools/derivar_pomar1_mm45.gd"
## Por padrão verifica. Para reconstruir os dois PNGs, passar -- --gravar.
## Nenhum arquivo de origem é salvo no pacote.
const FONTES := {
	"candidatos/mm43/copa_citrus_mm43":"7cd542dd15ab4a3b8633fdb9e0b03b841e15ef07f3e8e20c6b2aab137232a6e5",
	"sprites/arvore_fruta_f1":"2d468f1eb8187a52c84f059a51ec86087b2f11d9ff4789a7be8fb4d1cdce009c",
	"sprites/arvore_fruta_f2":"93398d84ce7ecf50f98260003a9fb63497a1c8661ea5a0801275344fe66ec5da"
}

func rodar():
	var raiz:=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	OS.set_environment("MM43_RAIZ",raiz)
	var man:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	for id in FONTES:
		assert(man[id].sha256==FONTES[id] and FileAccess.get_sha256(raiz.path_join(man[id].file))==FONTES[id])
	etapa="revisao"
	w=W.new()
	var sp:=Sprite2D.new()
	w.add_child(sp)
	var pm:={"id":"pomar1","sp":sp}
	w._pomares.append(pm)
	laranjeira()
	assert(sp.position==Vector2(420,-55) and sp.get_meta("eixo_tronco")==20.0)
	for estado in ["f1","f2"]:
		var id:="sprites/pomar1_mm45_"+String(estado)
		var caminho:="res://art/"+id+".png"
		var imagem:Image=pm[estado].get_image()
		assert(imagem.get_size()==Vector2i(46,55))
		if OS.get_cmdline_user_args().has("--gravar"):
			assert(imagem.save_png(caminho)==OK)
		else:
			assert(man[id].status=="autorizado_teste" and man[id].sha256==FileAccess.get_sha256(caminho))
			var publicado:=Image.new()
			assert(publicado.load_png_from_buffer(FileAccess.get_file_as_bytes(caminho))==OK)
			assert(imagem.get_data()==publicado.get_data())
	w.free()
	print("DERIVADOS_POMAR1_OK")
	quit()
