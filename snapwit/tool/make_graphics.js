// Store and social graphics.
//   node tool/make_graphics.js              feature graphic, social posts, link preview
//   node tool/make_graphics.js SHOTS_DIR    also frames emulator screenshots (from
//                                           tool/media/device_shots.sh) for all store locales
const {chromium} = require('playwright');
const fs = require('fs'), path = require('path');
process.chdir(path.join(__dirname, '..'));
const META = 'fastlane/metadata/android';
const LOCALES = {en: 'en-US', de: 'de-DE', es: 'es-ES', fr: 'fr-FR', it: 'it-IT', pl: 'pl-PL', pt: 'pt-BR'};
const font = fs.readFileSync('assets/fonts/Archivo.ttf').toString('base64');
const CSS = `<style>@font-face{font-family:A;src:url(data:font/ttf;base64,${font});font-weight:100 900;font-stretch:62% 125%}
*{margin:0;box-sizing:border-box}body{font-family:A;color:#131A2A;width:100vw;height:100vh;overflow:hidden;position:relative}
h1{font-weight:830;font-stretch:114%;letter-spacing:-.025em;line-height:1.03;text-wrap:balance}</style>`;
const half = (r, dx, top, bot) => `<svg viewBox="${-r - dx} ${-r - 3} ${2 * (r + dx)} ${2 * r + 6}"><path fill="${top}" d="M${-dx - r},-2A${r},${r} 0 0 1 ${r - dx},-2Z"/><path fill="${bot}" d="M${dx - r},2A${r},${r} 0 0 0 ${dx + r},2Z"/></svg>`;

(async () => {
  const b = await chromium.launch();
  const shot = async (html, w, h, out) => {
    const p = await b.newPage({viewport: {width: w, height: h}});
    await p.setContent(CSS + html, {waitUntil: 'load'});
    await p.evaluate(() => document.fonts.ready);
    fs.mkdirSync(path.dirname(out), {recursive: true});
    await p.screenshot({path: out});
    await p.close();
  };

  const feature = `<body style="background:#FFC533"><div style="position:absolute;left:64px;top:128px;width:520px">
    <h1 style="font-size:104px">Snapwit</h1><p style="font-size:38px;font-weight:640;margin-top:22px;line-height:1.2">15 quick brain games</p></div>
    <div style="position:absolute;right:-96px;top:64px;width:510px">${half(50, 16, '#FFFFFF', '#131A2A')}</div></body>`;
  await shot(feature, 1024, 500, `${META}/en-US/images/featureGraphic.png`);
  await shot(feature.replace('top:128px', 'top:190px').replace('top:64px', 'top:130px'), 1200, 630, 'site/static/og.png');
  fs.copyFileSync('store/graphics/icon-512.png', `${META}/en-US/images/icon.png`);

  const posts = [
    ['snap', 'Tap when they meet. Not before.', '#FF7A33', half(50, 25, '#131A2A', '#FFFFFF')],
    ['number', 'Pause. What was the number?', '#6C8CFF', '<div style="font-weight:850;font-stretch:118%;font-size:min(24vw,250px);line-height:1;white-space:nowrap;display:flex;justify-content:center">40729</div>'],
    ['same-rounds', 'Same rounds. Two phones. Who wins?', '#FFC533', `<div style="display:flex;gap:6%">${['#131A2A', '#FFFFFF'].map(c => `<div style="flex:1;aspect-ratio:1/1.35;border-radius:9% / 7%;background:${c};display:grid;place-items:center;padding:14%">${half(50, 16, '#FF7A33', c === '#FFFFFF' ? '#131A2A' : '#FFFFFF')}</div>`).join('')}</div>`],
    ['one-mistake', 'One mistake and it is over.', '#FF6B6B', `<div style="display:flex;gap:2.4%;align-items:end">${[.5, .7, .9, 1, .8, .95, .25].map((h, i) => `<i style="flex:1;aspect-ratio:1/${(4 * h).toFixed(2)};background:${i < 6 ? '#131A2A' : '#FFFFFF'};border-radius:14px"></i>`).join('')}</div>`],
    ['arrow', 'Hollow arrow? Go the other way.', '#FF7FAE', '<svg viewBox="-60 -60 120 120" style="width:74%;margin:auto;display:block"><path d="M0,-48L42,-4H17V46H-17V-4H-42Z" fill="none" stroke="#131A2A" stroke-width="9" stroke-linejoin="round" transform="rotate(90)"/></svg>'],
  ];
  for (const [id, text, bg, art] of posts)
    for (const [w, h, tag] of [[1080, 1080, '1x1'], [1080, 1920, '9x16']])
      await shot(`<body style="background:${bg};padding:${h > w ? '230px 80px 330px' : '80px'};display:flex;flex-direction:column;justify-content:space-between">
        <h1 style="font-size:${h > w ? 118 : 100}px">${text}</h1><div style="width:${h > w ? 100 : 62}%;margin:0 auto">${art}</div>
        <div style="font-size:42px;font-weight:760;font-stretch:108%">Snapwit</div></body>`, w, h, `marketing/social/${id}-${tag}.png`);

  const dir = process.argv[2];
  if (dir) {
    const H = JSON.parse(fs.readFileSync('store/headlines.json'));
    const alt = {};
    for (const [lang, loc] of Object.entries(LOCALES)) {
      const out = `${META}/${loc}/images/phoneScreenshots`;
      fs.rmSync(out, {recursive: true, force: true});
      for (const [id, t] of Object.entries(H)) {
        const img = fs.readFileSync(path.join(dir, `${lang}_${id}.png`)).toString('base64');
        await shot(`<body style="background:${t.bg};color:${t.fg || '#131A2A'}">
          <div style="height:390px;padding:40px 70px 0;display:flex;align-items:center"><h1 style="font-size:92px;width:100%">${t[lang]}</h1></div>
          <img src="data:image/png;base64,${img}" style="display:block;width:828px;margin:20px auto 0;border-radius:64px;border:12px solid ${t.fg ? '#34415F' : '#131A2A'}"></body>`,
          1080, 1920, `${out}/${id}.png`);
        if (lang === 'en') alt[id] = t.en;
      }
    }
    fs.mkdirSync('site/static/shots', {recursive: true});
    fs.writeFileSync('site/static/shots/alt.json', JSON.stringify(alt));
    const {execFileSync} = require('child_process');
    for (const id of Object.keys(H))
      execFileSync('convert', [`${META}/en-US/images/phoneScreenshots/${id}.png`, '-resize', '540x', '-quality', '82', `site/static/shots/${id}.webp`]);
  }
  await b.close();
})();
