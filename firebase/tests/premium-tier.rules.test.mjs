import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, getDoc, setDoc, updateDoc, deleteDoc, deleteField, arrayUnion, writeBatch} from 'firebase/firestore';

assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8187');
const env = await initializeTestEnvironment({projectId: 'demo-boyce-ss-pilot', firestore: {host: '127.0.0.1', port: 8187, rules: readFileSync('firestore.rules', 'utf8')}});
const db = uid => uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore();
const get = (d,p) => getDoc(doc(d,p));
const set = (d,p,v,opts) => opts ? setDoc(doc(d,p),v,opts) : setDoc(doc(d,p),v);
const update = (d,p,v) => updateDoc(doc(d,p),v);
let pass = 0;
const ok = async p => { await assertSucceeds(p); pass++; };
const no = async p => { await assertFails(p); pass++; };
const owner = db('owner'), free = db('free'), premium = db('premium'), legacy = db('legacy'), anon = db(null);
const freePath = 'users/free', premiumPath = 'users/premium', legacyPath = 'users/legacy';
const gated = ['scanner_alerts/public','ticker_outlooks/SPY','chat_rooms/admin_buys','chat_rooms/admin_buys/messages/example','academy_lessons/example','academy_images/example'];
const privatePaths = ['scanner_alerts/private','ss_grade_checklists/SPY','academy_drafts/example'];
try {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async c => {
    const d = c.firestore();
    for (const [p,v] of Object.entries({
      'users/owner': {role:'admin'},
      [freePath]: {role:'customer',tier:'free',displayName:'Free'},
      [premiumPath]: {role:'customer',tier:'premium'},
      [legacyPath]: {role:'customer'},
      'system_config/outlook': {visibility:'all'},
      'scanner_alerts/public': {visibility:'public'},
      'scanner_alerts/private': {visibility:'admin_only'},
      'ticker_outlooks/SPY': {symbol:'SPY'},
      'chat_rooms/admin_buys': {name:'Admin Buys'},
      'chat_rooms/admin_buys/messages/example': {caption:'example'},
      'academy_lessons/example': {status:'published',hasImage:true},
      'academy_images/example': {imageBase64:'example'},
      'ss_grade_checklists/SPY': {symbol:'SPY'},
      'academy_drafts/example': {status:'draft'}
    })) await set(d,p,v);
  });
  // Registration: default/missing tier and explicit free are supported.
  for (const [id, data] of [['new-missing',{role:'customer'}], ['new-free',{role:'customer',tier:'free'}]]) {
    await ok(set(db(id),'users/'+id,data));
  }
  for (const [i,tier] of ['premium',null,'Premium','admin','other',true,1,{},[]].entries()) {
    const id = 'invalid-'+i;
    await no(set(db(id),'users/'+id,{role:'customer',tier}));
  }
  await no(set(db('bad-role'),'users/bad-role',{role:'admin',tier:'free'}));
  await no(set(db('wrong-user'),'users/another',{role:'customer',tier:'free'}));
  await no(set(anon,'users/anonymous',{role:'customer',tier:'free'}));

  // Existing profiles: updates, merges, replacements, deletes and atomic batches.
  await ok(update(free,freePath,{displayName:'Renamed',photoUrl:'https://example.com/photo'}));
  await ok(set(free,freePath,{completedLessons:arrayUnion('lesson-1')},{merge:true}));
  await ok(set(free,freePath,{tier:'free'},{merge:true}));
  for (const tier of ['premium',null,'other',true,deleteField()]) await no(update(free,freePath,{tier}));
  await no(set(free,freePath,{tier:'premium'},{merge:true}));
  await no(set(free,freePath,{role:'customer',tier:'premium'}));
  await no(set(free,freePath,{role:'customer',displayName:'tier omitted'}));
  await no(update(free,freePath,{tier:'premium',displayName:'mixed attack'}));
  await no(update(free,freePath,{role:'admin'}));
  await no(update(free,freePath,{role:deleteField()}));
  await no(deleteDoc(doc(free,freePath)));
  await no(update(free,premiumPath,{displayName:'another user'}));
  await no(update(anon,freePath,{tier:'premium'}));
  const batch = writeBatch(free);
  batch.update(doc(free,freePath),{displayName:'batch'});
  batch.update(doc(free,freePath),{tier:'premium'});
  await no(batch.commit());
  assert.equal((await get(free,freePath)).data().tier,'free');
  assert.equal((await get(free,freePath)).data().displayName,'Renamed');

  // Legacy missing tier remains free; one-way initialization to free is allowed.
  await ok(update(legacy,legacyPath,{displayName:'Legacy'}));
  await no(update(legacy,legacyPath,{tier:'premium'}));
  await no(update(legacy,legacyPath,{tier:null}));
  await ok(update(legacy,legacyPath,{tier:'free'}));
  await no(update(legacy,legacyPath,{tier:'premium'}));
  await no(update(legacy,legacyPath,{tier:deleteField()}));
  await ok(update(premium,premiumPath,{displayName:'Premium profile'}));
  await no(update(premium,premiumPath,{tier:'free'}));
  await no(update(premium,premiumPath,{tier:deleteField()}));

  // Actual protected collections, not only profile writes.
  for (const p of gated) {
    await no(get(free,p)); await no(get(legacy,p)); await no(get(anon,p));
    await ok(get(premium,p)); await ok(get(owner,p));
  }
  for (const p of privatePaths) {
    await no(get(free,p)); await no(get(premium,p)); await ok(get(owner,p));
  }
  // Authorized admin entitlement changes remain effective immediately.
  await ok(update(owner,freePath,{tier:'premium'}));
  for (const p of gated) await ok(get(free,p));
  for (const p of privatePaths) await no(get(free,p));
  await ok(update(owner,freePath,{tier:'free'}));
  for (const p of gated) await no(get(free,p));
  await ok(update(owner,premiumPath,{tier:'free'}));
  for (const p of gated) await no(get(premium,p));
  await ok(update(owner,premiumPath,{tier:'premium'}));
  for (const p of gated) await ok(get(premium,p));
  console.log('Premium tier emulator permission assertions passed:',pass);
} finally { await env.cleanup(); }
