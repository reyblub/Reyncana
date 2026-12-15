import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp,rm} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {createReyncanaServer} from './server.mjs';

const date='2025-01-04';
const set={exercise:'Push-up lutut',weightKg:0,repetitions:10};
const workout={title:'Sesi A',date,sets:[set]};
async function fixture(t,verify) {
 const dir=await mkdtemp(join(tmpdir(),'reyncana-'));
 const file=join(dir,'data.json');
 let server,url;
 async function start() {
  server=createReyncanaServer(file,verify);
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  url='http://127.0.0.1:'+server.address().port+'/api/v1/';
 }
 async function stop(){server.closeAllConnections();await new Promise(resolve=>server.close(resolve));}
 t.after(async()=>{await stop();await rm(dir,{recursive:true,force:true});});
 await start();
 async function request(method,path,body,headers={}){
  const r=await fetch(url+path,{method,headers:{'Content-Type':'application/json',...headers},body:body?JSON.stringify(body):undefined});
  return {status:r.status,data:r.status===204?null:await r.json()};
 }
 return {request,restart:async()=>{await stop();await start();}};
}
test('Set lama, set tertunda, retry POST dan data setelah restart',(async t=>{
 const {request,restart}=await fixture(t);
 const payload={...workout,sets:[set,{...set,done:false}]},headers={'Idempotency-Key':'draft-one'};
 const [a,b]=await Promise.all([request('POST','workout-sessions',payload,headers),request('POST','workout-sessions',payload,headers)]);
 assert.equal(a.status,201);assert.equal(b.data.id,a.data.id);assert.equal('requestKey' in a.data,false);
 await restart();const rows=(await request('GET','workout-sessions?date='+date)).data;
 assert.equal(rows.length,1);assert.deepEqual(rows[0].sets.map(s=>s.done),[true,false]);
 assert.equal((await request('POST','workout-sessions',{...workout,sets:[{...set,done:false}]})).status,422);
}));
test('Jurnal tetap ada setelah sesi dipindah atau dihapus',async t=>{
 const {request}=await fixture(t),w=(await request('POST','workout-sessions',workout)).data;
 const j={date,workoutSessionId:w.id,title:'',body:'Hari pertama',mood:'Tenang'};
 const entry=(await request('POST','journal-entries',j)).data,wp='workout-sessions/'+w.id,jp='journal-entries/'+entry.id;
 assert.equal((await request('PUT',wp,{...workout,date:'2025-01-05'})).status,200);assert.equal((await request('GET',jp)).data.workoutSessionId,null);
 await request('PUT',wp,workout);assert.equal((await request('PUT',jp,{...j,body:'Selesai'})).data.workoutSessionId,w.id);
 assert.equal((await request('DELETE',wp)).status,204);assert.equal((await request('GET',jp)).data.workoutSessionId,null);
 assert.equal((await request('DELETE',jp)).status,204);assert.equal((await request('GET',jp)).status,404);
});
test('CRUD aktivitas, rencana dan total langkah',async t=>{
 const {request}=await fixture(t);
 for(const [path,body] of [['activities',{date,kind:'run',distanceM:2500,durationMin:20}],['activities',{date,kind:'walk',steps:1500}],['calendar-plans',{date,title:'Push',guide:'Push',startTime:'09:00'}],['daily-step-totals',{date,steps:0}]]){
  const a=await request('POST',path,body);assert.equal(a.status,201);const detail=path+'/'+a.data.id;
  assert.equal((await request('GET',detail)).data.date,date);
  assert.equal((await request('PUT',detail,{...body,date:'2025-01-06'})).data.date,'2025-01-06');
  assert.equal((await request('GET',path+'?date=2025-01-06')).data.length,1);
  assert.equal((await request('DELETE',detail)).status,204);assert.equal((await request('GET',detail)).status,404);
 }
});
test('Batas tanggal, jam, total harian dan jarak',async t=>{
 const {request}=await fixture(t);
 assert.equal((await request('POST','activities',{kind:'run',date,distanceM:1})).status,422);
 assert.equal((await request('POST','activities',{kind:'walk',date:'2099-01-01',steps:1})).status,422);
 assert.equal((await request('POST','calendar-plans',{date:'2099-01-01',title:'Pull'})).status,201);
 assert.equal((await request('POST','calendar-plans',{date,title:'Pull',startTime:'09:00',endTime:'08:00'})).status,422);
 assert.equal((await request('POST','daily-step-totals',{date,steps:0})).status,201);
 assert.equal((await request('POST','daily-step-totals',{date,steps:900})).status,409);
 assert.equal((await request('POST','journal-entries',{date,mood:'Tenang',body:'Isi',title:4})).status,422);
});
test('Mode akun membatasi akses per identitas terverifikasi',async t=>{
 const {request}=await fixture(t,async uid=>({uid,email_verified:uid!=='guest'}));
 const a={Authorization:'Bearer a'},b={Authorization:'Bearer b'};
 assert.equal((await request('GET','workout-sessions')).status,401);
 assert.equal((await request('GET','workout-sessions',undefined,{Authorization:'Bearer guest'})).status,403);
 const w=await request('POST','workout-sessions',workout,a);
 assert.equal(w.status,201);assert.deepEqual((await request('GET','workout-sessions',undefined,b)).data,[]);
 assert.equal((await request('DELETE','workout-sessions/'+w.data.id,undefined,b)).status,404);
 assert.equal((await request('GET','workout-sessions/'+w.data.id,undefined,a)).status,200);
});

test('Body weight: create, read, update, restart, delete, and per-day validation', async t => {
  const {request, restart} = await fixture(t);
  const clientId = 'b'.repeat(32);
  const body = {date, weightKg: 72.45, clientId};
  assert.equal((await request('POST', 'body-weights', {...body, weightKg: 0})).status, 422);
  const saved = await request('POST', 'body-weights', body, {'Idempotency-Key': 'weight-1'});
  assert.equal(saved.status, 201);
  assert.equal(saved.data.id, clientId);
  assert.equal(saved.data.kind, 'weight');
  assert.equal((await request('POST', 'body-weights', {date, weightKg: 71})).status, 409);
  assert.equal((await request('PUT', 'body-weights/' + clientId, {date, weightKg: 71.8})).status, 200);
  await restart();
  assert.equal((await request('GET', 'body-weights?date=' + date)).data[0].weightKg, 71.8);
  assert.equal((await request('DELETE', 'body-weights/' + clientId)).status, 204);
  assert.deepEqual((await request('GET', 'body-weights')).data, []);
});

test('Catalog IDs survive plan edits and workout logging; long names are accepted', async t => {
  const {request} = await fixture(t);
  const plan = {title: 'Upper Body Push', date, guide: 'Push', exerciseIds: ['0001','0294']};
  const created = await request('POST', 'calendar-plans', plan);
  assert.equal(created.status, 201);
  assert.deepEqual(created.data.exerciseIds, plan.exerciseIds);
  const detail = 'calendar-plans/' + created.data.id;
  assert.equal((await request('PUT', detail, {...plan, exerciseIds: ['0294']})).status, 200);
  assert.deepEqual((await request('GET', detail)).data.exerciseIds, ['0294']);
  assert.equal((await request('POST', 'calendar-plans', {...plan, exerciseIds: ['0001','0001']})).status, 422);
  const exercise = 'Dumbbell Seated Biceps Curl to Shoulder Press With Alternating Arms';
  const session = await request('POST', 'workout-sessions', {...workout,
    sets: [{...set, exercise, exerciseId: '3547'}]});
  assert.equal(session.status, 201);
  assert.equal(session.data.sets[0].exerciseId, '3547');
  assert.equal(session.data.sets[0].exercise, exercise);
});

test('Offline replay keeps IDs stable across retries and linked journal entries', async t => {
  const {request, restart} = await fixture(t);
  const workoutId = 'a'.repeat(32), journalId = 'c'.repeat(32);
  const post = () => request('POST', 'workout-sessions', {...workout, clientId: workoutId},
    {'Idempotency-Key': 'create-workout'});
  assert.equal((await post()).data.id, workoutId);
  await restart();
  assert.equal((await post()).data.id, workoutId);
  assert.equal((await request('GET', 'workout-sessions')).data.length, 1);
  const journal = await request('POST', 'journal-entries', {clientId: journalId, date,
    body: 'Felt good', mood: 'Fokus', workoutSessionId: workoutId});
  assert.equal(journal.data.workoutSessionId, workoutId);
  await request('DELETE', 'workout-sessions/' + workoutId);
  assert.equal((await request('GET', 'journal-entries/' + journalId)).data.workoutSessionId, null);
});

test('Every catalog entry has a unique ID, media filenames and English instructions', async () => {
  const {readFile} = await import('node:fs/promises');
  const list = JSON.parse(await readFile(new URL('../assets/catalog/exercises.json', import.meta.url)));
  assert.equal(list.length, 1324);
  assert.equal(new Set(list.map(e => e.id)).size, list.length);
  for (const e of list) {
    assert.ok(e.n && e.tg && e.bp && e.eq && e.st.length);
    assert.match(e.img, /\.jpg$/);
    assert.match(e.gif, /\.gif$/);
  }
});
