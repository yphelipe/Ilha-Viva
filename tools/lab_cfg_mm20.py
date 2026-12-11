#!/usr/bin/env python3
"""Aggregate control-flow and exception-table audit of an authorized Android ARM64 split.
Requires Python 3.10+, lz4. No proprietary instructions, method names, or code are exported.
Run without -O: assertions are integrity gates.
"""
import argparse, collections, hashlib, io, json, struct, zipfile
from collections import Counter, deque
import lz4.block

EXPECTED_SPLIT_SHA = "efa488b4ba5d5bead3924276a565eb992f022e11e03c7688b6921a484612eeb3"
EXPECTED_ASSEMBLY_SHA = "09a67870cbc4a31fa255b534012f3f55809725c5588892c2431eadfcd71cfbee"

def read_main(path):
    with open(path, "rb") as f:
        h=hashlib.sha256()
        while chunk:=f.read(1<<20):h.update(chunk)
    if h.hexdigest()!=EXPECTED_SPLIT_SHA:raise ValueError("Unexpected ARM64 split")
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        blob=z.read("lib/arm64-v8a/libassemblies.arm64-v8a.blob.so")
    st=blob[blob.index(b"XABA"):]
    assert struct.unpack_from("<5I",st)==(0x41424158,0x80010002,65,130,1560)
    f=io.BytesIO(st);f.seek(20+1560+65*28)
    names=[f.read(struct.unpack("<I",f.read(4))[0]).decode("utf8") for _ in range(65)]
    i=names.index("StardewValley.dll")
    desc=struct.unpack_from("<7I",st,20+1560+i*28)
    raw=st[desc[1]:desc[1]+desc[2]]
    data=lz4.block.decompress(raw[12:],uncompressed_size=struct.unpack_from("<I",raw,8)[0]) if raw[:4]==b"XALZ" else raw
    if hashlib.sha256(data).hexdigest()!=EXPECTED_ASSEMBLY_SHA:raise ValueError("Unexpected assembly")
    return data

def parse_cli(d):
    pe=struct.unpack_from('<I',d,0x3c)[0]; assert d[pe:pe+4]==b'PE\0\0'
    nsec=struct.unpack_from('<H',d,pe+6)[0]
    optsz=struct.unpack_from('<H',d,pe+20)[0]
    opt=pe+24; magic=struct.unpack_from('<H',d,opt)[0]
    sections=[struct.unpack_from('<4I',d,opt+optsz+40*i+8) for i in range(nsec)]
    def off(r):
        for vs,va,rs,rp in sections:
            if va<=r<va+max(vs,rs) and r-va<rs:return rp+r-va
        raise ValueError('RVA outside file')
    cli_rva=struct.unpack_from('<I',d,opt+(96 if magic==0x10b else 112)+14*8)[0]
    cli=off(cli_rva); md=off(struct.unpack_from('<I',d,cli+8)[0])
    assert d[md:md+4]==b'BSJB'
    f=io.BytesIO(d);f.seek(md+12); vlen=struct.unpack('<I',f.read(4))[0];f.read(vlen)
    flags,num=struct.unpack('<HH',f.read(4));streams={}
    for j in range(num):
        o,s=struct.unpack('<II',f.read(8));name=b''
        while (q:=f.read(1))!=b'\0':
            if not q: raise EOFError
            name+=q
        f.seek((f.tell()-md+3)//4*4+md)
        streams[name.decode()]=d[md+o:md+o+s]
    t=streams.get('#~',streams.get('#-'))
    _,major,minor,heap,_,valid,sortedmask=struct.unpack_from('<IBBBBQQ',t)
    counts={};pos=24
    for j in range(64):
        if valid>>j&1:
            counts[j]=struct.unpack_from('<I',t,pos)[0];pos+=4
    # ECMA-335 coded index tag widths, table numbers
    coded={'ResolutionScope':(2,[0,26,35,1]),'TypeDefOrRef':(2,[2,1,27]),
           'MemberRefParent':(3,[2,1,26,6,27]),'HasConstant':(2,[4,8,23]),
           'HasCustomAttribute':(5,[6,4,1,2,8,9,10,0,14,23,20,17,26,27,32,35,38,39,40,42,44,43]),
           'CustomAttributeType':(3,[6,10]),'HasFieldMarshal':(1,[4,8]),'HasDeclSecurity':(2,[2,6,32]),
           'HasSemantics':(1,[20,23]),'MethodDefOrRef':(1,[6,10]),'MemberForwarded':(1,[4,6]),
           'Implementation':(2,[38,35,39]),'TypeOrMethodDef':(1,[2,6])}
    schema={
        0:['h','s','g','g','g'],1:['ResolutionScope','s','s'],2:['i','s','s','TypeDefOrRef',4,6],
        3:[4],4:['h','s','b'],5:[6],6:['i','h','h','s','b',8],7:[8],8:['h','h','s'],
        9:[2,'TypeDefOrRef'],10:['MemberRefParent','s','b'],11:['h','HasConstant','b'],
        12:['HasCustomAttribute','CustomAttributeType','b'],13:['HasFieldMarshal','b'],
        14:['h','HasDeclSecurity','b'],15:['h','i',2],16:['i',4],17:['b'],
        18:[2,20],19:[20],20:['h','s','TypeDefOrRef'],21:[2,23],22:[23],23:['h','s','b'],
        24:['h',6,'HasSemantics'],25:[2,'MethodDefOrRef','MethodDefOrRef'],26:['s'],27:['b'],
        28:['h','MemberForwarded','s',26],29:['i',4],30:['i','i'],31:['i'],
        32:['i','h','h','h','h','i','b','s','s'],33:['i'],34:['i','i','i'],
        35:['h','h','h','h','i','b','s','s','b'],36:['i',35],37:['i','i','i',35],
        38:['i','s','b'],39:['i','i','s','s','Implementation'],40:['i','i','s','Implementation'],
        41:[2,2],42:['h','h','TypeOrMethodDef','s'],43:['MethodDefOrRef','b'],44:[42,'TypeDefOrRef']}
    def width(k):
        if k=='i':return 4
        if k=='h':return 2
        if k in ['s','g','b']:return 4 if heap&{'s':1,'g':2,'b':4}[k] else 2
        if isinstance(k,int):return 4 if counts.get(k,0)>=65536 else 2
        bits,ts=coded[k];return 4 if max((counts.get(x,0) for x in ts),default=0)>=1<<(16-bits) else 2
    tables={}
    for j,c in counts.items():
        fmt='<'+''.join('H' if width(k)==2 else 'I' for k in schema[j]);sz=struct.calcsize(fmt)
        tables[j]=list(struct.iter_unpack(fmt,t[pos:pos+c*sz]));pos+=c*sz
    def string(k):
        a=streams['#Strings']
        return a[k:a.index(b'\0',k)].decode('utf-8') if k else ''
    td=[(string(r[2]),string(r[1]),r[4],r[5]) for r in tables[2]]
    tr=[(string(r[2]),string(r[1])) for r in tables[1]]
    owners=[0]*(len(tables[6])+1)
    for i,(_,_,_,m) in enumerate(td):
        stop=td[i+1][3] if i+1<len(td) else len(tables[6])+1
        for rid in range(m,stop):owners[rid]=i
    methods=[]
    for rid,(rva,impl,flags,name,sg,params) in enumerate(tables[6],1):
        ns,ty,*_=td[owners[rid]]
        methods.append((rid,ns,ty,string(name),rva,impl,flags))
    return {'counts':counts,'tables':tables,'strings':string,'methods':methods,'td':td,'tr':tr,'off':off,'streams':streams,'dll':d}

def get_body(md,rva):
    d=md['dll'];o=md['off'](rva); first=d[o]
    if first&3==2:
        sz=first>>2;start=o+1
    elif first&3==3:
        fl,stack,sz,localsig=struct.unpack_from('<HHII',d,o); start=o+4*(fl>>12)
        if start<o+12:raise ValueError('fat size')
    else:raise ValueError('bad header')
    if start+sz>len(d):raise ValueError('bad body')
    return d[start:start+sz]

ops={}
for k in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 37, 38, 42, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 118, 122, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 142, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 179, 180, 181, 182, 183, 184, 185, 186, 195, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 223, 224, 65024, 65025, 65026, 65027, 65028, 65029, 65039, 65041, 65043, 65044, 65047, 65048, 65050, 65053, 65054]: ops[k]=(0,'plain')
for k in [14, 15, 16, 17, 18, 19, 31, 65042]: ops[k]=(1,'plain')
for k in [32, 34]: ops[k]=(4,'plain')
for k in [33, 35]: ops[k]=(8,'plain')
for k in [39, 40, 111, 115, 65030, 65031]: ops[k]=(4,'method')
for k in [41]: ops[k]=(4,'sig')
for k in [43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 222]: ops[k]=(1,'branch')
for k in [56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 221]: ops[k]=(4,'branch')
for k in [69]: ops[k]=(None,'switch')
for k in [112, 113, 116, 117, 121, 129, 140, 141, 143, 163, 164, 165, 194, 198, 65045, 65046, 65052]: ops[k]=(4,'type')
for k in [114]: ops[k]=(4,'string')
for k in [123, 124, 125, 126, 127, 128]: ops[k]=(4,'field')
for k in [208]: ops[k]=(4,'tok')
for k in [65033, 65034, 65035, 65036, 65037, 65038]: ops[k]=(2,'plain')

def instructions_cfg(code):
    i=0; records=[]
    while i<len(code):
        start=i; op=code[i]; i+=1
        if op==0xfe: op=0xfe00+code[i]; i+=1
        n,kind=ops[op]
        targets=()
        tok=None
        if kind=='switch':
            k=struct.unpack_from('<I',code,i)[0]; i+=4
            end=i+4*k
            assert end<=len(code)
            targets=tuple(end+v[0] for v in struct.iter_unpack('<i',code[i:end])); i=end
        else:
            end=i+n
            assert end<=len(code)
            if kind=='branch':targets=(end+int.from_bytes(code[i:end],'little',signed=True),)
            if kind=='method':tok=struct.unpack_from('<I',code,i)[0]
            i=end
        records.append((start,i,op,targets,tok))
    return records

def eh_clauses(md,rva,code_length,starts):
    data=md['dll']; p=md['off'](rva)
    if data[p]&3==2:return [],0
    flags,maxstack,sz,ls=struct.unpack_from('<HHII',data,p)
    assert sz==code_length
    if ls: assert ls>>24==17 and 0<(ls&0xffffff)<=md['counts'].get(17,0)
    if not flags&8:return [],0
    pos=(p+4*(flags>>12)+sz+3)&~3; result=[]; sections=0
    ends=starts|{sz}
    while True:
        kind=data[pos]; fat=bool(kind&64); more=bool(kind&128)
        assert kind&63==1, ('section kind',kind)
        length=int.from_bytes(data[pos+1:pos+4],'little') if fat else data[pos+1]
        step=24 if fat else 12
        assert length>=4 and (length-4)%step==0 and pos+length<=len(data)
        for o in range(pos+4,pos+length,step):
            if fat:f,to,tl,ho,hl,extra=struct.unpack_from('<6I',data,o)
            else:f,to,tl,ho,hl,extra=struct.unpack_from('<HHBHB I'.replace(' ',''),data,o)
            assert f in (0,1,2,4),('flag',f)
            assert tl>0 and hl>0
            assert to in starts and ho in starts and to+tl in ends and ho+hl in ends, ('boundary',to,tl,ho,hl)
            if f==0:assert extra>>24 in (1,2,27) and 0<(extra&0xffffff)<=md['counts'].get(extra>>24,0)
            elif f==1:assert extra in starts and extra<ho
            else:assert extra==0
            result.append((f,to,tl,ho,hl,extra))
        sections+=1
        pos=(pos+length+3)&~3
        if not more:break
    return result,sections

TERMINATORS={65041, 65050, 42, 39, 122, 220}
UNCONDITIONAL={56, 43, 221, 222}
def cfg_for(md,rva):
    code=get_body(md,rva); ins=instructions_cfg(code)
    assert ins
    starts={a[0] for a in ins}
    eh,sections=eh_clauses(md,rva,len(code),starts)
    leaders={0}; branching=0; backwards=0
    for pos,end,op,targets,tok in ins:
        if targets or op in TERMINATORS or op==0x45:
            leaders.update(targets)
            if end<len(code):leaders.add(end)
        branching+=len(targets);backwards+=sum(t<=pos for t in targets)
    for f,to,tl,ho,hl,extra in eh:
        leaders.update([to,ho])
        if to+tl<len(code):leaders.add(to+tl)
        if ho+hl<len(code):leaders.add(ho+hl)
        if f==1:leaders.add(extra)
    assert leaders<=starts
    blocks={};current=None
    for item in ins:
        if item[0] in leaders:current=item[0];blocks[current]=[]
        blocks[current].append(item)
    edges={}
    for pos,block in blocks.items():
        _,end,op,targets,_=block[-1]
        nxt=set(targets)
        if op not in TERMINATORS and op not in UNCONDITIONAL and end<len(code):nxt.add(end)
        assert nxt<=leaders
        edges[pos]=nxt
    # Normal-flow graph only; seed handlers as independent entries, not modeled exception dispatch.
    seed={0}|{h[3] for h in eh}|{h[5] for h in eh if h[0]==1}
    reach=set(seed);q=list(seed)
    while q:
        a=q.pop()
        for v in edges[a]:
            if v not in reach:reach.add(v);q.append(v)
    # Kahn: any remaining vertices indicate a directed cycle in the graph.
    deg={a:0 for a in reach}
    for a in reach:
        for v in edges[a]:deg[v]+=1
    q=deque(a for a,d in deg.items() if not d); visited=0
    while q:
        a=q.popleft();visited+=1
        for v in edges[a]:
            deg[v]-=1
            if deg[v]==0:q.append(v)
    return dict(instructions=len(ins),blocks=len(blocks),edges=sum(map(len,edges.values())),branch_targets=branching,backward_targets=backwards,has_cycle=int(visited<len(reach)),unreachable_blocks=len(blocks)-len(reach),eh=len(eh),eh_sections=sections,eh_kinds=Counter(h[0] for h in eh)),blocks,edges,eh


def audit(path):
    md=parse_cli(read_main(path)); totals=Counter();errors=[]
    for rid,ns,ty,name,rva,impl,flags in md["methods"]:
        if not rva:continue
        try:
            v,*_=cfg_for(md,rva)
            totals.update({k:n for k,n in v.items() if k!="eh_kinds"})
            totals.update({"methods":1,"with_eh":bool(v["eh"]),"with_backward_branch":bool(v["backward_targets"]),"with_unreachable":bool(v["unreachable_blocks"])})
            for k,n in v["eh_kinds"].items():totals[f"eh_kind_{k}"]+=n
        except Exception as ex:
            errors.append((rid,type(ex).__name__))
    return {"declared_methods":len(md["methods"]), "totals":dict(totals),"errors":len(errors),"error_categories":dict(Counter(x[1] for x in errors))}

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("arm64_split")
    a=p.parse_args()
    result=audit(a.arm64_split)
    print(json.dumps(result,indent=2))
    raise SystemExit(1 if result["errors"] else 0)
