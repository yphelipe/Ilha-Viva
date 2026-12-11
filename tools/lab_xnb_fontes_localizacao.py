#!/usr/bin/env python3
"""Independent aggregate XNB audit. Requires Python, lz4, libarchive (CAB/LZX).
Input: recovered content split (local ZIP entries, no central directory required).
No assets, text, glyph pixels, code, or audio are exported.
"""
import argparse, collections, ctypes as C, ctypes.util, io, json, math, mmap, re, struct, zlib
import lz4.block

def local_entries(b):
    off=0
    while off+30<=len(b):
        sig,ver,flags,method,t,d,crc,cs,us,nm,extra=struct.unpack_from('<4s5H3I2H',b,off)
        if sig!=b'PK\x03\x04': break
        if flags&8: raise ValueError("inner ZIP data descriptor unsupported")
        start=off+30+nm+extra
        if start+cs>len(b): break
        yield bytes(b[off+30:off+30+nm]).decode('utf8'),method,crc,cs,us,start
        off=start+cs

def fetch(b,e):
    name,method,crc,cs,us,start=e
    d=b[start:start+cs]
    if method==8: d=zlib.decompress(d,-15)
    elif method!=0: raise ValueError("compression")
    if len(d)!=us or zlib.crc32(d)&0xffffffff!=crc: raise ValueError("ZIP CRC/length")
    return d

def read7(f):
    v=0
    for i in range(5):
        b=f.read(1)
        if len(b)!=1: raise EOFError()
        v|=(b[0]&127)<<(7*i)
        if b[0]<128:return v
    raise ValueError("7-bit integer")

def unpackf(f,fmt):
    return struct.unpack(fmt,f.read(struct.calcsize(fmt)))

def readstr(f):
    n=read7(f)
    assert n<=100000000
    b=f.read(n);assert len(b)==n
    return b.decode('utf8')

def cab_decompress_xnb(b):
    # XNB LZX frames: big-endian block size, optionally FF + output size.
    # Adapt frame framing to a single-file cabinet with a 16-bit LZX window.
    size=struct.unpack_from('<I',b,10)[0]
    off=14;chunks=[];total=0
    while off<len(b):
        if b[off]==255:
            outn,inn=struct.unpack_from('>HH',b,off+1);off+=5
        else:
            inn=struct.unpack_from('>H',b,off)[0];outn=32768;off+=2
        if not inn or not outn:
            assert not any(b[off:]);break
        assert off+inn<=len(b)
        chunks.append(struct.pack('<IHH',0,inn,outn)+b[off:off+inn]);off+=inn;total+=outn
    assert total==size
    fileentry=struct.pack('<IIHHHH',size,0,0,0,0,0)+b'data\0'
    cofffiles=44;coffdata=cofffiles+len(fileentry);payload=b''.join(chunks)
    hdr=struct.pack('<4sIIIIIBBHHHHH',b'MSCF',0,coffdata+len(payload),0,cofffiles,0,3,1,1,1,0,0,0)
    cab=hdr+struct.pack('<IHH',coffdata,len(chunks),0x1003)+fileentry+payload
    lib=C.CDLL(ctypes.util.find_library('archive') or 'libarchive.so')
    def bind(n,r,a):
        q=getattr(lib,n);q.restype=r;q.argtypes=a;return q
    new=bind('archive_read_new',C.c_void_p,[])
    support=bind('archive_read_support_format_cab',C.c_int,[C.c_void_p])
    op=bind('archive_read_open_memory',C.c_int,[C.c_void_p,C.c_void_p,C.c_size_t])
    nxt=bind('archive_read_next_header',C.c_int,[C.c_void_p,C.POINTER(C.c_void_p)])
    read=bind('archive_read_data',C.c_ssize_t,[C.c_void_p,C.c_void_p,C.c_size_t])
    free=bind('archive_read_free',C.c_int,[C.c_void_p])
    err=bind('archive_error_string',C.c_char_p,[C.c_void_p])
    ar=new();out=C.create_string_buffer(size);buf=C.create_string_buffer(cab)
    try:
        if support(ar)!=0 or op(ar,buf,len(cab))!=0:raise ValueError(err(ar))
        ent=C.c_void_p()
        if nxt(ar,C.byref(ent))!=0:raise ValueError(err(ar))
        pos=0
        while pos<size:
            n=read(ar,C.byref(out,pos),size-pos)
            if n<=0:raise ValueError((n,err(ar),pos,size))
            pos+=n
        assert read(ar,C.create_string_buffer(1),1)==0
        return out.raw
    finally:free(ar)

def root(raw):
    assert raw[:3]==b'XNB' and len(raw)==struct.unpack_from('<I',raw,6)[0]
    if raw[5]&128:b=cab_decompress_xnb(raw)
    elif raw[5]&64:b=lz4.block.decompress(raw[14:],uncompressed_size=struct.unpack_from('<I',raw,10)[0])
    else:b=raw[10:]
    f=io.BytesIO(b);rr=[(readstr(f),unpackf(f,'<I')[0]) for _ in range(read7(f))]
    sh=read7(f);i=read7(f);assert 0<i<=len(rr)
    return f,rr,sh,i,len(b)

def marker(f,rr,ty):
    k=read7(f);assert 0<k<=len(rr) and ty in rr[k-1][0]

def dictionary(f,rr,sh,i):
    assert sh==0
    t=rr[i-1][0];n=unpackf(f,'<I')[0];assert n<1000000
    def s():marker(f,rr,'.StringReader');return readstr(f)
    d={}
    for _ in range(n):
        k=s() if '[[System.String,' in t else unpackf(f,'<i')[0]
        v=s();assert k not in d;d[k]=v
    assert not f.read();return d

def font(f,rr,sh,i):
    assert sh==0
    def char():
        first=f.read(1);assert first
        b=first[0];n=1 if b<128 else 2 if 192<=b<224 else 3 if 224<=b<240 else 4
        return (first+f.read(n-1)).decode('utf8')
    def vals(fmt=None):
        marker(f,rr,'ListReader')
        n=unpackf(f,'<I')[0];assert n<1000000
        return [unpackf(f,fmt) for _ in range(n)] if fmt else [char() for _ in range(n)]
    marker(f,rr,'Texture2DReader');fmt,w,h,mips=unpackf(f,'<4I')
    assert 0<w<2**31 and 0<h<2**31 and 1<=mips<=16
    payload=0
    for _ in range(mips):
        n=unpackf(f,'<I')[0];assert len(f.read(n))==n;payload+=n
    bounds=vals('<4i');crop=vals('<4i');chars=vals();lines,spacing=unpackf(f,'<if');kern=vals('<3f')
    default=unpackf(f,'<B')[0];assert default in (0,1)
    if default:assert char() in chars
    assert not f.read() and len(bounds)==len(crop)==len(chars)==len(kern)==len(set(chars))
    assert all(math.isfinite(x) for row in kern for x in row)
    return dict(glyphs=len(chars),format=fmt,texture_bytes=payload,default_character=default,
        full_pt_accent_set=all(c in chars for c in 'áàâãéêíóôõúüçÁÀÂÃÉÊÍÓÔÕÚÜÇ'))

def audit(path):
    roots=collections.Counter();stats=collections.defaultdict(collections.Counter)
    families=collections.defaultdict(dict);fonts=[];lists=collections.Counter();lzx=0;lzx_bytes=0
    with open(path,'rb') as handle:
        with mmap.mmap(handle.fileno(),0,access=mmap.ACCESS_READ) as b:
            for e in local_entries(b):
                if not e[0].endswith('.xnb'):continue
                raw=fetch(b,e);f,rr,sh,i,n=root(raw)
                ty=rr[i-1][0];rt=ty.split('`')[0].split(',')[0].rsplit('.',1)[-1];roots[rt]+=1
                if raw[5]&128:lzx+=1;lzx_bytes+=n
                if 'DictionaryReader' in ty and ('[[System.String,' in ty or '[[System.Int32,' in ty) and '],[System.String,' in ty:
                    d=dictionary(f,rr,sh,i);p=e[0].removeprefix('assets/Content/').removesuffix('.xnb')
                    stats[p.split('/')[0]].update(files=1,records=len(d),decoded_bytes=n)
                    lang=re.search(r'\.([a-z]{2}-[A-Z]{2})$',p)
                    families[p[:lang.start()] if lang else p][lang.group(1) if lang else 'neutral']=d
                elif 'SpriteFontReader' in ty:fonts.append(font(f,rr,sh,i))
                elif 'ListReader' in ty and '[[System.String,' in ty:
                    assert sh==0
                    q=unpackf(f,'<I')[0]
                    for _ in range(q):marker(f,rr,'.StringReader');readstr(f)
                    assert not f.read();lists.update(files=1,records=q,decoded_bytes=n)
    locales=collections.defaultdict(collections.Counter)
    ph=re.compile(r'(?<!\{)\{(\d+)(?:[^{}]*)\}(?!\})')
    for v in families.values():
        base=v['neutral'];a=set(base)
        for lang,d in v.items():
            if lang=='neutral':continue
            c=locales[lang];k=set(d)
            c.update(files=1,matching=len(a&k),missing=len(a-k),extra=len(k-a),identical_keyset=int(a==k),neutral_records=len(a))
            for x in a&k:
                p,q=collections.Counter(ph.findall(base[x])),collections.Counter(ph.findall(d[x]))
                if p or q:c.update(placeholder_comparisons=1,placeholder_different=int(p!=q))
    return dict(roots=roots,lzx_files=lzx,lzx_decoded_bytes=lzx_bytes,primitive_groups=stats,
        families=len(families),localized_families=sum(len(v)>1 for v in families.values()),locales=locales,
        primitive_lists=lists,sprite_fonts=dict(files=len(fonts),glyph_records=sum(v['glyphs'] for v in fonts),
        texture_bytes=sum(v['texture_bytes'] for v in fonts),default_character=sum(v['default_character'] for v in fonts),
        formats=collections.Counter(v['format'] for v in fonts),full_pt_accent_set=sum(v['full_pt_accent_set'] for v in fonts)))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('content_split');a=p.parse_args()
    print(json.dumps(audit(a.content_split),ensure_ascii=False,indent=2))
