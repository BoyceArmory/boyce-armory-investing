import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, collection, getDoc, getDocs, setDoc, updateDoc, deleteDoc, serverTimestamp} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync('firestore.rules','utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
const owner=db('owner'), free=db('free'), premium=db('premium'), anon=db(null), unknown=db('unknown');
let pass=0;const yes=async p=>{await assertSucceeds(p);pass++};const no=async p=>{await assertFails(p);pass++};
const path='admin_push_templates/general', watch='system_config/watchlist', visibility='system_config/outlook';
const data=(revision=1,actor='owner')=>({title:'Notice',body:'Sample text',revision,updatedBy:actor,updatedAt:serverTimestamp()});
const put=(a,p,v)=>setDoc(doc(a,p),v), get=(a,p)=>getDoc(doc(a,p));
try {
 await env.clearFirestore();
 await env.withSecurityRulesDisabled(async c=>{const a=c.firestore();for(const [i,r,t] of [['owner','admin','free'],['free','customer','free'],['premium','customer','premium']])await put(a,'users/'+i,{role:r,tier:t});});
 await yes(get(owner,path));await yes(put(owner,path,data()));await yes(get(owner,path));
 for(const a of [free,premium,anon,unknown]){
  await no(get(a,path));await no(put(a,path,data(2)));await no(updateDoc(doc(a,path),{title:'Changed'}));await no(deleteDoc(doc(a,path)));
 }
 for(const a of [owner,free,premium,anon])await no(getDocs(collection(a,'admin_push_templates')));
 await no(put(owner,'admin_push_templates/unknown',data()));
 for(const extra of [{force:true},{send:true},{audience:'everyone'},{recipientIds:['me']},{schedule:'now'},{deepLink:'/scanner'},{title:'x'.repeat(61)},{body:'x'.repeat(201)},{title:''},{body:''},{updatedBy:'free'},{updatedAt:new Date(0)}])await no(put(owner,path,{...data(2),...extra}));
 await no(put(owner,path,data(1)));await no(put(owner,path,data(3)));await no(deleteDoc(doc(owner,path)));
 await yes(put(owner,path,data(2)));await yes(put(owner,'admin_push_templates/market',data()));await yes(put(owner,'admin_push_templates/service',data()));
 const w={symbols:['SPY','QQQ'],updatedAt:'2026-12-23T17:00:00Z',updatedBy:'owner'};
 const v={visibility:'admin',updatedAt:'2026-12-23T17:00:00Z',updatedBy:'owner'};
 await yes(put(owner,watch,w));await yes(put(owner,visibility,v));
 for(const a of [free,premium,anon,unknown]){await no(put(a,watch,w));await no(put(a,visibility,{...v,visibility:'all'}));}
 await yes(put(owner,visibility,{...v,visibility:'all'}));
 await no(put(owner,'system_config/ss_grade',{visibility:'all',updatedAt:serverTimestamp(),updatedBy:'owner'}));
 assert.equal((await get(owner,path)).data().revision,2);pass++;
 console.log('Push template and scanner settings permission assertions passed:',pass);
}finally{await env.cleanup()}
