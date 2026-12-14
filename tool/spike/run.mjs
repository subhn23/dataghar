// Connects the Linux build and the web build of tool/spike/main.dart to each
// other on this computer, in both directions.
//   node tool/spike/run.mjs <linux binary> <web build dir> <scratch dir>
import {spawn} from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';

const [binary, webDir, scratch] = process.argv.slice(2);
const sleep = ms => new Promise(r => setTimeout(r, ms));
const types = {'.js': 'text/javascript', '.mjs': 'text/javascript',
  '.wasm': 'application/wasm', '.html': 'text/html', '.json': 'application/json'};
const server = http.createServer((req, res) => {
  let file = path.join(webDir, new URL(req.url, 'http://x').pathname);
  if (file.endsWith('/')) file += 'index.html';
  if (!file.startsWith(path.resolve(webDir)) || !fs.existsSync(file)) {
    res.writeHead(404); return res.end();
  }
  res.writeHead(200, {'content-type': types[path.extname(file)] ?? 'application/octet-stream'});
  fs.createReadStream(file).pipe(res);
}).listen(8766, '127.0.0.1');

const profile = fs.mkdtempSync(path.join(scratch, 'chrome-'));
const chrome = spawn('chromium', ['--headless', `--user-data-dir=${profile}`,
  '--remote-debugging-port=9334', '--enable-unsafe-swiftshader', 'about:blank']);
for (let i = 0; i < 50; i++) {
  try { await fetch('http://127.0.0.1:9334/json/version'); break; } catch { await sleep(200); }
}

async function round(webRole) {
  const dir = fs.mkdtempSync(path.join(scratch, 'spike-'));
  const lines = [];
  const say = (side, text) => { lines.push(text); console.log(`  ${side}: ${text.slice(0, 120)}`); };
  console.log(`web ${webRole}s, linux ${webRole === 'offer' ? 'answer' : 'offer'}s`);

  const linux = spawn(binary, [], {env: {...process.env, SPIKE_DIR: dir,
    SPIKE_ROLE: webRole === 'offer' ? 'answer' : 'offer'}});
  let buffer = '';
  linux.stdout.on('data', d => {
    buffer += d;
    let at;
    while ((at = buffer.indexOf('\n')) >= 0) {
      const line = buffer.slice(0, at); buffer = buffer.slice(at + 1);
      if (line.startsWith('SPIKE ')) say('linux', line.slice(6));
    }
  });
  const exited = new Promise(r => linux.on('exit', r));

  const page = await (await fetch('http://127.0.0.1:9334/json/new?about:blank', {method: 'PUT'})).json();
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  let id = 0;
  const send = (method, params = {}) => ws.send(JSON.stringify({id: ++id, method, params}));
  const give = code => send('Runtime.evaluate', {expression: `window.spikeIn = ${JSON.stringify(code)}`});
  let webDone;
  const web = new Promise(r => webDone = r);
  ws.onmessage = e => {
    const m = JSON.parse(e.data);
    if (m.method === 'Runtime.exceptionThrown') {
      say('web', 'exception ' + m.params.exceptionDetails.exception?.description);
    }
    if (m.method !== 'Runtime.consoleAPICalled') return;
    const text = m.params.args.map(a => a.value ?? a.description).join(' ');
    if (!text.startsWith('SPIKE ')) return;
    const [kind, code] = text.slice(6).split(' ');
    // The web side's code goes to the file the Linux side is waiting for.
    if ((kind === 'offer' || kind === 'answer') && code?.startsWith('DG1:')) {
      fs.writeFileSync(path.join(dir, kind + '.tmp'), code);
      fs.renameSync(path.join(dir, kind + '.tmp'), path.join(dir, kind));
      return;
    }
    say('web', text.slice(6));
    if (kind === 'ok' || kind === 'failed') webDone();
  };
  await new Promise(r => ws.onopen = r);
  send('Runtime.enable');
  send('Page.enable');
  send('Page.navigate', {url: `http://127.0.0.1:8766/?role=${webRole}`});

  // And the Linux side's code goes into the page.
  const wanted = path.join(dir, webRole === 'offer' ? 'answer' : 'offer');
  const poll = setInterval(() => {
    if (fs.existsSync(wanted)) { give(fs.readFileSync(wanted, 'utf8')); clearInterval(poll); }
  }, 200);

  await Promise.race([Promise.all([web, exited]), sleep(100000)]);
  clearInterval(poll);
  linux.kill();
  ws.close();
  await fetch(`http://127.0.0.1:9334/json/close/${page.id}`);
  return lines.filter(l => l === 'ok').length === 2;
}

const results = [await round('offer'), await round('answer')];
chrome.kill();
server.close();
console.log(results.every(Boolean) ? 'PASS' : 'FAIL');
process.exit(results.every(Boolean) ? 0 : 1);
