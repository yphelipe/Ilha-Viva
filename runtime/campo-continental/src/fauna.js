/* Daily individual model. Stocks and flows are kg of elemental C and N.
   Parameters are synthetic gameplay hypotheses for the eastern cottontail
   and gray fox. Carbon is a maintenance proxy, not an energy unit. */
const FAUNA = {
    rabbit: {need: .014, bite: .050, ratio: 8, adult: .18, reserve: .16, age: 620},
    fox: {need: .035, bite: .095, ratio: 5, adult: .65, reserve: .55, age: 1460},
    maturity: 100,
    weaning: 18,
    gestation: 28,
    kit: {C: .012, N: .003}
};
const faunaStock = (C = 0, N = 0) => ({C, N});
const faunaFlows = () => Object.fromEntries(
    ['grazed', 'fruit', 'returned', 'respired', 'meat'].map(key => [key, faunaStock()])
);
const faunaAdd = (a, b) => { a.C += b.C; a.N += b.N; };
const faunaTotal = animals => animals.reduce((sum, animal) => {
    faunaAdd(sum, animal);
    faunaAdd(sum, animal.reserve);
    if (animal.pregnancy) faunaAdd(sum, animal.pregnancy.stock);
    return sum;
}, faunaStock());

function faunaIndividual(position, stock, age, sex, reserve = faunaStock()) {
    return {...position, ...stock, age, sex, reserve, alive: true, pregnancy: null,
        memory: null, cooldown: 0, hungryDays: 0, cause: null};
}

function faunaMigrate(farm) {
    const z = farm.predation;
    if (z.schema !== 1) return farm;
    // Historical rabbit body stocks and carcasses already have an opening
    // balance. The newly modeled fox body is an explicit migration boundary.
    const fox = faunaIndividual(z.fox, faunaStock(.65, .16), 365, 'M', faunaStock(.28, .035));
    const prey = z.prey.filter(old => old.alive).map(old => {
        const a = farm.livestock.animals.find(animal => animal.id === old.id);
        const next = faunaIndividual(lvAnimal({id:a.id, kind:a.kind, x:a.x, y:a.y}),
            faunaStock(old.C, old.N), 120, a.id === 4 ? 'F' : 'M');
        return next;
    });
    return {...farm, predation:{...z, schema:2, fox, prey, nextId:6,
        opening:faunaTotal([fox]), flows:faunaFlows(), births:0, conceptions:0,
        interruptions:0, deaths:{hunger:0, age:0}}};
}

function faunaEat(z, animal, stock, spec, soil) {
    const retained = {
        C:Math.min(stock.C * .75, Math.max(0, spec.reserve - animal.reserve.C)),
        N:Math.min(stock.N * .75, Math.max(0, spec.reserve / 4 - animal.reserve.N))
    };
    faunaAdd(animal.reserve, retained);
    faunaReturn(z, soil, faunaStock(stock.C - retained.C, stock.N - retained.N));
}

function faunaReturn(z, soil, stock) {
    fwAdd(soil, 'litter', stock);
    faunaAdd(z.flows.returned, stock);
}

function faunaDie(z, a, cause) {
    const body = faunaTotal([a]);
    if (a.pregnancy) z.interruptions++;
    z.carcasses.push({id:a.id ?? 0, x:a.x, y:a.y, ...body});
    Object.assign(a, faunaStock(), {alive:false, cause, reserve:faunaStock(),
        pregnancy:null, route:[], action:'rest'});
    if (a.lastIntake) a.lastIntake = {C:0, N:0, targetN:0};
    else Object.assign(a,{intakeC:0,lastMeal:'none'});
    if (cause === 'predation') z.ledger.kills++;
    else z.deaths[cause]++;
}

function faunaMaintain(z, a, spec, soil, cold, scale = 1) {
    a.age++;
    // Reserve carbon pays maintenance first. A shortfall catabolizes body
    // mass, releasing its associated nitrogen back to litter.
    const need = spec.need * scale * (1 + cold);
    const consumed = Math.min(need, a.reserve.C);
    a.reserve.C -= consumed;
    const deficit = need - consumed;
    const tissue = pxTake(a, deficit);
    z.flows.respired.C += consumed + tissue.C;
    faunaReturn(z, soil, faunaStock(0, tissue.N));
    a.hungryDays = deficit > 1e-8 ? a.hungryDays + 1 : 0;
    a.hunger = 1 - rpClamp(a.reserve.C / (spec.need * 4));
    if (a.C < spec.adult * scale * .33 || a.hungryDays >= 14) faunaDie(z, a, 'hunger');
    else if (a.age >= spec.age) faunaDie(z, a, 'age');
}

function faunaGrow(a, target, rate) {
    const C = Math.min(rate, Math.max(0, target - a.C), a.reserve.C, a.reserve.N * 4);
    const N = C / 4;
    a.reserve.C -= C;
    a.reserve.N -= N;
    faunaAdd(a, {C,N});
}

function faunaFlee(a,predator,sites,budget){
    const start=Math.hypot(a.x-predator.x,a.y-predator.y),options=[];
    for(let i=0;i<16;i++){const angle=i*Math.PI/8;for(const radius of [budget,budget*.6]){
        const p={x:a.x+Math.cos(angle)*radius,y:a.y+Math.sin(angle)*radius};
        if(!blocked(p.x,p.y))options.push(p);
    }}
    for(const p of sites??[])if(Math.hypot(p.x-a.x,p.y-a.y)<=budget*1.2&&!blocked(p.x,p.y))options.push(p);
    options.sort((p,q)=>Math.hypot(q.x-predator.x,q.y-predator.y)-Math.hypot(p.x-predator.x,p.y-predator.y));
    for(const p of options.slice(0,8)){
        if(Math.hypot(p.x-predator.x,p.y-predator.y)<=start+8)continue;
        const t=fwTravel(a,p,budget),end=t.path.at(-1);
        if(Math.hypot(end.x-predator.x,end.y-predator.y)>start+5)return t;
    }
    return {path:[{x:a.x,y:a.y}],arrived:false};
}

function faunaRabbits(f, z, cells, cl, allowForage) {
    const spec = FAUNA.rabbit;
    const plots = new Set(f.garden.plots.map(p => p.index));
    const day = f.world.day;
    const living = z.prey.filter(a => a.alive);
    const males = living.filter(a => a.sex === 'M' && a.age >= FAUNA.maturity && a.hunger < .75)
        .map(({x,y}) => ({x,y}));
    const cold = rpClamp((8 - cl.tempC) / 20) * .35;
    // Rotate priority while debiting each actual bite immediately.
    for (let i = 0; i < living.length; i++) {
        const a = living[(i + day) % living.length];
        const scale = Math.min(1, .16 + a.age / FAUNA.maturity);
        const threat = z.fox.alive && Math.hypot(a.x-z.fox.x,a.y-z.fox.y) < 65;
        const shelter = lvShelter(a);
        const patch = a.memory && day - a.memory.day <= 5 ? a.memory : null;
        const remembered = patch && !threat && Math.hypot(a.x-patch.x,a.y-patch.y) < 160 &&
            cells[cellAt(patch.x,patch.y)].soil.plantC > .025;
        const seeksFood = allowForage && a.age >= FAUNA.weaning && !threat && (a.hunger > .15 || a.reserve.C < .10);
        const target = seeksFood ? (remembered ? patch : lvPasture({cells},plots,a)) : null;
        const move = a.age >= FAUNA.weaning ? (threat?faunaFlee(a,z.fox,[],100*scale):fwTravel(a,target ?? shelter,85*scale)) :
            {path:[{x:a.x,y:a.y}],arrived:false};
        const end = move.path.at(-1);
        if (Math.abs(end.x-a.x) > .5) a.face = end.x > a.x ? 1 : -1;
        Object.assign(a,end);
        const index = cellAt(a.x,a.y), soil = cells[index].soil;
        const bite = faunaStock();
        if (a.age < FAUNA.weaning) {
            const mother = living.find(p => p.id === a.motherId && p.alive);
            if (mother && Math.hypot(a.x-mother.x,a.y-mother.y) < 135) {
                const C = Math.min(.008, mother.reserve.C, mother.reserve.N*4);
                bite.C = C;
                bite.N = C/4;
                mother.reserve.C -= C;
                mother.reserve.N -= bite.N;
                faunaAdd(a.reserve,bite);
            }
        } else if (target && move.arrived && !plots.has(index) && soil.snow <= 1) {
            for (const group of ['legume','grass']) {
                faunaAdd(bite, lvTakePlant(soil, group, spec.bite*scale-bite.C, PX_AREA));
            }
            rpAggregate(soil);
            faunaAdd(z.flows.grazed,bite);
            faunaEat(z,a,bite,spec,soil);
            if (bite.C > spec.need*scale) a.memory = {x:a.x,y:a.y,day};
        }
        a.action = bite.C > 0 ? 'graze' : move.path.length > 1 ? 'walk' : 'rest';
        a.route = [{x:a.x,y:a.y,face:a.face,action:a.action,path:move.path}];
        a.lastIntake = {...bite,targetN:spec.need*scale/spec.ratio};
        a.nStress = rpClamp(1-a.reserve.N/(spec.need*scale/spec.ratio*3));
        faunaMaintain(z,a,spec,soil,cold,scale);
        if (!a.alive) continue;
        faunaGrow(a, spec.adult * Math.min(1,.16+a.age/FAUNA.maturity), .006);
        a.cooldown = Math.max(0,a.cooldown-1);
        if (a.pregnancy) {
            if (a.hungryDays >= 3) {
                faunaReturn(z,soil,a.pregnancy.stock);
                a.pregnancy = null;
                z.interruptions++;
                a.cooldown = 20;
            } else if (day >= a.pregnancy.due) {
                for (let k = 0; k < 2; k++) {
                    const id = z.nextId++;
                    const kit = faunaIndividual(lvAnimal({id,kind:'rabbit',x:a.x,y:a.y}),
                        faunaStock(a.pregnancy.stock.C/2,a.pregnancy.stock.N/2),0,
                        pxNoise(day+f.world.seed,id) < .5 ? 'F' : 'M');
                    kit.motherId = a.id;
                    z.prey.push(kit);
                    z.births++;
                }
                a.pregnancy = null;
                a.cooldown = 25;
            }
        } else if (a.sex === 'F' && a.age >= FAUNA.maturity && !a.cooldown &&
            cl.month >= 2 && cl.month <= 8 && a.reserve.C >= .086 && a.reserve.N >= .011 &&
            males.some(p => Math.hypot(p.x-a.x,p.y-a.y) < 135)) {
            const stock = faunaStock(2*FAUNA.kit.C, 2*FAUNA.kit.N);
            a.reserve.C -= stock.C;
            a.reserve.N -= stock.N;
            a.pregnancy = {stock,due:day+FAUNA.gestation};
            z.conceptions++;
        }
    }
    z.prey = z.prey.filter(a => a.alive);
}

function faunaSoilBoundary(farm, element) {
    const flows = farm.predation?.flows;
    return flows ? flows.returned[element]-flows.grazed[element]-flows.fruit[element] : 0;
}

function faunaVisible(farm) {
    return [...farm.livestock.animals.filter(a => a.kind !== 'rabbit'), ...farm.predation.prey.filter(a => a.alive)];
}
