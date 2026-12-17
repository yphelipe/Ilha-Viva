"""Contratos do comparativo M09, sem adb nem dispositivo."""
import unittest

from perf_android_m09 import abertura, apresentar, janelas, marcha, resumo, verificar_slot


class PerfilAndroid(unittest.TestCase):
    def test_abertura(self):
        log = ("1789010211.111   238   239 I IVPERF  : INICIO\n"
               "1789010213.800  8923  8923 I godot   : ILHA_VIVA_BOOT_READY|titulo\n"
               "1789010214.136  8923  8923 I godot   : ILHA_VIVA_BOOT_FRAME\n"
               "1789010273.000  8923  8923 I godot   : ILHA_VIVA_ANDROID_120")
        self.assertEqual(abertura(log), 3025.0)
        with self.assertRaises(RuntimeError):
            abertura(log.replace("titulo", "criacao"))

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
