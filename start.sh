#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
DIST_DIR="$PROJECT_DIR/dist"
DEPLOYMENT_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
DEPLOYMENT_FILE="/home/runner/work/_temp/omgithub-web/deployment-output.json"

run() { /usr/bin/time -p "$@"; }
run mkdir -p "$DIST_DIR" "$DEPLOYMENT_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run npm ci --no-audit --no-fund
  else
    run npm install --no-audit --no-fund
  fi
  has_build="$(run node -e 'const p=require(process.argv[1]); process.stdout.write(p.scripts?.build ? "yes" : "no")' "$PROJECT_DIR/package.json")"
  if [[ "$has_build" == yes ]]; then
    run npm run build
  fi
  if [[ ! -f "$DIST_DIR/index.html" ]]; then
    for candidate in "$PROJECT_DIR/build/index.html" "$PROJECT_DIR/out/index.html" "$PROJECT_DIR/index.html"; do
      if [[ -f "$candidate" ]]; then
        run cp -R "$(dirname "$candidate")/." "$DIST_DIR/"
        break
      fi
    done
  fi
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  run cp "$PROJECT_DIR/index.html" "$DIST_DIR/index.html"
fi

# This project has no checked-in app source yet. Keep the runnable Tetris build
# self-contained in dist so the normal static deployment path remains usable.
if [[ ! -f "$DIST_DIR/index.html" ]]; then
  run tee "$DIST_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#080b12">
<title>BLOCK//FALL — Tetris</title>
<style>
:root{color-scheme:dark;--bg:#080b12;--panel:#101521;--line:#252d3d;--muted:#8290a5;--ink:#f4f7ff;--cyan:#4de8d4;--pink:#ff5b9d;--yellow:#ffd166}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% -20%,#17233a 0,transparent 60%),var(--bg);color:var(--ink);font-family:'Space Grotesk',system-ui,sans-serif;display:flex;justify-content:center;align-items:center;padding:28px 16px}.shell{width:min(100%,850px)}header{display:flex;align-items:end;justify-content:space-between;margin-bottom:20px}.eyebrow,.label,.tag{font:500 10px 'DM Mono',monospace;letter-spacing:.17em;color:var(--muted)}h1{font-size:clamp(25px,5vw,38px);line-height:1;margin:8px 0 0;letter-spacing:-.06em}h1 span{color:var(--cyan)}.live{color:var(--cyan);font:11px 'DM Mono',monospace;letter-spacing:.12em}.layout{display:grid;grid-template-columns:minmax(0,1fr) 220px;gap:15px}.board-wrap,.card{border:1px solid var(--line);background:linear-gradient(145deg,rgba(20,27,41,.96),rgba(12,16,25,.96));border-radius:16px;box-shadow:0 20px 70px #0005}.board-wrap{padding:14px;display:flex;justify-content:center;position:relative}.board-inner{position:relative;width:min(100%,310px);aspect-ratio:1/2;max-height:620px}canvas#board{width:100%;height:100%;display:block;border-radius:8px;background:#090d16;border:1px solid #293249}.overlay{position:absolute;inset:0;display:grid;place-items:center;text-align:center;background:#080b12c9;border-radius:8px;padding:20px}.overlay.hidden{display:none}.overlay strong{display:block;font-size:24px;letter-spacing:-.04em}.overlay p{color:var(--muted);font-size:13px;margin:8px 0 18px}.side{display:flex;flex-direction:column;gap:12px}.card{padding:15px}.stats{display:grid;grid-template-columns:1fr 1fr;gap:12px}.stat{padding:11px;background:#080c14;border:1px solid #222b3b;border-radius:10px}.value{display:block;font:500 22px 'DM Mono',monospace;margin-top:7px}.next-box{height:104px;display:grid;place-items:center;margin-top:9px;border-radius:10px;background:#080c14;border:1px solid #222b3b}#next{width:105px;height:84px}.actions{display:flex;gap:8px}.button{border:0;border-radius:9px;padding:11px 13px;background:var(--cyan);color:#071113;font:700 12px 'Space Grotesk',sans-serif;cursor:pointer;flex:1}.button.secondary{background:#202a3b;color:var(--ink);border:1px solid #344057}.button:active,.control:active{transform:translateY(1px)}.keys{color:var(--muted);font-size:12px;line-height:1.8;margin-top:10px}.keys b{font:11px 'DM Mono',monospace;color:#dce6f5;background:#222a39;border-radius:4px;padding:2px 5px}.mobile-controls{display:none;grid-template-columns:repeat(5,1fr);gap:8px;margin-top:12px}.control{height:49px;border:1px solid #303a4d;border-radius:11px;background:#131b29;color:var(--ink);font-size:18px;touch-action:none}.control.drop{color:var(--cyan)}footer{display:flex;justify-content:space-between;color:#67758a;font:10px 'DM Mono',monospace;letter-spacing:.08em;margin-top:14px}@media(max-width:650px){body{padding:15px 12px;align-items:flex-start}.shell{max-width:480px}header{margin-bottom:13px}.layout{grid-template-columns:minmax(0,1fr) 118px;gap:9px}.board-wrap{padding:8px}.board-inner{width:min(100%,calc((100vh - 205px)/2));max-height:calc(100vh - 205px);min-height:310px}.side{gap:8px}.card{padding:10px;border-radius:12px}.stats{grid-template-columns:1fr;gap:7px}.stat{padding:7px}.label{font-size:8px}.value{font-size:16px;margin-top:3px}.next-box{height:78px}#next{width:88px;height:70px}.keys{display:none}.actions{flex-direction:column}.button{padding:9px 4px}.mobile-controls{display:grid}footer{font-size:8px;margin-top:10px}.live{font-size:9px}}@media(max-width:360px){.layout{grid-template-columns:minmax(0,1fr) 102px}.board-inner{min-height:275px}}
</style><link rel="icon" href="data:,"></head><body><main class="shell"><header><div><div class="eyebrow">ARCADE SYSTEMS / 001</div><h1>BLOCK<span>//</span>FALL</h1></div><div class="live">● LIVE SESSION</div></header><section class="layout"><div><div class="board-wrap"><div class="board-inner"><canvas id="board" width="300" height="600" aria-label="Tetris game board"></canvas><div class="overlay" id="overlay"><div><div class="tag">READY WHEN YOU ARE</div><strong id="overlay-title">Drop in.</strong><p id="overlay-copy">Stack clean. Stay sharp.</p><button class="button" id="start">START GAME&nbsp; ↗</button></div></div></div></div><div class="mobile-controls" aria-label="Touch controls"><button class="control" data-action="left" aria-label="Move left">←</button><button class="control" data-action="rotate" aria-label="Rotate">↻</button><button class="control" data-action="down" aria-label="Soft drop">↓</button><button class="control drop" data-action="drop" aria-label="Hard drop">⇊</button><button class="control" data-action="right" aria-label="Move right">→</button></div></div><aside class="side"><div class="card stats"><div class="stat"><span class="label">SCORE</span><span class="value" id="score">000000</span></div><div class="stat"><span class="label">BEST</span><span class="value" id="best">000000</span></div><div class="stat"><span class="label">LINES</span><span class="value" id="lines">00</span></div><div class="stat"><span class="label">LEVEL</span><span class="value" id="level">01</span></div></div><div class="card"><div class="label">UP NEXT</div><div class="next-box"><canvas id="next" width="120" height="90"></canvas></div></div><div class="card"><div class="actions"><button class="button" id="pause">PAUSE</button><button class="button secondary" id="restart">RESET</button></div><div class="keys">Move <b>←</b> <b>→</b><br>Rotate <b>↑</b> / <b>X</b><br>Drop <b>SPACE</b><br>Pause <b>P</b></div></div></aside></section><footer><span>7 PIECES · ENDLESS RUN</span><span>BUILT FOR THE NEXT DROP</span></footer></main>
<script>
(()=>{const C=10,R=20,S=30,colors={I:'#46e8d4',O:'#ffd166',T:'#b38bff',S:'#86e07f',Z:'#ff648a',J:'#68a2ff',L:'#ffa45b'},shapes={I:[[1,1,1,1]],O:[[1,1],[1,1]],T:[[0,1,0],[1,1,1]],S:[[0,1,1],[1,1,0]],Z:[[1,1,0],[0,1,1]],J:[[1,0,0],[1,1,1]],L:[[0,0,1],[1,1,1]]};const board=document.querySelector('#board'),ctx=board.getContext('2d'),nc=document.querySelector('#next'),nx=nc.getContext('2d'),overlay=document.querySelector('#overlay');let grid,piece,next,score=0,lines=0,level=1,running=false,over=false,last=0,acc=0,best=Number(localStorage.getItem('blockfall-best')||0);document.querySelector('#best').textContent=String(best).padStart(6,'0');function fresh(){grid=Array.from({length:R},()=>Array(C).fill(''));score=0;lines=0;level=1;over=false;running=true;next=random();spawn();overlay.classList.add('hidden');update();last=performance.now();requestAnimationFrame(loop)}function random(){let keys=Object.keys(shapes);return keys[Math.floor(Math.random()*keys.length)]}function spawn(){let k=next;next=random();piece={k,m:shapes[k].map(r=>r.slice()),x:Math.floor((C-shapes[k][0].length)/2),y:0};drawNext();if(collide(0,0,piece.m)){running=false;over=true;show('RUN OVER','That was a good run. Try again.','PLAY AGAIN')}}function collide(dx,dy,m){for(let y=0;y<m.length;y++)for(let x=0;x<m[y].length;x++)if(m[y][x]){let xx=piece.x+x+dx,yy=piece.y+y+dy;if(xx<0||xx>=C||yy>=R||(yy>=0&&grid[yy][xx]))return true}return false}function act(a){if(!running)return;if(a==='left'||a==='right'){let d=a==='left'?-1:1;if(!collide(d,0,piece.m))piece.x+=d}else if(a==='down'){if(!collide(0,1,piece.m)){piece.y++;score++}else lock()}else if(a==='drop'){let n=0;while(!collide(0,1,piece.m)){piece.y++;n++}score+=n*2;lock()}else if(a==='rotate'){let m=piece.m[0].map((_,i)=>piece.m.map(r=>r[i]).reverse());let old=piece.m;piece.m=m;if(collide(0,0,m)){piece.x--;if(collide(0,0,m)){piece.x+=2;if(collide(0,0,m)){piece.x--;piece.m=old}}}}update();draw()}function lock(){piece.m.forEach((row,y)=>row.forEach((v,x)=>{if(v&&piece.y+y>=0)grid[piece.y+y][piece.x+x]=colors[piece.k]}));let cleared=0;for(let y=R-1;y>=0;y--)if(grid[y].every(Boolean)){grid.splice(y,1);grid.unshift(Array(C).fill(''));cleared++;y++}if(cleared){lines+=cleared;score+=([0,100,300,500,800][cleared]||1000)*level;level=1+Math.floor(lines/10)}if(score>best){best=score;localStorage.setItem('blockfall-best',best)}spawn();update()}function drawCell(g,x,y,color,size,alpha=1){g.globalAlpha=alpha;g.fillStyle=color;g.fillRect(x*size+1,y*size+1,size-2,size-2);g.fillStyle='#ffffff24';g.fillRect(x*size+3,y*size+3,size-6,3);g.fillStyle='#00000022';g.fillRect(x*size+3,y*size+size-6,size-6,3);g.globalAlpha=1}function draw(){ctx.clearRect(0,0,300,600);ctx.strokeStyle='#ffffff0b';ctx.lineWidth=1;for(let x=1;x<C;x++){ctx.beginPath();ctx.moveTo(x*S,0);ctx.lineTo(x*S,600);ctx.stroke()}for(let y=1;y<R;y++){ctx.beginPath();ctx.moveTo(0,y*S);ctx.lineTo(300,y*S);ctx.stroke()}if(grid)grid.forEach((row,y)=>row.forEach((v,x)=>v&&drawCell(ctx,x,y,v,S)));if(piece){let gy=piece.y;while(!collide(0,gy-piece.y+1,piece.m))gy++;piece.m.forEach((row,y)=>row.forEach((v,x)=>{if(v){drawCell(ctx,piece.x+x,gy+y,colors[piece.k],S,.22);drawCell(ctx,piece.x+x,piece.y+y,colors[piece.k],S)}}))}}function drawNext(){nx.clearRect(0,0,120,90);let m=shapes[next],size=21,ox=(120-m[0].length*size)/2,oy=(90-m.length*size)/2;m.forEach((r,y)=>r.forEach((v,x)=>{if(v){nx.fillStyle=colors[next];nx.fillRect(ox+x*size+1,oy+y*size+1,size-3,size-3);nx.fillStyle='#ffffff35';nx.fillRect(ox+x*size+3,oy+y*size+3,size-7,3)}}))}function update(){document.querySelector('#score').textContent=String(score).padStart(6,'0');document.querySelector('#best').textContent=String(best).padStart(6,'0');document.querySelector('#lines').textContent=String(lines).padStart(2,'0');document.querySelector('#level').textContent=String(level).padStart(2,'0')}function show(title,copy,button){document.querySelector('#overlay-title').textContent=title;document.querySelector('#overlay-copy').textContent=copy;document.querySelector('#start').textContent=button;overlay.classList.remove('hidden')}function loop(t){if(!running)return;let dt=t-last;last=t;acc+=dt;if(acc>Math.max(90,750-(level-1)*55)){if(!collide(0,1,piece.m))piece.y++;else lock();acc=0}draw();requestAnimationFrame(loop)}function pause(){if(!running)return;running=false;show('PAUSED','Take a breath. The stack can wait.','RESUME')}document.querySelector('#start').onclick=()=>{if(over||!grid)fresh();else{running=true;overlay.classList.add('hidden');last=performance.now();requestAnimationFrame(loop)}};document.querySelector('#pause').onclick=()=>running?pause():(!over&&grid&&(running=true,overlay.classList.add('hidden'),last=performance.now(),requestAnimationFrame(loop)));document.querySelector('#restart').onclick=fresh;document.addEventListener('keydown',e=>{if(['ArrowLeft','ArrowRight','ArrowDown','ArrowUp',' ','x','X','p','P'].includes(e.key))e.preventDefault();if(e.key==='ArrowLeft')act('left');if(e.key==='ArrowRight')act('right');if(e.key==='ArrowDown')act('down');if(e.key==='ArrowUp'||e.key==='x'||e.key==='X')act('rotate');if(e.key===' ')act('drop');if(e.key==='p'||e.key==='P')running?pause():document.querySelector('#pause').click();if(e.key==='Enter'&&!running)document.querySelector('#start').click()});document.querySelectorAll('.control').forEach(b=>{let timer;b.addEventListener('pointerdown',e=>{e.preventDefault();b.setPointerCapture(e.pointerId);let a=b.dataset.action;act(a);if(['left','right','down'].includes(a))timer=setInterval(()=>act(a),115)});for(const ev of ['pointerup','pointercancel','lostpointercapture'])b.addEventListener(ev,()=>clearInterval(timer))});next=random();drawNext();draw();})();
</script></body></html>
HTML
fi

if [[ ! -f "$DIST_DIR/index.html" ]]; then
  echo "Build output missing: $DIST_DIR/index.html" >&2
  exit 1
fi
run node - "$PROJECT_DIR" "$DIST_DIR" "$DEPLOYMENT_FILE" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [project, directory, metadata] = process.argv.slice(2).map(value => path.resolve(value));
if (!directory.startsWith(project + path.sep)) throw new Error('Static output must remain inside PROJECT_DIR');
fs.mkdirSync(path.dirname(metadata), { recursive: true });
fs.writeFileSync(metadata, JSON.stringify({ project, directory }));
NODE

run node - "$DIST_DIR" "$PORT" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const mime = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp'};
const server = http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  let file = path.resolve(root, '.' + pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end('Forbidden'); return; }
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html'); const body = fs.readFileSync(file); res.writeHead(200, {'Content-Type': mime[path.extname(file)] || 'application/octet-stream','Cache-Control':'no-cache'}); res.end(body); }
  catch { res.writeHead(404, {'Content-Type':'text/plain'}); res.end('Not found'); }
});
server.listen(port, '0.0.0.0', () => console.log(`Serving ${root} on 0.0.0.0:${port}`));
NODE
