"""ABBA no mesmo emulador descartável. Comparar apenas o caminho comum."""
import json
import os
from pathlib import Path
import re
import statistics
import time
from percurso_android_mm35 import PACOTE_ATIVO as PKG, adb
from quadra_android_g2b import esperar, condicao

out = Path("marcha")
slot = Path("mirante.json")
condicao(os.environ.get("GITHUB_ACTIONS") == "true" and
         adb("shell","getprop","ro.kernel.qemu").strip()==b"1", "Apenas CI emulada")
condicao(adb("shell","settings","get","global","airplane_mode_on").strip()==b"1", "Modo avião")
condicao(json.loads(slot.read_bytes())["pos"]==[1768,910], "Fora do mirante")
out.mkdir(exist_ok=True)
adb("shell","settings","put","secure","immersive_mode_confirmations","confirmed")
adb("shell","wm","size","540x1170")
adb("shell","wm","density",220)
time.sleep(10)
adb("push",slot,"/data/local/tmp/mirante.json")
adb("shell","chmod","644","/data/local/tmp/mirante.json")
registros = []
dupla = (27,28) if Path("pr28/Fazenda.apk").is_file() else (26,27)
for rodada,pr in enumerate(dupla + dupla[::-1]):
    if rodada:
        adb("uninstall",PKG)
    adb("install","--no-incremental",f"pr{pr}/Fazenda.apk")
    act=adb("shell","cmd","package","resolve-activity","--brief","-a","android.intent.action.MAIN",
            "-c","android.intent.category.LAUNCHER",PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG+"/"),act)
    adb("shell","run-as",PKG,"mkdir","-p","files")
    adb("shell","run-as",PKG,"cp","/data/local/tmp/mirante.json","files/save_slot1.json")
    condicao(adb("exec-out","run-as",PKG,"cat","files/save_slot1.json")==slot.read_bytes(),"Slot diferente")
    adb("logcat","-c")
    adb("shell","am","start","-W","-n",act)
    esperar("ILHA_VIVA_BOOT_READY|titulo")
    esperar("ILHA_VIVA_BOOT_FRAME")
    time.sleep(6)
    adb("shell","input","tap",585,232)
    time.sleep(12)
    for i in range(12):
        x,alvo=(866,119) if i%2==0 else (610,109)
        adb("logcat","-c")
        adb("shell","input","tap",x,258)
        esperar(f"alvo={alvo},56")
        esperar("ILHA_VIVA_MARCHA")
        log=adb("logcat","-d","-v","brief").decode(errors="replace")
        amostras=re.findall(r"ILHA_VIVA_MARCHA n=(\d+) p50_ms=([\d.]+) p95_ms=([\d.]+) draws=(\d+)",log)
        condicao(amostras, "Sem tempos")
        n,a,b,d=amostras[-1]
        if i==1:
            (out/f"mirante{rodada}.png").write_bytes(adb("exec-out","screencap","-p"))
        if i>=2:
            registros.append([pr,rodada,i,int(n),float(a),float(b),int(d)])
        print("TRECHO",pr,rodada,i,n,a,b,d,flush=True)
    mem=adb("shell","dumpsys","meminfo",PKG).decode()
    (out/f"memoria{rodada}.txt").write_text(mem)
    print("::notice title=Memória rodada %s::PR %s PSS KiB %s"%(rodada,pr,re.findall(r"TOTAL PSS:\s+(\d+)",mem)))
    (out/"amostras.json").write_text(json.dumps(registros))
for pr in dupla:
    linhas=[r for r in registros if r[0]==pr]
    med=[statistics.median(r[i] for r in linhas) for i in (4,5,6)]
    print(f"::notice title=Marcha {pr}::{len(linhas)} trechos n={sum(r[3] for r in linhas)} medianas p50/p95/draws={med}")
