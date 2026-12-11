"""Audit the 69 neutral top-level Data XNB catalogs of the supplied Android reference.
Only aggregate counts/hashes are output; no game strings, assets, IDs or code are exported.
Requires Python 3.11+ and lz4. Supply the APKS and, when the APKS is truncated,
an independently recovered, verified split_content.apk.
Schema and exceptions are specific to Stardew Valley Android 1.6.15.3.
"""
import argparse, collections, hashlib, io, json, re, struct, zipfile, zlib, os
import lz4.block

def read7(f):
 n=0
 for i in range(5):
  b=f.read(1)
  if not b:raise EOFError()
  b=b[0];n|=(b&127)<<(7*i)
  if not b&128:return n
 raise ValueError('7bit')

def sread(f):
 n=read7(f); b=f.read(n)
 if len(b)!=n:raise EOFError()
 return b.decode('utf-8')

def u32(f):return struct.unpack('<I',f.read(4))[0]

def read_early_split(path, target):
    # APKS ZIP local entries are available before a truncated central directory.
    with open(path, 'rb') as f:
        while True:
            h = f.read(30)
            if len(h) != 30 or h[:4] != b'PK\x03\x04':
                raise ValueError("split local header unavailable")
            _,ver,flags,method,t,d,crc,cs,us,nm,extra = struct.unpack('<4s5H3I2H',h)
            name = f.read(nm).decode()
            f.read(extra)
            if flags & 8:
                if method != 8:
                    raise ValueError("unsupported streaming compression")
                dec = zlib.decompressobj(-15)
                out = io.BytesIO()
                while not dec.eof:
                    chunk=f.read(1<<20)
                    if not chunk:
                        raise ValueError("split truncated")
                    out.write(dec.decompress(chunk))
                f.seek(-len(dec.unused_data),1)
                sig=f.read(4)
                f.read(12 if sig==b'PK\x07\x08' else 8)
                data=out.getvalue()
            else:
                data=f.read(cs)
                if len(data)!=cs: raise ValueError("truncated split")
                data=zlib.decompress(data,-15) if method==8 else data
            if name==target:
                return data

def metadata(path):
    arm=zipfile.ZipFile(io.BytesIO(read_early_split(path,'split_config.arm64_v8a.apk')))
    blob=arm.read('lib/arm64-v8a/libassemblies.arm64-v8a.blob.so')
    off=blob.index(b'XABA')
    b=blob[off:]
    magic,version,count,indices,indexsize=struct.unpack_from('<5I',b)
    if (version,count,indices,indexsize)!=(0x80010002,65,130,1560):
        raise ValueError("unsupported assembly store")
    f=io.BytesIO(b);f.seek(20+indexsize+count*28)
    names=[f.read(u32(f)).decode() for _ in range(count)]
    i=names.index("StardewValley.GameData.dll")
    desc=struct.unpack_from('<7I',b,20+indexsize+28*i)
    raw=b[desc[1]:desc[1]+desc[2]]
    data=lz4.block.decompress(raw[12:],uncompressed_size=struct.unpack_from('<I',raw,8)[0]) if raw[:4]==b'XALZ' else raw
    if hashlib.sha256(data).hexdigest()!="045d6695f0af29f07cc1efd961316eb11f35cda6528f9c871acf413afd73653c":
        raise ValueError("unexpected GameData schema")
    return data

def init_types(dll):
    global streams, typedefs, typerefs, fields, counts
    m=dll.index(b'BSJB')
    f=io.BytesIO(dll);f.seek(m+12);vlen=u32(f);f.read(vlen)
    flags,num=struct.unpack('<HH',f.read(4))
    streams={}
    for j in range(num):
        offset,size=struct.unpack('<II',f.read(8));name=b''
        while (q:=f.read(1))!=b'\0':name+=q
        f.seek((f.tell()-m+3)//4*4+m)
        streams[name.decode()]=dll[m+offset:m+offset+size]
    t=streams['#~']
    _,major,minor,heap,_,valid,sortedmask=struct.unpack_from('<IBBBBQQ',t)
    if heap!=0:raise ValueError("unsupported heap widths")
    counts={};pos=24
    for j in range(64):
        if valid>>j&1:
            counts[j]=struct.unpack_from('<I',t,pos)[0];pos+=4
    if counts.get(0)!=1 or counts.get(1)!=38 or counts.get(2)!=170 or counts.get(4)!=1354 or counts.get(3,0)!=0:
        raise ValueError("unexpected metadata tables")
    pos+=counts[0]*10;typerefs=[]
    for i in range(counts[1]):
        scope,name,ns=struct.unpack_from('<HHH',t,pos);pos+=6
        typerefs.append(hstr(ns)+'.'+hstr(name))
    typedefs=[]
    for i in range(counts[2]):
        flags,name,ns,ext,fl,ml=struct.unpack_from('<I5H',t,pos);pos+=14
        typedefs.append((hstr(ns)+'.'+hstr(name),flags,ext,fl,ml))
    fields=[]
    for i in range(counts[4]):
        flags,name,sig=struct.unpack_from('<HHH',t,pos);pos+=6
        fields.append((hstr(name),flags,hblob(sig)))

def hstr(i):
 s=streams['#Strings'];return s[i:s.index(b'\0',i)].decode() if i else ''

def hblob(i):
 s=io.BytesIO(streams['#Blob']);s.seek(i)
 first=s.read(1)[0]
 n=first if first<128 else ((first&63)<<8)|s.read(1)[0] if first<192 else ((first&31)<<24)|int.from_bytes(s.read(3),'big')
 return s.read(n)

def typefields(name):
 for i,d in enumerate(typedefs):
  if d[0].endswith('.'+name):
   flds=fields[d[3]-1:typedefs[i+1][3]-1 if i+1<len(typedefs) else len(fields)]
   return d,flds

def ci(f):
 b=f.read(1)[0]
 if b<128:return b
 if b<192:return ((b&63)<<8)|f.read(1)[0]
 return ((b&31)<<24)|int.from_bytes(f.read(3),'big')

def tref(x):
 tag=x&3; rid=x>>2
 if tag==0:return typedefs[rid-1][0]
 if tag==1:return typerefs[rid-1]
 raise ValueError((tag,rid))

def sigtype(f):
 c=f.read(1)[0]
 if c in [2,8,12,13,14,28]:return {2:'bool',8:'int',12:'float',13:'double',14:'string',28:'System.Object'}[c]
 if c in [0x11,0x12]: return tref(ci(f))
 if c==0x1d:return ('System.Array',sigtype(f))
 if c==0x15:
  k=f.read(1)[0];name=tref(ci(f));n=ci(f)
  return (name,*[sigtype(f) for _ in range(n)])
 raise ValueError(c)

def schema(name):
 d,fs=typefields(name.split('.')[-1])
 res=[]
 for n,fl,s in fs:
  if fl&0x10:continue
  if n=='IdImpl':n='Id'
  elif n.startswith('<') and '>k__BackingField' in n:n=n[1:n.index('>')]
  elif fl&7!=6:continue
  assert s[0]==6
  res.append((n,sigtype(io.BytesIO(s[1:]))))
 # reflective property before public fields
 prop={n[1:n.index('>')] for n,fl,s in fs if n.startswith('<') and '>k__BackingField' in n}|({'Id'} if any(n=='IdImpl' for n,_,_ in fs) else set())
 res.sort(key=lambda x:x[0] not in prop)
 return (tref(d[2]) if d[2] else None,res)

oldschema=schema
def schema(ty):
 b,fs=oldschema(ty)
 if short(ty)=='ShopOwnerData':
  fs=[x for x in fs if x[0]!='Type']
  fs.insert(1,('Name','string'))
 return b,fs

def xnb(n):
 d=z.read(n)
 if d[:3]!=b'XNB':raise ValueError('XNB')
 if d[5]&0x80:raise ValueError('LZX')
 return lz4.block.decompress(d[14:],uncompressed_size=struct.unpack_from('<I',d,10)[0]) if d[5]&0x40 else d[10:]

def reader(n):
 f=io.BytesIO(xnb(n));r=[(sread(f),u32(f)) for _ in range(read7(f))];shared=read7(f);root=read7(f);return f,r,shared,root

def short(s):return s.split('.')[-1]

def typename(s):
 if isinstance(s,tuple):return short(s[0])+'['+','.join(typename(x) for x in s[1:])+']'
 return short(s)

def typematches(t,reader):
 n=typename(t)
 if t=='string':return '.StringReader' in reader
 if isinstance(t,tuple):
  return ('.ListReader' in reader if 'List`' in t[0] else '.DictionaryReader' in reader if 'Dictionary`' in t[0] else '.NullableReader' in reader) and all(typename(x).split('[')[0] in reader or (x=='string' and 'System.String' in reader) or (x=='int' and 'System.Int32' in reader) or (x=='float' and 'System.Single' in reader) for x in t[1:])
 return n in reader

oldmatch=typematches
def typematches(t,reader):
 if isinstance(t,tuple) and t[0]=='System.Array':return 'ArrayReader' in reader
 if isinstance(t,tuple) and t[0]=='System.Collections.Generic.List`1' and isinstance(t[1],tuple) and t[1][0]=='System.Array':return 'ListReader' in reader and '[]' in reader
 return oldmatch(t,reader)

valtypes={'Microsoft.Xna.Framework.Rectangle', 'bool', 'Microsoft.Xna.Framework.Point', 'double', 'Microsoft.Xna.Framework.Vector2', 'int', 'float'}
def isval(ty):
 if ty in valtypes:return True
 if isinstance(ty,tuple):return ty[0]=='System.Nullable`1'
 try:return schema(ty)[0]=='System.Enum'
 except:return False

def prim(f,fmt):
 n=struct.calcsize(fmt);buf=f.read(n)
 if len(buf)!=n:raise EOFError()
 x=struct.unpack(fmt,buf)
 return x[0] if len(x)==1 else x

def parseval(f,ty,rr,path='',inline=False):
 if not inline and not isval(ty):
  marker=read7(f)
  if marker==0:return None
  if not 1<=marker<=len(rr) or not typematches(ty,rr[marker-1][0]):raise ValueError(('marker',f.tell()-1,path,typename(ty),marker,rr[marker-1][0][:100] if 1<=marker<=len(rr) else None))
 if ty=='string':return sread(f)
 if ty in ('int','float','double','bool'):
  v=prim(f,{'int':'<i','float':'<f','double':'<d','bool':'<B'}[ty])
  if ty=='bool' and v not in [0,1]:raise ValueError(('bool',path,f.tell(),v))
  return v
 if ty in valtypes:return prim(f,{'Microsoft.Xna.Framework.Rectangle':'<4i','Microsoft.Xna.Framework.Point':'<2i','Microsoft.Xna.Framework.Vector2':'<2f'}[ty])
 if isinstance(ty,tuple):
  k=ty[0]
  if k=='System.Nullable`1':
   has=prim(f,'<B')
   if has not in [0,1]:raise ValueError(('nullable',path,f.tell(),has))
   return parseval(f,ty[1],rr,path,True) if has else None
  cnt=u32(f)
  if cnt>10000:raise ValueError(('count',path,f.tell(),cnt))
  if k=='System.Collections.Generic.List`1':return [parseval(f,ty[1],rr,path+'[]') for i in range(cnt)]
  if k=='System.Collections.Generic.Dictionary`2':
   out={}
   for i in range(cnt):
    key=parseval(f,ty[1],rr,path+'.key')
    if key is None or key in out:raise ValueError(('key',path,f.tell()))
    out[key]=parseval(f,ty[2],rr,path+'.val')
   return out
  raise ValueError(ty)
 base,fs=schema(ty)
 if base=='System.Enum':return prim(f,'<i')
 out={}
 if base not in ['System.Object',None]:
  out=parseval(f,base,rr,path+'.base',True)
 for n,t in fs:out[n]=parseval(f,t,rr,path+'.'+n)
 return out

oldparseval=parseval
def parseval(f,ty,rr,path='',inline=False):
 if isinstance(ty,tuple) and ty[0]=='System.Array':
  marker=read7(f)
  if marker==0:return None
  if not 1<=marker<=len(rr) or not typematches(ty,rr[marker-1][0]):raise ValueError(('array marker',path,marker))
  cnt=u32(f)
  if cnt>10000:raise ValueError(('array len',path,cnt))
  return [parseval(f,ty[1],rr,path+'[]') for i in range(cnt)]
 if ty=='System.Object':
  marker=read7(f)
  if not marker:return None
  raise ValueError(('object not null',path,marker))
 return oldparseval(f,ty,rr,path,inline)

def decode(n,ty,rootlist=False):
 f,r,shared,root=reader('assets/Content/Data/'+n+'.xnb')
 cnt=u32(f);out=[];keys=set()
 for j in range(cnt):
  key=j if rootlist else parseval(f,'string',r,f'{n}[{j}].key')
  if key is None or key in keys:raise ValueError('duplicate/root null')
  keys.add(key)
  v=parseval(f,ty,r,f'{n}[{j}]')
  out.append(v)
 assert f.tell()==len(f.getvalue()),(f.tell(),len(f.getvalue()))
 assert shared==0
 return out

def audit(apks,content):
    global z
    dll=metadata(apks)
    init_types(dll)
    if content:
        if hashlib.file_digest(open(content,'rb'),'sha256').hexdigest()!="a90797b428249e040ecfc724168ba1310858855990136b5f813da6d456872d25":
            raise ValueError("unexpected retained content split hash")
        z=zipfile.ZipFile(content)
    else:
        data=read_early_split(apks,'split_content.apk')
        if hashlib.sha256(data).hexdigest()!="a90797b428249e040ecfc724168ba1310858855990136b5f813da6d456872d25":
            raise ValueError("unexpected content split hash")
        z=zipfile.ZipFile(io.BytesIO(data))
    result={"catalogs":{},"complex":0,"primitive":0,"records_and_root_objects":0,"errors":[]}
    for path in sorted(z.namelist()):
        if not re.fullmatch(r'assets/Content/Data/[^/.]+\.xnb',path):
            continue
        name=path.rsplit('/',1)[1][:-4]
        try:
            f,r,shared,root=reader(path)
            assert shared==0 and root==1
            r0=r[0][0]
            cls=re.findall(r'(StardewValley\.GameData\.[\w.+]+),',r0)
            kind='dictionary' if 'DictionaryReader' in r0 else 'list' if 'ListReader' in r0 else 'singleton'
            if cls:
                ty=cls[0]
                if kind=='singleton':
                    v=parseval(f,ty,r,name,True)
                    assert f.tell()==len(f.getvalue())
                    n=1
                else:
                    n=len(decode(name,ty,kind=='list'))
                result['complex']+=1
            else:
                assert kind=='dictionary' and 'System.String,' in r0
                keytype='int' if r0.startswith('Microsoft.Xna.Framework.Content.DictionaryReader`2[[System.Int32,') else 'string'
                n=u32(f);keys=set()
                for i in range(n):
                    key=parseval(f,keytype,r,name+'.key')
                    assert key is not None and key not in keys
                    keys.add(key)
                    assert parseval(f,'string',r,name+'.value') is not None
                assert f.tell()==len(f.getvalue())
                result['primitive']+=1
            result['catalogs'][name]={'records':n,'kind':kind,'readers':len(r),'decoded_bytes':len(f.getvalue()),'sha256':hashlib.sha256(z.read(path)).hexdigest(),'unconsumed_bytes':0}
            result['records_and_root_objects']+=n
        except Exception as e:
            # Do not emit strings from data or exception details with original values.
            result['errors'].append({'catalog':name,'error_type':type(e).__name__})
    return result

if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('apks')
    ap.add_argument('--content')
    args=ap.parse_args()
    report=audit(args.apks,args.content)
    print(json.dumps(report,indent=2,ensure_ascii=False))
    raise SystemExit(1 if report['errors'] else 0)
