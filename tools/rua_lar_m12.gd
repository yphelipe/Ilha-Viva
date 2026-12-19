extends "lar_m12.gd"
## Segunda passagem pelas cinco compras, apontando trechos de rua na tela.
## Guia local serve apenas para escolher o próximo trecho. Sem mover por API.
func ate(destino:Vector2i):
	assert(s.loc=="fazenda" and s.tool_name()=="mao")
	var g:=Guia.new()
	g.marcar(s,destino)
	for trecho in 80:
		if s.celula()==destino: break
		var proximo:=s.celula()
		assert(g.distancias.has(proximo))
		for i in 4:
			if proximo==destino:break
			for r:Vector2i in Guia.RUMOS:
				if g.distancias.get(proximo+r,-1)==g.distancias[proximo]-1:
					proximo+=r
					break
		m.world.camera.force_update_scroll()
		await andar(proximo,"fazenda",proximo)
	assert(s.celula()==destino)
