"""Movimentação no emulador. Jamais repetir as ações de cultivo."""
from unittest import TestCase, main
from unittest.mock import patch
from configparser import ConfigParser
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import aberturas_android_mm38 as aberturas
import percurso_android_mm35 as rota


class Parada(TestCase):
    def simular(self, posicoes):
        movimentos = []
        logs = []

        def comando(*args):
            if args[0] == "logcat":
                return "\n".join(logs).encode()
            self.assertEqual(args[:7], ("shell", "input", "swipe", 104, 384, 104, 504))
            movimentos.append(args[-1])
            y, linha = posicoes[len(movimentos)-1]
            if linha:
                logs.append(f"godot: ILHA_VIVA_PARADA t={len(movimentos)} y={y} alvo=7,{linha}")

        with patch.object(rota, "adb", comando), patch.object(rota.time, "sleep"):
            alvo = rota.caminhar_ate_roca(2)
            self.assertEqual(alvo, [7, posicoes[len(movimentos)-1][1]])
        return movimentos

    def test_pacote_dos_prologos(self):
        # Exercitar a validação real de argv, sem chegar a operar um dispositivo.
        with TemporaryDirectory() as pasta, patch.dict(os.environ, GITHUB_ACTIONS="true"), patch.object(aberturas, "adb", return_value=b"1") as adb:
            for nome, motivo in [
                ("com.ynoviq.fazenda.rotina42", "salvo o nabo"),
                ("com.ynoviq.fazenda.ilha51", "salvo o nabo"),
                ("com.ynoviq.fazenda.ilha51b", "Apenas as edições"),
                ("com.ynoviq.fazenda.ilha51bx", "Apenas as edições"),
                ("com.ynoviq.fazenda.ilha51x", "Apenas as edições"),
                ("outra.app", "Apenas as edições"),
            ]:
                with patch("sys.argv", ["aberturas_android_mm38.py", pasta, nome]), self.assertRaisesRegex(RuntimeError, motivo):
                    aberturas.ensaiar()
            self.assertEqual(adb.call_count, 6)
            adb.assert_called_with("shell", "getprop", "ro.kernel.qemu")

    def test_aplicativo_unico_e_percurso_completo(self):
        raiz = Path(__file__).resolve().parents[1]
        presets = ConfigParser(interpolation=None)
        presets.read(raiz / "godot/export_presets.cfg", encoding="utf-8")
        opcoes = presets["preset.0.options"]
        pacote = opcoes["package/unique_name"].strip('"')
        self.assertEqual(pacote, "com.ynoviq.fazenda.ilha51")
        self.assertEqual(pacote, rota.PACOTE_ATIVO)
        self.assertEqual(opcoes["package/name"], '"Ilha Viva"')
        self.assertGreaterEqual(int(opcoes["version/code"]), 52)
        self.assertEqual(opcoes["version/name"], f'"0.1.{opcoes["version/code"]}-debug"')
        self.assertTrue(opcoes.getboolean("package/signed"))
        self.assertEqual([k for k in opcoes if k.startswith("architectures/") and opcoes.getboolean(k)],
                         ["architectures/arm64-v8a"])
        for nome in ("com.ynoviq.fazenda.rotina42", pacote):
            self.assertIn(nome, rota.PACOTES_CAMINHOS)
            self.assertIn(nome, rota.PACOTES_PROLOGOS)
        self.assertNotIn(pacote + "x", rota.PACOTES_CAMINHOS)
        self.assertNotIn(pacote + "b", rota.PACOTES_CAMINHOS)

    def desenho(self):
        linhas = [73, 72, 72, 72, 72, 72]
        stats = {f"piso_roca_{i}": valor for i, valor in enumerate(linhas)}
        return {"progresso": {"stats": stats}, "solo": [[7, 13, 1, 1, "nabo"]]}

    def test_caminhos_no_slot(self):
        dados = self.desenho()
        self.assertEqual(rota.conferir_caminhos(dados, [7, 13]), [73, 72, 72, 72, 72, 72])
        dados["solo"][0][3] = 0
        with self.assertRaisesRegex(AssertionError, "nabo"):
            rota.conferir_caminhos(dados, [7, 13])
        dados = self.desenho()
        del dados["progresso"]["stats"]["piso_roca_5"]
        with self.assertRaisesRegex(AssertionError, "Caminhos"):
            rota.conferir_caminhos(dados, [7, 13])

    def test_nabo_precisa_estar_no_alvo_da_parada(self):
        for linha in range(12, 18):
            dados = self.desenho()
            dados["solo"][0][1] = linha
            self.assertEqual(rota.conferir_caminhos(dados, [7, linha]), [73, 72, 72, 72, 72, 72])
            with self.assertRaisesRegex(AssertionError, "canteiro"):
                rota.conferir_caminhos(dados, [7, 13 if linha == 12 else 12])
        for alvo in ([7, 11], [7, 18], [7, 99], [8, 12], [7, 12.5]):
            dados = self.desenho()
            dados["solo"][0][:2] = alvo
            with self.subTest(alvo=alvo), self.assertRaisesRegex(AssertionError, "canteiro"):
                rota.conferir_caminhos(dados, alvo)

    def test_nabo_deslocado_antes_da_pausa(self):
        with patch.object(rota, "adb", return_value=json.dumps(self.desenho()).encode()), patch.object(rota.time, "sleep"):
            with self.assertRaisesRegex(AssertionError, "canteiro"):
                rota.conferir_antes_da_pausa([7, 12])

    def test_retomada_rejeita_nabo_movido_ou_seco_antes_de_trocar_o_slot(self):
        pacote = rota.PACOTE_ATIVO
        for indice, valor, erro in [(1, 12, "canteiro"), (3, 0, "nabo")]:
            alterado = self.desenho()
            alterado["solo"][0][indice] = valor
            with TemporaryDirectory() as pasta, patch.dict(os.environ, GITHUB_ACTIONS="true"), \
                    patch("sys.argv", ["aberturas_android_mm38.py", pasta, pacote]), \
                    patch.object(aberturas, "adb", side_effect=[b"1", json.dumps(alterado).encode()]) as adb:
                (Path(pasta) / "percurso.json").write_text(json.dumps({"solo": self.desenho()["solo"]}))
                with self.assertRaisesRegex(AssertionError, erro):
                    aberturas.ensaiar()
                self.assertEqual(adb.call_count, 2)
                adb.assert_called_with("exec-out", "run-as", pacote, "cat", "files/save_slot1.json")

    def test_editor_aguarda_somente_leitura(self):
        novo = self.desenho()
        velho = self.desenho()
        velho["progresso"]["stats"]["piso_roca_0"] = 72
        respostas = [json.dumps(d).encode() for d in (velho, novo)]
        with patch.object(rota, "PACOTE", rota.PACOTE_ATIVO), patch.object(rota, "adb", side_effect=respostas) as adb, patch.object(rota.time, "sleep"):
            self.assertEqual(rota.conferir_antes_da_pausa([7, 13]), [73, 72, 72, 72, 72, 72])
            self.assertEqual(adb.call_count, 2)
            for chamada in adb.call_args_list:
                self.assertEqual(chamada.args, ("exec-out", "run-as", rota.PACOTE_ATIVO, "cat", "files/save_slot1.json"))
        with patch.object(rota, "adb", return_value=json.dumps(velho).encode()), patch.object(rota.time, "sleep"):
            with self.assertRaisesRegex(AssertionError, "Caminhos"):
                rota.conferir_antes_da_pausa([7, 13])

    def test_contato_do_perfil_tem_duracao_sem_deslocar(self):
        with patch.object(rota, "adb") as comando, patch.object(rota.time, "sleep"):
            rota.contato_perfil(905, 124)
            comando.assert_called_once_with("shell", "input", "swipe", 905, 124, 905, 124, 120)

    def test_perfil_tres_quadros_distintos(self):
        toques, respostas = [], []
        for i, estado in enumerate(["historia_assistir", "vida_livre_assistir", "vida_livre_pular"]):
            anterior = respostas[-1] if respostas else b""
            respostas.extend([anterior]*4 + [f"ILHA_VIVA_PERFIL t={i} valor=masculino_{estado}".encode()])
        with patch.object(rota, "adb", side_effect=respostas), patch.object(rota.time, "sleep"):
            rota.escolher_perfil(292.5, lambda x,y: toques.append((x,y)))
        self.assertEqual(toques, [(240.5,195),(452.5,62),(410.5,199)])

    def test_perfil_nao_repete_toque_sem_quadro_novo(self):
        toques = []
        with patch.object(rota, "adb", return_value=b"ILHA_VIVA_PERFIL t=1 valor=masculino_historia_assistir"), patch.object(rota.time, "sleep"):
            with self.assertRaisesRegex(AssertionError, "PERFIL"):
                rota.escolher_perfil(292.5, lambda x,y: toques.append((x,y)))
        self.assertEqual(toques, [(240.5,195)])

    def test_vigia_quadros_atrasados(self):
        toques, fotos, respostas = [], [], []
        for i, valor in enumerate(["mochila","diario","colecoes","memorias_lugar","diario","rota"]):
            evento = "PAINEL" if i < 4 else "VIGIA"
            velho = f"ILHA_VIVA_{evento} t=3 valor={valor}".encode()
            novo = f"ILHA_VIVA_{evento} t={10+i} valor={valor}".encode()
            respostas.extend([velho]*5+[novo])
        with patch.object(rota, "adb", side_effect=respostas), patch.object(rota.time, "sleep"):
            rota.abrir_vigia(292.5, lambda x,y: toques.append((x,y)), fotos.append)
        self.assertEqual(len(toques), 6)
        self.assertEqual(len(set(toques)), 6)
        self.assertEqual(fotos, ["memorias","vigia","vigia_rota"])

    def test_vigia_nao_avanca_com_aba_errada(self):
        toques = []
        with patch.object(rota, "adb", side_effect=[b"", b"ILHA_VIVA_PAINEL t=321 valor=mapa"]), patch.object(rota.time, "sleep"):
            with self.assertRaisesRegex(AssertionError, "mochila"):
                rota.abrir_vigia(292.5, lambda x,y: toques.append((x,y)), self.fail)
        self.assertEqual(len(toques), 1)

    def test_contato_depois_de_quadro_lento(self):
        velho = b"ILHA_VIVA_CULTIVO t=415 valor=lavrar"
        novo = b"ILHA_VIVA_CULTIVO t=820 valor=plantar"
        toques = []
        with patch.object(rota, "adb", side_effect=[velho]*6+[novo]), patch.object(rota.time, "sleep"):
            rota.toque_confirmado(lambda: toques.append("A"), "CULTIVO", "plantar")
        self.assertEqual(toques, ["A"])

    def test_acao_antiga_nao_libera_outro_toque(self):
        toques = []
        with patch.object(rota, "adb", return_value=b"ILHA_VIVA_SLOT t=151 valor=2"), patch.object(rota.time, "sleep"):
            with self.assertRaisesRegex(AssertionError, "Sem confirmação"):
                rota.toque_confirmado(lambda: toques.append("sementes"), "SLOT", 2)
        self.assertEqual(toques, ["sementes"])

    def test_parada_tardia_do_mesmo_pid_envia_um_so_gesto(self):
        velho = b"godot: ILHA_VIVA_PARADA t=37 y=205.4 alvo=7,13"
        novo = b"godot: ILHA_VIVA_PARADA t=348 y=217.8 alvo=7,14"
        with patch.object(rota, "adb", side_effect=[velho, b""] + [velho]*12 + [novo]) as adb, \
                patch.object(rota.time, "sleep"):
            self.assertEqual(rota.caminhar_ate_roca(2, com_pe=True, pid="375"), ([7, 14], 217.8))
        gestos = [c.args for c in adb.call_args_list if c.args[0] != "logcat"]
        self.assertEqual(gestos, [("shell", "input", "swipe", 104, 384, 104, 504, 1450)])
        for c in adb.call_args_list:
            if c.args[0] == "logcat":
                self.assertEqual(c.args[-1], "--pid=375")

    def test_rejeita_log_mais_antigo_duplicado_ou_fora_do_prazo(self):
        velho = b"godot: ILHA_VIVA_PARADA t=37 y=205.4 alvo=7,13"
        novo = b"godot: ILHA_VIVA_PARADA t=348 y=217.8 alvo=7,14"
        for antes, depois, tempo, erro in [
            (novo, velho, 0, "Sem confirmação"),
            (b"", velho+b"\n"+novo, 1, "ambíguas"),
            (velho, novo, 12.05, "Sem confirmação"),
        ]:
            with self.subTest(erro=erro), patch.object(rota, "adb", side_effect=[antes, b""] + [depois]*24) as adb, \
                    patch.object(rota.time, "monotonic", side_effect=[0] + [tempo]*24), \
                    patch.object(rota.time, "sleep"):
                with self.assertRaisesRegex(AssertionError, erro):
                    rota.caminhar_ate_roca(2)
                self.assertEqual(sum(c.args[0] == "shell" for c in adb.call_args_list), 1)

    def test_chegou(self):
        self.assertEqual(self.simular([(215, 14)]), [1450])

    def test_paradas_reais(self):
        for y in (174.58, 168.18, 175.123):
            self.assertEqual(self.simular([(y, 11), (215, 14)]), [1450, 900])

    def test_paradas_tinturaria(self):
        self.assertEqual(self.simular([(171.718, 11), (174.075, 11), (233, 15)]), [1450, 900, 1250])

    def test_terceira_parada_ausente_na_pr31(self):
        with self.assertRaisesRegex(AssertionError, "Sem confirmação de parada pelo Godot"):
            self.simular([(171.718, 11), (174.075, 11), (174.075, None)])

    def test_amostra_antiga_nao_autoriza_cultivo(self):
        with self.assertRaisesRegex(AssertionError, "confirmação"):
            self.simular([(175, 11), (175, None)])

    def test_ultrapassou(self):
        with self.assertRaisesRegex(AssertionError, "Ultrapassou"):
            self.simular([(276, 18)])


if __name__ == "__main__":
    main()
