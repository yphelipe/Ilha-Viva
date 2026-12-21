"""Contratos da prova M10. Sem ADB, dispositivo ou partida do usuário."""
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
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
    @patch("animais_android_m10.time.sleep")
    @patch("animais_android_m10.preparar")
    @patch("animais_android_m10.adb")
    def test_foco_so_recupera_launcher_ativo_uma_vez(self, adb, preparar, esperar):
        alerta = b"mCurrentFocus=Window{52f7b1a u0 Application Not Responding: com.google.android.apps.nexuslauncher}"
        jogo = ("mCurrentFocus=Window{fe u0 " + m.PKG + "/.Game}").encode()
        adb.side_effect = [alerta, alerta, jogo]
        with TemporaryDirectory() as d:
            m.foco(Path(d), "catalogo")
            preparar.assert_called_once_with(Path(d) / "launcher_catalogo", apenas_launcher=True)
            preparar.reset_mock()
            for outro in (alerta.replace(b"com.google.android.apps.nexuslauncher", m.PKG.encode()),
                          alerta.replace(b"mCurrentFocus", b"mFocusedApp"), alerta[:-1]+b".outro}"):
                adb.side_effect = [outro] * 15
                with self.assertRaisesRegex(RuntimeError, "sem foco"):
                    m.foco(Path(d), "compras")
            preparar.assert_not_called()

    @patch("percurso_android_mm35.time.sleep")
    @patch("percurso_android_mm35.adb")
    def test_aguardar_somente_se_launcher_continua_no_foco(self, adb, esperar):
        alerta = b"mCurrentFocus=Window{aa u0 Application Not Responding: com.google.android.apps.nexuslauncher}"
        xml = b'<node resource-id="android:id/aerr_wait" bounds="[14,30][22,40]"/>'
        with TemporaryDirectory() as d:
            adb.side_effect = [alerta, b"", xml, b"mCurrentFocus=Window{SystemUI}"]
            m.preparar(Path(d), apenas_launcher=True)
            self.assertFalse(any("tap" in c.args for c in adb.call_args_list))
            adb.side_effect = [alerta, b"", xml, alerta, b""]
            m.preparar(Path(d), apenas_launcher=True)
            self.assertEqual([c for c in adb.call_args_list if "tap" in c.args],
                             [call("shell", "input", "tap", 18, 35)])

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

    @patch("animais_android_m10.foto")
    @patch("animais_android_m10.aguardar", return_value="ILHA_VIVA_ANIMAL fechar 30 20")
    @patch("animais_android_m10.time.sleep")
    @patch("animais_android_m10.adb")
    def test_abrir_catalogo(self, adb, esperar, ler_log, foto):
        adb.side_effect = [b"mCurrentFocus=Window{SystemUI}",
                           f"mCurrentFocus=Window{{xx {m.PKG}/.Main}}".encode(), b"", b""]
        with TemporaryDirectory() as d:
            pontos, _ = m.painel(Path(d), "catalogo", m.A, "fechar")
        self.assertEqual(pontos, {"fechar": (30, 20)})
        self.assertEqual(adb.call_args_list, [call("shell", "dumpsys", "window")] * 2
                         + [call("logcat", "-c"), call("shell", "input", "swipe", *m.A, *m.A, 120)])

    @patch("animais_android_m10.time.sleep")
    @patch("animais_android_m10.adb", return_value=b"mCurrentFocus=Window{SystemUI}")
    def test_sem_foco_nao_tocar(self, adb, esperar):
        with TemporaryDirectory() as d, self.assertRaisesRegex(RuntimeError, "sem foco em compras"):
            m.painel(Path(d), "compras", m.A, "fechar")
        self.assertEqual(adb.call_args_list, [call("shell", "dumpsys", "window")] * 15)

    @patch("animais_android_m10.aguardar", side_effect=RuntimeError("sem marco"))
    @patch("animais_android_m10.tocar")
    def test_recibo_precisa_pagar_e_desenhar(self, tocar, aguardar):
        with self.assertRaisesRegex(RuntimeError, "sem marco"):
            m.painel(None, "recibo_zebu", (200, 300), "voltar_animal", "zebu")
        tocar.assert_called_once_with((200, 300), duplo=True)
        aguardar.assert_called_once_with(None, "recibo_zebu", "ILHA_VIVA_ANIMAL voltar_animal ",
                                         "ILHA_VIVA_ANIMAL_PAGO zebu", "ILHA_VIVA_CELEIRO " + m.CELEIRO)

    def test_pasto_em_movimento(self):
        with TemporaryDirectory() as d:
            pasta = Path(d)
            for nome, _, _ in m.VISITA:
                (pasta / f"{nome}.log").touch()
            (pasta / "fim.log").touch()
            with self.assertRaises(RuntimeError):
                m.texturas_visiveis(pasta)
            # A primeira aparição pode anteceder o toque final.
            (pasta / "porteira.log").write_text("ILHA_VIVA_ZEBU andar " + m.ZEBU[0])
            self.assertEqual(m.texturas_visiveis(pasta), [("andar", m.ZEBU[0])])
            (pasta / "fim.log").write_text("ILHA_VIVA_ZEBU repouso res://art/antiga.png")
            with self.assertRaises(RuntimeError):
                m.texturas_visiveis(pasta)

    @patch("animais_android_m10.foto")
    @patch("animais_android_m10.aguardar")
    @patch("animais_android_m10.time.sleep")
    @patch("animais_android_m10.tocar")
    def test_porta(self, tocar, esperar, ler_log, foto):
        entrada = [passo for passo in m.VOLTA if passo[0] == "entrar_celeiro"]
        for nome in m.MODOS:
            m.percurso(Path(nome), entrada)
        self.assertEqual(tocar.call_args_list, [call((264, 148)), call((310, 148))])
        self.assertEqual(ler_log.call_args_list, [
            call(Path(nome), "entrar_celeiro", "ILHA_VIVA_CENA celeiro (7, 8)") for nome in m.MODOS])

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
