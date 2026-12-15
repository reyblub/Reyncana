export function extraFrom(body,key,validDate,requiredText,RequestError){
  const date=validDate(body.date);
  function number(v,label,limit,required=false,min=1){
    if(v==null&&!required)return null;
    if(!Number.isInteger(v)||v<min||v>limit)throw new RequestError(422,'Check '+label+'.');
    return v;
  }
  function time(v){if(v==null||v==='')return null;if(typeof v!=='string'||!/^([01]\d|2[0-3]):[0-5]\d$/.test(v))throw new RequestError(422,'Use 24-hour time.');return v;}
  const note=body.note==null||body.note===''?'':requiredText(body.note,'Notes',1000);
  if (key === 'weights') {
    const kg = body.weightKg;
    if (!Number.isFinite(kg) || kg < 1 || kg > 650) throw new RequestError(422, 'Enter a weight between 1 and 650 kg.');
    return {date, kind:'weight', title:'Body Weight', weightKg:Math.round(kg * 100) / 100};
  }
  if(key==='plans'){
    const start=time(body.startTime),end=time(body.endTime);
    if(end&&(!start||end<=start))throw new RequestError(422,'The end time must follow the start time.');
    const guide=body.guide??null;if(guide!==null&&!['Push','Pull','Legs'].includes(guide))throw new RequestError(422,'Unknown workout guide.');
    const exerciseIds = body.exerciseIds ?? [];
    if (!Array.isArray(exerciseIds) || exerciseIds.length > 100 ||
        !exerciseIds.every(id => typeof id === 'string' && /^[0-9]{4}$/.test(id)) ||
        new Set(exerciseIds).size !== exerciseIds.length) throw new RequestError(422,'Invalid planned exercise list.');
    return {date,kind:'plan',exerciseIds,title:requiredText(body.title,'Plan name',80),note,startTime:start,endTime:end,guide};
  }
  if(key==='totals')return {date,kind:'steps',title:'Daily Steps',steps:number(body.steps,'steps',999999,true,0)};
  const run=body.kind==='run';if(!run&&body.kind!=='walk')throw new RequestError(422,'Choose an activity type.');
  return {date,kind:body.kind,title:run?'Running':'Walking',note,distanceM:number(body.distanceM,'distance',1000000,run),durationMin:number(body.durationMin,'duration',1440,run),steps:number(body.steps,'steps',999999,!run)};
}
