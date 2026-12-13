<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><title>__TITLE__</title>
<script src="assets/gsap.min.js"></script>
<script src="assets/system/ios.js"></script>
<style>
/* SF Pro Display — личный шрифт из assets/fonts-local (в GitHub его нет); без него всё рисуется Onest */
@font-face{font-family:'SFD';src:url('assets/fonts-local/SF-Pro-Display-Light.otf') format('opentype');font-weight:300}
@font-face{font-family:'SFD';src:url('assets/fonts-local/SF-Pro-Display-Regular.otf') format('opentype');font-weight:400}
@font-face{font-family:'SFD';src:url('assets/fonts-local/SF-Pro-Display-Medium.otf') format('opentype');font-weight:500}
@font-face{font-family:'SFD';src:url('assets/fonts-local/SF-Pro-Display-Semibold.otf') format('opentype');font-weight:600}
@font-face{font-family:'SFD';src:url('assets/fonts-local/SF-Pro-Display-Bold.otf') format('opentype');font-weight:700}
@font-face{font-family:'Onest';src:url('assets/fonts/Onest.ttf') format('truetype');font-weight:100 900}
*{box-sizing:border-box}
html,body{margin:0;width:1080px;height:1920px;overflow:hidden;background:#222}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;font-family:'SFD','Onest',sans-serif;color:#fff}
#bg{position:absolute;inset:0;width:1080px;height:1920px}
#ui{position:absolute;left:-420px;top:420px;width:1920px;height:1080px}
.ab{position:absolute}
.ch,.wd{display:inline-block;will-change:transform,filter,opacity}
/* заголовок и «день 1» */
#t1,#day{position:absolute;left:0;width:1920px;text-align:center;font-weight:700;font-size:66px;letter-spacing:-.01em;line-height:1;white-space:pre}
#t1{top:490px}#day{top:490px;opacity:0}
/* стекло: тело (меняет форму) + линза (преломление, стоит на месте) */
.gl{position:absolute;border-radius:72px;opacity:0;
  background:rgba(255,255,255,.012);
  box-shadow:0 22px 50px rgba(0,0,0,.2),inset 0 0 0 1.5px rgba(255,255,255,.2),inset 0 2px 1.5px rgba(255,255,255,.2),
    inset 0 -1.5px 1.5px rgba(255,255,255,.07),inset 0 0 22px rgba(255,255,255,.045);
  backdrop-filter:brightness(1.03)}
.gl::after{content:'';position:absolute;top:-1px;left:24%;right:24%;height:3px;border-radius:2px;
  background:linear-gradient(90deg,rgba(255,255,255,0),rgba(255,255,255,.95) 50%,rgba(255,255,255,0));filter:blur(.7px)}
.lq{position:absolute;opacity:0;pointer-events:none}
/* бегущая светящаяся дорожка по краю плашки (реф: голубое свечение на появлении) */
.rim{position:absolute;inset:-1px;border-radius:inherit;padding:2.5px;opacity:0;
  background:conic-gradient(from var(--a,0deg),rgba(150,195,255,0) 0deg,rgba(150,195,255,0) 240deg,rgba(110,175,255,1) 310deg,#fff 340deg,rgba(150,200,255,0) 360deg);
  -webkit-mask:linear-gradient(#000 0 0) content-box,linear-gradient(#000 0 0);-webkit-mask-composite:xor;mask-composite:exclude}
.rb{filter:blur(9px);padding:7px;inset:-5px}
/* плеер */
#pc{position:absolute;left:0;top:0;width:1920px;height:1080px}
#pc .el{position:absolute;opacity:0}
.pt{font-weight:600;font-size:24px;letter-spacing:-.01em;white-space:pre;line-height:1}
.pa{font-weight:500;font-size:16px;color:rgba(255,255,255,.72);white-space:pre;line-height:1}
.tm{font-weight:500;font-size:16px;color:rgba(255,255,255,.8);line-height:1}
#bar{left:760px;top:537px;width:397px;height:6px;border-radius:3px;background:rgba(255,255,255,.24)}
#bar i{position:absolute;left:0;top:0;height:6px;width:157px;border-radius:3px;background:#fff}
#cov{position:absolute;left:780px;top:261px;width:358px;height:358px;border-radius:4px;background:url(__COVER__) center/cover,linear-gradient(135deg,#3a4a7a,#1c1c22);opacity:0}
/* вопрос и список */
#qw{position:absolute;left:958px;top:533px}
#q{position:absolute;left:0;top:0;font-weight:400;font-size:64px;letter-spacing:-.012em;white-space:pre;line-height:1}
#list{position:absolute;left:523px;top:-4px;font-weight:400;font-size:52px;letter-spacing:-.01em;line-height:1}
#list .ln{position:absolute;left:0;white-space:pre}
#list .wd{opacity:0}
/* аватар */
#av{position:absolute;left:592px;top:445px;width:186px;height:186px;border-radius:50%;
  background:url(__AVATAR__) __AVFIT__ no-repeat,#d9dde2;opacity:0}

/* ---- календарь ---- */
#ci{position:absolute;left:810px;top:390px;width:300px;height:300px;border-radius:68px;background:#fff;opacity:0;
  box-shadow:0 30px 70px rgba(0,0,0,.45);text-align:center;color:#111}
#ci b{display:block;margin-top:30px;font-weight:500;font-size:64px;color:#ff3b30;line-height:1}
#ci i{display:block;font-style:normal;font-weight:300;font-size:176px;line-height:1;letter-spacing:-.04em;margin-top:2px}
#cal{position:absolute;left:500px;top:110px;width:920px;height:870px;opacity:0}
#cal .hd{position:absolute;left:60px;top:58px;font-weight:700;font-size:64px;letter-spacing:-.01em;line-height:1.2}
#cal .hd em{font-style:normal;color:#ff453a}
#cal .wk,#cal .gr{position:absolute;left:50px;width:820px;display:grid;grid-template-columns:repeat(7,1fr);text-align:center}
#cal .wk{top:168px;font-weight:500;font-size:24px;color:rgba(255,255,255,.55)}
#cal .gr{top:214px;row-gap:6px}
#cal .gr span{position:relative;height:84px;line-height:84px;font-weight:400;font-size:40px}
#cal .gr span.o{color:rgba(255,255,255,.35)}
#hl,#td{position:absolute;width:80px;height:80px;margin:-40px 0 0 -40px;border-radius:50%}
#hl{background:rgba(255,255,255,.17);opacity:0}#td{background:#ff3b30;}
#cal .ev{position:absolute;left:60px;top:706px}
#cal .ev .d{font-weight:600;font-size:26px;color:#ff453a;letter-spacing:.02em}
#cal .ev .d span{color:rgba(255,255,255,.55);font-weight:400}
#cal .ev .p{display:inline-block;margin-top:14px;padding:10px 22px;border-radius:14px;background:rgba(255,69,58,.85);font-weight:600;font-size:32px}
#nm{position:absolute;left:830px;top:540px;font-weight:600;font-size:66px;letter-spacing:-.012em;line-height:1;white-space:pre;opacity:0}
</style></head><body>
<div id="main" data-composition-id="main" data-start="0" data-duration="__END__" data-width="1080" data-height="1920">
  <img id="bg" src="__BG__" alt="">
  <div id="ui">

  <div id="t1">__INTRO__</div>
  <div id="day">__NAME__</div>

  <div id="gl" class="gl"><i class="rim"></i><i class="rim rb"></i></div>
  <div id="lqA" class="lq" style="left:668px;top:434px;width:578px;height:208px;border-radius:72px"></div>
  <div id="lqB" class="lq" style="left:627px;top:200px;width:662px;height:678px;border-radius:64px"></div>
  <div id="lqC" class="lq" style="left:628px;top:455px;width:660px;height:168px;border-radius:84px"></div>
  <div id="lqD" class="lq" style="border-radius:62px"></div>
  <div id="lqE" class="lq" style="left:548px;top:417px;width:820px;height:243px;border-radius:72px"></div>

  <div id="cal"><div id="hl"></div><div id="td"></div>
    <div class="hd">__MONTH__ <em>__YEAR__</em></div>
    <div class="wk"><span>ПН</span><span>ВТ</span><span>СР</span><span>ЧТ</span><span>ПТ</span><span>СБ</span><span>ВС</span></div>
    <div class="gr" id="cgr">__GRID__</div>
    <div class="ev"><div class="d">СЕГОДНЯ <span>__DATE__</span></div><div class="p">__EVENT__</div></div>
  </div>
  <div id="ci"><b>__WD__</b><i>__DAY__</i></div>
  <div id="lqF" class="lq" style="border-radius:64px"></div>
  <div id="cov"></div>
  <div id="pc">
    <div id="ptl" class="el pt" style="left:966px;top:463px"></div>
    <div id="pal" class="el pa" style="left:966px;top:489px"></div>
    <svg id="pwv" class="el" style="left:1168px;top:467px" width="36" height="34" viewBox="0 0 36 34"><g fill="#fff">
      <rect x="1" y="12" width="3" height="10" rx="1.5"/><rect x="7" y="7" width="3" height="20" rx="1.5"/><rect x="13" y="2" width="3" height="30" rx="1.5"/>
      <rect x="19" y="5" width="3" height="24" rx="1.5"/><rect x="25" y="9" width="3" height="16" rx="1.5"/><rect x="31" y="13" width="3" height="8" rx="1.5"/></g></svg>
    <div id="t0" class="el tm" style="left:702px;top:530px">__T0__</div>
    <div id="t9" class="el tm" style="left:1172px;top:530px">__T9__</div>
    <div id="bar" class="el"><i></i></div>
    <svg id="prw" class="el" style="left:843px;top:579px" width="56" height="32" viewBox="0 0 56 32"><g fill="#fff">
      <path d="M27 3 L27 29 Q27 31 25 30 L3 17.5 Q1 16 3 14.5 L25 2 Q27 1 27 3Z"/><path d="M54 3 L54 29 Q54 31 52 30 L30 17.5 Q28 16 30 14.5 L52 2 Q54 1 54 3Z"/></g></svg>
    <svg id="pps" class="el" style="left:948px;top:575px" width="34" height="40" viewBox="0 0 34 40"><g fill="#fff">
      <rect x="2" y="0" width="11" height="40" rx="3"/><rect x="21" y="0" width="11" height="40" rx="3"/></g></svg>
    <svg id="pff" class="el" style="left:1031px;top:579px" width="56" height="32" viewBox="0 0 56 32"><g fill="#fff">
      <path d="M2 3 L2 29 Q2 31 4 30 L26 17.5 Q28 16 26 14.5 L4 2 Q2 1 2 3Z"/><path d="M29 3 L29 29 Q29 31 31 30 L53 17.5 Q55 16 53 14.5 L31 2 Q29 1 29 3Z"/></g></svg>
    <svg id="pap" class="el" style="left:1169px;top:578px" width="34" height="34" viewBox="0 0 34 34"><g fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round">
      <path d="M8.5 24.5 A12 12 0 1 1 25.5 24.5"/><path d="M12 20.5 A6.5 6.5 0 1 1 22 20.5"/></g>
      <path d="M17 19 L25 31 L9 31Z" fill="#fff"/></svg>
  </div>

  <div id="qw"><div id="q"></div></div>
  <div id="list">
    __LIST__
  </div>

  <div id="av"></div>
  <div id="nm">__HANDLE__</div>

  </div>
  __VOICE__
  __MUSIC__
  __AUDIO__
</div>
<script>
const C = __CUES__;            /* моменты (секунды) из build.py: BEATS или слова озвучки */
const G = __GEO__;             /* размеры карточек под число строк и под месяц */
const LT = __LT__, IT = __IT__; /* щелчки слов списка и вступления */
const tl = gsap.timeline({ paused: true });
const I = moIOS(tl, C.END);
const $ = s => document.querySelector(s), $$ = s => [...document.querySelectorAll(s)];
const split = (el, txt) => { el.innerHTML = [...txt].map(c => `<span class="ch">${c === ' ' ? '&nbsp;' : c}</span>`).join(''); return [...el.children]; };
const box = (el, [l, t, w, h]) => Object.assign($(el).style, { left: l + 'px', top: t + 'px', width: w + 'px', height: h + 'px' });
const geo = ([l, t, w, h]) => ({ left: l, top: t, width: w, height: h });
box('#lqD', G.D); box('#lqF', G.cal); box('#cal', G.cal);
$('#cal .ev').style.top = G.ev + 'px'; $('#list').style.top = G.listTop + 'px';

/* ---------- 1 · вступление: слова снизу из размытия, по щелчкам ---------- */
const W = $$('#t1 .wd');
tl.set(W, { opacity: 0, y: 150, filter: 'blur(12px)' }, 0);
IT.forEach((t, i) => {
  tl.to(W[i], { opacity: 1, duration: .08, ease: 'none' }, t);
  tl.to(W[i], { y: 0, duration: .8, ease: 'expo.out' }, t);
  tl.to(W[i], { filter: 'blur(0px)', duration: .18, ease: 'power2.out' }, t);
});
tl.set('#t1', { opacity: 0 }, C.title);          /* жёсткая склейка на название */
tl.set('#day', { opacity: 1 }, C.title);

/* ---------- 2 · название улетает с конца по буквам ---------- */
const D = $$('#day .ch');
{ let t = C.fly;
  for (let k = 0; k < D.length - 1; k++) {
    const i = D.length - 1 - k, d = Math.max(.15, .38 - .04 * k), y = Math.min(-90, -170 + 12 * k);
    tl.to(D[i], { y, x: 40, filter: 'blur(8px)', duration: d, ease: 'power3.in' }, t);
    tl.to(D[i], { opacity: 0, duration: d, ease: 'power4.in' }, t);
    t += Math.max(.05, .133 * Math.pow(.85, k));
  }
  tl.to(D[0], { y: -30, opacity: 0, filter: 'blur(4px)', duration: .13, ease: 'power1.in' }, t + .05); }

/* ---------- 3 · плеер-капсула из точки ---------- */
const GL = '#gl';
tl.set(GL, { opacity: 1, left: 928, top: 533, width: 60, height: 10, borderRadius: 5 }, C.cap);
tl.to(GL, { left: 588, top: 407, width: 740, height: 262, borderRadius: 90, duration: .183, ease: 'power3.out' }, C.cap + .017);
tl.to(GL, { left: 668, top: 434, width: 578, height: 208, borderRadius: 72, duration: .25, ease: 'sine.inOut' }, C.cap + .2);
const pop = (sel, t) => { tl.set(sel, { opacity: 0, scale: .5, filter: 'blur(6px)' }, 0);
  tl.to(sel, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .3, ease: 'expo.out' }, t); };
[['#bar', .05], ['#prw', .05], ['#pwv', .083], ['#pps', .133], ['#pff', .167], ['#pap', .233], ['#t0', .3], ['#t9', .3]].forEach(([s, o]) => pop(s, C.cap + o));
const wave = (el, txt, t, st) => { el.style.opacity = 1; const L = split(el, txt);
  tl.set(L, { opacity: 0, y: 16, filter: 'blur(4px)' }, 0);
  L.forEach((c, i) => tl.to(c, { opacity: 1, y: 0, filter: 'blur(0px)', duration: .35, ease: 'expo.out' }, t + i * st)); };
wave($('#ptl'), '__TRACK__', C.cap + .2, .05);
wave($('#pal'), '__ARTIST__', C.cap + .3, .05);
tl.set(['#ptl', '#pal'], { xPercent: -50 }, 0);

/* ---------- 4 · капсула вырастает в карточку с обложкой ---------- */
tl.to(GL, { left: 611, top: 139, width: 694, height: 800, borderRadius: 66, duration: .2, ease: 'power2.out' }, C.cover);
tl.to(GL, { left: 627, top: 210, width: 662, height: 668, borderRadius: 64, duration: .3, ease: 'sine.inOut' }, C.cover + .2);
tl.to(GL, { top: 203, height: 682, duration: .45, ease: 'sine.inOut' }, C.cover + .55);
tl.to('#pc', { y: 198, duration: .2, ease: 'power2.out' }, C.cover);
tl.to('#pc', { y: 181, duration: .3, ease: 'sine.inOut' }, C.cover + .2);
tl.set('#cov', { opacity: 0, scale: .12 }, 0);
tl.to('#cov', { opacity: 1, scale: 1.06, duration: .17, ease: 'power2.out' }, C.cover + .03);
tl.to('#cov', { scale: 1, duration: .3, ease: 'sine.inOut' }, C.cover + .2);

/* ---------- 5 · удар: плеер схлопывается в значок Календаря ---------- */
tl.to(['#pc', '#cov'], { opacity: 0, filter: 'blur(10px)', duration: .07, ease: 'none' }, C.icon);
tl.to(GL, { left: 810, top: 390, width: 300, height: 300, borderRadius: 68, duration: .17, ease: 'power2.inOut' }, C.icon);
tl.to(GL, { opacity: 0, duration: .08, ease: 'none' }, C.icon + .14);
tl.set('#ci', { scale: .2, opacity: 0 }, 0);
tl.to('#ci', { opacity: 1, duration: .06, ease: 'none' }, C.icon + .08);
tl.to('#ci', { scale: 1.08, duration: .22, ease: 'expo.out' }, C.icon + .08);
tl.to('#ci', { scale: 1, duration: .3, ease: 'sine.inOut' }, C.icon + .3);

/* ---------- 6 · значок раскрывается в стеклянный месяц ---------- */
tl.set(GL, { opacity: 1 }, C.month);
tl.to('#ci', { scale: 1.5, opacity: 0, filter: 'blur(8px)', duration: .16, ease: 'power2.in' }, C.month);
tl.to(GL, { ...geo(G.calx), borderRadius: 66, duration: .3, ease: 'power3.out' }, C.month);
tl.to(GL, { ...geo(G.cal), borderRadius: 64, duration: .3, ease: 'sine.inOut' }, C.month + .28);
tl.set('#cal', { opacity: 0, y: 30, filter: 'blur(8px)' }, 0);
tl.to('#cal', { opacity: 1, y: 0, filter: 'blur(0px)', duration: .35, ease: 'expo.out' }, C.month + .1);
tl.set('#cal .ev', { opacity: 0, y: 24 }, 0);
/* серое выделение идёт по дням к сегодняшнему — на щелчки */
if (G.walk.length) {
  tl.set('#hl', { left: G.walk[0][0], top: G.walk[0][1] }, 0);
  tl.to('#hl', { opacity: 1, duration: .06, ease: 'none' }, C.walk);
  G.walk.slice(1).forEach(([x, y], k) => tl.to('#hl', { left: x, top: y, duration: .12, ease: 'power3.out' }, C.walk + .2 * (k + 1)));
}
$('#td').style.left = G.today[0] + 'px'; $('#td').style.top = G.today[1] + 'px';
tl.to('#hl', { left: G.today[0], top: G.today[1], opacity: 0, duration: .14, ease: 'power3.out' }, C.today);
tl.to('#td', { scale: 1.12, duration: .16, ease: 'back.out(3)' }, C.today + .03);
tl.to('#td', { scale: 1, duration: .2, ease: 'sine.inOut' }, C.today + .19);
tl.set('#td', { scale: 0 }, 0);
tl.set($$('#cgr span')[G.today[2] - 1], { fontWeight: 600 }, C.today + .03);
tl.to('#cal .ev', { opacity: 1, y: 0, duration: .4, ease: 'expo.out' }, C.today + .3);
tl.to('#cal', { opacity: 0, filter: 'blur(10px)', duration: .07, ease: 'none' }, C.ask);

/* ---------- 7 · удар: месяц схлопывается в капсулу, вопрос волной ---------- */
tl.to(GL, { left: 628, top: 455, width: 660, height: 168, borderRadius: 84, duration: .17, ease: 'power2.inOut' }, C.ask);
const Q = split($('#q'), '__QUESTION__');
tl.set('#q', { xPercent: -50, yPercent: -50, transformOrigin: '0% 50%' }, 0);
tl.set(Q, { opacity: 0, x: 40, y: 140, rotation: 25, filter: 'blur(6px)' }, 0);
Q.forEach((c, i) => tl.to(c, { opacity: 1, x: 0, y: 0, rotation: 0, filter: 'blur(0px)', duration: .4, ease: 'expo.out' }, C.ask + .06 + i * .03));

/* ---------- 8 · капсула растёт в карточку, список по щелчкам ---------- */
tl.to(GL, { ...geo(G.Dx), borderRadius: 66, duration: .3, ease: 'power3.out' }, C.card);
tl.to(GL, { ...geo(G.D), borderRadius: 62, duration: .3, ease: 'sine.inOut' }, C.card + .27);
tl.to('#qw', { x: 520 - 958, y: G.qTop - 548, duration: .3, ease: 'power3.out' }, C.card);
tl.to('#q', { xPercent: 0, duration: .3, ease: 'power3.out' }, C.card);
const L = $$('#list .wd');
tl.set(L, { opacity: 0, x: 45, filter: 'blur(8px)' }, 0);
LT.forEach((t, i) => {
  tl.to(L[i], { x: 0, duration: .45, ease: 'expo.out' }, t);
  tl.to(L[i], { opacity: 1, duration: .08, ease: 'none' }, t);
  tl.to(L[i], { filter: 'blur(0px)', duration: .2, ease: 'power2.out' }, t); });

/* ---------- 9 · карточка → плашка с аватаром и ником ---------- */
tl.to(['#q', '#list'], { opacity: 0, filter: 'blur(10px)', duration: .06, ease: 'none' }, C.nick + .01);
tl.to(GL, { left: 548, top: 417, width: 820, height: 243, borderRadius: 72, duration: .2, ease: 'power2.inOut' }, C.nick);
tl.set('#av', { scale: .05, opacity: 0 }, 0);
tl.to('#av', { scale: 1, opacity: 1, duration: .25, ease: 'expo.out' }, C.nick + .03);
tl.set('#nm', { yPercent: -50, x: 170, opacity: 0, filter: 'blur(14px)' }, 0);
tl.to('#nm', { x: 0, duration: .6, ease: 'expo.out' }, C.nick + .2);
tl.to('#nm', { opacity: 1, duration: .2, ease: 'none' }, C.nick + .2);
tl.to('#nm', { filter: 'blur(0px)', duration: .55, ease: 'power2.out' }, C.nick + .2);

/* ---------- 10 · конец: ник в размытие, аватар в точку, плашка в линию ---------- */
tl.to('#nm', { x: 60, opacity: 0, filter: 'blur(10px)', duration: .2, ease: 'power2.in' }, C.out);
tl.to('#av', { scale: 0, opacity: 0, duration: .12, ease: 'power2.in' }, C.out + .07);
tl.to(GL, { left: 558, top: 536, width: 804, height: 6, borderRadius: 3, duration: .2, ease: 'power2.inOut' }, C.out + .07);
tl.to(GL, { opacity: .35, duration: .08, ease: 'none' }, C.out + .32);

/* ---------- линзы: преломление только по краю и только пока форма стоит ---------- */
['#lqA', '#lqB', '#lqC', '#lqD', '#lqE', '#lqF'].forEach(s => { const e = $(s); const id = I.liquid(e, 34, 44); e.style.backdropFilter = e.style.webkitBackdropFilter = `url(#${id})`; });
[['#lqA', C.cap + .82, C.cover], ['#lqB', C.cover + .5, C.icon], ['#lqF', C.walk + .05, C.ask], ['#lqC', C.ask + .6, C.card],
 ['#lqD', C.card + .65, C.nick], ['#lqE', C.nick + .58, C.out + .02]].forEach(([s, a, b]) => {
  tl.to(s, { opacity: 1, duration: .2, ease: 'sine.inOut' }, a);
  tl.to(s, { opacity: 0, duration: .08, ease: 'sine.in' }, b - .04);
});

/* ---------- голубая дорожка света обегает плашку на каждом её появлении ---------- */
const rim = (t, d = .8) => {
  tl.to('.rim', { opacity: 1, duration: .1, ease: 'none' }, t);
  tl.fromTo('.rim', { '--a': '200deg' }, { '--a': '560deg', duration: d, ease: 'power2.inOut', immediateRender: false }, t);
  tl.to('.rim', { opacity: 0, duration: .2, ease: 'sine.in' }, t + d - .2); };
rim(C.cap + .02, .9); rim(C.cover, .75); rim(C.month, .8); rim(C.ask + .01, .75); rim(C.card - .02, .8); rim(C.nick + .005, .8);

tl.set({}, {}, C.END);
window.__timelines = window.__timelines || {};
window.__timelines['main'] = tl;
</script></body></html>
