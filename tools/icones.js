// Emblèmes dorés sur tache d'encre, monnaies, objets. Usage : node tools/icones.js (Playwright + Chromium)
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const out = path.join(__dirname, '..', 'assets', 'ui');
const D = `<defs>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff0c4"/><stop offset=".5" stop-color="#e9c98c"/><stop offset="1" stop-color="#b98848"/></linearGradient>
<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#cfc6b6"/></linearGradient>
<radialGradient id="c" cx=".38" cy=".3" r=".8"><stop offset="0" stop-color="#ffe7a0"/><stop offset=".45" stop-color="#d9962e"/><stop offset="1" stop-color="#7a4212"/></radialGradient>
<radialGradient id="j" cx=".35" cy=".28" r=".85"><stop offset="0" stop-color="#d8ffe6"/><stop offset=".4" stop-color="#3ecf94"/><stop offset="1" stop-color="#0b6a55"/></radialGradient>
<filter id="r" x="-20%" y="-20%" width="140%" height="140%"><feTurbulence type="fractalNoise" baseFrequency=".045 .02" numOctaves="3" seed="4"/><feDisplacementMap in="SourceGraphic" scale="16"/></filter>
<filter id="o" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="2.2"/></filter></defs>`;
const ink = `<g filter="url(#r)" fill="#0c090d" opacity=".9"><ellipse cx="66" cy="66" rx="44" ry="42"/><path d="M14 84Q60 62 118 70L112 86Q60 80 18 98Z"/><path d="M26 34L98 24L104 34L30 46Z"/></g>`;
const swirl = `<path d="M22 100q12-13 22-4q-3-9-13-9M110 100q-12-13-22-4q3-9 13-9" fill="none" stroke-width="3.6"/>`;
// chaque tracé : remplissage par défaut or ; k = détail sombre
const K = 'fill="#20161a" stroke="none"', KL = 'fill="none" stroke="#20161a" stroke-width="3.4"';
const E = {
  entrainement: `<path d="M44 92V60q0-6 6-6t6 6v-14q0-6 6-6t6 6v12v-16q0-6 6-6t6 6v18v-10q0-6 6-6t6 6v26q0 22-22 22h-10q-14 0-22-12z"/><path d="M56 60v14M68 58v14M80 60v14M46 84q18 8 44 0" ${KL}/>`,
  techniques: `<path d="M34 34h54q8 0 8 8v56H42q-8 0-8-8z"/><path d="M42 42h46v48H42z" ${K}/><path d="M65 48l5 12 13 1-10 8 4 13-12-7-12 7 4-13-10-8 13-1z"/><path d="M96 42l8 6v54l-8-4z"/>`,
  equipement: `<path d="M32 30l10 2 44 48-7 7-46-46zM100 30l-10 2-44 48 7 7 46-46z"/><path d="M78 92l16-16 5 5-7 6 12 13-6 6-12-13-6 6zM54 92L38 76l-5 5 7 6-12 13 6 6 12-13 6 6z"/><path d="M40 38l40 43M92 38L52 81" fill="none" stroke="#20161a" stroke-width="1.8"/>`,
  percee: `<path d="M66 18l6 10h18l8 9H34l8-9h18z"/><path d="M40 42h52l5 24-5 26H40l-5-26z"/><path d="M48 48h36l4 18-4 20H48l-4-20z" ${K}/><path d="M66 52q14 14 6 26q-2 5-6 6q-5-1-7-6q-4-9 4-15q1 5 4 6q3-7-1-17z"/><path d="M42 95h48l-6 8H48zM62 104h8v12h-8z"/>`,
  royaume: `<path d="M20 96q4-20 16-24q2-26 22-30q8-14 22-6q16 0 16 22q16 8 18 38z"/><path d="M50 97V76q2-16 16-17q14 1 16 17v21z" ${K}/><path d="M58 97V82q1-8 8-9q7 1 8 9v15z"/><path d="M12 62q12-8 20 0M92 40q12-10 22 0" fill="none" stroke-width="4.5"/>`,
  quetes: `<path d="M34 38q0-8 8-8h50q-7 2-7 9v48H34z"/><path d="M92 30q9 0 9 10H85q0-9 7-10z"/><path d="M26 87h54q0 14 9 14H36q-10 0-10-14z"/><path d="M44 46h30M44 57h30M44 68h20" ${KL}/><path d="M108 52l7 6-26 34-10 4 3-11z"/>`,
  invocation: `<path d="M50 34q16-8 32 0l-6 12H56z"/><path d="M56 50h20q26 14 24 36q-3 18-34 18t-34-18q-2-22 24-36z"/><path d="M54 45h24v6H54z"/><path d="M66 60l5 12 13 1-10 8 3 13-11-7-11 7 3-13-10-8 13-1z" ${K}/>`,
  presence: `<path d="M28 34h76v12H28zM34 50h64v46H34z"/><path d="M28 98h76v8H28z"/><path d="M50 72l12 12 22-24" fill="none" stroke="#20161a" stroke-width="7"/>`,
  heros: `<path d="M14 66Q40 56 58 30q8-8 16 0q18 26 44 36q-52 18-104 0z"/><path d="M42 78q24 6 48 0q4 24-24 30q-28-6-24-30z"/><path d="M54 86h7M71 86h7" ${KL}/>`,
  carte: `<path d="M24 38l26-8 32 10 26-9v60l-26 10-32-10-26 9z"/><path d="M50 32v58M82 42v56" ${KL}/><path d="M32 78q12-18 26-10t38-22" fill="none" stroke="#20161a" stroke-width="3" stroke-dasharray="6 5"/>`,
};
const P = {
  deplacer: `<path d="M36 20v90" stroke-width="7" fill="none"/><path d="M40 24q22-12 36 0t32 0l-12 22 10 20q-18 12-32 2t-34 0z"/>`,
  repeter: `<path d="M30 62a36 36 0 0 1 64-20" fill="none" stroke-width="10"/><path d="M100 24v28H72z"/><path d="M102 70a36 36 0 0 1-64 20" fill="none" stroke-width="10"/><path d="M32 108V80h28z"/>`,
  avancer: `<path d="M22 30l34 36-34 36h22l34-36-34-36zM62 30l34 36-34 36h22l34-36-34-36z"/>`,
  fuir: `<path d="M96 28H50v24M50 80v24h46" fill="none" stroke-width="9"/><path d="M12 66l28-24v16h42v16H40v16z"/>`,
  menu: `<path d="M22 36h88v10H22zM22 61h88v10H22zM22 86h88v10H22z"/>`,
  crane: `<path d="M28 60q0-34 38-34t38 34q0 16-12 24v18H40V84q-12-8-12-24z"/><circle cx="51" cy="62" r="9" ${K}/><circle cx="81" cy="62" r="9" ${K}/><path d="M66 72l6 11H60z" ${K}/><path d="M55 92v10M66 92v10M77 92v10" ${KL}/><path d="M30 44Q12 34 14 12q14 18 30 18zM102 44q18-10 16-32q-14 18-30 18z"/>`,
};
const buff = (p, c) => `<circle cx="66" cy="66" r="58" fill="#1a0c06"/><circle cx="66" cy="66" r="55" fill="none" stroke="${c}" stroke-width="7"/><circle cx="66" cy="66" r="46" fill="${c}" opacity=".32"/><g fill="#fff4cf" stroke="#fff4cf">${p}</g>`;
const B = {
  b_atk: buff('<path d="M90 28l14 0 0 14-42 42-14-14zM42 64l26 26-6 6-9-9-14 14-8-8 14-14-9-9z" stroke="none"/>', '#ff7a2a'),
  b_or: buff('<circle cx="66" cy="66" r="30" fill="none" stroke-width="9"/><path d="M57 57h18v18H57z" stroke="none"/>', '#ffb52a'),
  b_xp: buff('<path d="M36 40q16-8 30 2q14-10 30-2v48q-16-6-30 4q-14-10-30-4z" stroke="none"/><path d="M66 46v42" stroke="#5a2c10" stroke-width="5"/>', '#5cc8ff'),
};
const M = {
  or: `<circle cx="66" cy="66" r="56" fill="#3a1c08"/><circle cx="66" cy="66" r="52" fill="url(#c)"/><circle cx="66" cy="66" r="40" fill="none" stroke="#6e3a10" stroke-width="4"/><path d="M52 52h28v28H52z" fill="#2a1408" stroke="#ffe49a" stroke-width="4"/><path d="M66 32v10M66 90v10M32 66h10M90 66h10" stroke="#6e3a10" stroke-width="7"/><path d="M30 44q12-22 36-24" fill="none" stroke="#fff6cc" stroke-width="5" opacity=".8"/>`,
  jade: `<path d="M66 4q-12 12 0 22M60 108v18M66 108v22M72 108v18" fill="none" stroke="#c8303a" stroke-width="5"/><circle cx="66" cy="66" r="48" fill="#063c33"/><circle cx="66" cy="66" r="44" fill="url(#j)"/><circle cx="66" cy="66" r="31" fill="none" stroke="#0a7a5c" stroke-width="3" stroke-dasharray="7 6"/><circle cx="66" cy="66" r="15" fill="#07352f" stroke="#a6f7cd" stroke-width="4"/><path d="M34 50q8-20 28-23" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity=".85"/>`,
  tome: `<path d="M26 26h70q10 0 10 10v72H36q-10 0-10-10z" fill="#1c1030"/><path d="M31 31h64q6 0 6 6v58H31z" fill="#6a3cb4"/><path d="M36 98h66v6H36z" fill="#f2e6c4"/><path d="M44 40h40v44H44z" fill="none" stroke="#f0c860" stroke-width="4"/><path d="M64 46l5 11 12 1-9 8 3 12-11-6-11 6 3-12-9-8 12-1z" fill="#ffd970"/>`,
  essence: `<path d="M66 12q44 48 30 82q-10 22-30 24q-20-2-30-24q-14-34 30-82z" fill="#3a0a0c"/><path d="M66 24q34 42 24 68q-8 18-24 20q-16-2-24-20q-10-26 24-68z" fill="#f0641e"/><path d="M66 58q18 22 11 38q-4 9-11 10q-7-1-11-10q-7-16 11-38z" fill="#ffe27a"/>`,
};
// objets : trois formes, six raretés
const R = [['#5a5f68', '#a9b0ba', '#eef2f6', '#7b838f'], ['#255c34', '#57a85c', '#c4f0b0', '#5fc06a'], ['#1c4478', '#4a90dc', '#c4e8ff', '#4f9cf0'], ['#4a2480', '#9a5ae0', '#e8caff', '#b06cff'], ['#8a4a0c', '#e8a02c', '#fff0a8', '#ffb02e'], ['#8a1420', '#ea4a40', '#ffd0a8', '#ff5146']];
const O = {
  arme: (a, b, c, i) => `<g transform="rotate(45 66 66)" stroke="#140d12" stroke-width="4" stroke-linejoin="round"><path d="M${58 - i} 14l${8 + i}-${12} ${8 + i} 12v66h-${16 + 2 * i}z" fill="${b}"/><path d="M66 4l${7 + i} 10v64h-7z" fill="${c}" stroke="none"/><path d="M${44 - i} ${76 + i}q22-${8 + i} 44 0l${3 + i} 9q-25-6-50 0z" fill="url(#c)"/><path d="M61 86h10v28H61z" fill="${a}"/><circle cx="66" cy="119" r="${6 + i * .6}" fill="url(#c)"/>${i > 2 ? `<circle cx="66" cy="80" r="5.5" fill="${c}"/>` : ''}</g>${i > 3 ? `<path d="M22 60q-6-22 14-36M96 112q20-4 20-26" fill="none" stroke="${c}" stroke-width="4" opacity=".8"/>` : ''}`,
  habit: (a, b, c, i) => `<g stroke="#140d12" stroke-width="4" stroke-linejoin="round"><path d="M44 22l22 12 22-12 30 24-12 22-14-8v54H40V60l-14 8L14 46z" fill="${b}"/><path d="M66 34l22-12 30 24-12 22-14-8v54H70z" fill="${c}" opacity=".5" stroke="none"/><path d="M44 22l22 34 22-34-8-4H52z" fill="${a}"/><path d="M40 78h52v12H40z" fill="url(#c)"/>${i > 1 ? '<path d="M14 46l12-10 10 14-10 18zM118 46l-12-10-10 14 10 18z" fill="url(#c)"/>' : ''}${i > 3 ? `<circle cx="66" cy="84" r="9" fill="${c}"/>` : ''}<path d="M56 92v22M76 92v22" stroke-width="2.6"/></g>`,
  pendentif: (a, b, c, i) => `<g stroke="#140d12" stroke-width="4" stroke-linejoin="round"><path d="M66 40Q34 34 40 8M66 40q32-6 26-32" fill="none" stroke="#140d12" stroke-width="9"/><path d="M66 40Q34 34 40 8M66 40q32-6 26-32" fill="none" stroke="#d8a048" stroke-width="4"/><circle cx="66" cy="68" r="${28 + i}" fill="${b}"/><path d="M66 ${40 - i}a${28 + i} ${28 + i} 0 0 1 0 ${56 + 2 * i}z" fill="${c}" opacity=".55" stroke="none"/><circle cx="66" cy="68" r="${i > 2 ? 11 : 9}" fill="${i > 2 ? 'url(#c)' : '#1c1218'}"/>${i > 1 ? `<path d="M66 ${42 - i}v8M66 86v8M40 68h8M84 68h8" stroke="${a}" stroke-width="5"/>` : ''}<path d="M58 ${97 + i}h16l-3 27H61z" fill="${i > 3 ? 'url(#c)' : '#c23038'}"/></g>`,
};
const wrap = (b, w = 132, h = 132) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${D}${b}</svg>`;
const or = (p, f) => `<g fill="#0a070a" stroke="#0a070a" stroke-width="9" stroke-linejoin="round" stroke-linecap="round" opacity=".85">${p.replace(/ (fill|stroke|stroke-width)="[^"]*"/g, m => /fill="none"/.test(m) ? m : '')}</g><g fill="url(#${f})" stroke="url(#${f})" stroke-width="0" stroke-linejoin="round" stroke-linecap="round">${p}</g>`;
const L = {};
for (const k in E) L['ic_' + k] = wrap(ink + or(E[k] + swirl.replace('<path', '<path '), 'g'));
for (const k in P) L['pt_' + k] = wrap(or(P[k], k === 'crane' ? 's' : 'g'));
for (const k in B) L[k] = wrap(B[k]);
for (const k in M) L[k] = wrap(M[k]);
for (const k in O) R.forEach((c, i) => { L[`obj_${k}_${i}`] = wrap(O[k](c[0], c[1], c[2], i)); });
R.forEach((c, i) => { L['cadre_' + i] = wrap(`<radialGradient id="f" cx=".5" cy=".45" r=".75"><stop offset="0" stop-color="${c[1]}"/><stop offset="1" stop-color="${c[0]}"/></radialGradient><rect x="4" y="4" width="124" height="124" rx="14" fill="#120c10"/><rect x="8" y="8" width="116" height="116" rx="10" fill="url(#f)" opacity=".75"/><rect x="8" y="8" width="116" height="116" rx="10" fill="none" stroke="${c[3]}" stroke-width="5"/><path d="M8 30V8h22M102 8h22v22M124 102v22h-22M30 124H8v-22" fill="none" stroke="${c[2]}" stroke-width="6"/>`); });
const inkbar = (w, h, s, f) => wrap(`<filter id="q" x="-10%" y="-30%" width="120%" height="160%"><feTurbulence type="fractalNoise" baseFrequency=".012 .09" numOctaves="4" seed="${s}"/><feDisplacementMap in="SourceGraphic" scale="${f}" xChannelSelector="R" yChannelSelector="G"/></filter><linearGradient id="z"><stop offset="0" stop-color="#0b080c" stop-opacity=".25"/><stop offset=".14" stop-color="#0b080c" stop-opacity=".93"/><stop offset=".86" stop-color="#0b080c" stop-opacity=".93"/><stop offset="1" stop-color="#0b080c" stop-opacity=".2"/></linearGradient><g filter="url(#q)" fill="url(#z)"><rect x="${w * .05}" y="${h * .16}" width="${w * .9}" height="${h * .68}"/><rect x="${w * .02}" y="${h * .34}" width="${w * .96}" height="${h * .2}"/><rect x="${w * .1}" y="${h * .08}" width="${w * .72}" height="${h * .82}"/></g>`, w, h);
L.ink_bar = inkbar(960, 190, 7, 46); L.ink_small = inkbar(480, 110, 3, 26);
L.barre = wrap(`<path d="M4 24L26 4H934L956 24L934 44H26Z" fill="#0d0a10"/><path d="M8 24L28 6H932L952 24L932 42H28Z" fill="none" stroke="#c9924a" stroke-width="3.4"/><path d="M4 24L30 4V44ZM956 24L930 4V44Z" fill="#e3b064"/><path d="M12 24L26 13V35ZM948 24L934 13V35Z" fill="#7a4a1c"/>`, 960, 48);
L.auto = wrap(`<filter id="h" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="6"/></filter><circle cx="80" cy="80" r="56" fill="#160d08" opacity=".92"/><circle cx="80" cy="80" r="60" fill="none" stroke="#ff8a1e" stroke-width="12" filter="url(#h)"/><circle cx="80" cy="80" r="59" fill="none" stroke="#ffd27a" stroke-width="5"/><path d="M27 54A59 59 0 0 1 70 22M133 106A59 59 0 0 1 90 138" fill="none" stroke="#fffbe0" stroke-width="7" stroke-linecap="round"/>`, 160, 160);
L.auto_off = wrap(`<circle cx="80" cy="80" r="56" fill="#141014" opacity=".85"/><circle cx="80" cy="80" r="59" fill="none" stroke="#7d7568" stroke-width="5"/>`, 160, 160);
L.nav = wrap(`<linearGradient id="v" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#140d10" stop-opacity="0"/><stop offset=".35" stop-color="#140d10" stop-opacity=".82"/><stop offset="1" stop-color="#140d10" stop-opacity=".97"/></linearGradient><rect width="1170" height="300" fill="url(#v)"/><path d="M0 120Q290 200 430 232Q585 262 740 232Q880 200 1170 120M0 130Q290 214 430 246Q585 276 740 246Q880 214 1170 130" fill="none" stroke="url(#g)" stroke-width="3.4" opacity=".55"/>`, 1170, 300);
(async () => {
  const b = await chromium.launch(); const pages = await Promise.all([0, 1, 2, 3].map(() => b.newPage({ viewport: { width: 1200, height: 320 } }))); const l = Object.entries(L);
  await Promise.all(pages.map(async (p, i) => { for (let k = i; k < l.length; k += 4) { await p.setContent(`<style>*{margin:0;background:transparent}svg{display:block}</style>${l[k][1]}`); await p.locator('svg').screenshot({ path: `${out}/${l[k][0]}.png`, omitBackground: true }); } }));
  await b.close(); console.log(l.length, 'images');
})();
