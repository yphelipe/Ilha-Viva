extends "res://scripts/tests/enxada_solo_tests.gd"
## Uma lavoura montada para comparar a câmera em três horários/estados.
## O cultivo sem estoque preparado é testado em ciclo_m09 e pista_chuva_m09.
const ENCERRAR := preload("encerrar_m08.gd")
const PEDRA := Vector2i(10,12)
var antiga := OS.get_environment("M09_ANTES") == "1"

func conferir_centros() -> void:
	var s: Object = m.sim
	for nivel in 3:
		s.prog.melhorias.roca = nivel
		assert(s.lay.aplicar_expansoes(nivel) == 10 * nivel)
		m.world.redesenhar()
		await process_frame
		await RenderingServer.frame_post_draw
		var piso: Image = m.world._grama_tex.get_image()
		var total := 0
		for y in s.lay.h:
			for x in s.lay.w:
				var celula := Vector2i(x,y)
				if s.lay.terreno(celula) != "f":
					continue
				total += 1
				# Nenhuma língua de grama, nem mesmo na ampliação da lagoa.
				for i in range(6,10):
					for j in range(6,10):
						var c := piso.get_pixel(16*x+i,16*y+j)
						checar(c.r > c.g and c.g > c.b, "terra no centro %s"%celula)
		checar(total == 60 + nivel*10, "área ampliada")
		print("M09_CENTROS ", total)

func rodar() -> void:
	saida = OS.get_environment("M09_OUT")
	assert(not saida.is_empty() and DisplayServer.get_name() != "headless")
	assert(DirAccess.make_dir_recursive_absolute(saida) == OK)
	var s := F.new()
	s.clima_forcado = "sol"
	s.minute = 720
	s.tool_idx = 0
	m = Main.new()
	m.save_path = "user://margens_m09_%s.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	posicionar(PEDRA + Vector2i.UP)
	await foto("pedra")
	if not antiga:
		checar("pedra solta" in m.hud.rotulo_ctx.text and "4 energia" in m.hud.rotulo_ctx.text, "pedra removível e custo")
	var caminho := s.Passagens.ler(s)
	tocar(ponto(PEDRA))
	passar()
	caminho[0] &= ~16
	checar(s.soil.size() == 1 and s.soil[PEDRA].lavrado and s.Passagens.ler(s)==caminho, "só uma pedra saiu")
	await foto("retirada")
	# Três fileiras longas. Em cada uma, preparado, úmido, semeado,
	# semeado com água e broto. A quarta fileira mantém o corredor.
	for y in range(12,15):
		for x in range(6,16):
			var c := Vector2i(x,y)
			var faixa := (x-6)/2
			s.soil[c] = {"lavrado":true, "molhado":faixa in [1,3,4],
				"cultura":"nabo" if faixa>=2 else "", "idade":int(faixa==4)}
	s.tool_idx = 1
	m.world.redesenhar()
	for i in 20:
		m._process(1.0/60.0)
	await foto("faixas")
	s.clima = "chuva"
	s.clima_forcado = "chuva"
	for i in 20:
		m._process(1.0/60.0)
	await foto("contraste_chuva")
	# Mesma posição sobre a argila de outono, com uma cultura da estação.
	s.day = 68
	s.minute = 720
	s.clima = "sol"
	s.clima_forcado = "sol"
	for c in s.soil:
		if s.soil[c].cultura == "nabo":
			s.soil[c].cultura = "abobora"
			if s.soil[c].idade == 1:
				s.soil[c].idade = 3
	m.world.redesenhar()
	for i in 20:
		m._process(1.0/60.0)
	await foto("faixas_outono")
	var img := root.get_texture().get_image()
	var medias := []
	for x in [98,130,162,194]:
		var luz := 0.0
		for dx in 12:
			for dy in 12:
				luz += img.get_pixel(x+dx,156+dy).get_luminance()
		medias.append(luz/144.0)
	checar(medias[0] > 1.5 * medias[1], "sulco molhado distinto no outono")
	print("M09_OUTONO sulcos_e_sementes=",medias)
	if not antiga:
		checar(medias[2] > 1.35 * medias[3], "rega sob a semente legível no outono")
		await conferir_centros()
	await ENCERRAR.liberar(m)
	if falhas == 0:
		print("MARGENS_M09_OK")
	quit(int(falhas != 0))
