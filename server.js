// Realities of Universe - serwer multiplayer (relay przez WebSocket)
// Uruchom: npm install && npm start     (port z env PORT, domyślnie 8080)
// Zmienne: MAX_PLAYERS (domyślnie 5), ALLOWED_ORIGINS (po przecinku, puste = wszyscy)

const http = require('http');
const { WebSocketServer } = require('ws');

const PORT = parseInt(process.env.PORT || '8080', 10);
const MAX_PLAYERS = parseInt(process.env.MAX_PLAYERS || '5', 10);
const ALLOWED_ORIGINS = (process.env.ALLOWED_ORIGINS || '')
  .split(',').map((s) => s.trim()).filter(Boolean);
const MAX_MSGS_PER_SEC = 40;

const players = new Map(); // id -> { ws, name, state, msgCount, windowStart }
let nextId = 1;

const server = http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8', 'Access-Control-Allow-Origin': '*' });
  res.end(`Realities of Universe server OK - gracze ${players.size}/${MAX_PLAYERS}\n`);
});

const wss = new WebSocketServer({ server, maxPayload: 1024 });

function send(ws, obj) {
  if (ws.readyState === ws.OPEN) ws.send(JSON.stringify(obj));
}

function broadcast(obj, exceptId) {
  const text = JSON.stringify(obj);
  for (const [id, p] of players) {
    if (id !== exceptId && p.ws.readyState === p.ws.OPEN) p.ws.send(text);
  }
}

function cleanName(raw, id) {
  const s = String(raw || '').replace(/[^\p{L}\p{N} _.\-]/gu, '').trim().slice(0, 16);
  return s || `Pilot${id}`;
}

const num = (v) => typeof v === 'number' && Number.isFinite(v);
const numArray = (a, n) => Array.isArray(a) && a.length === n && a.every(num);

function cleanState(m) {
  if (!numArray(m.p, 3) || !numArray(m.q, 4)) return null;
  if (m.p.some((v) => Math.abs(v) > 1e7)) return null;
  return {
    p: m.p,
    q: m.q,
    f: m.f === 1 ? 1 : 0,
    sc: String(m.sc || 'w').slice(0, 8),
    sh: Number.isInteger(m.sh) && m.sh >= 0 && m.sh < 16 ? m.sh : 0,
  };
}

wss.on('connection', (ws, req) => {
  const origin = req.headers.origin;
  if (ALLOWED_ORIGINS.length && origin && !ALLOWED_ORIGINS.includes(origin)) {
    ws.close(1008, 'origin');
    return;
  }

  if (players.size >= MAX_PLAYERS) {
    send(ws, { t: 'full' });
    ws.close(1013, 'full');
    return;
  }

  const id = nextId++;
  const player = { ws, name: `Pilot${id}`, state: null, msgCount: 0, windowStart: Date.now(), alive: true };
  players.set(id, player);

  send(ws, {
    t: 'welcome',
    id,
    players: [...players].filter(([pid]) => pid !== id).map(([pid, p]) => ({ id: pid, name: p.name })),
  });
  broadcast({ t: 'join', id, name: player.name }, id);

  // dotychczasowe pozycje innych graczy
  for (const [pid, p] of players) {
    if (pid !== id && p.state) send(ws, { t: 's', id: pid, ...p.state });
  }

  ws.on('pong', () => { player.alive = true; });

  ws.on('message', (data) => {
    const now = Date.now();
    if (now - player.windowStart > 1000) { player.windowStart = now; player.msgCount = 0; }
    if (++player.msgCount > MAX_MSGS_PER_SEC) return;

    let m;
    try { m = JSON.parse(data.toString()); } catch { return; }
    if (!m || typeof m !== 'object') return;

    if (m.t === 'hello') {
      player.name = cleanName(m.name, id);
      broadcast({ t: 'join', id, name: player.name }, id);
    } else if (m.t === 's') {
      const st = cleanState(m);
      if (!st) return;
      player.state = st;
      broadcast({ t: 's', id, ...st }, id);
    }
  });

  ws.on('close', () => {
    if (players.get(id) === player) {
      players.delete(id);
      broadcast({ t: 'leave', id });
    }
  });

  ws.on('error', () => {});
});

// wykrywanie martwych połączeń (utrzymuje też połączenie przy proxy)
setInterval(() => {
  for (const [, p] of players) {
    if (!p.alive) { p.ws.terminate(); continue; }
    p.alive = false;
    p.ws.ping();
  }
}, 25000);

server.listen(PORT, () => console.log(`ROU server na porcie ${PORT}, max graczy: ${MAX_PLAYERS}`));
