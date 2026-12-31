// Run with Node 22+ or Bun against a fresh local instance.
import assert from 'node:assert/strict';
const sockets = [];
async function connect(){
  const ws = new WebSocket('ws://127.0.0.1:8787/royale/v1');
  sockets.push(ws);
  const queue = [], waiting = [];
  ws.onmessage = e => { const msg = JSON.parse(e.data); if (waiting.length) waiting.shift()(msg); else queue.push(msg); };
  ws.take = () => new Promise((resolve,reject) => {
    const timeout = setTimeout(()=>reject(Error('Reply timed out')),2500);
    const done = v => {clearTimeout(timeout);resolve(v)};
    if(queue.length) done(queue.shift()); else waiting.push(done);
  });
  ws.ask = (...msg)=>{ws.send(JSON.stringify(msg));return ws.take()};
  await new Promise((ok,no)=>{ws.onopen=ok;ws.onerror=no});
  return ws;
}
try {
  const a = await connect(), b = await connect();
  const hidden = (await a.ask("host","Hidden",false))[1];
  assert.deepEqual(await (await connect()).ask("list"),["rooms",[]]);
  const [op,code,id,listed] = await b.ask("quick","June");
  assert.equal(op,'room');assert.equal(id,1);assert.equal(listed,true);
  assert.notEqual(code,hidden);
  assert.deepEqual(await (await connect()).ask("list"),["rooms",[[code,"June",1]]]);
  const f = await connect();
  assert.deepEqual(await f.ask("join","Friend",hidden.toLowerCase()),["room",hidden,2,false]);
  assert.deepEqual(await a.take(),["arrived",2,"Friend"]);
  f.send(JSON.stringify(["game",1,"sit",1000]));
  assert.deepEqual(await a.take(),["game",2,"sit",1000]);
  a.send(JSON.stringify(["game",2,"notice","Seated"]));
  assert.deepEqual(await f.take(),["game",1,"notice","Seated"]);
  const bad = await connect();
  await bad.ask("join","Invalid",hidden);await a.take();
  bad.send(JSON.stringify(["game",2,"notice","Spoof"]));
  assert.deepEqual(await a.take(),["left",3]);
  a.close();
  assert.deepEqual(await f.take(),["ended"]);
  assert.equal((await (await connect()).ask("join","Test",hidden))[0],"error");
  for(let i=2;i<=8;i++){
    const player = await connect();
    assert.deepEqual(await player.ask("quick","Player"),["room",code,i,true]);
    assert.deepEqual(await b.take(),["arrived",i,"Player"]);
  }
  assert.equal((await (await connect()).ask("join","Overflow",code))[0],"error");
  assert.deepEqual(await (await connect()).ask("list"),["rooms",[]]);
  assert.notEqual((await (await connect()).ask("quick","Next"))[1],code);
  console.log('PASS private codes, discovery, quick match, isolation, invalid route rejection, cleanup, 8-seat cap');
} finally { for (const ws of sockets) ws.close(); }
