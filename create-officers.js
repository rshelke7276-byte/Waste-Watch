// WasteWatch: creates / renames / resets ONE officer login per region and approves it. Safe to run again.
// Run on YOUR computer (Node 18+). PowerShell:
//   $env:SUPABASE_SECRET_KEY="sb_secret_..."      (use a NEW key, delete it afterwards)
//   Logins are built in: municipalcorporation+ww-nagpur@gmail.com, municipalcorporation+ww-buldhana-rural@gmail.com ...
//   (To use a different base address: $env:BASE_EMAIL="other@gmail.com")
//   node create-officers.js
// By default EVERY region gets the same simple password: Municipal@2026  (change it: $env:FIXED_CODE="YourPassword"; random per region: $env:RANDOM_CODES="true")
// Optional: $env:OLD_BASE_EMAIL="palgandhi09@gmail.com" (renames the earlier +ww- logins)   $env:PER_ZONE="true"
const fs = require('fs'), crypto = require('crypto');
const URL_ = process.env.SUPABASE_URL || 'https://leyfzinmkyouroknhxht.supabase.co';
const KEY = process.env.SUPABASE_SECRET_KEY, BASE = process.env.BASE_EMAIL || 'municipalcorporation@gmail.com';
const OLD = process.env.OLD_BASE_EMAIL || 'palgandhi09@gmail.com', PER_ZONE = process.env.PER_ZONE === 'true';
if (!KEY) { console.error('Set SUPABASE_SECRET_KEY first (see top of this file).'); process.exit(1); }
const H = { apikey: KEY, 'Content-Type': 'application/json' }; if (KEY.startsWith('eyJ')) H.Authorization = 'Bearer ' + KEY;
const api = async (p, o = {}) => { const r = await fetch(URL_ + p, { ...o, headers: H }); const t = await r.text(); let b; try { b = t ? JSON.parse(t) : null; } catch { b = t; } return { ok: r.ok, status: r.status, body: b }; };
const pass = () => crypto.randomBytes(9).toString('base64').replace(/[+/=]/g, 'x') + '#7';
const slug = s => { const rural = /District \(Other Areas\)/.test(s); const b = s.replace(/ District \(Other Areas\)| (City )?Municipal Corporation/gi, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, ''); return b + (rural ? '-rural' : ''); };
const legacySlug = s => s.replace(/ (City )?Municipal Corporation/i, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
const _w = fs.writeFileSync; fs.writeFileSync = (f, d) => { try { return _w(f, d); } catch (e) { const g = 'officer-logins-' + Date.now() + '.csv'; _w(g, d); console.log('officer-logins.csv was open in Excel, saved as ' + g + ' instead'); } };
(async () => {
  const corps = (await api('/rest/v1/corporations?select=name&order=name&limit=1000')).body;
  const zones = (await api('/rest/v1/zones?select=corporation,zone&order=corporation,zone&limit=5000')).body;
  if (!Array.isArray(corps) || !corps.length) { console.error('Could not read corporations. Run the SQL files first, and check the key.'); process.exit(1); }
  const targets = []; corps.forEach(c => PER_ZONE ? zones.filter(z => z.corporation === c.name).forEach(z => targets.push({ corp: c.name, zone: z.zone })) : targets.push({ corp: c.name, zone: null }));
  const byEmail = {}; for (let page = 1; ; page++) { const r = await api('/auth/v1/admin/users?page=' + page + '&per_page=200'); const u = (r.body && r.body.users) || []; u.forEach(x => byEmail[(x.email || '').toLowerCase()] = x); if (u.length < 200) break; }
  const rows = [['corporation', 'zone', 'officer_id', 'login_email', 'password', 'status']];
  for (const t of targets) {
    const zn = t.zone && (t.zone.match(/Zone (\d+)/) || [])[1], tag = slug(t.corp) + (zn ? '-z' + zn : '');
    const email = BASE.replace('@', '+ww-' + tag + '@').toLowerCase(), oldEmail = OLD.replace('@', '+ww-' + legacySlug(t.corp) + (zn ? '-z' + zn : '') + '@').toLowerCase(), password = process.env.RANDOM_CODES === 'true' ? pass() : (process.env.FIXED_CODE || 'Municipal@2026');
    let r, status;
    if (byEmail[email]) { r = await api('/auth/v1/admin/users/' + byEmail[email].id, { method: 'PUT', body: JSON.stringify({ password }) }); status = 'password reset'; }
    else if (byEmail[oldEmail]) { r = await api('/auth/v1/admin/users/' + byEmail[oldEmail].id, { method: 'PUT', body: JSON.stringify({ email, password, email_confirm: true }) }); status = 'renamed'; }
    else { r = await api('/auth/v1/admin/users', { method: 'POST', body: JSON.stringify({ email, password, email_confirm: true }) }); status = 'created'; }
    if (!r.ok) { console.error('FAILED', email, JSON.stringify(r.body)); continue; }
    const a = await api('/rest/v1/rpc/approve_officer', { method: 'POST', body: JSON.stringify({ p_email: email, p_name: t.corp + ' Officer', p_corp: t.corp, p_zone: t.zone }) });
    if (!a.ok) { console.error('APPROVE FAILED', email, JSON.stringify(a.body)); continue; }
    rows.push([t.corp, t.zone || '(all zones)', 'municipalcorporation' + tag.replace(/-/g, ''), email, password, status]); console.log(status, email);
  }
  fs.writeFileSync('officer-logins.csv', rows.map(r => r.map(x => '"' + String(x).replace(/"/g, '""') + '"').join(',')).join('\n'));
  console.log('\nDone. ' + (rows.length - 1) + ' logins saved with NEW passwords in officer-logins.csv');
})();
