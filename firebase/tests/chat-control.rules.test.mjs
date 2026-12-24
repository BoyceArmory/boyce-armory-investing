import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment,assertSucceeds,assertFails} from '@firebase/rules-unit-testing';
import {doc,getDoc,setDoc,updateDoc,serverTimestamp,Timestamp} from 'firebase/firestore';
assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8187');
const env=await initializeTestEnvironment({projectId:'demo-boyce-ss-pilot',firestore:{host:'127.0.0.1',port:8187,rules:readFileSync('firestore.rules','utf8')}});
const db=id=>id?env.authenticatedContext(id).firestore():env.unauthenticatedContext().firestore();
const a=db('admin'), u=db('user'), p=db('premium'), other=db('other'), anon=db(null);
let pass=0; const ok=async p=>{await assertSucceeds(p);pass++},no=async p=>{await assertFails(p);pass++};
const set=(d,path,data)=>setDoc(doc(d,path),data),get=(d,path)=>getDoc(doc(d,path)),upd=(d,path,data)=>updateDoc(doc(d,path),data);
const m=(uid,room,fields={})=>({senderId:uid,roomId:room,isAdmin:uid==='admin',deleted:false,text:'hello',type:'text',reactions:{},senderName:'Member',createdAt:serverTimestamp(),updatedAt:serverTimestamp(),...fields});
const path=(room,id='message')=>'chat_rooms/'+room+'/messages/'+id;
const config=(fields={})=>({title:'Day trading',description:'Discussion',visible:true,locked:false,allowImages:true,order:50,updatedAt:serverTimestamp(),updatedBy:'admin',...fields});
try{
await env.clearFirestore();
await env.withSecurityRulesDisabled(async c=>{const d=c.firestore();for(const [k,v] of Object.entries({
'users/admin':{role:'admin'},'users/user':{role:'customer',tier:'free',chatRulesAcceptedAt:'2026-12-23'},'users/premium':{role:'customer',tier:'premium',chatRulesAcceptedAt:'2026-12-23'},'users/other':{role:'customer'},
[path('admin_buys')]:m('admin','admin_buys'),[path('general')]:m('user','general'),
'chat_reports/report':{status:'open',senderId:'user',roomId:'general',messageId:'message'}
}))await set(d,k,v)});
await ok(get(u,path('general')));await no(get(anon,path('general')));await no(get(u,path('admin_buys')));await ok(get(p,path('admin_buys')));
await no(set(other,path('general','unaccepted'),m('other','general')));await ok(set(u,path('general','new'),m('user','general')));await no(set(u,path('general','fake'),m('user','general',{isAdmin:true})));
await no(set(u,path('general','spoof'),m('admin','general',{isAdmin:false})));
await no(set(u,path('general','fake-reactions'),m('user','general',{reactions:{'🔥':['other']}})));
await no(set(u,path('general','fake-time'),m('user','general',{createdAt:Timestamp.fromMillis(0)})));
await no(set(u,path('general','invalid-name'),m('user','general',{senderName:42})));
await no(set(u,path('general','everyone'),m('user','general',{mentionEveryone:true})));
await no(set(u,path('general','huge'),m('user','general',{text:'x'.repeat(4001)})));
await no(set(p,path('admin_buys','new'),m('premium','admin_buys')));
await no(set(u,path('not_registered','new'),m('user','not_registered')));
await ok(set(u,path('call_abc-12','new'),m('user','call_abc-12')));
await ok(upd(u,path('general'),{text:'edited',edited:true,updatedAt:serverTimestamp()}));
for(const data of [{senderId:'other'},{isAdmin:true},{roomId:'admin_buys'},{imageUrl:'https://example.com'},{createdAt:serverTimestamp()},{deleted:true}])await no(upd(u,path('general'),data));
await no(upd(other,path('general'),{text:'hijack',edited:true}));await no(upd(u,path('admin_buys'),{reactions:{'🔥':['user']}}));await ok(upd(p,path('admin_buys'),{reactions:{'🔥':['premium']}}));await no(upd(p,path('admin_buys'),{reactions:{'🔥':['user']}}));
await no(set(u,'chat_room_config/day',config({updatedBy:'user'})));await no(set(a,'chat_room_config/admin_buys',config()));await no(set(a,'chat_room_config/call_abc',config()));await ok(set(a,'chat_room_config/day',config()));
await ok(get(u,'chat_room_config/day'));await ok(set(u,path('day'),m('user','day')));
await ok(set(a,'chat_room_config/day',config({locked:true})));await no(set(u,path('day','locked'),m('user','day')));await ok(get(u,path('day')));await ok(set(a,path('day','admin'),m('admin','day')));
await ok(set(a,'chat_room_config/day',config({allowImages:false})));await no(set(u,path('day','image'),m('user','day',{type:'image'})));
await ok(set(a,'chat_room_config/day',config({visible:false})));await no(get(u,path('day')));await no(set(u,path('day','hidden'),m('user','day')));await ok(get(a,path('day')));
const restriction={until:Timestamp.fromMillis(Date.now()+3600000),reason:'test',updatedBy:'admin',updatedAt:serverTimestamp()};
await no(set(u,'chat_restrictions/user',{...restriction,updatedBy:'user'}));await no(set(a,'chat_restrictions/admin',restriction));await ok(set(a,'chat_restrictions/user',restriction));await ok(get(u,'chat_restrictions/user'));await no(get(other,'chat_restrictions/user'));
await no(set(u,path('general','banned'),m('user','general')));await no(upd(u,path('general'),{reactions:{'🔥':['user']}}));await ok(get(u,path('general')));
await ok(set(a,'chat_restrictions/user',{...restriction,until:Timestamp.fromMillis(0),updatedAt:serverTimestamp()}));await ok(set(u,path('general','restored'),m('user','general')));
await no(get(u,'chat_reports/report'));await no(set(u,'chat_reports/forged',{status:'open'}));await ok(get(a,'chat_reports/report'));await no(upd(a,'chat_reports/report',{messageId:'other'}));
await ok(upd(a,'chat_reports/report',{status:'resolved',resolvedBy:'admin',resolvedAt:serverTimestamp()}));
await no(upd(a,'chat_reports/report',{status:'dismissed',resolvedBy:'admin',resolvedAt:serverTimestamp()}));
await ok(upd(u,path('general'),{deleted:true,text:'',imageUrl:'',deletedBy:'user',deletedAt:serverTimestamp(),updatedAt:serverTimestamp()}));
await no(upd(u,path('general'),{deleted:false}));
console.log('Chat security and moderation assertions passed:',pass);
}finally{await env.cleanup()}
