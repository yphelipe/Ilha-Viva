extends "cafe_feira_mm49.gd"
func rodar():
	for modo in ["vida_livre","historia","legado"]:
		s=F.new() if modo=="legado" else F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.avatar="masculino" if modo=="historia" else "feminino"
		for i in range(112):
			var com_geleia:=i%2==0
			fechar(com_geleia)
			s.dormir(false)
			mirar(R.PEDIDO)
			assert(R.cafe_aberto(s))
			if com_geleia:
				s.energy-=25
				agir(R.PEDIDO,"frutos_geleia")
				assert(s.energy==s.energia_max()-7)
			else:
				s.inv.ovo=2
				var caixa:=s.gold
				var valor:=s.valor_item("ovo",2)+8
				agir(R.PEDIDO,"frutos_bilhete")
				agir(R.PEDIDO,"frutos_ovos")
				assert(s.gold==caixa+valor and s.inv.ovo==0)
			if i%14==13:
				reabrir()
			assert(not R.cafe_aberto(s))
			recusar(R.PEDIDO)
		print("SEQUENCIA_OK ",modo," dias=112")
	print("PERSISTENCIA_OK ",recargas)
	quit()
