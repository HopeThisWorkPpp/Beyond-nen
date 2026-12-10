// Zentynal Hub - sync supported games.
// Runs from .github/workflows/sync-games.yml whenever games.json changes on main.
// Adds new games to: Supabase zentkey_games, zentynalHub games/index.html, and the Discord loader + supported-games embeds.
//
// Repo secrets needed (Settings > Secrets and variables > Actions):
//   DISCORD_BOT_TOKEN     - bot token of the Zentynal Hub bot
//   SUPABASE_SERVICE_KEY  - Supabase service_role key (same one the Worker uses)
//   SITE_REPO_TOKEN       - GitHub token with Contents read/write on HopeThisWorkPpp/zentynalHub

import { readFileSync } from 'node:fs';

const SUPABASE_URL = 'https://phmyoevpgzcgbwuvvtok.supabase.co';
const SITE_REPO = 'HopeThisWorkPpp/zentynalHub';
const SITE_PATH = 'games/index.html';
// Discord embeds that show the games list
const DISCORD_MESSAGES = [
  { label: 'script-loader', channel: '1556058676970786967', message: '1579201671525830687' },
  { label: 'supported-games', channel: '1579194373957230602', message: '1579209010022719634' },
];

const env = process.env;

export function loadGames(text) {
  const data = JSON.parse(text);
  // Real games only: skip the "More games soon" card (no place_id)
  const games = (data.games || []).filter((g) => g && g.name && g.place_id);
  if (!games.length) throw new Error('games.json has no games - stopping so nothing gets wiped');
  return games;
}

export function missingLoaderRows(games, existingPlaceIds) {
  const existing = new Set(existingPlaceIds.map(String));
  const out = [];
  for (const g of games) {
    // Premium games are left out: the Worker does not check key tier per game
    if (g.premium || !g.script) continue;
    const ids = [g.place_id].concat(g.place_ids || []).map(String);
    for (const id of ids) {
      if (existing.has(id)) continue;
      existing.add(id);
      out.push({ place_id: id, game_name: g.name, script_url: g.script, enabled: true });
    }
  }
  return out;
}

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

export function addGamesToPage(html, games) {
  const listed = new Set();
  const re = /<div class="game[^"]*">(?:<img[^>]*>)?<div><strong>([^<]*)<\/strong>/g;
  let m;
  while ((m = re.exec(html))) listed.add(m[1].trim().toLowerCase());
  const added = [];
  let rows = '';
  for (const g of games) {
    if (listed.has(esc(g.name).toLowerCase())) continue;
    const desc = String(g.description || 'Key system')
      .replace(/^Premium game\.\s*/i, '')
      .replace(/,?\s*and more\.?$/i, '')
      .replace(/\.$/, '');
    const tag = g.premium ? '<span class="tag prem">Premium</span>' : '<span class="tag free">Free</span>';
    const icon = '<img class="gicon" src="/thumb/' + String(g.place_id).replace(/[^0-9]/g, '') + '" alt="" loading="lazy" width="56" height="56" onerror="this.remove()">';
    rows += '    <div class="game">' + icon + '<div><strong>' + esc(g.name) + '</strong><span>' + esc(desc) + '</span></div>' + tag + '</div>\n';
    added.push(g.name);
  }
  if (!added.length) return { added, content: html };
  const soon = '    <div class="game soon">';
  const open = '<div class="games">\n';
  let content;
  if (html.includes(soon)) content = html.replace(soon, rows + soon);
  else if (html.includes(open)) content = html.replace(open, open + rows);
  else throw new Error('Could not find the games list in ' + SITE_PATH);
  return { added, content };
}

export function rebuildEmbeds(message, games) {
  // Handles both layouts: a "Supported games" field (script-loader embed), and a bold
  // "**Game** \u2014 Free" list in the description plus "Free" / "Premium" fields (supported-games embed).
  const bold = games.map((g) => '**' + g.name + '** \u2014 ' + (g.premium ? 'Premium' : 'Free'));
  const freeList = games.filter((g) => !g.premium).map((g) => '\u2022 ' + g.name).join('\n') || '\u2014';
  const premList = games.filter((g) => g.premium).map((g) => '\u2022 ' + g.name).join('\n') || '\u2014';
  const strip = (o) => {
    if (o && typeof o === 'object') {
      for (const k of ['proxy_url', 'proxy_icon_url', 'width', 'height', 'flags', 'placeholder', 'placeholder_version', 'content_type']) delete o[k];
    }
    return o;
  };
  const embeds = (message.embeds || []).map((e) => {
    const c = JSON.parse(JSON.stringify(e));
    ['image', 'thumbnail', 'footer', 'author'].forEach((k) => strip(c[k]));
    delete c.video; delete c.provider; delete c.content_scan_version;
    return c;
  });
  const before = JSON.stringify(embeds);
  const lineRe = /^\*\*.+\*\*\s+\u2014\s+(Free|Premium)\s*$/;
  let touched = false;
  for (const e of embeds) {
    for (const f of e.fields || []) {
      if (/supported games/i.test(f.name || '')) { f.value = bold.join('\n').slice(0, 1024); touched = true; }
      else if (/^free/i.test(f.name || '')) { f.value = freeList.slice(0, 1024); touched = true; }
      else if (/^premium/i.test(f.name || '')) { f.value = premList.slice(0, 1024); touched = true; }
    }
    if (e.description) {
      const lines = e.description.split('\n');
      const idx = lines.map((l, i) => (lineRe.test(l) ? i : -1)).filter((i) => i >= 0);
      if (idx.length) {
        lines.splice(idx[0], idx[idx.length - 1] - idx[0] + 1, ...bold);
        e.description = lines.join('\n').slice(0, 4096);
        touched = true;
      }
    }
  }
  if (!touched) throw new Error('No games list found in Discord message ' + message.id);
  return { embeds, changed: JSON.stringify(embeds) !== before };
}

async function call(url, init, label) {
  const r = await fetch(url, init);
  const text = await r.text();
  if (!r.ok) throw new Error(label + ' failed: ' + r.status + ' ' + text.slice(0, 300));
  return text ? JSON.parse(text) : null;
}

async function syncSupabase(games) {
  const headers = {
    apikey: env.SUPABASE_SERVICE_KEY,
    Authorization: 'Bearer ' + env.SUPABASE_SERVICE_KEY,
    'Content-Type': 'application/json',
  };
  const rows = await call(SUPABASE_URL + '/rest/v1/zentkey_games?select=place_id', { headers }, 'Read zentkey_games');
  const missing = missingLoaderRows(games, rows.map((r) => r.place_id));
  if (!missing.length) return console.log('Supabase: nothing to add');
  await call(SUPABASE_URL + '/rest/v1/zentkey_games', {
    method: 'POST',
    headers: { ...headers, Prefer: 'return=minimal' },
    body: JSON.stringify(missing),
  }, 'Insert zentkey_games');
  console.log('Supabase: added ' + missing.map((r) => r.game_name + ' (' + r.place_id + ')').join(', '));
}

async function syncSite(games) {
  const headers = {
    Authorization: 'Bearer ' + env.SITE_REPO_TOKEN,
    Accept: 'application/vnd.github+json',
    'User-Agent': 'zentynal-sync',
  };
  const api = 'https://api.github.com/repos/' + SITE_REPO + '/contents/' + SITE_PATH;
  const file = await call(api + '?ref=main', { headers }, 'Read site games page');
  const html = Buffer.from(file.content, 'base64').toString('utf8');
  const { added, content } = addGamesToPage(html, games);
  if (!added.length) return console.log('Site: nothing to add');
  await call(api, {
    method: 'PUT',
    headers,
    body: JSON.stringify({
      message: 'Add ' + added.join(', ') + ' to supported games',
      content: Buffer.from(content, 'utf8').toString('base64'),
      sha: file.sha,
      branch: 'main',
    }),
  }, 'Commit site games page');
  console.log('Site: added ' + added.join(', '));
}

async function syncDiscord(games) {
  const headers = { Authorization: 'Bot ' + env.DISCORD_BOT_TOKEN, 'Content-Type': 'application/json' };
  for (const t of DISCORD_MESSAGES) {
    const url = 'https://discord.com/api/v10/channels/' + t.channel + '/messages/' + t.message;
    const msg = await call(url, { headers }, 'Read ' + t.label + ' embed');
    const { embeds, changed } = rebuildEmbeds(msg, games);
    if (!changed) { console.log('Discord ' + t.label + ': already up to date'); continue; }
    await call(url, { method: 'PATCH', headers, body: JSON.stringify({ embeds }) }, 'Update ' + t.label + ' embed');
    console.log('Discord ' + t.label + ': games list updated');
  }
}

async function main() {
  const games = loadGames(readFileSync('games.json', 'utf8'));
  console.log('games.json: ' + games.map((g) => g.name).join(', '));
  const steps = [
    ['Supabase', syncSupabase, 'SUPABASE_SERVICE_KEY'],
    ['Site', syncSite, 'SITE_REPO_TOKEN'],
    ['Discord', syncDiscord, 'DISCORD_BOT_TOKEN'],
  ];
  let failed = 0;
  for (const [name, fn, secret] of steps) {
    if (!env[secret]) { console.error(name + ': skipped, secret ' + secret + ' is not set'); failed++; continue; }
    try { await fn(games); } catch (e) { console.error(name + ': ' + e.message); failed++; }
  }
  if (failed) process.exit(1);
}

if (process.argv[1] && process.argv[1].endsWith('sync-games.mjs')) main();
