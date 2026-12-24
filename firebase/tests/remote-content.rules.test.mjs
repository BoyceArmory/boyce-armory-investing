import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, collection, getDoc, getDocs, setDoc, updateDoc, deleteDoc, serverTimestamp, writeBatch} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync('firestore.rules','utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
const owner=db('owner'), free=db('free'), premium=db('premium'), anon=db(null), unknown=db('unknown');
let pass=0;const yes=async p=>{await assertSucceeds(p);pass++};const no=async p=>{await assertFails(p);pass++};
const slot='home_banner', draft='remote_content_drafts/'+slot, live='remote_content_publications/'+slot, hist='remote_content_history/'+slot+'/revisions';
const id=n=>('x'+n).padEnd(20,'a');
const copy=(title='Notice')=>({title,body:'Sample text'});
const d=(rev,title='Notice',actor='owner')=>({...copy(title),revision:rev,status:'draft',updatedBy:actor,updatedAt:serverTimestamp()});
const pub=(rev,title='Notice',status='published')=>({...(status==='published'?copy(title):{}),revision:rev,status,eventId:id(rev),updatedAt:serverTimestamp()});
const get=(a,p)=>getDoc(doc(a,p)), put=(a,p,v)=>setDoc(doc(a,p),v);
function change(a,{rev,dr,title='Notice',status='published',actor='owner',event=true,draftWrite=true,override={}}){
 const b=writeBatch(a), p={...pub(rev,title,status),...override};
 if(draftWrite)b.set(doc(a,draft),d(dr,title,actor));
 b.set(doc(a,live),p);
 if(event)b.set(doc(a,hist+'/'+p.eventId),{publication:p,actor});
 return b.commit();
}
try {
 await env.clearFirestore();
 await env.withSecurityRulesDisabled(async c=>{const a=c.firestore();for(const [i,r,t] of [['owner','admin','free'],['free','customer','free'],['premium','customer','premium']])await put(a,'users/'+i,{role:r,tier:t});});
 await yes(get(owner,draft)); await yes(get(free,live)); await yes(get(premium,live)); await no(get(anon,live));
 await yes(put(owner,draft,d(1)));
 for(const a of [free,premium,anon,unknown]){
   await no(get(a,draft));await no(put(a,draft,d(2)));
   await no(getDocs(collection(a,hist)));await no(put(a,live,pub(1)));
 }
 await no(put(owner,'remote_content_drafts/unapproved',d(1)));
 await no(put(owner,draft,d(4)));
 await no(put(owner,draft,{...d(2),body:'x'.repeat(601)}));
 await no(put(owner,draft,{...d(2),remoteUrl:'https://example.com'}));
 await no(put(owner,draft,d(2,'Notice','free')));
 await no(put(owner,draft,{...d(2),updatedAt:new Date(0)}));
 await no(put(owner,live,pub(1)));
 await no(change(owner,{rev:1,dr:2,event:false}));
 await no(change(owner,{rev:1,dr:2,override:{extra:'private'}}));
 await no(change(owner,{rev:1,dr:2,actor:'free'}));
 await no(change(owner,{rev:1,dr:2,title:'Mismatch',draftWrite:false}));
 await yes(change(owner,{rev:1,dr:2}));
 for(const a of [free,premium,unknown])await yes(get(a,live));
 await no(get(anon,live));
 await yes(get(owner,hist+'/'+id(1)));await yes(getDocs(collection(owner,hist)));
 for(const a of [free,premium,anon,unknown])await no(get(a,hist+'/'+id(1)));
 for(const a of [owner,free,premium,anon])await no(getDocs(collection(a,'remote_content_publications')));
 await no(updateDoc(doc(owner,hist+'/'+id(1)),{actor:'free'}));await no(deleteDoc(doc(owner,hist+'/'+id(1))));
 await no(put(owner,hist+'/'+id(9),{actor:'owner',publication:pub(9)}));
 await no(deleteDoc(doc(owner,live)));await no(deleteDoc(doc(owner,draft)));
 await yes(put(owner,draft,d(3,'Private edit')));
 assert.equal((await get(free,live)).data().title,'Notice');pass++;
 await no(change(owner,{rev:1,dr:4,title:'Stale'}));
 await yes(change(owner,{rev:2,dr:4,title:'Private edit'}));
 assert.equal((await get(premium,live)).data().title,'Private edit');pass++;
 await yes(change(owner,{rev:3,status:'hidden',draftWrite:false}));
 const hidden=(await get(free,live)).data();assert.equal(hidden.status,'hidden');assert.equal(hidden.title,undefined);pass+=2;
 await no(change(owner,{rev:4,status:'hidden',draftWrite:false}));
 await yes(change(owner,{rev:4,dr:5,title:'Notice'}));
 assert.equal((await get(free,live)).data().title,'Notice');pass++;
 assert.equal((await get(owner,hist+'/'+id(1))).data().publication.title,'Notice');pass++;
 console.log('Remote content permission and atomic history assertions passed:',pass);
}finally{await env.cleanup()}
