"""Ensaios do verificador de Android. Nenhuma chamada ao adb ou a um aparelho."""
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase, main
from unittest.mock import patch

from PIL import Image

import solo_android_m09 as m


class Solo(TestCase):
    def setUp(self):
        self.base = dict(dia=1, loc="fazenda", solo=[], energia=100, agua=16, ouro=250,
                         carreira=dict(modo="historia", dificuldade="classico"),
                         inv=dict(semente_nabo=12, racao=0))
        self.final = dict(self.base, solo=[[8, 13, 1, 1, "nabo", 0, 0]], pos=[120, 217.99],
                          energia=93, agua=15, inv=dict(semente_nabo=11, racao=0),
                          progresso=dict(stats=dict(lavrar=1, plantar=1, regar=1)))

    def test_contrato(self):
        for avatar, modo in [("feminino", "historia"), ("masculino", "vida_livre")]:
            for d in [self.base, self.final]:
                d.update(avatar=avatar)
                d["carreira"]["modo"] = modo
            custo = m.conferir_canteiro(self.base, self.final, [8, 13], avatar)
            self.assertEqual(custo, dict(energia=7, agua=1, ouro=0, semente_nabo=1))

    def test_nao_aceita_erro_ou_debito_duplo(self):
        for alteracao in [dict(agua=14), dict(energia=92), dict(ouro=249),
                          dict(inv=dict(semente_nabo=10, racao=0)),
                          dict(progresso=dict(stats=dict(lavrar=2, plantar=1, regar=1))),
                          dict(solo=[[7, 14, 1, 1, "nabo", 0, 0]]),
                          dict(solo=[[8, 13, 1, 0, "nabo", 0, 0]]),
                          dict(solo=self.final["solo"] + [[7, 14, 1, 0, "", 0, 0]])]:
            with self.subTest(alteracao=alteracao), self.assertRaises(RuntimeError):
                m.conferir_canteiro(self.base, self.final | alteracao, [8, 13], "feminino")

    def test_celula_frontal_ou_lateral(self):
        for linha in range(12, 18):
            alvo = m.alvo_do_toque([7, linha])
            self.assertEqual(alvo, [8, linha-1] if linha>12 else [7, 12])
            for pe in [16*(linha-1)+1.01, 16*linha, 16*linha+.99]:
                x,y = m.centro(alvo, pe)
                self.assertEqual([x//32, (y-270+2*round(pe))//32], alvo)
        with self.assertRaises(RuntimeError):
            m.alvo_do_toque([7, 11])

    def test_alterar_apenas_hud_nao_basta(self):
        with TemporaryDirectory() as pasta:
            for i, nome in enumerate(["roca","lavrar","plantar","regar"]):
                img = Image.new("RGB", (1170,540))
                img.putpixel((100,30), (40*i,0,0))
                img.save(Path(pasta) / (nome + ".png"))
            with self.assertRaisesRegex(RuntimeError,"lavrar"):
                m.quadro(Path(pasta), (272, 266))

    def test_atraso_na_gravacao_nao_repete_acoes(self):
        contatos = []
        pausa = []

        def entrada(*args):
            pausa.append(args)
            return b""

        with TemporaryDirectory() as pasta, patch.object(m,"processo_ci",return_value="321"), \
                patch.object(m,"caminhar_ate_roca",return_value=([7,14],217.99)), \
                patch.object(m,"ler",side_effect=[self.base, self.base, self.final]), \
                patch.object(m,"toque_confirmado",side_effect=lambda toque,*args:toque()), \
                patch.object(m,"contato_perfil",side_effect=lambda *xy: contatos.append(xy)), \
                patch.object(m,"foto"), patch.object(m,"quadro",return_value={}), \
                patch.object(m.time,"sleep"), patch.object(m,"adb",side_effect=entrada):
            with redirect_stdout(StringIO()):
                m.ensaiar_toque(Path(pasta),"teste")
            self.assertEqual(contatos, [(821,398), (899,448), (381,496), (272,266),
                                        (517,496), (272,266), (449,496), (272,266)])
            self.assertEqual(pausa.count(("shell", "input", "keyevent", "KEYCODE_HOME")), 1)
            self.assertTrue((Path(pasta) / "m09.json").is_file())


if __name__ == "__main__":
    main()
