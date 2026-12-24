import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, getDoc, getDocs, collection, setDoc, updateDoc, deleteDoc, serverTimestamp, writeBatch} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync(new URL('../firestore.rules',import.meta.url),'utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
const owner=db('owner'), free=db('free'), premium=db('premium'), anon=db(null);
const put=(d,p,v)=>setDoc(doc(d,p),v), get=(d,p)=>getDoc(doc(d,p)), list=(d,p)=>getDocs(collection(d,p));
const lesson='academy_lessons/test',draft='academy_drafts/test',image='academy_images/test';
let pass=0;async function yes(p){await assertSucceeds(p);pass++}async function no(p){await assertFails(p);pass++}
const meta=(status,rev=1,uid='owner')=>({status,revision:rev,sectionId:'technicals',updatedBy:uid,updatedAt:serverTimestamp()});
const content=(status='draft',rev=1)=>({...meta(status,rev),title:'Test lesson',summary:'Summary',body:'Body',bullets:['point'],featured:false,quiz:[],hasImage:true,useBundledImage:false,imageTitle:'Graphic'});
try {
await env.clearFirestore();
await env.withSecurityRulesDisabled(async c=>{for(const [id,role,tier] of [['owner','admin','free'],['free','customer','free'],['premium','customer','premium']]) await put(c.firestore(),'users/'+id,{role,tier,completedLessons:['old']})});
await yes(put(owner,draft,{...content(),imageBase64:'AA=='}));
await yes(get(owner,draft));await yes(list(owner,'academy_drafts'));
for(const d of [free,premium,anon]){
 await no(get(d,draft));await no(list(d,'academy_drafts'));
 await no(put(d,draft,content()));await no(put(d,lesson,content('published')));
 await no(put(d,image,{base64:'AA=='}));await no(get(d,image));
}
await yes(list(premium,'academy_lessons')); await no(list(free,'academy_lessons'));await no(list(anon,'academy_lessons'));
await no(put(owner,lesson,{...content('published'),imageBase64:'AA=='}));
await no(put(owner,lesson,{...content('draft')}));
await no(put(owner,lesson,{...meta('hidden'),title:'private'}));
await no(put(owner,image,{base64:'AA=='}));
await no(put(owner,draft,{...content(),imageBase64:'x'.repeat(400001)}));
await no(put(owner,draft,{...content(),imageBase64:'AA==',quiz:[{prompt:'bad'}]}));
await no(put(owner,draft,{...content(),imageBase64:'AA==',updatedBy:'free'}));
const b=writeBatch(owner);b.set(doc(owner,lesson),content('published',2));b.set(doc(owner,draft),{...content('draft',2),imageBase64:'AA=='});b.set(doc(owner,image),{base64:'AA=='});await yes(b.commit());
await yes(get(premium,lesson));await yes(get(premium,image));await no(list(premium,'academy_images'));await no(get(free,lesson));await no(get(free,image));await no(get(anon,image));
await yes(put(owner,draft,{...content('draft',3),title:'Unpublished edit',imageBase64:'AA=='}));
const publicDoc=await get(premium,lesson);assert.equal(publicDoc.data().title,'Test lesson');pass++;
await no(get(premium,draft));
const h=writeBatch(owner);h.set(doc(owner,lesson),meta('hidden',4));h.set(doc(owner,draft),{...content('draft',4),title:'Unpublished edit',imageBase64:'AA=='});h.delete(doc(owner,image));await yes(h.commit());
const hidden=await get(premium,lesson);assert.equal(hidden.data().status,'hidden');assert.equal(hidden.data().title,undefined);pass++;
await no(get(premium,image));await yes(get(owner,draft));await no(deleteDoc(doc(owner,draft)));await no(deleteDoc(doc(owner,lesson)));
assert.deepEqual((await get(premium,'users/premium')).data().completedLessons,['old']);pass++;
console.log('Academy assertions passed:',pass);
}finally{await env.cleanup()}
