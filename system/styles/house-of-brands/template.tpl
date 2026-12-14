<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><title>__TITLE__</title>
<script src="assets/gsap.min.js"></script>
<script src="assets/system/ios.js"></script>
<link rel="stylesheet" href="assets/system/ios.css">
<style>
/* House of Brands · стиль на основе iOS Glass. Бренд: янтарь #F59A2A, тёплый чёрный #1F1D0D, серая крыша #737373, сливочная бумага.
   Заголовки — фирменный Barlow ExtraBold (assets/fonts/Barlow-ExtraBold.ttf, OFL; запасной — Montserrat 800), текст — Onest. */
@font-face{font-family:'Barlow';src:url('assets/fonts/Barlow-ExtraBold.ttf') format('truetype');font-weight:800}
@font-face{font-family:'Onest';src:url('assets/fonts/Onest.ttf') format('truetype');font-weight:100 900}
@font-face{font-family:'Montserrat';src:url('assets/fonts/Montserrat.ttf') format('truetype');font-weight:100 900}
@font-face{font-family:'JBMono';src:url('assets/fonts/JetBrainsMono.ttf') format('truetype');font-weight:100 800}
:root{--hb:#F59A2A;--hb2:#E8871A;--hb-lt:#FFD08A;--hb-ink:#1F1D0D;--hb-roof:#737373;--hb-paper:#FBF6EC;
  --ios-blue:#F59A2A;--ios-blue2:#E8871A;--ios-yellow:#E8871A;--ios-sel:rgba(245,154,42,.22);--ios-paper:#FBF6EC;--ios-ink:#1F1D0D}
*{box-sizing:border-box}
html,body{margin:0;width:1080px;height:1920px;overflow:hidden;background:#000}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;background:#000;font-family:Onest,sans-serif;color:#fff}
.hd-font{font-family:Barlow,Montserrat,Onest,sans-serif}
.ios-layer > .ios-wp{inset:-14%}
.cen{position:absolute;left:0;right:0;text-align:center}
.blk{position:absolute;inset:-14%;background:radial-gradient(ellipse 70% 50% at 50% 48%,#2a2010 0%,#0f0c06 60%,#000 100%)}

/* ---- бренд поверх библиотеки iOS: янтарь вместо синего ---- */
.ios-wp.dark{background:radial-gradient(ellipse 70% 45% at 50% 42%,#2a2010 0%,#0f0c06 55%,#060503 100%)}
.ios-wp.waves{background:#120d05}
.ios-wp.waves i:nth-child(1){background:radial-gradient(circle at 72% 28%,#ffd27a 0%,#f59a2a 26%,#a85a0c 52%,#3a2206 78%);box-shadow:inset 0 0 0 6px rgba(255,255,255,.2),0 0 140px rgba(245,154,42,.35)}
.ios-wp.waves i:nth-child(2){background:repeating-linear-gradient(115deg,rgba(255,255,255,.08) 0 24px,rgba(255,255,255,0) 24px 72px),radial-gradient(ellipse at 28% 72%,#ffb347 0%,#e07a10 38%,#5a3008 74%);box-shadow:inset 0 0 0 5px rgba(255,255,255,.24),0 0 120px rgba(232,135,26,.4)}
.ios-wp.waves i:nth-child(3){background:radial-gradient(circle at 30% 30%,#ffc46b 0%,#c96d10 45%,#3d2408 80%);box-shadow:inset 0 0 0 5px rgba(255,255,255,.2)}
.ios-fold .bk{background:linear-gradient(160deg,#ffb547,#d9770f);box-shadow:0 0 70px rgba(245,154,42,.85),0 0 160px rgba(245,154,42,.45)}
.ios-fold .tab{background:#e88a1c}
.ios-fold .fr{background:linear-gradient(170deg,rgba(255,214,140,.95),rgba(232,135,28,.92));box-shadow:inset 0 3px 0 rgba(255,255,255,.7),0 20px 50px rgba(90,45,0,.5)}
.ios-gcard{box-shadow:0 0 0 2px rgba(255,200,120,.4),0 0 50px rgba(245,154,42,.55),0 0 120px rgba(200,110,20,.45),inset 0 2px 0 rgba(255,255,255,.7)}
.ios-grow{background:linear-gradient(180deg,#ffb547,#e8871a);box-shadow:0 20px 60px rgba(232,135,26,.45),inset 0 2px 0 rgba(255,255,255,.35);color:var(--hb-ink)}
.ios-grow .ios-caret{background:var(--hb-ink)}
.ios-chips .c{color:var(--hb-ink)}
.ios-chips .c .fill{background:linear-gradient(90deg,#e8871a,#ffc46b)}
.ios-burst{background:radial-gradient(circle,#ffe1a8 0%,#ffb547 30%,#e8871a 62%,#7a3f05 100%)}
.ios-echo{border-color:rgba(255,190,100,.85)}
.ios-unf .r .ck{background:var(--hb)}

/* подпись в стекле */
.cap{position:absolute;left:60px;right:60px;top:260px;padding:28px 44px 32px;border-radius:52px;text-align:center;font:700 52px/1.22 Onest}
.cap span{display:inline-block;opacity:0}
/* «дом»-папка с логотипом и ярлык */
#fo{left:330px;top:700px}
#fo .num img{width:170px;height:170px;margin-top:0;filter:drop-shadow(0 0 20px rgba(255,220,160,.9))}
.ftag{position:absolute;left:50%;top:1150px;padding:22px 44px 26px;border-radius:18px;background:linear-gradient(180deg,#2f2a1a,#1a170d);border:2px solid var(--hb);font:800 50px/1 Barlow,Montserrat,Onest;white-space:nowrap;box-shadow:0 0 40px rgba(245,154,42,.45)}
.ftag:before,.ftag:after{content:"";position:absolute;width:22px;height:22px;border-radius:50%;background:var(--hb);box-shadow:0 0 14px var(--hb)}
.ftag:before{left:-11px;top:-11px}.ftag:after{right:-11px;bottom:-11px}
/* стеклянная карта бренда */
#gc{left:140px;top:700px;width:800px;height:460px;background:linear-gradient(135deg,rgba(45,28,6,.42),rgba(45,28,6,.16))}
#gc .nm,#gc .sb{text-shadow:0 2px 18px rgba(70,30,0,.5)}
#gc .lg{position:absolute;left:44px;top:40px;width:84px;height:84px}
#gc .nm{position:absolute;left:44px;right:30px;top:134px;font:800 116px/.95 Barlow,Montserrat,Onest;letter-spacing:-1.5px}
#gc .sb{position:absolute;left:46px;bottom:40px;font:500 30px/1 JBMono;opacity:.85}
/* жидкое стекло и телефон */
#Lw{opacity:0}
#bigT{top:880px;font:800 150px/1 Barlow,Montserrat,Onest;letter-spacing:-5px;text-shadow:0 6px 40px rgba(90,45,0,.4)}
#lens{left:100px;top:815px;width:880px;height:290px;border-radius:145px}
#phG{position:absolute;left:263px;top:473px;width:554px;height:974px;transform:scale(2);transform-origin:50% 50%}
#phG .body{position:absolute;inset:0;border-radius:78px;background:#1a1710;box-shadow:inset 0 0 0 1.5px rgba(255,255,255,.4),0 30px 80px rgba(60,30,0,.35)}
#phG .scr{position:absolute;left:7px;top:7px;width:540px;height:960px;border-radius:72px;overflow:hidden;background:#fff;color:var(--hb-ink)}
#phG .isl{position:absolute;left:50%;top:16px;width:128px;height:38px;margin-left:-64px;border-radius:20px;background:#000;z-index:5}
.nh{position:absolute;left:30px;right:30px;top:86px;display:flex;align-items:center;gap:10px;font:500 22px/1 Onest;color:var(--hb2)}
.nh .sp{flex:1}
.nt{position:absolute;left:34px;top:150px;font:800 52px/1 Barlow,Montserrat,Onest;letter-spacing:-1.5px}
.nt .ios-caret{background:var(--hb2)}
.nr{position:absolute;left:34px;right:30px;display:flex;align-items:center;gap:14px;font:600 28px/1 Onest}
.nr .rd{width:28px;height:28px;border-radius:50%;border:3px solid #d8d2c4;position:relative;flex:none}
.nr .rd i{position:absolute;inset:4px;border-radius:50%;background:var(--hb);transform:scale(0)}
.ban{position:absolute;left:16px;right:16px;height:96px;border-radius:30px;display:flex;align-items:center;gap:14px;padding:0 18px;color:var(--hb-ink);
  background:rgba(250,247,240,.86);backdrop-filter:blur(18px) saturate(1.6);box-shadow:0 14px 40px rgba(0,0,0,.18),inset 0 1px 0 #fff}
.ban .ap{width:56px;height:56px;border-radius:14px;background:#fff;display:flex;align-items:center;justify-content:center;flex:none;box-shadow:0 2px 6px rgba(0,0,0,.08)}
.ban .ap img{width:34px;height:34px}
.ban b{display:block;font:700 22px/1.2 Onest}.ban span{display:block;font:500 20px/1.25 Onest;opacity:.75}
.ban .tm{margin-left:auto;align-self:flex-start;margin-top:16px;font:500 17px/1 Onest;opacity:.5}
/* бумага: барабан ароматов, пузырь, карточка заказа */
#Lp{opacity:0}
#pkH{top:420px;font:600 44px/1 Onest;color:#9a917c}
.ios-pick .it{color:var(--hb-ink)}
#bub{left:110px;top:880px}
#uc{left:140px;top:520px;width:800px;height:640px}
#uc .r .ic{font-size:44px;color:var(--hb2)}
#ch{left:60px;top:1260px}
#ch .c .ic{font-size:40px;color:var(--hb2)}
#chA{color:#fff!important;background:linear-gradient(180deg,#2f2a1a,#17140a)!important;border-color:var(--hb)!important;box-shadow:0 0 30px rgba(245,154,42,.45)!important}
#chA .ic{color:var(--hb-lt)!important}
#chOk{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0;font-size:56px}
/* янтарный взрыв и призыв */
#Lb{opacity:0}
#bg2{position:absolute;inset:-14%;background:radial-gradient(circle at 50% 46%,#ffe1a8 0%,#ffb547 28%,#e8871a 58%,#6b3a06 100%)}
.gl{display:flex;align-items:center;gap:30px;padding:0 44px;color:var(--hb-ink);font:700 46px/1.1 Onest;white-space:nowrap;background:rgba(255,248,235,.38)}
.gl .ap{width:96px;height:96px;border-radius:26px;background:#fff;display:flex;align-items:center;justify-content:center;flex:none;color:var(--hb2);font-size:54px}
.gl .ap img{width:60px;height:60px}
.gl small{display:block;font:500 34px/1.2 Onest;opacity:.72}
#sub{position:absolute;left:240px;top:1320px;width:600px;height:150px;border-radius:75px;display:flex;align-items:center;justify-content:center;gap:20px;background:#fff;color:#b8600a;font:700 52px/1 Onest;box-shadow:0 30px 80px rgba(90,40,0,.45)}
/* курсор */
.ios-cur .tag{background:var(--hb);color:var(--hb-ink)}
.ios-cur .clk{border-color:var(--hb)}
/* финал: крыша House of Brands рисуется светом */
#Lf{opacity:0}
#logo{position:absolute;left:340px;top:560px;width:400px;height:400px;overflow:visible}
#logo .st{fill:none;stroke:var(--hb-lt);stroke-width:.22;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 .5px #ffd08a) drop-shadow(0 0 1.2px #f59a2a)}
#logo .fi{fill:var(--hb);opacity:0}
#wm{top:1004px;font:800 104px/1 Barlow,Montserrat,Onest;letter-spacing:-1px}
#wm .ios-caret{background:var(--hb)}
#wmS{top:1130px;font:500 40px/1.2 Onest;color:#cfc6b0;opacity:0}
</style></head><body>
<div id="main" data-composition-id="main" data-start="0" data-duration="__END__" data-width="1080" data-height="1920">
<div id="sc" class="clip" data-start="0" data-duration="__END__" data-track-index="1" style="position:absolute;inset:0">
<div class="ios-stage"><div class="ios-cam" id="cam">

  <!-- 1 · тьма: подпись в стекле, светящийся «дом» с крышей бренда, ярлык -->
  <div class="ios-layer" id="Ld">
    <div class="blk"></div>
    <div class="ios-halo" id="halo1" style="left:540px;top:900px"></div>
    <div class="ios-glass dark cap" id="cap1">__CAP1__</div>
    <div class="ios-fold" id="fo"><div class="tab"></div><div class="bk"></div><div class="fr"><div class="num"><img src="__LOGO__" alt=""></div></div></div>
    <div class="ftag" id="ftag">__TAG__</div>
  </div>

  <!-- 2–3 · янтарные волны: карта бренда вылетает из «дома», жидкая линза, Заметки-заказ, телефон -->
  <div class="ios-layer" id="Lw">
    <div class="ios-wp waves"><i></i><i></i><i></i></div>
    <div class="cen" id="bigT">__LENS__</div>
    <div class="ios-gcard" id="gc"><img class="lg" src="__LOGO__" alt=""><div class="nm" id="gcN">__BRAND__</div><div class="sb">__CARDSUB__</div><div class="ios-sheen"><i></i></div></div>
    <div class="ios-liquid" id="lens"><div class="ios-sheen"><i></i></div></div>
    <div id="phG"><div class="body"></div><div class="scr">
      <div class="isl"></div>
      <div class="nh"><i class="ic" style="--i:url(assets/icons/chevron-left.svg)"></i>__NOTESAPP__<span class="sp"></span>__DONE__</div>
      <div class="nt" id="nT"><span class="t"></span><span class="ios-caret"></span></div>
      <div class="nr" id="nr1" style="top:250px"><span class="rd"><i></i></span>__ROW1__</div>
      <div class="nr" id="nr2" style="top:310px"><span class="rd"><i></i></span>__ROW2__</div>
      <div class="nr" id="nr3" style="top:370px"><span class="rd"><i></i></span>__ROW3__</div>
      <div class="ban" id="b1" style="top:520px"><div class="ap"><img src="assets/logos/whatsapp.svg" alt=""></div><div><b>__B1T__</b><span>__B1S__</span></div><div class="tm">__NOW__</div></div>
      <div class="ban" id="b2" style="top:520px"><div class="ap"><img src="assets/logos/instagram.svg" alt=""></div><div><b>__B2T__</b><span>__B2S__</span></div><div class="tm">__NOW__</div></div>
      <div class="ban" id="b3" style="top:520px"><div class="ap"><img src="assets/logos/telegram.svg" alt=""></div><div><b>__B3T__</b><span>__B3S__</span></div><div class="tm">__NOW__</div></div>
    </div></div>
  </div>

  <!-- 4–5 · бумага: барабан ароматов с курсором, пузырь растёт с текстом, капсула → карточка заказа, ряд кнопок -->
  <div class="ios-layer" id="Lp">
    <div class="ios-wp paper"></div>
    <div id="pkG">
      <div class="cen" id="pkH">__PICKH__</div>
      <div class="ios-pick" style="top:520px"><div class="lead">__PICKLEAD__</div><div class="reel" id="pReel">__PICK__</div></div>
    </div>
    <div class="ios-grow" id="bub"><span class="t"></span><span class="ios-caret"></span><div class="stamp">__TIME__ <i class="ic" style="--i:url(assets/icons/check.svg)"></i></div></div>
    <div class="ios-unf" id="uc">
      <div class="hd">__CARDH__</div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/sparkles.svg)"></i>__R1__<span class="ck" id="ck1"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/star.svg)"></i>__R2__<span class="ck" id="ck2"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/send.svg)"></i>__R3__<span class="ck" id="ck3"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
    </div>
    <div class="ios-chips" id="ch">
      <div class="c"><i class="ic" style="--i:url(assets/icons/sparkles.svg)"></i>__C1__</div>
      <div class="c"><i class="ic" style="--i:url(assets/icons/star.svg)"></i>__C2__</div>
      <div class="c" id="chA"><div class="fill"></div><span id="chT" style="display:flex;align-items:center;gap:16px"><i class="ic" style="--i:url(assets/icons/wand-sparkles.svg)"></i>__C3__</span><span id="chOk"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
    </div>
  </div>

  <!-- 6–7 · янтарный взрыв, жидкие карточки призыва, «Подписаться» -->
  <div class="ios-layer" id="Lb">
    <div id="bg2"></div>
    <div id="rings2" style="position:absolute;inset:0"></div>
    <div class="ios-liquid gl" id="c1" style="left:90px;top:640px;width:900px;height:180px;border-radius:90px"><div class="ap"><img src="assets/logos/whatsapp.svg" alt=""></div><div>__CTA1__<small>__CTA1S__</small></div></div>
    <div class="ios-liquid gl" id="c2" style="left:90px;top:870px;width:900px;height:180px;border-radius:90px"><div class="ap"><i class="ic" style="--i:url(assets/icons/link.svg)"></i></div><div>__CTA2__<small>__CTA2S__</small></div></div>
    <div id="sub"><i class="ic" style="--i:url(assets/icons/user-plus.svg)"></i>__SUB__</div>
  </div>
  <div class="ios-burst" id="burst" style="opacity:0"></div>
  <div class="ios-cur" id="mc"><i class="clk"></i><svg viewBox="0 0 24 24"><path d="M4.037 4.688a.495.495 0 0 1 .651-.651l16 6.5a.5.5 0 0 1-.063.947l-6.124 1.58a2 2 0 0 0-1.438 1.435l-1.579 6.126a.5.5 0 0 1-.947.063z" fill="#F59A2A" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg><span class="tag">__CURSOR__</span></div>

  <!-- финал: крыша бренда рисуется светом, название печатается -->
  <div class="ios-layer" id="Lf">
    <div class="ios-wp dark"></div>
    <div class="ios-halo" id="halo3" style="left:540px;top:800px"></div>
    <svg id="logo" viewBox="0 0 24 24"><path class="fi" d="__LOGO_D__"/><path class="st" id="logoP" d="__LOGO_D__"/></svg>
    <div class="cen" id="wm"><span class="t"></span><span class="ios-caret"></span></div>
    <div class="cen" id="wmS">__SLOGAN__</div>
  </div>

</div></div>
</div>
__VOICE__
__MUSIC__
__AUDIO__
</div>
<script>
const C = __CUES__, END = C.END;
const tl = gsap.timeline({ paused: true });
const I = moIOS(tl, END);
const T = s => C[s];
const AMBER = [245, 154, 42], GOLD = [255, 196, 107], DEEP = [200, 110, 20];

/* янтарное свечение по буквам (вместо голубого I.glowText) */
const glowAmber = (sel, t, d = .9) => { const el = document.querySelector(sel);
  if (!el.dataset.split) { el.dataset.split = 1;   /* буквы внутри слов: перенос строки только между словами */
    el.innerHTML = el.textContent.trim().split(/\s+/).map(w => `<span style="display:inline-block;white-space:nowrap">${Array.from(w).map(ch => `<span style="display:inline-block">${ch}</span>`).join('')}</span>`).join(' '); }
  const ch = el.querySelectorAll('span span');
  tl.fromTo(ch,{ color: '#ffffff', textShadow: '0 0 0px rgba(245,154,42,0)' }, { color: '#ffc46b', textShadow: '0 0 28px rgba(245,154,42,.95)', duration: .18, stagger: d / ch.length, yoyo: true, repeat: 1, ease: 'sine.inOut', immediateRender: false }, t); };

I.hide('#cap1', '#fo', '#ftag', '#gc', '#bigT', '#lens', '#phG', '#nT', '#nr1', '#nr2', '#nr3', '#b1', '#b2', '#b3',
  '#bub', '#uc', '#ch', '#ck1', '#ck2', '#ck3', '#c1', '#c2', '#sub', '#wm');
I.liquid('#lens', 120, 78); I.liquid('#c1', 60); I.liquid('#c2', 60);
I.halo('#halo1', 0, AMBER, .01, false);

/* ===== КАМЕРА: не стоит ни секунды ===== */
I.cam('#cam', [
  [0, T('plag'), { scale: 1.07, rotationY: -4, rotationX: 3 }],
  [T('plag'), T('s2') - T('plag') + .4, { scale: 1.12, rotationY: 0, rotationX: 0 }, 'power2.in'],
  [T('s2') + .4, T('s3') - T('s2') - .4, { scale: 1.02, rotationZ: -1.2, rotationY: 4 }],
  [T('s3'), T('uved') - T('s3'), { scale: 1.07, rotationZ: 0, rotationY: -3 }],
  [T('uved'), T('s4') - T('uved'), { scale: 1, rotationY: 2, rotationX: -2 }],
  [T('s4'), T('tekst') - T('s4'), { scale: 1.05, rotationY: -3, rotationX: 2 }],
  [T('tekst'), T('s5') - T('tekst'), { scale: 1.02, rotationY: 2, rotationX: -1 }],
  [T('s5'), T('anim') - T('s5'), { scale: 1.06, rotationY: -2, rotationX: 2 }],
  [T('anim'), T('s6') - T('anim'), { scale: 1.12, rotationY: 0, rotationX: 0 }],
  [T('s6'), T('s7') - T('s6'), { scale: 1, rotationZ: 1, rotationY: 3 }],
  [T('s7'), T('fin') - T('s7'), { scale: 1.06, rotationZ: 0, rotationY: -2 }],
  [T('fin'), END - T('fin'), { scale: 1.03, rotationY: 0, y: -10 }],
]);

/* ===== 1 · тьма: подпись, «дом», ярлык ===== */
tl.fromTo('#cap1', { opacity: 0, y: 40, scale: .92, filter: 'blur(10px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: .5, ease: 'expo.out', immediateRender: false }, .02);
I.words('#cap1 span[data-t]');
tl.set('#fo', { opacity: 1 }, T('sist') - .1); I.folder('#fo', T('sist') - .1);
tl.fromTo('#ftag', { opacity: 0, y: 60, xPercent: -50, rotation: -5 }, { opacity: 1, y: 0, xPercent: -50, rotation: -5, duration: .5, ease: 'back.out(1.6)', immediateRender: false }, T('mous'));
I.halo('#halo1', T('sist'), AMBER, .6);
I.press('#fo', T('plag')); I.halo('#halo1', T('plag'), GOLD, .3);

/* ===== 2 · карта бренда вылетает из «дома», тьма перетекает в янтарные волны ===== */
tl.to('#cap1', { opacity: 0, y: -40, filter: 'blur(10px)', duration: .3 }, T('s2') - .1);
tl.fromTo('#gc', { opacity: 0, scale: .25, y: 120, rotationX: 70, rotationY: -20, transformPerspective: 1400 },
  { opacity: 1, scale: 1, y: 0, rotationX: 0, rotationY: -8, transformPerspective: 1400, duration: .9, ease: 'expo.out', immediateRender: false }, T('s2'));
tl.to('#gc', { rotationY: 6, rotationX: 4, duration: T('s3') - T('s2') - .9, ease: 'sine.inOut' }, T('s2') + .9);
tl.to(['#fo', '#ftag'], { opacity: 0, scale: .8, filter: 'blur(12px)', duration: .4, ease: 'power2.in' }, T('s2') + .15);
tl.fromTo('#Lw', { opacity: 0, scale: 1.08, filter: 'blur(24px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: 1, ease: 'power2.inOut', immediateRender: false }, T('s2') + .15);
tl.set('#Lw', { filter: 'none' }, T('s2') + 1.2);
tl.to('#Ld', { opacity: 0, filter: 'blur(16px)', duration: .9, ease: 'power2.inOut' }, T('s2') + .25);
tl.set('#Ld', { opacity: 0 }, T('novyi') + .75);
glowAmber('#gcN', T('ios'));
I.sheen('#gc', T('ios') + .35, .8);

/* ===== 3 · жидкое стекло → Заметки (заказ) → телефон ===== */
tl.to('#gc', { opacity: 0, scale: .9, filter: 'blur(14px)', duration: .35, ease: 'power2.in' }, T('s3') - .15);
tl.fromTo('#bigT', { opacity: 0, scale: 1.1, filter: 'blur(14px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .45, ease: 'expo.out', immediateRender: false }, T('s3') - .05);
tl.set('#lens', { opacity: 1, x: 1000 }, T('s3'));
I.liquidMove('#lens', T('s3'), 0, .9);
tl.to('#lens', { x: -30, duration: Math.max(.3, T('zam') - T('s3') - 1.05), ease: 'sine.inOut' }, T('s3') + .9);
I.sheen('#lens', T('s3') + .5, .7);
tl.set('#lens', { backdropFilter: 'blur(26px) saturate(1.5)', webkitBackdropFilter: 'blur(26px) saturate(1.5)' }, T('zam') - .15);
I.shape('#lens', T('zam') - .15, { left: 0, top: 0, width: 1080, height: 1920, borderRadius: 0, x: 0, background: 'rgba(255,255,255,1)' }, .6);
tl.to('#bigT', { opacity: 0, scale: 1.2, filter: 'blur(12px)', duration: .35 }, T('zam') - .1);
tl.set('#phG', { opacity: 1 }, T('zam') + .45); tl.set('#lens', { opacity: 0 }, T('zam') + .5);
I.type('#nT', '__NOTE__', T('zam') + .45, .35, .3);
[['#nr1', .55], ['#nr2', .7], ['#nr3', .85]].forEach(([r, k]) => { const t = T('zam') + k;
  tl.fromTo(r, { opacity: 0, x: -20 }, { opacity: 1, x: 0, duration: .25, ease: 'power3.out', immediateRender: false }, t);
  tl.to(r + ' .rd', { borderColor: '#F59A2A', duration: .12 }, t + .08);
  tl.fromTo(r + ' .rd i', { scale: 0 }, { scale: 1, duration: .25, ease: 'back.out(2)', immediateRender: false }, t + .08); });
tl.to('#phG', { scale: 1, rotationY: -18, rotationX: 6, transformPerspective: 2200, duration: 1, ease: 'expo.inOut' }, T('uved') - .1);
tl.to('#phG', { rotationY: 14, rotationX: 2, duration: Math.max(.3, T('s4') - T('uved') - .9), ease: 'sine.inOut' }, T('uved') + .9);
I.banner('#b1', T('uved') + .6);
I.banner('#b2', T('pad') + .3, ['#b1'], 112);
I.banner('#b3', T('tel'), ['#b2', '#b1'], 112);

/* ===== 4 · нырок в телефон → барабан ароматов, курсор выбирает и нажимает → пузырь растёт с текстом ===== */
tl.to('#phG', { scale: 3.2, opacity: 0, filter: 'blur(14px)', duration: .5, ease: 'power3.in' }, T('s4') - .4);
tl.to('#Lw', { opacity: 0, duration: .25 }, T('s4') - .12);
tl.fromTo('#Lp', { opacity: 0, scale: 1.25, filter: 'blur(14px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .55, ease: 'expo.out', immediateRender: false }, T('s4') - .12);
I.picker('#pReel', T('s4'), 0, .01);
const m = I.cursor('#mc', 900, 1500);
m.show(T('s4') + .1).to(T('s4') + .15, 760, 860, .5);
I.picker('#pReel', T('vyb'), __PICKON__, .75);
m.to(T('vyb') + .55, 860, 860, .5);
m.click(T('naj'));
const sel = '#pReel .it:nth-child(' + (__PICKON__ + 1) + ')';
tl.fromTo(sel, { textShadow: '0 0 0px rgba(245,154,42,0)' }, { textShadow: '0 0 30px rgba(245,154,42,.6)', duration: .25, yoyo: true, repeat: 1, immediateRender: false }, T('naj'));
tl.to(sel, { color: '#E8871A', duration: .15 }, T('naj'));
I.focus('#pkG', T('tekst') - .3, 16, .4);
tl.to('#pkG', { opacity: 0, duration: .3 }, T('tekst') - .05);
m.hide(T('tekst') - .2);
I.grow('#bub', '__BUBBLE__', T('tekst'), Math.max(.8, T('kadre') - T('tekst') + .2), T('kadre') + .35);

/* ===== 5 · пузырь → капсула → карточка заказа, строки по очереди, ряд кнопок, «Заказать» ===== */
tl.to('#bub', { scale: .3, opacity: 0, y: -260, filter: 'blur(8px)', duration: .4, ease: 'power3.in' }, T('s5') - .25);
I.unfold('#uc', T('s5') - .05, 320, 110, .7, [T('s5') + .35, T('pish') + .35, T('stil'), T('claude')]);
[['#ck1', T('pish') + .6], ['#ck2', T('stil') + .3]].forEach(([c, t]) => I.pop(c, t, .2));
I.chips('#ch', T('vybst'), 800, .8);
m.show(T('claude') - .2); m.to(T('claude') - .2, 900, 1320, .45); m.click(T('anim'));
I.press('#chA', T('anim'), 14, 10);
I.fill('#chA', T('anim') + .1, Math.max(.45, T('rolik') - T('anim') - .1));
tl.to('#chT', { opacity: 0, x: 60, duration: .25 }, T('rolik') - .05);
tl.to('#chOk', { opacity: 1, duration: .2 }, T('rolik'));
I.pop('#ck3', T('rolik'), .2);
m.hide(T('rolik') + .1);

/* ===== 6 · янтарный взрыв, карточки призыва ===== */
gsap.set('#burst', { left: 820, top: 1315 });
tl.set('#burst', { opacity: 1 }, T('s6') - .5);
I.burstFill('#burst', T('s6') - .5, 26, .8, '#rings2');
tl.set('#Lb', { opacity: 1 }, T('s6') + .25); tl.set(['#Lp', '#burst'], { opacity: 0 }, T('s6') + .3);
I.banner('#c1', T('ssyl') - .15);
I.banner('#c2', T('teleg') - .15);
I.sheen('#c1', T('teleg') + .5, .8); I.sheen('#c2', T('teleg') + .75, .8);

/* ===== 7 · «Подписаться» нажимается и становится фирменной ===== */
tl.fromTo('#sub', { opacity: 0, y: 120, scale: .85, filter: 'blur(10px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: .5, ease: 'back.out(1.5)', immediateRender: false }, T('s7') - .2);
m.show(T('s7')); tl.set('#mc', { x: 900, y: 1700 }, T('s7')); m.to(T('s7') + .05, 560, 1400, .4).click(T('s7') + .5);
I.press('#sub', T('s7') + .5); I.echo('#sub', T('s7') + .5);
tl.to('#sub', { backgroundColor: '#1F1D0D', color: '#F59A2A', duration: .2 }, T('s7') + .55);
m.hide(T('s7') + .9);

/* ===== финал: крыша рисуется янтарным светом, название и слоган ===== */
tl.to('#Lb', { opacity: 0, filter: 'blur(16px)', duration: .45, ease: 'power2.in' }, T('fin') - .35);
tl.set('#Lf', { opacity: 1 }, T('fin') - .05);
I.halo('#halo3', T('fin'), DEEP, .8, false);
I.draw('#logoP', T('fin'), 1.2);
tl.to('#logo .fi', { opacity: 1, duration: .45 }, T('fin') + 1.0);
tl.to('#logoP', { opacity: 0, duration: .45 }, T('fin') + 1.2);
I.type('#wm', '__WORDMARK__', T('fin') + 1.1, .55, 1.2);
tl.fromTo('#wmS', { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: .5, ease: 'power2.out', immediateRender: false }, T('fin') + 1.75);

window.__timelines = window.__timelines || {};
window.__timelines['main'] = tl;
</script></body></html>
