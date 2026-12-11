"""Small, real, playable demo games for Tugboat's demo crew. Every one reports to Tugboat (score, deaths, game over),
so they show up on the Boardwalk, get high scores, and can be sea-trialed, launched and forked like real ones.

Each game is one self-contained HTML page: a shared mini engine (canvas, keys + touch, sound, title and game-over
screens, Tugboat calls) plus the game's own rules in a `G` object. `P` holds tunable settings, so a fork can be the same
game with a different look or feel."""
import json

ENGINE = r"""
const W=480,H=300,cv=document.getElementById('c'),ctx=cv.getContext('2d');ctx.imageSmoothingEnabled=false;
function fit(){const s=Math.max(1,Math.min(innerWidth/W,innerHeight/H));cv.style.width=Math.floor(W*s)+'px';cv.style.height=Math.floor(H*s)+'px'}addEventListener('resize',fit);fit();
const keys={};const ptr={x:W/2,y:H/2,down:false};
addEventListener('keydown',e=>{const k=e.key.toLowerCase();if(!keys[k])press(null,k);keys[k]=true;if(e.key.startsWith('Arrow')||e.key===' ')e.preventDefault()});
addEventListener('keyup',e=>{keys[e.key.toLowerCase()]=false});
function local(e){const r=cv.getBoundingClientRect();return{x:(e.clientX-r.left)*W/r.width,y:(e.clientY-r.top)*H/r.height}}
cv.addEventListener('pointerdown',e=>{const p=local(e);ptr.x=p.x;ptr.y=p.y;ptr.down=true;press(p,null)});
cv.addEventListener('pointermove',e=>{const p=local(e);ptr.x=p.x;ptr.y=p.y});
addEventListener('pointerup',()=>{ptr.down=false});
let ac=null;function beep(f,d,ty,v){try{ac=ac||new AudioContext();const o=ac.createOscillator(),g=ac.createGain();o.type=ty||'square';o.frequency.value=f;g.gain.setValueAtTime(v||.05,ac.currentTime);g.gain.linearRampToValueAtTime(0,ac.currentTime+(d||.1));o.connect(g);g.connect(ac.destination);o.start();o.stop(ac.currentTime+(d||.1)+.02)}catch(e){}}
const TB={score:n=>window.Tugboat&&window.Tugboat.score(n,P.lower?{lowerIsBetter:true}:undefined),died:n=>window.Tugboat&&window.Tugboat.died(n),over:n=>window.Tugboat&&window.Tugboat.over(n)};
let state='title',score=0,best=0,t=0,lastScore=-1,overAt=0;
function setScore(n){score=n;const s=Math.floor(n);if(s!==lastScore){lastScore=s;TB.score(s)}}
function end(){state='over';best=Math.max(best,Math.floor(score));TB.over(Math.floor(score));overAt=performance.now()}
function die(note){TB.died(note);beep(110,.4,'sawtooth',.06);end()}
function press(p,k){if(state==='title'||(state==='over'&&performance.now()-overAt>700)){state='play';score=0;lastScore=-1;t=0;G.reset();beep(660,.08)}else if(state==='play'&&G.press)G.press(p,k)}
function txt(s,x,y,sz,c,al){ctx.font='bold '+sz+'px monospace';ctx.textAlign=al||'center';ctx.fillStyle='#10283d';ctx.fillText(s,x+1,y+1);ctx.fillStyle=c||'#fff';ctx.fillText(s,x,y)}
function sea(top,bot){ctx.fillStyle=top||P.sea;ctx.fillRect(0,0,W,H);ctx.fillStyle=bot||P.wave;const o=(performance.now()/90)|0;for(let y=6;y<H;y+=14)for(let x=((y*7+o)%28)-28;x<W;x+=28)ctx.fillRect(x,y,6,1)}
function boat(x,y,c,w,h){ctx.fillStyle='#10283d';ctx.fillRect(x-w/2-1,y-h/2-1,w+2,h+2);ctx.fillStyle=c;ctx.fillRect(x-w/2,y-h/2,w,h);ctx.fillStyle='#fff';ctx.fillRect(x-w/6,y-h/2-4,w/3,5)}
const hit=(a,b)=>Math.abs(a.x-b.x)<(a.w+b.w)/2&&Math.abs(a.y-b.y)<(a.h+b.h)/2;
const rnd=(a,b)=>a+Math.random()*(b-a);
let last=performance.now();
function frame(now){const dt=Math.min(.05,(now-last)/1000);last=now;
 if(state==='play'){t+=dt;G.update(dt)}
 G.draw();
 if(state!=='title'&&!G.ownHud)txt(String(Math.floor(score)),W/2,24,18);
 if(state==='title'){ctx.fillStyle='rgba(16,40,61,.35)';ctx.fillRect(0,0,W,H);txt(G.name,W/2,H/2-22,28,'#ffe36b');txt(G.how,W/2,H/2+6,11);txt('press any key or tap to start',W/2,H/2+28,10,'#cfeaf8')}
 if(state==='over'){ctx.fillStyle='rgba(16,40,61,.62)';ctx.fillRect(0,0,W,H);txt(G.overText?G.overText():'GAME OVER',W/2,H/2-14,26,'#ffe36b');txt('score '+Math.floor(score)+'  ·  best '+best,W/2,H/2+10,12);txt('press any key or tap to play again',W/2,H/2+30,10,'#cfeaf8')}
 requestAnimationFrame(frame)}
"""

GAMES = {}

GAMES['gull-dodge'] = dict(name='Gull Dodge', how='Arrows or drag to steer. Dodge the falling anchors.', P=dict(sea='#1a5f8f', wave='#2a76a8', boat='#e0533f', speed=1.0), js=r"""
let me,drops,spawn;
const G={name:P.title||'Gull Dodge',how:'Arrows or drag to steer. Dodge the falling anchors.',
reset(){me={x:W/2,y:H-24,w:30,h:12};drops=[];spawn=0},
update(dt){const v=260*dt;if(keys.arrowleft||keys.a)me.x-=v;if(keys.arrowright||keys.d)me.x+=v;if(ptr.down)me.x+=(ptr.x-me.x)*Math.min(1,dt*10);me.x=Math.max(16,Math.min(W-16,me.x));
 spawn-=dt;if(spawn<=0){spawn=Math.max(.18,.8-t*.02)/P.speed;drops.push({x:rnd(10,W-10),y:-10,w:10,h:10,v:rnd(90,150)*P.speed+t*4})}
 for(const d of drops){d.y+=d.v*dt;if(hit(d,me))return die('hit by an anchor after '+Math.floor(t)+'s')}drops=drops.filter(d=>d.y<H+20);setScore(t*10)},
draw(){sea();for(const d of drops){ctx.fillStyle='#14304a';ctx.fillRect(d.x-2,d.y-5,4,10);ctx.fillRect(d.x-5,d.y+3,10,3)}
 ctx.fillStyle='#f2f2f2';const gx=(performance.now()/12)%(W+60)-30;ctx.fillRect(gx,30,8,3);ctx.fillRect(gx+3,27,3,3);boat(me?me.x:W/2,H-24,P.boat,30,12)}};
G.reset();""")

GAMES['buoy-breaker'] = dict(name='Buoy Breaker', how='Arrows or drag the raft. Break every buoy.', P=dict(sea='#174e75', wave='#22648f', ball='#ffe36b'), js=r"""
let pad,ball,bricks,lives,wave;
function newWave(){bricks=[];for(let r=0;r<5;r++)for(let c=0;c<12;c++)bricks.push({x:30+c*38,y:40+r*16,w:34,h:12,col:['#e0533f','#f2f2f2','#e0533f','#f6c945','#24744a'][r]})}
function serve(){ball={x:W/2,y:H-60,vx:rnd(-120,120),vy:-200-wave*20,w:7,h:7}}
const G={name:P.title||'Buoy Breaker',how:'Arrows or drag the raft. Break every buoy.',
reset(){pad={x:W/2,y:H-16,w:64,h:8};lives=3;wave=0;newWave();serve()},
update(dt){const v=340*dt;if(keys.arrowleft||keys.a)pad.x-=v;if(keys.arrowright||keys.d)pad.x+=v;if(ptr.down)pad.x=ptr.x;pad.x=Math.max(32,Math.min(W-32,pad.x));
 ball.x+=ball.vx*dt;ball.y+=ball.vy*dt;if(ball.x<4||ball.x>W-4)ball.vx*=-1;if(ball.y<4)ball.vy=Math.abs(ball.vy);
 if(hit(ball,pad)&&ball.vy>0){ball.vy=-Math.abs(ball.vy)*1.02;ball.vx+=(ball.x-pad.x)*4;beep(440,.04)}
 for(const b of bricks)if(!b.gone&&hit(ball,b)){b.gone=true;ball.vy*=-1;setScore(score+10);beep(880,.03);break}
 if(bricks.every(b=>b.gone)){wave++;newWave();serve()}
 if(ball.y>H+10){lives--;TB.died('lost the ball on wave '+(wave+1));if(lives<=0)return end();serve()}},
draw(){sea();for(const b of bricks||[])if(!b.gone){ctx.fillStyle='#10283d';ctx.fillRect(b.x-b.w/2-1,b.y-b.h/2-1,b.w+2,b.h+2);ctx.fillStyle=b.col;ctx.fillRect(b.x-b.w/2,b.y-b.h/2,b.w,b.h)}
 if(pad){ctx.fillStyle='#8a5a2f';ctx.fillRect(pad.x-pad.w/2,pad.y-4,pad.w,8)}if(ball){ctx.fillStyle=P.ball;ctx.fillRect(ball.x-3,ball.y-3,7,7)}
 if(state==='play')txt('♥'.repeat(lives),W-8,20,12,'#ffb4a8','right')}};
G.reset();""")

GAMES['reef-hopper'] = dict(name='Reef Hopper', how='Space or tap to puff the tug over the reefs.', P=dict(sea='#1d6aa0', wave='#2a7bb3', reef='#d9733f', gravity=520, gap=92), js=r"""
let tug,reefs,spawn,passed;
const G={name:P.title||'Reef Hopper',how:'Space or tap to puff the tug over the reefs.',
reset(){tug={x:110,y:H/2,v:0,w:22,h:12};reefs=[];spawn=0;passed=0},
press(){tug.v=-210;beep(520,.05)},
update(dt){tug.v+=P.gravity*dt;tug.y+=tug.v*dt;spawn-=dt;
 if(spawn<=0){spawn=1.35;const g=rnd(60,H-60-P.gap);reefs.push({x:W+20,top:g,gap:P.gap,done:false})}
 for(const r of reefs){r.x-=(130+t*2)*dt;if(!r.done&&r.x<tug.x){r.done=true;passed++;setScore(passed);beep(990,.04)}
  if(Math.abs(r.x-tug.x)<20&&(tug.y-6<r.top||tug.y+6>r.top+r.gap))return die('hit a reef after '+passed+' gaps')}
 reefs=reefs.filter(r=>r.x>-40);if(tug.y>H-4||tug.y<4)die(tug.y>H/2?'sank after '+passed+' gaps':'flew too high after '+passed+' gaps')},
draw(){sea();for(const r of reefs||[]){ctx.fillStyle=P.reef;ctx.fillRect(r.x-14,0,28,r.top);ctx.fillRect(r.x-14,r.top+r.gap,28,H);ctx.fillStyle='#10283d';ctx.fillRect(r.x-14,r.top-3,28,3);ctx.fillRect(r.x-14,r.top+r.gap,28,3)}
 if(tug)boat(tug.x,tug.y,'#e0533f',22,12)}};
G.reset();""")

GAMES['crate-stack'] = dict(name='Crate Stack', how='Space or tap to drop. Stack the crates as high as you can.', P=dict(sea='#24587f', wave='#2f6c96', crate='#c8921f', speed=1.0), js=r"""
let stack,cur,dir,cam;
const G={name:P.title||'Crate Stack',how:'Space or tap to drop. Stack the crates as high as you can.',
reset(){stack=[{x:W/2,w:120}];cur={x:60,w:120};dir=1;cam=0},
press(){const top=stack[stack.length-1];const l=Math.max(cur.x-cur.w/2,top.x-top.w/2),r=Math.min(cur.x+cur.w/2,top.x+top.w/2);
 if(r-l<=2)return die('missed the stack at height '+(stack.length-1));
 stack.push({x:(l+r)/2,w:r-l});setScore(stack.length-1);beep(300+stack.length*20,.06);cur={x:dir>0?40:W-40,w:r-l};dir*=-1},
update(dt){cur.x+=dir*(140+stack.length*8)*P.speed*dt;if(cur.x>W-20||cur.x<20)dir*=-1;cam+=((stack.length-6)*14-cam)*Math.min(1,dt*4)},
draw(){sea();const base=H-20+Math.max(0,cam);for(let i=0;i<(stack||[]).length;i++){const s=stack[i];const y=base-i*14;ctx.fillStyle='#10283d';ctx.fillRect(s.x-s.w/2-1,y-13,s.w+2,14);ctx.fillStyle=i?P.crate:'#6b4423';ctx.fillRect(s.x-s.w/2,y-12,s.w,12)}
 if(cur&&state==='play'){const y=base-stack.length*14;ctx.fillStyle=P.crate;ctx.fillRect(cur.x-cur.w/2,y-12,cur.w,12)}}};
G.reset();""")

GAMES['kraken-snake'] = dict(name='Kraken Snake', how='Arrows to steer the kraken. Eat the fish, not yourself.', P=dict(sea='#123f5f', wave='#1a4f73', body='#a83a52', tick=0.11), js=r"""
const C=20,CW=24,CH=15;let body,dirx,diry,next,fish,acc;
function place(){do{fish={x:(Math.random()*CW)|0,y:(Math.random()*CH)|0}}while(body.some(b=>b.x===fish.x&&b.y===fish.y))}
const G={name:P.title||'Kraken Snake',how:'Arrows to steer the kraken. Eat the fish, not yourself.',
reset(){body=[{x:6,y:7},{x:5,y:7},{x:4,y:7}];dirx=1;diry=0;next=[1,0];acc=0;place()},
press(p,k){const m={arrowup:[0,-1],w:[0,-1],arrowdown:[0,1],s:[0,1],arrowleft:[-1,0],a:[-1,0],arrowright:[1,0],d:[1,0]}[k];
 if(p){const h=body[0];const dx=p.x/C-h.x,dy=p.y/C-h.y;next=Math.abs(dx)>Math.abs(dy)?[Math.sign(dx),0]:[0,Math.sign(dy)]}
 else if(m)next=m},
update(dt){acc+=dt;const tick=Math.max(.05,P.tick-score*.002);if(acc<tick)return;acc=0;if(next[0]!==-dirx||next[1]!==-diry){dirx=next[0];diry=next[1]}
 const h={x:body[0].x+dirx,y:body[0].y+diry};if(h.x<0||h.y<0||h.x>=CW||h.y>=CH)return die('swam into the wall at length '+body.length);
 if(body.some(b=>b.x===h.x&&b.y===h.y))return die('bit its own tentacle at length '+body.length);
 body.unshift(h);if(h.x===fish.x&&h.y===fish.y){setScore(score+1);beep(700,.05);place()}else body.pop()},
draw(){sea();if(fish){ctx.fillStyle='#ffe36b';ctx.fillRect(fish.x*C+5,fish.y*C+7,10,6);ctx.fillRect(fish.x*C+13,fish.y*C+5,4,10)}
 (body||[]).forEach((b,i)=>{ctx.fillStyle=i?P.body:'#ff7a8f';ctx.fillRect(b.x*C+2,b.y*C+2,C-4,C-4)})}};
G.reset();""")

GAMES['tide-racer'] = dict(name='Tide Racer', how='Left / right to switch lanes. Don’t get rammed.', P=dict(sea='#1a5f8f', wave='#2a76a8', boat='#f6c945', foe='#e0533f', speed=1.0), js=r"""
const LANES=[120,240,360];let lane,x,foes,spawn;
const G={name:P.title||'Tide Racer',how:'Left / right to switch lanes. Don’t get rammed.',
reset(){lane=1;x=LANES[1];foes=[];spawn=0},
press(p,k){if(p){lane=p.x<x?Math.max(0,lane-1):Math.min(2,lane+1)}else if(k==='arrowleft'||k==='a')lane=Math.max(0,lane-1);else if(k==='arrowright'||k==='d')lane=Math.min(2,lane+1);beep(500,.03)},
update(dt){x+=(LANES[lane]-x)*Math.min(1,dt*14);spawn-=dt;const sp=(160+t*6)*P.speed;
 if(spawn<=0){spawn=Math.max(.35,1-t*.015);foes.push({x:LANES[(Math.random()*3)|0],y:-20,w:26,h:34})}
 for(const f of foes){f.y+=sp*dt;if(hit(f,{x,y:H-40,w:22,h:30}))return die('rammed by a ferry after '+Math.floor(t)+'s')}foes=foes.filter(f=>f.y<H+40);setScore(t*12)},
draw(){sea();ctx.fillStyle='rgba(255,255,255,.18)';for(const l of [180,300])for(let y=((performance.now()/6)%40)-40;y<H;y+=40)ctx.fillRect(l-1,y,2,20);
 for(const f of foes||[]){boat(f.x,f.y,P.foe,26,34)}boat(x||240,H-40,P.boat,22,30)}};
G.reset();""")

GAMES['fish-frenzy'] = dict(name='Fish Frenzy', how='Tap the fish (or keys 1-9) before they dive. 30 seconds.', P=dict(sea='#1f6f8b', wave='#2b84a3', fish='#ffb84d', time=30), js=r"""
let holes,timer,spawn;
const G={name:P.title||'Fish Frenzy',how:'Tap the fish (or keys 1-9) before they dive. 30 seconds.',ownHud:true,
reset(){holes=[];for(let r=0;r<3;r++)for(let c=0;c<3;c++)holes.push({x:120+c*120,y:80+r*80,up:0});timer=P.time;spawn=0},
press(p,k){let i=-1;if(p)i=holes.findIndex(h=>Math.abs(h.x-p.x)<40&&Math.abs(h.y-p.y)<30);else if(k>='1'&&k<='9')i=+k-1;
 if(i>=0&&holes[i].up>0){holes[i].up=0;setScore(score+1);beep(780+score*10,.04)}},
update(dt){timer-=dt;spawn-=dt;if(spawn<=0){spawn=Math.max(.25,.7-t*.012);const h=holes[(Math.random()*9)|0];if(h.up<=0)h.up=Math.max(.5,1.1-t*.015)}
 for(const h of holes)h.up-=dt;if(timer<=0)end()},
draw(){sea();(holes||[]).forEach((h,i)=>{ctx.fillStyle='#0d3d55';ctx.beginPath();ctx.ellipse(h.x,h.y+14,34,10,0,0,7);ctx.fill();
 if(h.up>0){ctx.fillStyle=P.fish;ctx.fillRect(h.x-14,h.y-8,26,14);ctx.fillRect(h.x+12,h.y-12,8,22);ctx.fillStyle='#10283d';ctx.fillRect(h.x-8,h.y-4,3,3)}
 txt(String(i+1),h.x-30,h.y+28,9,'#cfeaf8')});
 if(state==='play'){txt('⏱ '+Math.ceil(timer),12,22,14,timer<6?'#ffb4a8':'#fff','left');txt(String(score),W-12,22,16,'#ffe36b','right')}}};
G.reset();""")

GAMES['signal-flags'] = dict(name='Signal Flags', how='Watch the flags, then repeat them (arrows or tap).', P=dict(sea='#183f5c', wave='#21516f'), js=r"""
const F=[{c:'#e0533f',k:'arrowup',x:240,y:70},{c:'#f6c945',k:'arrowright',x:330,y:150},{c:'#24744a',k:'arrowdown',x:240,y:230},{c:'#1b679a',k:'arrowleft',x:150,y:150}];
let seq,i,showing,showT,lit;
function more(){seq.push((Math.random()*4)|0);showing=true;i=0;showT=-.4;lit=-1}
const G={name:P.title||'Signal Flags',how:'Watch the flags, then repeat them (arrows or tap).',
reset(){seq=[];more()},
press(p,k){if(showing)return;let f=-1;if(p)f=F.findIndex(q=>Math.abs(q.x-p.x)<40&&Math.abs(q.y-p.y)<34);else f=F.findIndex(q=>q.k===k||q.k===({w:'arrowup',d:'arrowright',s:'arrowdown',a:'arrowleft'})[k]);
 if(f<0)return;lit=f;showT=.18;beep(300+f*120,.12);if(f!==seq[i])return die('wrong flag at round '+seq.length);i++;if(i>=seq.length){setScore(seq.length);setTimeout(more,500)}},
update(dt){showT-=dt;if(showing&&showT<=0){if(lit>=0&&i<seq.length){lit=-1;showT=.18}else if(i<seq.length){lit=seq[i];beep(300+lit*120,.25);i++;showT=Math.max(.25,.55-seq.length*.02)}else{showing=false;i=0;lit=-1}}else if(!showing&&showT<=0)lit=-1},
draw(){sea();ctx.fillStyle='#8a5a2f';ctx.fillRect(237,40,6,230);for(let f=0;f<4;f++){const q=F[f];ctx.fillStyle=lit===f?'#fff':q.c;ctx.fillRect(q.x-34,q.y-24,68,48);ctx.fillStyle='#10283d';ctx.fillRect(q.x-34,q.y-24,68,3)}
 if(state==='play')txt(showing?'watch…':'your turn',W/2,H-10,11,'#cfeaf8')}};
G.reset();""")

GAMES['pirate-pong'] = dict(name='Pirate Pong', how='Up / down or drag. First to 7 wins.', P=dict(sea='#163a55', wave='#1f4b6b', bot=0.85), js=r"""
let me,bot,ball,mine,theirs;
function serve(d){ball={x:W/2,y:H/2,vx:220*d,vy:rnd(-120,120),w:8,h:8}}
const G={name:P.title||'Pirate Pong',how:'Up / down or drag. First to 7 wins.',ownHud:true,overText:()=>mine>=7?'YOU WIN!':'THE PIRATE WINS',
reset(){me={x:16,y:H/2,w:8,h:52};bot={x:W-16,y:H/2,w:8,h:52};mine=0;theirs=0;serve(1)},
update(dt){const v=300*dt;if(keys.arrowup||keys.w)me.y-=v;if(keys.arrowdown||keys.s)me.y+=v;if(ptr.down)me.y=ptr.y;me.y=Math.max(26,Math.min(H-26,me.y));
 bot.y+=(ball.y-bot.y)*Math.min(1,dt*6*P.bot);ball.x+=ball.vx*dt;ball.y+=ball.vy*dt;if(ball.y<4||ball.y>H-4)ball.vy*=-1;
 if(hit(ball,me)&&ball.vx<0){ball.vx=Math.abs(ball.vx)*1.05;ball.vy+=(ball.y-me.y)*5;beep(420,.04)}
 if(hit(ball,bot)&&ball.vx>0){ball.vx=-Math.abs(ball.vx)*1.05;ball.vy+=(ball.y-bot.y)*5;beep(360,.04)}
 if(ball.x<-10){theirs++;TB.died('the pirate scored ('+mine+'-'+theirs+')');if(theirs>=7)return end();serve(1)}
 if(ball.x>W+10){mine++;setScore(mine);beep(880,.08);if(mine>=7)return end();serve(-1)}},
draw(){sea();ctx.fillStyle='rgba(255,255,255,.2)';for(let y=0;y<H;y+=20)ctx.fillRect(W/2-1,y,2,10);
 if(me){ctx.fillStyle='#f6c945';ctx.fillRect(me.x-4,me.y-26,8,52);ctx.fillStyle='#e0533f';ctx.fillRect(bot.x-4,bot.y-26,8,52);ctx.fillStyle='#fff';ctx.fillRect(ball.x-4,ball.y-4,8,8)}
 if(state==='play'){txt(String(mine),W/2-40,30,22,'#f6c945');txt(String(theirs),W/2+40,30,22,'#ffb4a8')}}};
G.reset();""")

GAMES['cannon-cove'] = dict(name='Cannon Cove', how='Up/down aim, left/right power, space fires. Mind the wind.', P=dict(sea='#87c1e4', wave='#1a5f8f'), js=r"""
let ang,pow,shot,target,wind,misses;
function newTarget(){target={x:rnd(260,450),y:H-40,w:34,h:16};wind=rnd(-60,60)}
const G={name:P.title||'Cannon Cove',how:'Up/down aim, left/right power, space fires. Mind the wind.',
reset(){ang=.8;pow=300;shot=null;misses=0;newTarget()},
press(p,k){if(shot)return;if(p){const dx=p.x-40,dy=(H-40)-p.y;ang=Math.max(.1,Math.min(1.5,Math.atan2(dy,dx)));pow=Math.max(150,Math.min(480,Math.hypot(dx,dy)*1.6))}
 if(k===' '||p){shot={x:40,y:H-44,vx:Math.cos(ang)*pow,vy:-Math.sin(ang)*pow};beep(160,.15,'sawtooth',.07)}},
update(dt){if(keys.arrowup||keys.w)ang=Math.min(1.5,ang+dt);if(keys.arrowdown||keys.s)ang=Math.max(.1,ang-dt);if(keys.arrowright||keys.d)pow=Math.min(480,pow+200*dt);if(keys.arrowleft||keys.a)pow=Math.max(150,pow-200*dt);
 if(shot){shot.vy+=300*dt;shot.vx+=wind*dt;shot.x+=shot.vx*dt;shot.y+=shot.vy*dt;
  if(Math.abs(shot.x-target.x)<20&&Math.abs(shot.y-target.y)<12){setScore(score+1);beep(880,.2);shot=null;newTarget()}
  else if(shot.y>H-30||shot.x>W+20||shot.x<-20){shot=null;misses++;if(misses>=3)return die('ran out of cannonballs at '+score+' hits')}}},
draw(){ctx.fillStyle=P.sea;ctx.fillRect(0,0,W,H);ctx.fillStyle=P.wave;ctx.fillRect(0,H-32,W,32);
 boat(40,H-40,'#6b4423',40,14);if(ang!==undefined){ctx.strokeStyle='#10283d';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(40,H-46);ctx.lineTo(40+Math.cos(ang)*pow/12,H-46-Math.sin(ang)*pow/12);ctx.stroke()}
 if(target)boat(target.x,target.y,'#a83a52',34,16);if(shot){ctx.fillStyle='#10283d';ctx.fillRect(shot.x-3,shot.y-3,6,6)}
 if(state==='play'){txt('wind '+(wind>0?'→ ':'← ')+Math.abs(Math.round(wind)),W-10,40,11,'#10283d','right');txt('●'.repeat(3-misses),10,40,12,'#10283d','left')}}};
G.reset();""")

GAMES['lighthouse-timing'] = dict(name='Lighthouse Beam', how='Press when the beam lands on a ship. Miss once and it’s over.', P=dict(sea='#0f2c44', wave='#173a57', speed=1.0), js=r"""
let a,ships,cur,flash;
function newShip(){cur=rnd(-2.6,-.5)}
const G={name:P.title||'Lighthouse Beam',how:'Press when the beam lands on a ship. Miss once and it’s over.',
reset(){a=-3;flash=0;newShip()},
press(){let d=Math.abs(((a-cur)+Math.PI*3)%(Math.PI*2)-Math.PI);if(d<.13){setScore(score+1);flash=.25;beep(990,.08);newShip()}else die('missed the ship on beam '+(score+1))},
update(dt){a+=dt*(1.6+score*.12)*P.speed;if(a>.3)a-=Math.PI*1.2;flash-=dt},
draw(){sea();const cx=W/2,cy=H-20;ctx.fillStyle='rgba(255,236,150,'+(flash>0?.55:.25)+')';ctx.beginPath();ctx.moveTo(cx,cy);ctx.arc(cx,cy,330,a-.12,a+.12);ctx.fill();
 if(cur!==undefined){const sx=cx+Math.cos(cur)*190,sy=cy+Math.sin(cur)*190;boat(sx,sy,'#e0533f',24,10)}
 ctx.fillStyle='#f2f2f2';ctx.fillRect(cx-8,cy-40,16,40);ctx.fillStyle='#e0533f';ctx.fillRect(cx-8,cy-28,16,8);ctx.fillStyle='#ffe36b';ctx.fillRect(cx-6,cy-48,12,8)}};
G.reset();""")


def html(key: str, overrides: dict | None = None) -> str:
    g = GAMES[key]
    p = {**g['P'], **(overrides or {})}
    return ('<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">'
            f'<title>{p.get("title", g["name"])}</title>'
            '<style>html,body{margin:0;height:100%;background:#0b2236;overflow:hidden}body{display:flex;align-items:center;justify-content:center}'
            'canvas{image-rendering:pixelated;touch-action:none;outline:none}</style></head><body>'
            '<canvas id="c" width="480" height="300" tabindex="0"></canvas><script>\n'
            f'const P={json.dumps(p)};\n' + ENGINE + g['js'] + '\nrequestAnimationFrame(frame);\n</script></body></html>')
