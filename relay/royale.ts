// Single-process Casino Royale matchmaker and WebSocket relay. No persistent player records.
import { randomInt } from "node:crypto";
import type { ServerWebSocket } from "bun";

type Client = { id: number; room?: Room; active: number; tokens: number; rateTime: number; nextQuery: number };
type Socket = ServerWebSocket<Client>;
type Room = { code: string; name: string; listed: boolean; next: number; peers: Map<number, Socket> };
const rooms = new Map<string, Room>();
const clients = new Set<Socket>();
const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const guestActions = new Set(["move","table","sit","stand","ready","plus","minus","add","drop","call","raise","fold"]);
const hostActions = new Set(["world","enter","people","notice","answer","reject","chairs","hand","table","table_denied"]);
function invite() {
  let code;
  do { code = Array.from({length:8}, () => alphabet[randomInt(alphabet.length)]).join(""); }
  while (rooms.has(code));
  return code;
}
function send(ws: Socket | undefined, ...data: unknown[]) {
  if (ws && ws.readyState === 1 && ws.send(JSON.stringify(data)) === 0) ws.close(1013,"Slow connection");
}
function leave(ws: Socket) {
  clients.delete(ws);
  const {room,id} = ws.data;
  if (!room) return;
  ws.data.room = undefined;
  room.peers.delete(id);
  if (id === 1) {
    rooms.delete(room.code);
    for (const guest of room.peers.values()) {
      guest.data.room = undefined;
      send(guest,"ended");
      guest.close(4001,"Host left");
    }
    room.peers.clear();
  } else send(room.peers.get(1),"left",id);
}
function lobby(ws: Socket, msg: unknown[]) {
  const [op, raw, option] = msg;
  if (Date.now() < ws.data.nextQuery) return send(ws,"error","Slow down and try again.");
  ws.data.nextQuery = Date.now()+250;
  const open = [...rooms.values()].filter(r => r.listed && r.peers.size < 8)
    .sort((a,b) => b.peers.size-a.peers.size);
  if (op === "list") return send(ws,"rooms",open.map(r => [r.code,r.name,r.peers.size]));
  if (typeof op !== "string" || typeof raw !== "string" || !["host","join","quick"].includes(String(op))) return ws.close(1008);
  const name = raw.replace(/[^a-zA-Z0-9 _-]/g,"").trim().slice(0,14) || "Guest";
  let room: Room | undefined;
  if (op === "join") {
    room = rooms.get(String(option).trim().toUpperCase());
    if (!room) return send(ws,"error","Room not found. Check the invite code and relay.");
    if (room.peers.size >= 8) return send(ws,"error","Casino full. Try Quick match.");
  } else if (op === "quick") room = open[0];
  if (!room) {
    if (rooms.size >= 100) return send(ws,"error","Hosting capacity reached. Join an open casino.");
    room = {code:invite(),name,listed:op === "quick" || option === true,next:1,peers:new Map()};
    rooms.set(room.code,room);
  }
  const id = room.next++;
  room.peers.set(id,ws);
  ws.data.id = id;
  ws.data.room = room;
  send(ws,"room",room.code,id,room.listed);
  if (id !== 1) send(room.peers.get(1),"arrived",id,name);
}
const railway = Boolean(process.env.RAILWAY_PROJECT_ID);
const server = Bun.serve<Client>({
  hostname: process.env.BIND_HOST || (railway || process.env.PORT ? "0.0.0.0" : "127.0.0.1"),
  port: Number(process.env.PORT || (railway ? 8080 : 8787)),
  fetch(req, server) {
    const path = new URL(req.url).pathname;
    if (path === "/health") return Response.json({service:"royale",protocol:1});
    if (path !== "/royale/v1" || req.headers.has("origin")) return new Response("Not found",{status:404});
    if (clients.size >= 512) return new Response("Full",{status:503});
    const now = Date.now();
    if (server.upgrade(req,{data:{id:0,active:now,tokens:100,rateTime:now,nextQuery:0}})) return;
    return new Response("WebSocket required",{status:426});
  },
  websocket: {
    maxPayloadLength: 32768, backpressureLimit: 524288, closeOnBackpressureLimit: true,
    idleTimeout: 60, perMessageDeflate: false,
    open(ws) { clients.add(ws); },
    close(ws) { leave(ws); },
    message(ws, text) {
      const d = ws.data;
      const now = Date.now();
      const rate = d.id === 1 ? 480 : 50;
      d.tokens = Math.min(rate*2,d.tokens+(now-d.rateTime)*rate/1000) - 1 - text.length/4096;
      d.rateTime = d.active = now;
      if (typeof text !== "string" || d.tokens < 0 || (d.id !== 1 && text.length > 4096)) return ws.close(1008);
      let msg;
      try { msg = JSON.parse(text); } catch { return ws.close(1007); }
      if (!Array.isArray(msg)) return ws.close(1008);
      if (msg[0] === "ping") return send(ws,"pong");
      const room = d.room;
      if (!room) return lobby(ws,msg);
      const [op,to,kind,value] = msg;
      // Only the host can address guests. Replace the destination with the authenticated socket ID.
      if (op !== "game" || !Number.isSafeInteger(to) || (d.id === 1
          ? to <= 1 || !hostActions.has(kind)
          : to !== 1 || !guestActions.has(kind))) return ws.close(1008);
      try { send(room.peers.get(to),"game",d.id,kind,value); }
      catch { ws.close(1007); }
    }
  }
});
setInterval(() => {
  for (const ws of clients) if (Date.now()-ws.data.active > 35000) ws.close(4000,"Timed out");
},5000).unref();
console.log("Royale relay listening on",server.hostname,server.port);
