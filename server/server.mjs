import {extraFrom} from './extra.mjs';
import { randomUUID,createHash } from 'node:crypto';
import { mkdir, readFile, rename, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const maxBodyBytes = 128 * 1024;
const moods = new Set(['Tenang', 'Fokus', 'Lega', 'Lelah']);
const resources = {
  'workout-sessions': 'workouts',
  'journal-entries': 'journals',
  activities:'activities','calendar-plans':'plans','daily-step-totals':'totals','body-weights':'weights',
};

class RequestError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function createStore(file) {
  let pending = Promise.resolve();

  async function read() {
    try {
      return JSON.parse(await readFile(file, 'utf8'));
    } catch (error) {
      if (error.code === 'ENOENT') return { workouts: [], journals: [] };
      throw error;
    }
  }

  return {
    async snapshot() {
      await pending;
      return read();
    },
    change(update) {
      const task = pending.then(async () => {
        const data = await read();
        const result = update(data);
        await mkdir(dirname(file), { recursive: true });
        const temporary = file + '.tmp';
        // A reader can see the previous or the next complete database.
        await writeFile(temporary, JSON.stringify(data, null, 2) + '\n', 'utf8');
        await rename(temporary, file);
        return result;
      });
      pending = task.catch(() => {});
      return task;
    },
  };
}

function requiredText(value, field, max) {
  if (typeof value !== 'string' || value.trim().length === 0 || value.trim().length > max) {
    throw new RequestError(422, field +  ' is required, up to ' + max + ' characters.');
  }
  return value.trim();
}

function validDate(value) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    throw new RequestError(422, 'Use a YYYY-MM-DD date.');
  }
  const parsed = new Date(value + 'T00:00:00.000Z');
  if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value) {
    throw new RequestError(422, 'Invalid date.');
  }
  return value;
}

function workoutFrom(body) {
  if (!Array.isArray(body.sets) || body.sets.length === 0 || body.sets.length > 100) {
    throw new RequestError(422, 'Record between 1 and 100 sets.');
  }
  const sets = body.sets.map(set => {
    if (!set || typeof set !== 'object' ||
        (set.done!=null && typeof set.done!=='boolean') || !Number.isFinite(set.weightKg) || set.weightKg < 0 || set.weightKg > 9999 ||
        !Number.isInteger(set.repetitions) || set.repetitions < 1 || set.repetitions > 999) {
      throw new RequestError(422, 'Check the weight and reps in each set.');
    }
    return {
      exercise: requiredText(set.exercise, 'Exercise name', 100),
      ...(typeof set.exerciseId === 'string' && /^\d{4}$/.test(set.exerciseId) ? {exerciseId: set.exerciseId} : {}),
      weightKg: set.weightKg,
      repetitions: set.repetitions,
      done: set.done ?? true,
    };
  });
  if(!sets.some(s=>s.done)) throw new RequestError(422,'Complete at least one set.');
  if(body.durationMin!=null && (!Number.isInteger(body.durationMin)||body.durationMin<1||body.durationMin>1440)) throw new RequestError(422,'Duration must be between 1 and 1,440 minutes.');
  return { title: requiredText(body.title, 'Session name', 80), date: validDate(body.date), sets, durationMin:body.durationMin??null };
}

function journalFrom(body, data) {
  const date = validDate(body.date);
  if (!moods.has(body.mood)) throw new RequestError(422, 'Choose a valid mood.');
  const workoutSessionId = body.workoutSessionId ?? null;
  if (workoutSessionId !== null &&
      !data.workouts.some(session => session.id === workoutSessionId && session.date === date)) {
    throw new RequestError(422, 'Choose a workout from the same date.');
  }
  return {
    title: body.title == null || (typeof body.title === 'string' && !body.title.trim()) ? '' : requiredText(body.title, 'Journal title', 80),
    body: requiredText(body.body, 'Journal body', 5000),
    mood: body.mood,
    date,
    workoutSessionId,
  };
}

async function readJson(request) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size <= maxBodyBytes) chunks.push(chunk);
  }
  if (size > maxBodyBytes) throw new RequestError(413, 'The request is too large.');
  try {
    const body = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if (body === null || typeof body !== 'object' || Array.isArray(body)) throw new Error('Invalid body');
    return body;
  } catch {
    throw new RequestError(400, 'The request body must be a JSON object.');
  }
}

function send(response, status, body) {
  if (status === 204) {
    response.writeHead(status);
    response.end();
    return;
  }
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  response.end(JSON.stringify(body,(k,v)=>k==='requestKey'?undefined:v));
}

function clearLinks(data, sessionId, dateToKeep) {
  for (const entry of data.journals) {
    if (entry.workoutSessionId === sessionId && entry.date !== dateToKeep) {
      entry.workoutSessionId = null;
    }
  }
}

export function createReyncanaServer(file = fileURLToPath(new URL('./data/reyncana.json', import.meta.url)), verify = null) {
  const store = createStore(file);
  return createServer(async (request, response) => {
    try {
      const url = new URL(request.url, 'http://localhost');
      const method = request.method;
      if (method === 'GET' && url.pathname === '/health') {
        await store.snapshot();
        return send(response, 200, { status: 'ok' });
      }

      let uid=null;
      if (verify) {
        const auth=request.headers.authorization;
        if(!auth?.startsWith('Bearer ')) throw new RequestError(401,'Sign in again.');
        let claims;try{claims=await verify(auth.slice(7));}catch{throw new RequestError(401,'Your session expired.');}
        if(!claims?.uid || claims.email_verified!==true)throw new RequestError(403,'Verify your email first.');
        uid=createHash('sha256').update(claims.uid).digest('hex');
      }else if(request.headers.authorization) throw new RequestError(403,'This server is using local mode. Check account settings.');
      function scope(db){
        let data=db;if(uid){db.accounts??={};data=db.accounts[uid]??={};}
        for(const name of Object.values(resources))data[name]??=[];
        return data;
      }
      const path=url.pathname.replace(/^[/]api[/]v1(?=[/])/,'').replace(/[/]$/,'');
      const [,resource,id,...rest]=path.split('/');
      if(!Object.hasOwn(resources,resource)||rest.length)throw new RequestError(404,'Endpoint not found.');
      const key=resources[resource];
      const fieldsFor=(body,data)=>{
        const date=validDate(body.date);
        const offset=Number(request.headers['x-utc-offset']??-new Date().getTimezoneOffset());
        if(!Number.isInteger(offset)||Math.abs(offset)>840)throw new RequestError(400,'Invalid time zone.');
        if(key!=='plans' && date>new Date(Date.now()+offset*60000).toISOString().slice(0,10))throw new RequestError(422,'Choose today or an earlier date.');
        if(key==='weights' && data.weights.some(e=>e.date===date&&e.id!==id)) throw new RequestError(409,'A weight entry already exists for this date.');
        if(key==='totals' && data.totals.some(e=>e.date===date&&e.id!==id))throw new RequestError(409,'A step total already exists for this date.');
        return key==='workouts'?workoutFrom(body):key==='journals'?journalFrom(body,data):extraFrom(body,key,validDate,requiredText,RequestError);
      };
      if (method === 'GET') {
        const data = scope(await store.snapshot());
        if (id) {
          const item = data[key].find(record => record.id === id);
          if (!item) throw new RequestError(404, 'Record not found.');
          return send(response, 200, item);
        }
        const date = url.searchParams.get('date');
        if (date !== null) validDate(date);
        const items = data[key]
          .filter(item => date === null || item.date === date)
          .sort((a, b) => b.date.localeCompare(a.date) || b.createdAt.localeCompare(a.createdAt));
        return send(response, 200, items);
      }

      if (method === 'POST' && !id) {
        const body = await readJson(request);
        const item = await store.change(db => {
          const data=scope(db);
          const requestKey=String(request.headers['idempotency-key']??'').slice(0,128);
          if(requestKey){const prior=data[key].find(e=>e.requestKey===requestKey);if(prior)return prior;}
          const clientId = body.clientId;
          if (clientId != null && (typeof clientId !== 'string' || !/^[0-9a-f]{32}$/.test(clientId))) {
            throw new RequestError(422, 'Invalid record ID.');
          }
          if (clientId && data[key].some(row => row.id === clientId)) {
            throw new RequestError(409, 'This record already exists.');
          }
          const fields = fieldsFor(body,data);
          const record = { ...fields, requestKey, id: clientId ?? randomUUID(), createdAt: new Date().toISOString() };
          data[key].push(record);
          return record;
        });
        return send(response, 201, item);
      }

      if (method === 'PUT' && id) {
        const body = await readJson(request);
        const item = await store.change(db => {
          const data=scope(db);
          const position = data[key].findIndex(record => record.id === id);
          if (position === -1) throw new RequestError(404, 'Record not found.');
          const fields = fieldsFor(body,data);
          const record = { ...data[key][position], ...fields };
          data[key][position] = record;
          if (key === 'workouts') clearLinks(data, id, record.date);
          return record;
        });
        return send(response, 200, item);
      }

      if (method === 'DELETE' && id) {
        await store.change(db => {
          const data=scope(db);
          const position = data[key].findIndex(record => record.id === id);
          if (position === -1) throw new RequestError(404, 'Record not found.');
          data[key].splice(position, 1);
          if (key === 'workouts') clearLinks(data, id);
        });
        return send(response, 204);
      }

      response.setHeader('Allow', id ? 'GET, PUT, DELETE' : 'GET, POST');
      throw new RequestError(405, 'This HTTP method is unavailable here.');
    } catch (error) {
      if (error instanceof RequestError) return send(response, error.status, { message: error.message });
      console.error(error);
      return send(response, 500, { message: 'The server could not process this request. Try again.' });
    }
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const port = Number(process.env.PORT || 8080);
  let verify=null;
  if(process.env.FIREBASE_PROJECT_ID){
    const {initializeApp}=await import('firebase-admin/app');
    const {getAuth}=await import('firebase-admin/auth');
    const auth=getAuth(initializeApp({projectId:process.env.FIREBASE_PROJECT_ID}));verify=token=>auth.verifyIdToken(token);
  }
  createReyncanaServer(undefined,verify).listen(port, '127.0.0.1', () => {
    console.log('REST API Reyncana berjalan di http://127.0.0.1:' + port);
  });
}
