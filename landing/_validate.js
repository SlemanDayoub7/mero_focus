const fs = require('fs');
const path = require('path');
const vm = require('vm');

const root = __dirname;
const context = { window: {} };
vm.createContext(context);
vm.runInContext(fs.readFileSync(path.join(root, 'i18n.js'), 'utf8'), context);
const dict = context.window.LANDING_I18N;
const release = context.window.LANDING_RELEASE_URL;

let problems = [];

function lookup(lang, key) {
  return key.split('.').reduce((v, k) => (v == null ? undefined : v[k]), dict[lang]);
}

for (const file of ['index.html', 'en/index.html']) {
  const html = fs.readFileSync(path.join(root, file), 'utf8');
  const lang = file.startsWith('en/') ? 'en' : 'ar';
  const keys = [
    ...[...html.matchAll(/data-i18n="([^"]+)"/g)].map((m) => m[1]),
    ...[...html.matchAll(/data-i18n-html="([^"]+)"/g)].map((m) => m[1]),
    ...[...html.matchAll(/data-i18n-index="([^"]+)"/g)].map((m) => m[1]),
  ];
  for (const key of keys) {
    if (lookup(lang, key) === undefined) problems.push(`${file}: missing copy key ${key}`);
  }
  for (const m of html.matchAll(/<img[^>]+src="([^"]+)"/g)) {
    const src = m[1];
    if (/^https?:/.test(src)) continue;
    const target = path.resolve(root, file.startsWith('en/') ? path.dirname(file) : '.', src);
    if (!fs.existsSync(target)) problems.push(`${file}: missing image ${src}`);
  }
  for (const m of html.matchAll(/data-cta[^>]*href="([^"]+)"/g)) {
    if (m[1] !== release) problems.push(`${file}: CTA href ${m[1]}`);
  }
  if ((html.match(/data-cta/g) || []).length < 2) problems.push(`${file}: fewer than two CTA instances`);
  if (!html.includes('<h1')) problems.push(`${file}: no h1`);
}

if (release !== 'https://github.com/SlemanDayoub7/mero_focus/releases/latest') {
  problems.push(`release url is ${release}`);
}

if (problems.length) {
  console.log(problems.join('\n'));
  process.exit(1);
}
console.log('landing validation passed');
