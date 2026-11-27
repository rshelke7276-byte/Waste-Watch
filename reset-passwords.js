// WasteWatch: reset officer passwords from YOUR computer (Node 18+). Writes officer-logins.csv with the new passwords.
//   $env:SUPABASE_SECRET_KEY="sb_secret_..."          (PowerShell; use a NEW secret key, delete it afterwards)
//   node reset-passwords.js all                        -> reset every officer
//   node reset-passwords.js nagpur                     -> reset only logins whose email contains "nagpur"
const fs = require('fs'), crypto = require('crypto');
const URL_ = process.env.SUPABASE_URL || 'https://leyfzinmkyouroknhxht.supabase.co';
const KEY = process.env.SUPABASE_SECRET_KEY, WHO = (process.argv[2] || '').toLowerCase();
if (!KEY || !WHO) { console.error('Usage: set SUPABASE_SECRET_KEY, then: node reset-passwords.js all  (or a word like nagpur)'); process.exit(1); }
const H = { apikey: KEY, 'Content-Type': 'application/json' }; if (KEY.startsWith('eyJ')) H.Authorization = 'Bearer ' + KEY;
const api = async (p, o = {}) => { const r = await fetch(URL_ + p, { ...o, headers: H }); const t = await r.text(); let b; try { b = t ? JSON.parse(t) : null; } catch { b = t; } return { ok: r.ok, status: r.status, body: b }; };
const pass = () => crypto.randomBytes(9).toString('base64').replace(/[+/=]/g, 'x') + '#7';
(async () => {
  const prof = (await api('/rest/v1/officer_profiles?select=email,corporation,zone')).body || [];
  const info = {}; prof.forEach(p => info[p.email] = p);
  let users = [], page = 1;
  for (;;) { const r = await api('/auth/v1/admin/users?page=' + page + '&per_page=200'); const u = (r.body && r.body.users) || []; users = users.concat(u); if (u.length < 200) break; page++; }
  const targets = users.filter(u => info[(u.email || '').toLowerCase()] && (WHO === 'all' || u.email.toLowerCase().includes(WHO)));
  if (!targets.length) { console.error('No matching officer logins found.'); process.exit(1); }
  const rows = [['corporation', 'zone', 'login_email', 'password']];
  for (const u of targets) {
    const password = pass(), r = await api('/auth/v1/admin/users/' + u.id, { method: 'PUT', body: JSON.stringify({ password }) });
    if (!r.ok) { console.error('FAILED', u.email, JSON.stringify(r.body)); continue; }
    const p = info[u.email.toLowerCase()]; rows.push([p.corporation, p.zone || '(all zones)', u.email, password]); console.log('reset', u.email);
  }
  fs.writeFileSync('officer-logins.csv', rows.map(r => r.map(x => '"' + String(x).replace(/"/g, '""') + '"').join(',')).join('\n'));
  console.log('\nDone. New passwords saved to officer-logins.csv');
})();
