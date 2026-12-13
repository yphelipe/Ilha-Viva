"""Ilha Viva | partituras próprias. Python, numpy, scipy e FFmpeg com libvorbis.
Sem amostras externas. Tonalidades por graus da escala.
Os acordes indicam graus das fundamentais no baixo.
"""
import hashlib, json, math, subprocess
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 32000
OUT = Path(__file__).resolve().parents[1] / "godot" / "audio" / "ilha"
MAIOR = (0,2,4,5,7,9,11)
DORICO = (0,2,3,5,7,9,10)
# Em cada compasso, o ponto é uma pausa, o traço prolonga a última nota.
# A e B têm oito compassos. Na volta C, o baixo e as respostas mudam.
OBRAS = {
 "rio": ("A curva de lápis", 62, DORICO, 76, 3, "14561451 36412541 16452541",
   "3--21- 6--5-- 2-45-- 3---.. 5-61-- 6-543- 2--5-- 1---..",
   "5--68- 9-865- 6--53- 2---.. 4--35- 2-13-- 6--54- 3---..", "ar"),
 "banca": ("Tinta na manga", 55, MAIOR, 106, 4, "16451525 43624155 16454251",
   "3-5.6-5. 8-76-5.. 46.5-4-3 2---..12 3-5.8-9. 7-56-5.. 24.6-42. 5---.2..",
   "6-.68-9. 7-5-32.. 3-.35-6. 4-2---.. 6-588-6. 5-3.2-1. 2-4.6-7. 8---..5.", "madeira"),
 "primavera": ("Varal de manhã", 60, MAIOR, 92, 4, "14253645 65142355 14362451",
   ".13-5--6 8---.65. 4-2.3-4. 5---..2. .35-7--8 6---.53. 4-6.8-6. 5---....",
   "8--9-856 7---.23. 5--6-532 4---.56. 9-8.6-4. 7-5.3-2. 2-.34-7. 5---....", "vidro"),
 "verao": ("A roda do cais", 57, MAIOR, 112, 4, "14511625 45263425 14512651",
   "5.3-1..2 4.6-5-4. 2.5-7..5 8-5-3-.. 53.58..9 86.53-.. 4.2-6.4. 5--.2-..",
   ".68.9--8 75.27-.. .46.8--9 86.53-.. 7-53.5-7 8-64.6-8 9-64.2-4 5---.2..", "maré"),
 "outono": ("Cesto na varanda", 59, DORICO, 82, 3, "14731451 63472551 14734521",
   "5-3-2- 1--4.5 7-5-4- 3---.. 3-2-1- 6--5.4 2-3-2- 1---..",
   "8--96- 5--3.4 6-8-9- 7---.. 4--24- 5--7.8 9-7-5- 8---..", "corda"),
 "inverno": ("A janela acesa", 58, MAIOR, 70, 4, "13644125 63512455 13644251",
   "1---.3-5 7----.5. 6-3-2--- 4---.... 8---.6-4 5----.3. 4-2-3--- 2---....",
   ".68-9--- 7---.5-3 .57-9--- 8---.... .46-8--- 6---.5-4 2---.4-7 5---....", "neve")
}

def grau(n, escala, tom):
    oitava, indice = divmod(n-1,7)
    return tom+12*oitava+escala[indice]

def onda(midi,dur,tipo,rng):
    f=440*2**((midi-69)/12)
    t=np.arange(round(SR*(dur+.44)))/SR
    a=2*np.pi*f*t
    cauda=np.exp(-np.maximum(t-dur,0)*13)
    if tipo=='ar':
        p=a+.055*np.sin(2*np.pi*4.82*t)*np.minimum(1,3*t)-.17*np.exp(-t*26)
        s=np.sin(p)+.22*np.sin(2*p)+.045*np.sin(3*p)
        s+=.046*sosfilt(butter(2,[1150,4300],btype="bandpass",fs=SR,output="sos"),rng.standard_normal(t.size))
        return s*(1-np.exp(-35*t))*np.exp(-.68*t)*cauda
    if tipo=='bruma':
        s=np.sin(a)+.35*np.sin(a*1.003)+.19*np.sin(2*a*.998)
        return s*(1-np.exp(-6*t))*np.exp(-.5*t)*cauda
    if tipo=='baixo':
        return (np.sin(a)+.34*np.sin(2*a)+.11*np.sin(3*a))*(1-np.exp(-95*t))*np.exp(-2.35*t)*cauda
    if tipo in ('pulso','folha','aro'):
        ruido=rng.standard_normal(t.size)
        if tipo=='pulso':
            return np.sin(2*np.pi*(76*t+1.8*(1-np.exp(-41*t))))*np.exp(-16*t)
        if tipo=='aro':
            return (.7*np.sin(2*np.pi*420*t)+.4*np.sin(2*np.pi*630*t)+.3*ruido)*np.exp(-31*t)
        return sosfilt(butter(2,6100,btype="highpass",fs=SR,output="sos"),ruido)*np.exp(-23*t)*(1-np.exp(-430*t))
    timbres={
     'vidro': [(1,1,2.1),(2,.32,4),(3.012,.22,6),(4.17,.09,9),(6.9,.043,14)],
     'madeira':[(1,1,4.6),(3.98,.36,13),(9.16,.12,25),(2,.16,9)],
     'corda':[(1,1,2.3),(2,.54,3.2),(3.001,.26,5.8),(4.005,.12,8),(6,.052,13)],
     'piano':[(1,1,1.7),(1.002,.36,2.3),(2,.36,3.8),(3.004,.19,5.5),(4.009,.11,7)]
    }
    s=sum(g*np.sin(a*h)*np.exp(-r*t) for h,g,r in timbres[tipo] if f*h<14000)
    return s*(1-np.exp(-(225 if tipo=='piano' else 525)*t))*cauda

def compor(nome,dados):
    titulo,tom,escala,bpm,metro,acordes,A,B,cor=dados
    tempo=60/bpm
    rng=np.random.default_rng(5468+tom)
    n=round(24*tempo*metro*SR)
    mix=np.zeros((n,2))
    def tocar(tempo_local,nota,dur,tipo,ganho,pan=0):
        sinal=onda(grau(nota,escala,tom),dur*tempo,tipo,rng)*ganho*rng.uniform(.926,1.052)
        pos=round(SR*(tempo_local*tempo+rng.uniform(-.007,.007)))%n
        f=min(n-pos,len(sinal))
        for ch,bal in enumerate((math.sqrt((1-pan)/2),math.sqrt((1+pan)/2))):
            mix[pos:pos+f,ch]+=bal*sinal[:f]
            if f<len(sinal):
                mix[:len(sinal)-f,ch]+=bal*sinal[f:]
    A,B=A.split(),B.split()
    C=A[:4]+[B[0],A[5],B[6],"1---.." if metro==3 else "1----..."]
    raizes=[int(x) for x in acordes.replace(" ","")]
    assert len(A)==len(B)==8 and len(raizes)==24
    veloz=cor in ("madeira","maré")
    tema={"neve":"piano","maré":"corda"}.get(cor,cor)
    for k,(r,frase) in enumerate(zip(raizes,A+B+C)):
        assert len(frase)==metro*2, (nome,k,frase)
        p=k*metro
        grave=r-14 if r>=4 or tom>58 else r-7
        # Baixo com quinta alternada e pausas no fim das frases.
        tocar(p,grave,1.82,"baixo",.40)
        if k%4!=3:
            tocar(p+(2 if metro==4 else 1.5),grave+(4 if grave<-5 else -3),.83,"baixo",.255)
        vozes=[r+i for i in (0,2,4,8)]
        acorde=sorted(a-7 if a>5 else a for a in vozes[:3])
        if (k>=4 or cor in ("neve","ar")) and k!=23:
            for j,g in enumerate(acorde):
                tocar(p,g-7 if tom>=59 else g,metro-.04,"bruma",.059,(j-1)*.55)
        if veloz:
            for j in range(metro):
                if j==3 and k%4==3: continue
                for t,g in enumerate(acorde):
                    tocar(p+j+.51+t*.017,g,.25,"corda" if cor=="madeira" else "madeira",.108,-.42)
                tocar(p+j,1,.22,"folha",.065,.56)
                tocar(p+j+.52,1,.16,"folha",.091,.52)
                if j%2==0: tocar(p+j,1,.24,"pulso",.22)
                if j%2 and k not in (0,7,15,23): tocar(p+j,1,.2,"aro",.127,-.13)
        else:
            for j in range(metro*2):
                if (k%4==3 and j>=metro*2-2) or (cor=="neve" and j%3==0):continue
                g=acorde[[0,1,2,1,2,1,0,1][j]]
                tocar(p+.5*j,g,.87,"corda" if cor in ("neve","ar","vidro") else "piano",.147 if j%2==0 else .102,-.43)
            if cor in ('vidro','corda') and 4<=k<20:
                tocar(p,1,.25,'pulso',.165)
                for j in range(1,metro):tocar(p+j+.03,1,.21,'folha',.077,.47)
        voz=tema if not 8<=k<16 else {"ar":"piano","neve":"vidro","madeira":"corda","maré":"madeira","corda":"ar","vidro":"ar"}[cor]
        for j,d in enumerate(frase):
            if not d.isdigit():continue
            dur=1
            while j+dur<len(frase) and frase[j+dur]=='-':dur+=1
            nota=int(d)+(7 if tom<59 and cor!="neve" else 0)
            tocar(p+j/2,nota,.46*dur,voz,.315 if voz in ('ar','piano') else .422,.12)
        if k%4==3 or k in (2,10,18,21):
            for j,g in enumerate((acorde[2],acorde[1],acorde[0])):
                tocar(p+metro-1+j*.333,g+7,.38,'vidro' if cor!='vidro' else 'madeira',.105,.52)
    # Reflexões do compasso final voltam ao primeiro, sem pausa no loop.
    for i in range(2):
        t=np.arange(int(.97*SR))/SR
        ir=sosfilt(butter(2,5900,fs=SR,output='sos'),rng.standard_normal(t.size))*np.exp(-6*t)
        ir[:int(.022*SR)]=0
        ir/=np.linalg.norm(ir)
        reverb=fftconvolve(mix[:,i],ir)
        reverb[:len(ir)-1]+=reverb[n:]
        mix[:,i]+=reverb[:n]*.196
    mix-=mix.mean(axis=0)
    mix=np.tanh(mix*.124/np.sqrt(np.mean(mix**2)))
    mix*=min(.84/np.max(abs(mix)),1.)
    path=OUT/(nome+'.ogg')
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4','-fflags','+bitexact','-flags:a','+bitexact',str(path)],input=mix.astype('<f4').tobytes(),check=True)
    return dict(titulo=titulo,bpm=bpm,compasso=metro,duracao=round(n/SR,3),sha256=hashlib.sha256(path.read_bytes()).hexdigest())

if __name__=='__main__':
    OUT.mkdir(parents=True,exist_ok=True)
    catalogo=OUT/'partituras.json'
    obras=json.loads(catalogo.read_text(encoding='utf-8')) if catalogo.exists() else {}
    for nome,dados in OBRAS.items():
        obras[nome]=compor(nome,dados)
        print(nome,obras[nome],flush=True)
    (OUT/'partituras.json').write_text(json.dumps(obras,ensure_ascii=False,indent=2)+'\n')
