"""Contratos das bases no mesmo comparativo, sem adb nem dispositivo."""
import json
import os
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import call, patch

from perf_android_m09 import (BASE, FAZENDA, ORDEM, PKG, SHA_BASE, VERSOES, aguardar, apresentar, avisos_etapas,
                              carregar_partida, comparar_pacotes, continuar, etapas_abertura, etapas_internas,
                              janelas, marcha, pacotes as ler_pacotes, relatar, resumo, triplas, verificar_slot)


class PerfilAndroid(unittest.TestCase):
    def test_referencia_validada(self):
        cmd = [sys.executable, "-B", str(Path(__file__).with_name("perf_android_m09.py")), "--run-base"]
        env = os.environ.copy()
        env.pop("ILHA_PERFIL_BASE", None)
        self.assertEqual(subprocess.check_output(cmd, env=env).strip(), b"50095290446")
        env["ILHA_PERFIL_BASE"] = "f97adef9"
        self.assertEqual(subprocess.check_output(cmd, env=env).strip(), b"50170598778")
        env["ILHA_PERFIL_BASE"] = "fb2e80cb"
        self.assertEqual(subprocess.check_output(cmd, env=env).strip(), b"50190394371")
        env["ILHA_PERFIL_BASE"] = "outra"
        self.assertNotEqual(subprocess.run(cmd, capture_output=True, env=env).returncode, 0)

    def test_artefato_fixo_so_na_revisao_da_ilha(self):
        cmd = [sys.executable, "-B", str(Path(__file__).with_name("perf_android_m09.py")), "--artefato-base"]
        for base, esperado in [("cb813b7e", b"17311337875"), ("e15759b7", b""), ("f97adef9", b""), ("fb2e80cb", b"17179757963"), ("4c884d5e", b"17222432782"), ("e3c3b842", b"17255955075")]:
            with self.subTest(base=base):
                env = dict(os.environ, ILHA_PERFIL_BASE=base)
                self.assertEqual(subprocess.check_output(cmd, env=env).strip(), esperado)
        if BASE == "4c884d5e":
            self.assertEqual(SHA_BASE, "d94a5e8a7f4eeec4e470efcf401d5ded6288aeb12864878df988e69e11b3d40b")
        if BASE == "fb2e80cb":
            self.assertEqual(SHA_BASE, "74f18b830ec9bff94ea67e462691d14415de92e2f55d96ffd38c5a6dc06f98ca")

    def test_recusa_outro_apk_mesmo_com_nome_correto(self):
        with patch.object(Path, "read_bytes", return_value=b"apk incorreto"), \
                patch.object(Path, "read_text", return_value=SHA_BASE):
            with self.assertRaisesRegex(RuntimeError, "APK fora da comparação"):
                ler_pacotes()

    @patch("perf_android_m09.SLOT")
    @patch("perf_android_m09.medir_apk")
    @patch("perf_android_m09.pacotes")
    @patch("builtins.print")
    def test_pacotes(self, log, pacotes, medir_apk, slot):
        pacotes.return_value = ({v: v for v in VERSOES}, {BASE: SHA_BASE, "atual": "abc"})
        slot.read_bytes.return_value = b"save isolado"
        esperado = {"cb813b7e": 41_948_898, "e15759b7": 41_794_049, "f97adef9": 41_882_676, "fb2e80cb": 41_911_676, "4c884d5e": 41_932_343, "e3c3b842": 41_944_802}[BASE]
        base = dict(bytes=esperado, abis=["arm64-v8a"], destinos_layout=50,
                    permissao_internet=False, indevidos=[], midia_sha256=dict(arte="a", audio="b"))
        medir_apk.side_effect = [base, dict(base, bytes=esperado - 127)]
        comparar_pacotes()
        self.assertIn("-0.000127 MB", log.call_args_list[0].args[0])
        self.assertIn(SHA_BASE, log.call_args_list[1].args[0])
        medir_apk.side_effect = [dict(base, bytes=41_789_627), base]
        with self.assertRaises(RuntimeError):
            comparar_pacotes()
        for troca in (dict(abis=["x86"]), dict(destinos_layout=49), dict(permissao_internet=True),
                      dict(indevidos=["teste"]), dict(midia_sha256=dict(arte="a", audio="x"))):
            medir_apk.side_effect = [base, dict(base, **troca)]
            with self.assertRaises(RuntimeError):
                comparar_pacotes()

    @patch("perf_android_m09.time.sleep")
    def test_reler_log_sem_reenviar_gesto(self, dormir):
        comando = ("logcat", "-d", "-v", "epoch")
        parcial = subprocess.CalledProcessError(255, comando, output=b"ILHA_VIVA_OK parcial")
        with TemporaryDirectory() as pasta:
            d = Path(pasta)
            with patch("perf_android_m09.adb", side_effect=[parcial, b"ILHA_VIVA_OK final"]) as ler:
                self.assertEqual(aguardar(d, "passo", "ILHA_VIVA_OK"), "ILHA_VIVA_OK final")
                self.assertEqual(ler.call_args_list, [call(*comando)] * 2)
                self.assertIn("passo logcat 255", (d / "releituras.txt").read_text())
            for codigo, limite, prazo in [(255, 3, 75), (1, 1, 75), (255, 1, 0)]:
                with patch("perf_android_m09.adb", side_effect=subprocess.CalledProcessError(codigo, comando)) as ler:
                    with self.assertRaises(subprocess.CalledProcessError):
                        aguardar(d, "bloqueio", "ILHA_VIVA_OK", prazo=prazo)
                    self.assertEqual(ler.call_args_list, [call(*comando)] * limite)
            with patch("perf_android_m09.adb", side_effect=[parcial, b"godot SCRIPT ERROR: falha\nILHA_VIVA_OK"]):
                with self.assertRaises(RuntimeError):
                    aguardar(d, "erro", "ILHA_VIVA_OK")

    def test_abertura(self):
        log = ("1789010211.111   238   239 I IVPERF  : INICIO\n"
               "1789010213.800  8923  8923 I godot   : ILHA_VIVA_BOOT_READY|titulo\n"
               "1789010214.136  8923  8923 I godot   : ILHA_VIVA_BOOT_FRAME\n"
               "1789010273.000  8923  8923 I godot   : ILHA_VIVA_ANDROID_120")
        self.assertEqual(etapas_abertura(log), dict(total=3025, ate_ready=2689, ate_frame=336))
        for incorreto in (log.replace("titulo", "criacao"), log + log,
                          log.replace("213.800", "215.800"), log.replace("211.111", "214.111")):
            with self.assertRaises(RuntimeError):
                etapas_abertura(incorreto)

    def test_carregamento(self):
        log = f"1789010274.111 I IVPERF  : CONTINUAR\n1789010276.419 I godot : {FAZENDA}"
        self.assertEqual(carregar_partida(log), 2308)
        with self.assertRaises(RuntimeError):
            carregar_partida(log.replace("10, 11", "11, 11"))
        with self.assertRaises(RuntimeError):
            carregar_partida(log.replace("274.111", "279.111"))

    @patch("perf_android_m09.time.sleep")
    @patch("perf_android_m09.preparar")
    @patch("perf_android_m09.foto")
    @patch("perf_android_m09.aguardar")
    @patch("perf_android_m09.adb")
    def test_continuar_exige_foco_e_um_toque(self, adb, aguardar, foto, preparar, dormir):
        com_foco = f"mCurrentFocus=Window{{c11 u0 {PKG}/com.godot.game.GodotApp}}".encode()
        sem_foco = f"mCurrentFocus=Window{{a33 u0 android/Alerta}}\nmFocusedApp={PKG}/A".encode()
        toque = call("shell", "log -t IVPERF CONTINUAR; input tap 585 232")
        with TemporaryDirectory() as pasta:
            p = Path(pasta)
            adb.side_effect = [sem_foco, com_foco, b"", b""]
            aguardar.return_value = f"1.100 IVPERF CONTINUAR\n1.587 {FAZENDA}"
            self.assertEqual(continuar(p), 487)
            preparar.assert_called_once_with(p)
            foto.assert_called_once_with(p, "titulo")
            dormir.assert_called_once()
            self.assertEqual(adb.call_args_list[-2:], [call("logcat", "-c"), toque])
            self.assertEqual(adb.call_args_list.count(toque), 1)
            self.assertIn(PKG, (p / "foco.txt").read_text())
            adb.reset_mock()
            adb.side_effect = [sem_foco] * 10
            with self.assertRaisesRegex(RuntimeError, "sem foco"):
                continuar(p)
            self.assertNotIn(toque, adb.call_args_list)
            adb.reset_mock()
            adb.side_effect = [com_foco, b"", b""]
            aguardar.side_effect = RuntimeError("sem fazenda")
            with self.assertRaisesRegex(RuntimeError, "sem fazenda"):
                continuar(p)
            self.assertEqual(adb.call_args_list.count(toque), 1)

    def test_titulo_em_blocos_numerados(self):
        quadros = [[i, 402, 53999] for i in range(120)]
        inicio = "I godot : ILHA_VIVA_ETAPAS titulo "
        linhas = [inicio + f"{i}/120 " + json.dumps(quadros[i:i+12]) + "\n"
                  for i in range(0, 120, 12)]
        fim = "I godot : ILHA_VIVA_ANDROID_120 p50_ms=30 p95_ms=60 draws=6"
        inteiro = "".join(linhas)
        self.assertEqual(triplas(inteiro + fim, "titulo"), quadros)
        for erro in (inteiro.replace(linhas[4], ""), inteiro + linhas[-1],
                     inteiro.replace("24/120", "24/121"), inteiro.replace("0/120", "3/120"),
                     inteiro.replace("48/120", "48/0"), inteiro.replace("402", "false", 1),
                     inteiro[:-10], linhas[1]+linhas[0]+"".join(linhas[2:])):
            self.assertEqual(triplas(erro + fim, "titulo"), [])
        self.assertEqual(triplas(inteiro, "titulo"), [])
        marcha_curta = "ILHA_VIVA_ETAPAS marcha 0/2 [[15,6,0],[22,4,5]]\nILHA_VIVA_MARCHA"
        self.assertEqual(triplas(marcha_curta, "marcha"), [[15, 6, 0], [22, 4, 5]])

    def test_etapas_opcionais(self):
        linha = "I godot : ILHA_VIVA_ETAPAS titulo [[15,250,6207],[20,300,6400]]\n"
        fim = "I godot : ILHA_VIVA_ANDROID_120 p50_ms=8 p95_ms=9 draws=220\n"
        self.assertEqual(triplas(linha + fim, "titulo"), [[15, 250, 6207], [20, 300, 6400]])
        self.assertEqual(triplas(linha.replace("titulo", "marcha") + "ILHA_VIVA_MARCHA", "marcha"),
                         [[15, 250, 6207], [20, 300, 6400]])
        for log in [fim, fim + linha, linha * 2 + fim, linha[:-4], linha.replace("titulo", "marcha"),
                    linha.replace("15", "-5"), linha.replace("15", "true"), linha.replace("15,", "")]:
            self.assertEqual(triplas(log, "titulo"), [])

    def test_quadro_por_quadro(self):
        # Um quadro lento em cada janela curta e muitos rápidos na janela
        # comprida. A mediana das medianas esconderia a frequência real.
        rodadas = [dict(versao=BASE, etapas_us=dict(titulo=[[[9999, 0, 0]]], marcha=[]))]
        for n in [18, 1, 1]:
            quadro = [15, 250, 6207] if n == 18 else [20, 300, 6400]
            rodadas.append(dict(versao="atual", etapas_us=dict(titulo=[[quadro] * n],
                                                              marcha=[[quadro] for _ in range(6)])))
        dados = etapas_internas(rodadas)
        self.assertEqual(dados["titulo"]["fases"]["controlador"],
                         dict(n=20, p50_ms=0.015, p95_ms=0.02))
        self.assertEqual(dados["titulo"]["fases"]["preparo"]["p95_ms"], 0.3)
        self.assertEqual(dados["marcha"]["fases"]["desenho"]["p50_ms"], 6.4)
        self.assertEqual(dados["marcha"]["janelas"], 18)
        self.assertEqual(sum("OK" in linha for linha in avisos_etapas(dados)), 2)
        rodadas[2]["etapas_us"]["marcha"][0] = []
        parcial = list(avisos_etapas(etapas_internas(rodadas)))
        self.assertIn("LACUNA", parcial[1])
        self.assertIn("17/18", parcial[1])
        vazio = list(avisos_etapas(etapas_internas(rodadas[:1])))
        self.assertTrue(all("LACUNA" in linha and "quadros=0" in linha for linha in vazio))
        base = etapas_internas(rodadas, BASE)
        self.assertEqual(base["titulo"]["fases"]["controlador"]["p50_ms"], 9.999)
        self.assertTrue(all(linha.startswith(BASE) for linha in avisos_etapas(base, BASE)))

    @patch("perf_android_m09.registrar")
    def test_tres_pares(self, registrar):
        self.assertEqual(ORDEM, (BASE, "atual", "atual", BASE, BASE, "atual"))
        linhas = [dict(versao=v, abertura_ms=[dict(total=1050, ate_ready=1000, ate_frame=50)] * 2,
                       continuar_ms=400+i, titulo=dict(n=120, p50_ms=1+i, p95_ms=90+i, draws=220),
                       marcha=[dict(n=17, p50_ms=10+i, p95_ms=20+i, draws=250)] * 6,
                       superficie_parado_ms=[]) for i, v in enumerate(ORDEM)]
        for v, meio in zip(VERSOES, [3, 2]):
            dados = relatar(v, linhas)
            self.assertEqual(dados["abertura_ms"]["total"]["n"], 6)
            self.assertEqual(dados["continuar_ms"]["p50_ms"], 400+meio)
            self.assertEqual(dados["titulo"]["n"], 360)
            self.assertEqual(dados["titulo"]["p95_ms"], 90+meio)
            self.assertEqual(dados["marcha"]["trechos"], 18)
            self.assertEqual(dados["marcha"]["p50_ms"], 10+meio)
        self.assertEqual(registrar.call_count, 4)
        with self.assertRaises(RuntimeError):
            relatar(BASE, linhas[1:])
        linhas[-1]["marcha"].pop()
        with self.assertRaises(RuntimeError):
            relatar("atual", linhas)

    def test_percurso(self):
        log = ("ILHA_VIVA_PARADA t=5550000 y=190.000 alvo=15,11\n"
               "ILHA_VIVA_MARCHA n=16 p50_ms=100.01 p95_ms=350.13 draws=402")
        self.assertEqual(marcha(log, 15)["n"], 16)
        for incorreto in (log.replace("190.", "191."), log.replace("15,11", "6,11"),
                          log.replace("15,11", "15,10"), log.replace("100.01", "441.22"),
                          log + log, log.splitlines()[0]):
            with self.assertRaises(RuntimeError):
                marcha(incorreto, 15)

    def test_p95_e_mediana_de_janelas(self):
        self.assertEqual(resumo(range(1, 21)), dict(n=20, p50_ms=10.5, p95_ms=19))
        medias = janelas([dict(n=14, p50_ms=45, p95_ms=90, draws=192),
                          dict(n=27, p50_ms=60, p95_ms=100, draws=190)])
        self.assertEqual(medias, dict(n=41, trechos=2, p50_ms=52.5, p95_ms=95, draws=191))

    def test_surfaceflinger(self):
        latencia = ("16666667\n0\t0\t0\n123 9223372036854775807 789\n"
                    "123 456 789\n123 456 780\n456 789 912\n")
        self.assertEqual(apresentar(latencia), [456, 789])
        self.assertEqual(apresentar("permission denied"), [])

    def test_slot_incompativel(self):
        slot = dict(loc="fazenda", pos=[168, 190], dia=1, ferramenta=3, avatar="masculino",
                    carreira=dict(modo="vida_livre"), agua=13, energia=79,
                    inv=dict(semente_nabo=9), solo=[[x, 12, 1, 1, "nabo", 0, 0] for x in (8, 9, 10)])
        verificar_slot(slot)
        slot["solo"][0][3] = 0
        with self.assertRaises(RuntimeError):
            verificar_slot(slot)


if __name__ == "__main__":
    unittest.main()
