// Renders brand/*.svg to the PNG sizes Android 7 and Google Play need.
//   node tool/make_icons.js
const {chromium} = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch();
  const draw = async (svg, px, out) => {
    const p = await b.newPage({viewport: {width: px, height: px}});
    await p.setContent(`<style>*{margin:0}svg{display:block;width:${px}px;height:${px}px}</style>` + fs.readFileSync(svg, 'utf8'));
    await p.screenshot({path: out, omitBackground: true}); await p.close();
  };
  const res = 'android/app/src/main/res/mipmap-';
  for (const [d, px] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]])
    await draw('brand/icon-rounded.svg', px, `${res}${d}/ic_launcher.png`);
  await draw('brand/icon.svg', 512, 'store/graphics/icon-512.png');
  await b.close();
})();
