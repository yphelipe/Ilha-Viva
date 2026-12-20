extends SceneTree
## Três rotinas com o mesmo caixa de abertura e sem a dotação de pares
## do laboratório MM23. O relógio de viagem é estimado. A venda é por remessa.
class Caderno extends "res://scripts/tests/politica_mm23.gd":
	func _aves() -> void:
		if estrategia=="aves":super._aves()

func _initialize():
	call_deferred("rodar")

func rodar():
	for modo in ["vida_livre","historia"]:
		for chave in [2301,2302]:
			for nome in ["lavoura","pesca","aves"]:
				var lab:=Caderno.new("coleta","classico",chave)
				lab.estrategia=nome
				var s=lab.F.nova_carreira_configurada(lab.P.criar(modo,"classico",true))
				assert(s.gold==lab.origem and s.gold==250 and not s.galinhas)
				lab.s=s
				lab.alcancaveis.clear()
				lab._mapear()
				var primeira:=0
				var chuva:=0
				var feira:=0
				for dia in range(1,113):
					chuva+=int(s.clima=="chuva")
					feira+=int(not s.feira_evento().is_empty())
					lab.dia()
					assert(lab.erro=="" and s.day==dia+1,lab.erro)
					if not primeira and s.gold>=600:
						primeira=s.day
						# O ramo de compra não retira capital das próximas estações.
						var copia=lab.F.new()
						assert(copia.de_dict(s.para_dict().duplicate(true))=="")
						var previa:Dictionary=copia.previa_reforma("ampliacao")
						assert(previa.ok and previa.preco==600 and copia.pagar_reforma(previa,"geral",copia.salvar.bind("user://obra.json")).ok)
						assert(copia.gold==s.gold-600 and copia.entregas.ampliacao==1)
						copia.dormir(false)
						assert(copia.vagas_galinheiro==s.vagas_galinheiro+2)
					if dia%28==0:
						var saldo:int=s.gold
						assert(s.salvar("user://anual.json") and s.carregar("user://anual.json")=="" and s.gold==saldo)
						print("M16_SALDO ",modo,",",chave,",",nome,",",dia,",",primeira,",",saldo,",",chuva,",",feira)
				assert(primeira>0 and chuva>0 and feira>0)
				if nome=="aves":assert(lab.primeira_ave>0 and lab.producao.ovo>0)
				if nome=="lavoura":assert(lab.safras>0 and not s.galinhas)
				if nome=="pesca":assert(lab.safras==0 and not s.galinhas and not lab.producao.is_empty())
	print("M16_CAPITAL_OK")
	quit()
