// CP-47: executable reference, not connected to Godot runtime.
import {pathToFileURL} from "node:url";
export function animalMarket(state,cmd){
  const fail=reason=>({ok:false,reason,state});
  if(!state||!cmd||typeof cmd!=="object")return fail("invalid_input");
  const id=v=>typeof v==="string"&&/^[a-zA-Z0-9_-]{1,100}$/.test(v)&&!["__proto__","constructor","prototype"].includes(v);
  const cash=v=>Number.isSafeInteger(v)&&v>=0;
  const own=(obj,k)=>Object.prototype.hasOwnProperty.call(obj,k);
  if(!id(cmd.order_id)||!["reserve","deliver","cancel"].includes(cmd.type)||!cash(cmd.tick))return fail("invalid_command");
  if(!cash(state.wallet)||!cash(state.escrow)||!cash(state.seller_cash)||!cash(state.tick)||cmd.tick<state.tick)return fail("invalid_clock_or_wallet");
  const existing=own(state.orders,cmd.order_id)?state.orders[cmd.order_id]:null;
  if(cmd.type==="reserve"&&existing){
    if(existing.animal_id===cmd.animal_id&&existing.facility_id===cmd.facility_id&&existing.price===cmd.price&&existing.delivery_tick===cmd.delivery_tick)return {ok:true,duplicate:true,state};
    return fail("order_id_conflict");
  }
  if(cmd.type==="deliver"&&existing?.status==="delivered"||cmd.type==="cancel"&&existing?.status==="cancelled")return {ok:true,duplicate:true,state};
  const next=JSON.parse(JSON.stringify(state));
  const sumSlots=(facility)=>Object.values(next.animals).filter(a=>a.owner==="player"&&a.facility_id===facility).length+Object.values(next.orders).filter(o=>o.status==="reserved"&&o.facility_id===facility).length;
  function ready(f,kind){return f&&f.operational===true&&f.reachable===true&&f.water_ready===true&&f.feed_ready===true&&Array.isArray(f.allowed)&&f.allowed.includes(kind)&&cash(f.capacity);}
  const validMass=a=>a&&["carbon_kg","nitrogen_kg","water_l"].every(k=>Number.isFinite(a[k])&&a[k]>=0);
  if(cmd.type==="reserve"){
    if(!id(cmd.animal_id)||!id(cmd.facility_id)||!cash(cmd.price)||cmd.price===0||!cash(cmd.delivery_tick)||cmd.delivery_tick<cmd.tick)return fail("invalid_quote");
    const a=own(next.animals,cmd.animal_id)?next.animals[cmd.animal_id]:null;
    const f=own(next.facilities,cmd.facility_id)?next.facilities[cmd.facility_id]:null;
    if(!a||a.owner!=="seller"||a.reserved_by||a.alive!==true||!validMass(a))return fail("animal_unavailable");
    if(a.price!==cmd.price)return fail("quote_changed");
    if(!ready(f,a.kind)||sumSlots(cmd.facility_id)>=f.capacity)return fail("facility_unavailable");
    if(next.wallet<cmd.price||!cash(next.escrow+cmd.price))return fail("insufficient_funds");
    next.wallet-=cmd.price;next.escrow+=cmd.price;
    a.reserved_by=cmd.order_id;
    next.orders[cmd.order_id]={animal_id:cmd.animal_id,facility_id:cmd.facility_id,price:cmd.price,delivery_tick:cmd.delivery_tick,status:"reserved"};
  }else{
    if(!existing||existing.status!=="reserved")return fail("order_not_reserved");
    const a=next.animals[existing.animal_id],f=next.facilities[existing.facility_id];
    if(!a||a.reserved_by!==cmd.order_id||a.owner!=="seller"||next.escrow<existing.price)return fail("reservation_inconsistent");
    const o=next.orders[cmd.order_id];
    if(cmd.type==="cancel"){
      if(!cash(next.wallet+o.price))return fail("wallet_overflow");
      next.escrow-=o.price;next.wallet+=o.price;a.reserved_by=null;o.status="cancelled";
    }else{
      if(cmd.tick<o.delivery_tick)return fail("delivery_not_due");
      if(a.alive!==true||!validMass(a))return fail("animal_unavailable");
      if(!ready(f,a.kind)||sumSlots(o.facility_id)>f.capacity)return fail("delivery_blocked");
      if(!cash(next.seller_cash+o.price))return fail("seller_overflow");
      next.escrow-=o.price;next.seller_cash+=o.price;
      a.owner="player";a.facility_id=o.facility_id;a.reserved_by=null;
      o.status="delivered";
      // This event is consumed once by the actual world ledger; reserves do not import mass.
      next.imports.push({event_id:cmd.order_id,animal_id:o.animal_id,carbon_kg:a.carbon_kg,nitrogen_kg:a.nitrogen_kg,water_l:a.water_l,tick:cmd.tick});
    }
  }
  next.tick=cmd.tick;
  return {ok:true,duplicate:false,state:next};
}
export function runTests(){
 const fixture=()=>({tick:0,wallet:500,escrow:0,seller_cash:0,orders:{},imports:[],facilities:{coop:{operational:true,reachable:true,water_ready:true,feed_ready:true,allowed:["hen"],capacity:1}},animals:{h1:{kind:"hen",owner:"seller",price:100,alive:true,reserved_by:null,carbon_kg:0.3,nitrogen_kg:0.06,water_l:1},h2:{kind:"hen",owner:"seller",price:100,alive:true,reserved_by:null,carbon_kg:0.35,nitrogen_kg:0.07,water_l:1.1}}});
 const reserve=(patch={})=>({type:"reserve",order_id:"o1",animal_id:"h1",facility_id:"coop",price:100,tick:1,delivery_tick:2,...patch});
 const deliver=(patch={})=>({type:"deliver",order_id:"o1",tick:2,...patch});
 const cancel=(patch={})=>({type:"cancel",order_id:"o1",tick:2,...patch});
 const s=fixture(),r=animalMarket(s,reserve()),d=animalMarket(r.state,deliver()),c=animalMarket(r.state,cancel());
 let count=0,failures=[];
 const check=(name,b)=>{count++;if(!b)failures.push(name);};
 const invariant=x=>x.wallet+x.escrow+x.seller_cash===500;
 check("reserve",r.ok&&r.state.wallet===400&&r.state.escrow===100);
 check("pure input",s.wallet===500&&s.animals.h1.reserved_by===null);
 check("money conserved",invariant(r.state)&&invariant(d.state)&&invariant(c.state));
 check("no import on reserve",r.state.imports.length===0&&r.state.animals.h1.owner==="seller");
 check("deliver",d.ok&&d.state.animals.h1.owner==="player"&&d.state.seller_cash===100&&d.state.escrow===0);
 check("mass import once",d.state.imports.length===1&&d.state.imports[0].carbon_kg===0.3&&d.state.imports[0].nitrogen_kg===0.06);
 check("retry delivery",animalMarket(d.state,deliver()).duplicate===true&&animalMarket(d.state,deliver()).state.imports.length===1);
 check("retry reserve",animalMarket(r.state,reserve()).duplicate===true&&animalMarket(r.state,reserve()).state.wallet===400);
 check("conflicting id",!animalMarket(r.state,reserve({animal_id:"h2"})).ok);
 check("no double reservation",!animalMarket(r.state,reserve({order_id:"o2"})).ok);
 check("capacity reserved",!animalMarket(r.state,reserve({order_id:"o2",animal_id:"h2"})).ok);
 check("capacity delivered",!animalMarket(d.state,reserve({order_id:"o2",animal_id:"h2",tick:3,delivery_tick:4})).ok);
 check("refund",c.ok&&c.state.wallet===500&&c.state.escrow===0&&c.state.animals.h1.reserved_by===null);
 check("retry cancel",animalMarket(c.state,cancel()).duplicate===true&&animalMarket(c.state,cancel()).state.wallet===500);
 check("no delivery cancelled",!animalMarket(c.state,deliver()).ok);
 check("no cancel delivered",!animalMarket(d.state,cancel()).ok);
 check("can reserve again after cancel",animalMarket(c.state,reserve({order_id:"o2",tick:3,delivery_tick:4})).ok);
 check("insufficient wallet",!animalMarket({...fixture(),wallet:99},reserve()).ok);
 check("quote changed",!animalMarket(fixture(),reserve({price:99})).ok);
 check("early delivery",!animalMarket(r.state,deliver({tick:1})).ok);
 check("missing order",!animalMarket(s,deliver()).ok);
 for(const key of ["operational","reachable","water_ready","feed_ready"]){const x=fixture();x.facilities.coop[key]=false;check("facility "+key,!animalMarket(x,reserve()).ok);}
 const x=JSON.parse(JSON.stringify(r.state));x.facilities.coop.operational=false;check("damaged before delivery",!animalMarket(x,deliver()).ok&&animalMarket(x,cancel()).ok);
 const y=JSON.parse(JSON.stringify(r.state));y.facilities.coop.capacity=0;check("capacity shrinks",!animalMarket(y,deliver()).ok);
 const z=fixture();z.animals.h1.alive=false;check("dead animal",!animalMarket(z,reserve()).ok);
 const w=fixture();w.animals.h1.carbon_kg=-1;check("invalid mass",!animalMarket(w,reserve()).ok);
 check("negative price",!animalMarket(fixture(),reserve({price:-1})).ok);
 check("fractional money",!animalMarket(fixture(),reserve({price:99.5})).ok);
 check("unsafe id",!animalMarket(fixture(),reserve({order_id:"__proto__"})).ok);
 check("time rewind",!animalMarket(d.state,reserve({order_id:"o2",tick:1})).ok);
 check("save roundtrip",JSON.stringify(animalMarket(JSON.parse(JSON.stringify(r.state)),deliver()).state)===JSON.stringify(d.state));
 check("failed transaction unchanged",animalMarket(r.state,deliver({tick:1})).state===r.state);
 return {count,passed:count-failures.length,failures};
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){const r=runTests();console.log(JSON.stringify(r,null,2));process.exitCode=r.failures.length?1:0;}
