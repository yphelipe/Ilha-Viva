"""Aberturas do APK já publicado. Somente um emulador novo do runner de CI."""
import json
import os
import sys
from pathlib import Path
import time
from PIL import Image, ImageChops, ImageStat
from percurso_android_mm35 import PACOTE_ATIVO, PACOTES_PROLOGOS, adb, conferir_caminhos, preparar

def condicao(verdade, msg):
    if not verdade:
        raise RuntimeError(msg)

def foto(pasta, nome):
    destino = pasta / (nome + '.png')
    destino.write_bytes(adb('exec-out','screencap','-p'))
    with Image.open(destino) as im:
        condicao(im.size == (1170,540),im.size)
        return im.convert('RGB')

def diferenca(a,b):
    return sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3

def ensaiar():
    pacote = sys.argv[2]
    condicao(os.environ.get('GITHUB_ACTIONS')=='true' and adb("shell","getprop","ro.kernel.qemu").strip()==b'1',"Só emulador de CI")
    condicao(pacote in PACOTES_PROLOGOS, "Apenas as edições de teste com prólogos registrados")
    raiz=Path(sys.argv[1])
    # Teste já suspenso no passo de cultivo. Guardar o próprio slot
    # dessa máquina efêmera para que as aberturas sejam independentes.
    condicao((raiz/'percurso.json').is_file(),"O percurso anterior deve ter salvo o nabo")
    if pacote == PACOTE_ATIVO:
        # A posição do avatar muda na retomada. O canteiro salvo deve ser o mesmo.
        alvo=json.loads((raiz/'percurso.json').read_text())["solo"][0][:2]
        reaberto=json.loads(adb("exec-out","run-as",pacote,"cat","files/save_slot1.json"))
        print("ANDROID_CAMINHOS_RETOMADA",conferir_caminhos(reaberto,alvo),flush=True)
    adb("shell","am","force-stop",pacote)
    adb("shell","run-as",pacote,"mv","files/save_slot1.json","files/qa_vida_livre.json")
    act=adb("shell","cmd","package","resolve-activity","--brief","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER",pacote).decode().strip().splitlines()[-1]
    condicao(act.startswith(pacote+'/'),act)
    quadros=[]
    perfis = [('feminino',277),('masculino',481)]
    if os.getenv("M09_SOLO") == "1":
        perfis.insert(0, ("solo_m09", None))
    for avatar,x in perfis:
        pasta=raiz/avatar
        pasta.mkdir(parents=True,exist_ok=True)
        adb("logcat","-c")
        adb("shell","am","start","-W","-n",act)
        for i in range(75):
            if b"ILHA_VIVA_BOOT_READY|criacao" in adb("logcat","-d","-v","brief"):
                break
            time.sleep(2)
        else:
            raise RuntimeError('Não chegou à tela de criação')
        time.sleep(10)
        preparar(pasta)
        if avatar == "solo_m09":
            from solo_android_m09 import ensaiar_toque
            ensaiar_toque(pasta, pacote)
            adb("shell", "am", "force-stop", pacote)
            adb("shell", "run-as", pacote, "mv", "files/save_slot1.json", "files/qa_solo_m09.json")
            continue
        adb("shell","input","tap",x,390)
        time.sleep(3)
        perfil=foto(pasta,"perfil")
        adb("shell","input","tap",899,448)
        time.sleep(11)
        cena=foto(pasta,"prologo")
        quadros.append(cena.crop((20,35,1150,298)))
        condicao(diferenca(perfil,cena)>10,"A introdução não abriu")
        for nome in ['segunda','retorno']:
            adb("shell","input","tap",865,474)
            time.sleep(3)
            quadro=foto(pasta,nome)
            if nome=="retorno":
                condicao(diferenca(quadros[-1],quadro.crop((20,35,1150,298)))>10,"A chave precisa voltar à fazenda")
        arq = adb("exec-out","run-as",pacote,"cat","files/save_slot1.json")
        d=json.loads(arq)
        # FarmSim omite Avatares.PADRAO no disco e o recompõe ao ler.
        avatar_gravado=d.get("avatar","feminino")
        condicao(avatar_gravado==avatar and d['carreira']['modo']=='historia' and not d['carreira']['pular_intro'],"Perfil de abertura incorreto")
        campos={k:d.get(k) for k in ('avatar','carreira','energia','agua','pos','solo','dia')}
        campos.update(avatar=avatar_gravado,avatar_explicito='avatar' in d)
        (pasta/'save.json').write_text(json.dumps(campos,ensure_ascii=False,indent=2))
        print(avatar,campos,flush=True)
        erros=[l[:190] for l in adb('logcat','-d','-v','brief').decode(errors='replace').splitlines() if 'godot' in l.lower() and ('SCRIPT ERROR:' in l or 'Parse Error:' in l or 'Compile Error:' in l)]
        condicao(not erros,erros)
        if avatar=='feminino':
            # Preserva o primeiro slot do ensaio antes de criar o segundo.
            adb('shell','am','force-stop',pacote)
            adb('shell','run-as',pacote,'mv','files/save_slot1.json','files/qa_feminino.json')
    condicao(diferenca(*quadros)>14,"A câmera repetiu o mesmo cenário")
    print("ANDROID_ABERTURAS_OK")

if __name__=='__main__':
    ensaiar()
