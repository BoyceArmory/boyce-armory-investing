import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, getDoc, getDocs, collection, setDoc, updateDoc, deleteDoc} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync('firestore.rules','utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
let passed=0; const yes=async p=>{await assertSucceeds(p);passed++}; const no=async p=>{await assertFails(p);passed++};
const path='system_config/webhook_heartbeat', owner=db('owner'), free=db('free'), premium=db('premium'), anon=db(null), unknown=db('unknown');
try {
await env.clearFirestore();
await env.withSecurityRulesDisabled(async c=>{const d=c.firestore();for(const [id,role,tier] of [['owner','admin','free'],['free','customer','free'],['premium','customer','premium']])await setDoc(doc(d,'users/'+id),{role,tier});await setDoc(doc(d,path),{lastAt:'2026-12-23T17:00:00Z',lastProductionAt:'2026-12-23T16:59:00Z'});await setDoc(doc(d,'system_config/unrelated'),{value:'private'});});
await yes(getDoc(doc(owner,path)));
await no(getDoc(doc(owner,'system_config/unrelated')));
for(const d of [owner,free,premium,anon,unknown]){
 if(d!==owner) await no(getDoc(doc(d,path)));
 await no(getDocs(collection(d,'system_config')));
 await no(setDoc(doc(d,path),{lastAt:'fake'}));
 await no(updateDoc(doc(d,path),{lastProductionAt:'fake'}));
 await no(deleteDoc(doc(d,path)));
}
console.log('Scanner operations permissions passed:',passed);
} finally {await env.cleanup()}
