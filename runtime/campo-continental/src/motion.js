/* A daily transaction provides routes. Playback samples them without
   mutating ecological positions, stock or save state. */
const MOTION_SECONDS = 4;
const MOTION_REVEAL = 2.9;

function motionActors(f) {
    return [...faunaVisible(f),...f.forest.animals,
        ...(f.predation.fox.alive?[{...f.predation.fox,kind:'fox',id:0}]:[])];
}
function motionDepartures(prior,f){
    const living=new Set(motionActors(f).map(a=>a.kind+':'+a.id));
    const deaths=new Map(f.predation.carcasses.map(a=>[a.id,a]));
    return prior.map(a=>{
        const carcass=deaths.get(a.id);
        if(living.has(a.kind+':'+a.id)||!carcass)return a;
        const path=fwTravel(a,carcass,250).path;
        return {...a,...path.at(-1),action:'rest',departure:true,
            route:a.kind==='fox'?path:[{path,action:'rest',face:a.face}]};
    });
}
function motionAge(now=performance.now()) {
    return lvMotion?Math.max(0,(now-lvMotion.start)/1000):MOTION_SECONDS;
}
function motionRoute(animal,elapsed) {
    const routes=animal.route;
    if(elapsed>=MOTION_SECONDS||!routes.length){
        return {x:animal.x,y:animal.y,face:animal.face,
            action:animal.action==='walk'?'rest':animal.action,lift:0};
    }
    const duration=(animal.departure?MOTION_REVEAL:MOTION_SECONDS)/routes.length;
    const i=Math.min(routes.length-1,Math.floor(elapsed/duration));
    const route=routes[i], fraction=Math.min(1,(elapsed-i*duration)/(duration*.86));
    const point=lvInterpolate(route.path,fraction);
    const moving=fraction<1&&route.path.length>1;
    const lift=moving&&animal.kind==='cardinal'?Math.sin(Math.PI*fraction)*18:
        !moving&&animal.response==='canopy'?7:0;
    return {...point,face:moving?(point.face??route.face):route.face,
        action:moving?'walk':route.action==='walk'?'rest':route.action,lift};
}
function motionFauna(current,kind,elapsed){
    if(!lvMotion||elapsed>=MOTION_REVEAL)return current;
    const prior=lvMotion.prior.filter(a=>kind(a.kind));
    const existing=new Set(current.map(a=>a.id));
    const previous=new Set(prior.map(a=>a.id));
    return [...current.filter(a=>previous.has(a.id)),
        ...prior.filter(a=>!existing.has(a.id)).map(a=>a.departure?a:{...a,route:[],action:'rest'})];
}

const FAUNA_SIGHT={rabbit:65,squirrel:85,cardinal:70,hen:72,rooster:72,cow:48,fox:210};
function faunaPerceives(observer,target,range){
    return target?.alive!==false&&Boolean(target)&&
        Math.hypot(target.x-observer.x,target.y-observer.y)<=range&&lvClear(observer,target);
}
function faunaAlert(a,fox,day,radius=FAUNA_SIGHT[a.kind]) {
    const held=a.alertUntil>=day;
    const visible=faunaPerceives(a,fox,radius*(held?1.25:1));
    if(visible)a.alertUntil=day+1;
    return visible;
}
function wildlifeRefuge(a,fox,sites,budget){
    const options=sites.filter(p=>Math.hypot(a.x-p.x,a.y-p.y)<budget&&
        Math.hypot(p.x-fox.x,p.y-fox.y)>Math.hypot(a.x-fox.x,a.y-fox.y)+8)
        .sort((p,q)=>Math.hypot(a.x-p.x,a.y-p.y)-Math.hypot(a.x-q.x,a.y-q.y)||p.i-q.i);
    for(const p of options.slice(0,4)){
        const route=fwTravel(a,p,budget);
        if(route.arrived)return route;
    }
    return faunaFlee(a,fox,sites,budget);
}
function faunaChase(fox,prey){
    let hunter={x:fox.x,y:fox.y}, runner={x:prey.x,y:prey.y};
    const foxPath=[hunter], preyPath=[runner];
    for(let phase=0;phase<4;phase++){
        // One phase of reaction delay unless the rabbit already detected the fox.
        if(phase||faunaPerceives(runner,hunter,34)){
            const flee=faunaFlee(runner,hunter,[],phase<2?19:15);
            preyPath.push(...flee.path.slice(1));
            runner=preyPath.at(-1);
        }
        if(!faunaPerceives(hunter,runner,FAUNA_SIGHT.fox))break;
        const advance=fwTravel(hunter,runner,35);
        foxPath.push(...advance.path.slice(1));
        hunter=foxPath.at(-1);
        if(Math.hypot(hunter.x-runner.x,hunter.y-runner.y)<9&&lvClear(hunter,runner)){
            return {foxPath,preyPath,contact:true};
        }
    }
    return {foxPath,preyPath,contact:false};
}

// An investigation returns to the last observed point. Its position is
// independent of the prey's current location after line of sight is lost.
function faunaSighting(fox,day){
    const p=fox.sighting;
    if(!p||day-p.day>2||Math.hypot(p.x-fox.x,p.y-fox.y)<12)return null;
    return p;
}
