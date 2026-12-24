import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, getDoc, getDocs, collection, setDoc, updateDoc, deleteDoc, serverTimestamp} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync('firestore.rules','utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
const get=(d,p)=>getDoc(doc(d,p)); const set=(d,p,v)=>setDoc(doc(d,p),v); const upd=(d,p,v)=>updateDoc(doc(d,p),v);
const owner=db('owner'), free=db('free'), premium=db('premium'), anon=db(null), unknown=db('unknown');
const ss=['ss_grade_checklists/SPY','ss_grade_sessions/SPY-2026-12-23','ss_grade_events/example','ss_grade_notifications/example'];
let pass=0;async function ok(p){await assertSucceeds(p);pass++} async function no(p){await assertFails(p);pass++}
try {
await env.clearFirestore();
await env.withSecurityRulesDisabled(async c=>{const d=c.firestore();for(const [p,v] of Object.entries({'users/owner':{role:'admin'},'users/free':{role:'customer',tier:'free'},'users/premium':{role:'customer',tier:'premium'},'system_config/outlook':{visibility:'all'},'ticker_outlooks/SPY':{symbol:'SPY'},'scanner_alerts/example':{visibility:'public'},...Object.fromEntries(ss.map(p=>[p,{symbol:'SPY'}]))}))await set(d,p,v)});
for(const p of ss){await ok(get(owner,p));await ok(getDocs(collection(owner,p.split('/')[0])));for(const d of [free,premium,anon,unknown]){await no(get(d,p));await no(getDocs(collection(d,p.split('/')[0])))}for(const d of [owner,free,premium,anon]){await no(upd(d,p,{symbol:'QQQ'}));await no(set(d,p+'x',{symbol:'QQQ'}));await no(deleteDoc(doc(d,p)))}}
const vis='system_config/ss_grade', prefs='system_config/ss_grade_notifications'; const config=(id,visibility='admin')=>({visibility,updatedAt:serverTimestamp(),updatedBy:id}); const pref=id=>({enabled:false,updatedAt:serverTimestamp(),updatedBy:id});
assert.equal((await get(owner,vis)).exists(),false);
for(const [d,id] of [[free,'free'],[premium,'premium'],[anon,'anon'],[unknown,'unknown']]){await no(get(d,vis));await no(set(d,vis,config(id)));await no(get(d,prefs));await no(set(d,prefs,pref(id)))}
await no(set(owner,vis,config('owner','all')));await no(set(owner,vis,config('free')));await no(set(owner,vis,{visibility:'admin'}));await ok(set(owner,vis,config('owner')));await ok(get(owner,vis));await no(upd(owner,vis,{visibility:'all'}));await no(deleteDoc(doc(owner,vis)));
await ok(set(owner,prefs,pref('owner')));await ok(get(owner,prefs));await no(set(owner,prefs,{...pref('owner'),token:'fake'}));await no(set(owner,prefs,{...pref('free'),enabled:true}));await no(deleteDoc(doc(owner,prefs)));
await no(upd(free,'users/free',{role:'admin'}));await no(set(unknown,'users/unknown',{role:'admin'}));await ok(upd(free,'users/free',{tier:'premium'}));await no(get(free,ss[0]));await no(get(free,vis));
await ok(get(owner,'ticker_outlooks/SPY'));await ok(get(premium,'ticker_outlooks/SPY'));await ok(get(owner,'scanner_alerts/example'));await ok(get(premium,'scanner_alerts/example'));
console.log('SS emulator permission assertions passed:',pass,'; legacy tier flaw reproduced but SS still denied');
}finally{await env.cleanup()}
