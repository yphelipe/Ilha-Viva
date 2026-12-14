extends "rota_broa.gd"
## Usa as ações e todos os asserts da rota original com a arte apenas em memória.
var sala_nova=preload("padaria_exclusiva.gd").new()

func comparar(nome:String):
	if nome=="sala":
		assert(s.loc=="padaria")
		sala_nova.instalar(m,s)
	await super.comparar(nome)
	if s.loc=="padaria":
		var f=m.world.fornada
		var fase:int={"sala":0,"aceso":1,"pronto":2}[nome]
		assert(B.estado(s,B.FORNO)==fase and f.boca.texture==f.fases[fase])
		assert(f.boca.is_visible_in_tree())
		print("PADARIA_NOVA ",s.avatar," ",nome," ",fase," ",s.pos)
