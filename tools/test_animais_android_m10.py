"""Contratos da prova M10. Sem ADB, dispositivo ou partida do usuário."""
import unittest
from unittest.mock import call, patch

import animais_android_m10 as m


def inicio():
    return dict(loc="mercearia", pos=[120, 138.5], dia=71, minuto=488.75, ferramenta=3,
                carreira=dict(modo="historia", dificuldade="classico"), ouro=1652,
                galinhas=0, aves=[], pintos=[], chocando=[], vagas=6, entregas={}, remessa={},
                obras=dict(celeiro=dict(estado="pronta", lote="sul_a")), inv=dict(nabo=3),
                progresso=dict(stats=dict(comprou=9, entrega=1)))


def pago():
    return dict(inicio(), ouro=252, entregas=dict(galinha=1, zebu=1),
                progresso=dict(stats=dict(comprou=11, entrega=1,
                                          comprou_galinha=1, comprou_zebu=1,
                                          gasto_animal=1400)))


def chegada():
    s = pago()
    s["progresso"]["stats"]["entrega"] += 1
    return dict(s, loc="casa", dia=72, entregas={}, galinhas=1,
                aves=[dict(id=0, dias=0)], gado=[dict(id=0, alim=72)])


class AnimaisAndroid(unittest.TestCase):
    def test_carreira(self):
        m.verificar_origem(inicio(), "feminino")
        with self.assertRaises(RuntimeError):
            m.verificar_origem(inicio(), "masculino")
        for troca in (dict(loc="fazenda"), dict(pos=[122, 138]), dict(ouro=2000),
                      dict(entregas=dict(galinha=1)), dict(gado=[{}]), dict(chocando=[1])):
            with self.assertRaises(RuntimeError):
                m.verificar_origem(dict(inicio(), **troca), "feminino")

    def test_cancelamento(self):
        for troca in (dict(ouro=1352), dict(entregas=dict(zebu=1)), dict(inv={})):
            with self.assertRaises(RuntimeError):
                m.verificar(inicio(), dict(inicio(), **troca), (), False, "mercearia")

    def test_reserva(self):
        m.verificar(inicio(), pago(), ["galinha", "zebu"], False, "mercearia")
        for troca in (dict(ouro=-48), dict(entregas=dict(galinha=2, zebu=1)),
                      dict(aves=[dict(id=0)]), dict(progresso=inicio()["progresso"])):
            with self.assertRaises(RuntimeError):
                m.verificar(inicio(), dict(pago(), **troca), ["galinha", "zebu"], False, "mercearia")

    def test_amanhecer(self):
        m.verificar(inicio(), chegada(), ["galinha", "zebu"], True, "casa")
        for troca in (dict(gado=[]), dict(galinhas=2), dict(gado=[{}, {}]),
                      dict(entregas=dict(zebu=1)), dict(dia=73), dict(ouro=200),
                      dict(aves=[dict(id=0, dias=7)]), dict(gado=[dict(id=0, alim=71)]),
                      dict(obras=dict(celeiro=dict(estado="andamento")))):
            with self.assertRaises(RuntimeError):
                m.verificar(inicio(), dict(chegada(), **troca), ["galinha", "zebu"], True, "casa")

    def test_recibo(self):
        alvo = "I godot : ILHA_VIVA_ANIMAL voltar_animal 425 332\n"
        pagamento = "I godot : ILHA_VIVA_ANIMAL_PAGO galinha\n"
        self.assertEqual(m.botoes(alvo + pagamento, "galinha"), {"voltar_animal": (425, 332)})
        for log in (alvo, alvo * 2 + pagamento, alvo + pagamento * 2, pagamento.replace("galinha", "zebu"),
                    alvo.replace("332", "541") + pagamento):
            with self.assertRaises(RuntimeError):
                m.botoes(log, "galinha")
        with self.assertRaises(RuntimeError):
            m.botoes(pagamento)

    @patch("animais_android_m10.adb")
    def test_duplo(self, adb):
        m.tocar((345, 230), duplo=True)
        self.assertEqual(adb.call_args_list, [call("logcat", "-c"),
                         call("shell", "input tap 345 230 && input tap 345 230")])

    @patch("animais_android_m10.painel")
    def test_ficha_sem_saldo(self, painel):
        painel.side_effect = [({"item_galinha": (700, 150)}, None),
                              ({"cancelar_animal": (300, 125)}, None)]
        pontos, _ = m.ficha(None, {"seguinte": (600, 352)}, "sem_saldo", "galinha", False)
        self.assertIn("cancelar_animal", pontos)
        painel.side_effect = [({"cancelar_animal": (300, 125), "confirmar_animal": (600, 310)}, None)]
        with self.assertRaises(RuntimeError):
            m.ficha(None, {"item_galinha": (700, 150)}, "sem_saldo", "galinha", False)

    @patch("animais_android_m10.adb")
    def test_nao_tocar_dispositivo_real(self, adb):
        with patch.dict("os.environ", GITHUB_ACTIONS="false"), self.assertRaises(RuntimeError):
            m.executar(None, None, None)
        adb.assert_not_called()
        with patch.dict("os.environ", GITHUB_ACTIONS="true"):
            adb.return_value = b"0"
            with self.assertRaises(RuntimeError):
                m.executar(None, None, None)
        adb.assert_called_once_with("shell", "getprop", "ro.kernel.qemu")


if __name__ == "__main__":
    unittest.main()
