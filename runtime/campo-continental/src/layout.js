/* World pixels. Roofs, collision, door thresholds and floor use the same plan. */
const FIELD_BUILDINGS = [
    {id:'casa', label:'Casa', x:798,y:372,hw:66,depth:27, cover:101,
        corners:[[699,337],[788,371],[895,304],[808,268]], door:[.38,.71],
        furniture:[[.73,.75,28,16,'cama'],[.30,.73,19,13,'mesa'],[.82,.30,11,10,'baú']]},
    {id:'celeiro', label:'Celeiro', x:1070,y:362,hw:78,depth:31, cover:111,
        corners:[[965,308],[1070,361],[1176,299],[1072,248]], door:[.32,.67],
        furniture:[[.24,.72,23,15,'feno'],[.78,.70,16,14,'caixas'],[.79,.30,20,12,'feno']]},
    {id:'galinheiro', label:'Galinheiro', x:915,y:315,hw:34,depth:21, cover:35,
        corners:[[876,300],[923,315],[958,290],[911,276]], door:[.34,.79],
        furniture:[[.69,.69,14,9,'ninho']]},
    {id:'deposito', label:'Depósito', x:990,y:242,hw:38,depth:22, cover:39,
        corners:[[944,227],[991,242],[1037,214],[990,199]], door:[.28,.70],
        furniture:[[.27,.73,13,10,'caixas'],[.73,.65,15,13,'baú']]}
];
const FIELD_PATHS = [
    [[747,387],[746,375],[747,355]], [[1041,458],[1038,396],[1024,355],[1017,334]],
    [[914,452],[915,371],[899,326],[902,309]], [[915,371],[927,294],[948,260],[967,235]],
    [[783,401],[767,451],[748,468]]
];
const fieldPoint = (a,b,t) => [a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t];
function fieldLocal(building,u,v) {
    const [a,b,c,d]=building.corners;
    return fieldPoint(fieldPoint(a,b,u),fieldPoint(d,c,u),v);
}
// Ground contact of a facade column. Above it, the wall can occlude
// an actor; below it, the actor's feet are in front of the facade.
function fieldFacadeDepth(building,x){
    const [left,front,right]=building.corners;
    const [a,b]=x<=front[0]?[left,front]:[front,right];
    const t=Math.max(0,Math.min(1,(x-a[0])/(b[0]-a[0])));
    return a[1]+(b[1]-a[1])*t;
}
const buildingColumns=new WeakMap();
function fieldBuildingLayers(building,image,rect,x,y){
    const [sx,sy,w,h]=rect;
    let columns=buildingColumns.get(building);
    if(!columns){
        columns=[];
        for(let i=0;i<w;i+=3){
            const width=Math.min(3,w-i);
            columns.push({offset:i,rect:[sx+i,sy,width,h],
                y:fieldFacadeDepth(building,x+i+width/2)});
        }
        buildingColumns.set(building,columns);
    }
    const left=Math.round(x-camera.x),top=Math.round(y-camera.y);
    return columns.filter(c=>left+c.offset+3>0&&left+c.offset<fieldCanvas.width)
        .map(c=>({y:c.y,draw:g=>worldSprite(g,image,c.rect,left+c.offset,top,c.rect[2],h)}));
}
function fieldSegmentDistance(x,y,a,b) {
    const dx=b[0]-a[0],dy=b[1]-a[1];
    const u=Math.max(0,Math.min(1,((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy)));
    const p=fieldPoint(a,b,u);
    return Math.hypot(x-p[0],y-p[1]);
}
function fieldInside(building,x,y,margin=0) {
    return building.corners.every((p,i)=>{
        const q=building.corners[(i+1)%4],dx=q[0]-p[0],dy=q[1]-p[1];
        return dy*(x-p[0])-dx*(y-p[1])>=margin*Math.hypot(dx,dy);
    });
}
for(const b of FIELD_BUILDINGS){
    const [a,f,c,d]=b.corners;
    const l=fieldLocal(b,b.door[0],0),r=fieldLocal(b,b.door[1],0);
    b.walls=[[a,l],[r,f],[f,c],[c,d],[d,a]];
    b.objects=b.furniture.map(([u,v,w,h,kind])=>{
        const [x,y]=fieldLocal(b,u,v);
        return {x,y,w,h,kind};
    });
}
function fieldBuildingBlocked(b,x,y) {
    if(Math.abs(x-b.x)>135||Math.abs(y-b.y)>125)return false;
    return b.walls.some(([a,c])=>fieldSegmentDistance(x,y,a,c)<3.5)||
        b.objects.some(o=>Math.abs(o.x-x)<o.w/2+2&&y>o.y-o.h/2-2&&y<o.y+2);
}
function fieldRoomAt(x,y,previous=null) {
    return FIELD_BUILDINGS.find(b=>fieldInside(b,x,y,b===previous?-2:2))??null;
}
function fieldLine(g,points) {
    g.beginPath();
    for(const [i,[x,y]] of points.entries())i?g.lineTo(Math.round(x),Math.round(y)):g.moveTo(Math.round(x),Math.round(y));
}
function fieldFill(g,points,color) {
    fieldLine(g,points);
    g.closePath();
    g.fillStyle=color;
    g.fill();
}
function fieldPaintPaths(g) {
    g.lineJoin='round';
    g.lineCap='round';
    for(const [width,color] of [[17,'#928356'],[12,'#baaa78'],[3,'#c9b887']]){
        g.lineWidth=width;
        g.strokeStyle=color;
        for(const path of FIELD_PATHS){fieldLine(g,path);g.stroke()}
    }
}
function fieldWall(g,a,b,height,wood,edge) {
    const top=p=>[p[0],p[1]-height];
    fieldFill(g,[a,b,top(b),top(a)],wood);
    g.strokeStyle=edge;
    g.lineWidth=1;
    fieldLine(g,[a,top(a),top(b),b]);g.stroke();
    for(let y=5;y<height;y+=5){
        fieldLine(g,[[a[0],a[1]-y],[b[0],b[1]-y]]);g.stroke();
    }
}
function fieldPaintRoom(g,b) {
    g.save();
    g.translate(-camera.x,-camera.y);
    const [a,f,c,d]=b.corners;
    const floor=b.id==='celeiro'?'#a18659':'#a68a61';
    fieldFill(g,b.corners,floor);
    for(let k=0;k<14;k++){
        const left=fieldLocal(b,k/14,0),right=fieldLocal(b,k/14,1);
        g.strokeStyle=k%3?'#786046':'#d2b385';
        g.lineWidth=1;
        fieldLine(g,[left,right]);g.stroke();
        for(let j=1;j<4;j++){
            const v=(j+.18*(k%3))/4.4;
            fieldLine(g,[fieldLocal(b,k/14,v),fieldLocal(b,(k+1)/14,v)]);g.stroke();
        }
    }
    fieldWall(g,d,c,18,'#775e47','#564737');
    fieldWall(g,a,d,15,'#937556','#654d38');
    for(const u of [.16,.48,.81]){
        const [x,y]=fieldLocal(b,u,1);
        g.fillStyle='#b49971';g.fillRect(Math.round(x)-1,Math.round(y)-17,3,17);
        g.fillStyle='#513e32';g.fillRect(Math.round(x)+1,Math.round(y)-17,1,17);
    }
    fieldWall(g,f,c,5,'#75563c','#533e30');
    const l=fieldLocal(b,b.door[0],0),r=fieldLocal(b,b.door[1],0);
    fieldWall(g,a,l,4,'#92724c','#533e30');
    fieldWall(g,r,f,4,'#92724c','#533e30');
    g.strokeStyle='#d6b77f';g.lineWidth=3;fieldLine(g,[l,r]);g.stroke();
    g.restore();
}
function fieldPaintOutbuilding(g,b) {
    g.save();g.translate(-camera.x,-camera.y);
    const [a,f,c,d]=b.corners,h=b.cover;
    const top=([x,y])=>[x,y-h];
    const e=fieldPoint(a,f,.5), ridge=[e[0],e[1]-h-8];
    const back=fieldPoint(d,c,.5), end=[back[0],back[1]-h-8];
    const barn=b.id==='galinheiro';
    fieldWall(g,f,c,h,barn?'#8a6750':'#726b55','#4d4837');
    fieldWall(g,a,f,h,barn?'#ad8b60':'#938362','#604c36');
    fieldFill(g,[top(a),ridge,top(f)],barn?'#b29670':'#a08e71');
    fieldFill(g,[top(a),ridge,end,top(d)],'#625f52');
    fieldFill(g,[ridge,top(f),top(c),end],'#46493c');
    g.strokeStyle='#7f7962';g.lineWidth=1;
    for(let i=0;i<=8;i++){
        const u=i/8;
        fieldLine(g,[fieldPoint(ridge,end,u),fieldPoint(top(f),top(c),u)]);g.stroke();
    }
    const l=fieldLocal(b,b.door[0],0),r=fieldLocal(b,b.door[1],0);
    fieldWall(g,l,r,21,'#322d25','#46392b');
    g.restore();
}
function fieldFurniture(g,o) {
    const x=Math.round(o.x-camera.x-o.w/2),y=Math.round(o.y-camera.y),w=o.w,h=o.h;
    const palette={cama:['#514736','#d5bd89','#7d6149'],mesa:['#58402d','#b88f60','#765436'],
        'baú':['#4f422d','#b1925d','#7e623d'],caixas:['#5e4831','#ab8054','#816347'],
        feno:['#7e6839','#c1a363','#a58748'],ninho:['#66543b','#c39b63','#986e4f']}[o.kind];
    g.fillStyle='#2828254f';g.fillRect(x-2,y-3,w+4,5);
    g.fillStyle=palette[0];g.fillRect(x,y-h,w,h);
    g.fillStyle=palette[1];g.fillRect(x+1,y-h+1,w-2,Math.ceil(h*.53));
    g.fillStyle=palette[2];g.fillRect(x+2,y-Math.floor(h*.40),w-4,Math.floor(h*.34));
    g.fillStyle=palette[0];
    for(let i=4;i<w-3;i+=5)g.fillRect(x+i,y-Math.floor(h*.39),1,Math.floor(h*.39));
    if(o.kind==='cama'){g.fillStyle='#e6d4b1';g.fillRect(x+2,y-h+2,6,5);}
    if(o.kind==='baú'){g.fillStyle='#d5b86f';g.fillRect(x+Math.floor(w/2),y-5,2,3);}
}


const FIELD_SHORE = [[215,-1,'junco'],[264,1,'taboa'],[348,1,'junco'],
    [476,-1,'taboa'],[542,1,'junco'],[618,-1,'taboa'],[731,1,'taboa']];
const FIELD_MARKERS = [{x:679,y:407,dir:-1},{x:948,y:439,dir:1},{x:762,y:463,dir:1}];
const shoreArt=Object.fromEntries(Object.entries({
    junco:'data:image/png;base64,@@CANDIDATE:junco.png@@',
    taboa:'data:image/png;base64,@@CANDIDATE:taboa.png@@'
}).map(([key,src])=>{
    const image=new Image();
    image.addEventListener('load',()=>{if(typeof schedule==='function')schedule()});
    image.src=src;
    return [key,image];
}));
function fieldGroundDetails(){
    const shore=FIELD_SHORE.map(([y,side,key])=>{
        const x=riverX(y)+side*(riverWidth(y)+4),image=shoreArt[key];
        return {y,draw:g=>{
            if(image.naturalWidth)worldSprite(g,image,[0,0,24,28],
                Math.round(x-camera.x-8),Math.round(y-camera.y-17),16,18);
        }};
    });
    const signs=FIELD_MARKERS.map(({x,y,dir})=>({y,draw:g=>{
        const sx=Math.round(x-camera.x),sy=Math.round(y-camera.y);
        g.fillStyle='#493e2e';g.fillRect(sx-1,sy-14,3,14);
        g.fillRect(sx-8,sy-18,16,8);
        g.fillStyle='#a58355';g.fillRect(sx-7,sy-17,14,6);
        g.fillStyle='#ecd1a0';g.fillRect(sx-4,sy-15,8,2);
        g.fillRect(sx+dir*3,sy-16,2,4);
    }}));
    return [...shore,...signs];
}

function fieldLegacyPosition(point){
    if(!point||!Number.isFinite(point.x)||!Number.isFinite(point.y))return;
    if(!FIELD_BUILDINGS.some(b=>fieldInside(b,point.x,point.y,-4)))return;
    const x=point.x,y=point.y;
    for(let radius=0;radius<=104;radius+=2){
        for(let i=0;i<24;i++){
            const angle=i*Math.PI/12,px=x+Math.cos(angle)*radius,py=y+Math.sin(angle)*radius;
            if(!blocked(px,py)&&!FIELD_BUILDINGS.some(b=>fieldInside(b,px,py,-3))){
                Object.assign(point,{x:px,y:py});
                return;
            }
        }
    }
}