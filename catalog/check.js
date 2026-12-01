// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// catalog/*.json を確かめて docs/catalog.json にまとめる。使い方: node catalog/check.js
const fs = require('fs'), path = require('path');
const dir = __dirname, out = [], errors = [];
const TYPES = ['piece', 'base', 'window', 'tool'], STATUS = ['idea', 'early', 'stable'];
for (const f of fs.readdirSync(dir).filter(f => f.endsWith('.json')).sort()) {
  const bad = m => errors.push(`${f}: ${m}`);
  let d;
  try { d = JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8')); } catch (e) { bad('JSON として読めない'); continue; }
  for (const k of ['id', 'type', 'name', 'summary', 'author', 'license', 'status', 'repo']) if (typeof d[k] !== 'string' || !d[k].trim()) bad(`${k} が無い`);
  if (d.id + '.json' !== f || !/^[a-z0-9][a-z0-9-]{1,40}$/.test(d.id || '')) bad('id は小文字の英数字とハイフンで、ファイル名と同じにする');
  if (!TYPES.includes(d.type)) bad(`type は ${TYPES.join(' / ')}`);
  if (!STATUS.includes(d.status)) bad(`status は ${STATUS.join(' / ')}`);
  for (const k of ['repo', 'store', 'image']) if (d[k] !== undefined && !/^https:\/\/[^\s"'<>]+$/.test(d[k])) bad(`${k} は https の URL`);
  if (d.sizes !== undefined && !(Array.isArray(d.sizes) && d.sizes.every(s => /^\d{1,2}x\d{1,2}$/.test(s)))) bad('sizes は "4x2" の形の並び');
  if (d.type === 'piece' && !d.sizes) bad('駒には sizes が要る');
  for (const k in d) if (typeof d[k] === 'string' && d[k].length > 300) bad(`${k} が長い`);
  out.push(d);
}
if (errors.length) { console.error(errors.join('\n')); process.exit(1); }
fs.writeFileSync(path.join(dir, '..', 'docs', 'catalog.json'), JSON.stringify(out, null, 1) + '\n');
console.log(`OK ${out.length} 件`);
