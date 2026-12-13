"""Monta a comparação dos dois prólogos com quadros reais do ensaio.
python tools/video_mm38.py pasta/qa_out/mm38 comparacao.mp4
Requer o artefato de CI com PROLOGO_FILME=1, FFmpeg e fontes DejaVu.
"""
import argparse
from pathlib import Path
import subprocess
import tempfile

TEMAS = [
    ("feminino","A Volta da Lua","rio","A curva de lápis",
     "Um desenho de infância leva ao casco do barco de Teo.",
     "A primeira margem que você medir muda as anotações da escola.",
     "A Foz traz a previsão da pesca. A Curva acompanha a chuva."),
    ("masculino","A tabuleta da feira","banca","Tinta na manga",
     "A promessa de voltar à feira está no verso de uma placa.",
     "A receita que você cozinha vai para o varal da loja ou para o cais.",
     "A escolha muda quem procura você e o que o caderno informa.")
]

def gravar(pasta, destino):
    with tempfile.TemporaryDirectory() as temp:
        seq=Path(temp)
        cont=0
        def trecho(p,n):
            nonlocal cont
            assert p.stat().st_size>2000,p
            for _ in range(n):
                (seq/('%04d.png'%cont)).symlink_to(p.resolve())
                cont+=1
        filtros=['pad=1170:658:0:56:color=0x102723']
        def texto(t, b, fim, x, y, size=24, bold=False, color='0xf5e9cc'):
            f='DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf'
            filtros.append("drawtext=fontfile=/usr/share/fonts/truetype/dejavu/%s:text='%s':fontsize=%s:fontcolor=%s:x=%s:y=%s:enable='between(n,%s,%s)'"%(f,t,size,color,x,y,b,fim-1))
        texto("ILHA VIVA    /    MM38",0,880,25,17,20,True,"0xf3bf72")
        for i,(sexo,titulo,musica,cancao,motivo,escolha,consequencia) in enumerate(TEMAS):
            b=cont
            def foto(nome,n):
                trecho(pasta/(nome+'_'+sexo+'.png'),n)
            foto('criacao',53)
            for j in range(72):
                trecho(pasta/'filme'/('%s_%03d.png'%(sexo,j)),1)
            foto('prologo',25)
            foto('lembranca',74)
            foto('retorno',72)
            foto('escolha',83)
            foto('rota',61)
            assert cont-b==440
            texto(titulo,b,cont,294,12,27,True)
            texto("Tema   ·   "+cancao,b,cont,'w-tw-25',18,18,False,'0xb5d7c1')
            texto("História   /   "+("Fazendeira" if not i else "Fazendeiro"),b,b+53,25,616,21,True)
            texto(motivo,b+53,b+224,25,616,22)
            texto("Com a chave de Almir, a câmera volta à propriedade.",b+224,b+296,25,616,22)
            texto("Ensaio do capítulo II",b+296,cont,25,617,19,True,'0xf3bf72')
            texto(escolha,b+296,b+379,282,616,21)
            texto(consequencia,b+379,cont,282,616,21)
        cmd=['ffmpeg','-y','-loglevel','error','-framerate','20','-i',str(seq/'%04d.png')]
        for t in TEMAS:
            cmd.extend(['-i',str(Path(__file__).resolve().parents[1]/'godot'/'audio'/'ilha'/(t[2]+'.ogg'))])
        som="atrim=0:22,asetpts=PTS-STARTPTS,afade=in:st=0:d=0.16,afade=out:st=20.65:d=1.35"
        cmd+=['-vf',','.join(filtros),'-filter_complex',f'[1:a]{som}[a];[2:a]{som}[b];[a][b]concat=n=2:v=0:a=1[s]',
              '-map','0:v','-map','[s]','-c:v','libx264','-crf','14','-pix_fmt','yuv420p','-threads','4',
              '-c:a','aac','-b:a','160k','-ar','48000','-movflags','+faststart','-metadata','title=Ilha Viva | Duas histórias',str(destino)]
        subprocess.run(cmd,check=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('pasta',type=Path)
    parser.add_argument('destino',type=Path)
    args=parser.parse_args()
    gravar(args.pasta,args.destino)
