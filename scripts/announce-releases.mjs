// Zentynal Hub - announce newly added games in the Discord #updates channel.
// Runs from .github/workflows/announce-releases.yml when games.json changes on main, or by hand.
// Compares games.json before and after the push. For each new game it reads the game's script,
// lists every feature per tab (free vs premium), and posts one release embed with an Update Ping.
//
// Optional per-game fields in games.json:
//   "features": { "Tab name": ["Free feature", "\uD83D\uDC8E Premium feature"] }   - written by hand, wins over auto-detect
//   "features_src": "<raw url>"                                                     - read features from this file instead of "script"
//
// Repo secrets needed (Settings > Secrets and variables > Actions):
//   DISCORD_BOT_TOKEN - bot token of the Zentynal Hub bot (already used by post-updates.yml)
// GITHUB_TOKEN is provided by Actions.
//
// Manual run (Actions tab > Announce new games > Run workflow): type a game name to post it again.

import { readFileSync } from 'node:fs';

const UPDATES_CHANNEL = '1530408850426040452';
const UPDATE_PING_ROLE = '1579196889994367076';
const COLOR = 0x7c5cff;
const REPO = process.env.GITHUB_REPOSITORY || 'HopeThisWorkPpp/Beyond-nen';
const env = process.env;

async function call(url, init, label) {
  const r = await fetch(url, init);
  const text = await r.text();
  if (!r.ok) throw new Error(label + ' failed: ' + r.status + ' ' + text.slice(0, 300));
  try { return text ? JSON.parse(text) : null; } catch { return text; }
}

const ghHeaders = () => Object.assign(
  { Accept: 'application/vnd.github+json', 'User-Agent': 'zentynal-releases' },
  env.GITHUB_TOKEN ? { Authorization: 'Bearer ' + env.GITHUB_TOKEN } : {}
);

function listGames(data) {
  return ((data && data.games) || []).filter((g) => g && g.name && g.place_id && g.script);
}

async function gamesAt(sha) {
  const f = await call('https://api.github.com/repos/' + REPO + '/contents/games.json?ref=' + sha, { headers: ghHeaders() }, 'Read old games.json');
  return listGames(JSON.parse(Buffer.from(f.content, 'base64').toString('utf8')));
}

// Ported scripts (WindUI / PuckUI style): read the real game menu in source order and ignore the
// UI adapter block (everything before the "end adapter" marker), so only game features are listed.
//   tabVar = x:Tab({ Title = "Main" })  |  tabVar = x:CreateTab('Farm')   (the variable may be reused)
//   tabVar:Section({ Title = "..." })   |  tabVar:CreateSection('...')
//   tabVar:Toggle/Button({ Title|Name|Text = "..." })  |  tabVar:CreateToggle/CreateButton({ Name = "..." })
//   toggle(tabVar, 'Key', 'Label')      (helper style)
function parseSequential(full) {
  const mark = full.lastIndexOf('end adapter');
  const src = mark >= 0 ? full.slice(mark) : full;
  const clean = (s) => String(s).replace(/\s+/g, ' ').trim();
  const skip = /^(enable|enabled|toggle|on|off|unload script|unload|destroy ui|copy discord.*|refresh .*|rejoin|debug logging)$/i;
  const ev = [];
  const add = (re, kind) => { let m; for (; (m = re.exec(src));) ev.push({ at: m.index, k: kind, v: m[1], name: m[2] }); };
  add(/(\w+)\s*=\s*[\w.]+:(?:Tab|CreateTab|AddTab)\(\s*\{?\s*(?:(?:Title|Name)\s*=\s*)?["']([^"']+)["']/g, 'tab');
  add(/(\w+):(?:Section|CreateSection)\(\s*\{?\s*(?:(?:Title|Name)\s*=\s*)?["']([^"']+)["']/g, 'sec');
  add(/(\w+):(?:Create)?(?:Toggle|Button)\(\s*\{[^}]{0,300}?(?:Title|Name|Text)\s*=\s*["']([^"']+)["']/g, 'item');
  add(/\b(?:toggle|button)\(\s*(\w+)\s*,\s*[^,]+,\s*["']([^"']+)["']/g, 'item');
  ev.sort((a, b) => a.at - b.at);
  const tabOf = {};
  const secOf = {};
  const order = [];
  const out = {};
  for (const e of ev) {
    if (e.k === 'tab') { tabOf[e.v] = clean(e.name); delete secOf[e.v]; continue; }
    const tab = tabOf[e.v];
    if (!tab) continue;
    if (e.k === 'sec') { secOf[e.v] = clean(e.name); continue; }
    const item = clean(e.name);
    if (!item || item.length > 45 || skip.test(item) || /^settings$/i.test(tab)) continue;
    const group = secOf[e.v] || '';
    if (!out[tab]) { out[tab] = { order: [], groups: {} }; order.push(tab); }
    const t = out[tab];
    if (!t.groups[group]) { t.groups[group] = []; t.order.push(group); }
    if (!t.groups[group].includes(item)) t.groups[group].push(item);
  }
  return order.map((tab) => ({ tab, groups: out[tab].order.map((g) => ({ name: (g && g !== tab) ? g : null, items: out[tab].groups[g] })) }));
}

// Read the hub layout: tabs -> sections -> toggles/buttons. Works with both Zentynal UI styles:
//   Window:CreateTopTab / CreateCategory / Library:CreateSection / Library:CreateToggle(sec, { Name = ... })
//   Window:AddTab / Tab:Section / sec:Toggle({ Text = ... }) or toggle(sec, "Name", ...)
function parseLegacy(src) {
  const seq = parseSequential(src);
  if (seq.length) return seq;
  const clean = (s) => String(s).replace(/\s+/g, ' ').trim();
  const skipItem = /^(enable|enabled|toggle|on|off|unload script|unload|destroy ui|copy discord.*)$/i;
  let m;
  const tabs = {};
  for (const r = /(\w+)\s*=\s*\w+:(?:CreateTopTab|AddTab|CreateTab|Tab)\(\s*\{?\s*(?:Name|Title)?\s*=?\s*["']([^"']+)["']/g; (m = r.exec(src));) tabs[m[1]] = m[2];
  const cats = {};
  for (const r = /(\w+)\s*=\s*\w+:CreateCategory\(\s*(\w+)\s*,\s*["']([^"']+)["']/g; (m = r.exec(src));) cats[m[1]] = { tab: tabs[m[2]] || m[2], name: m[3] };
  const secs = {};
  for (const r = /(\w+)\s*=\s*\w+:CreateSection\(\s*(\w+)\s*,\s*["']([^"']+)["']/g; (m = r.exec(src));) {
    const c = cats[m[2]];
    if (c) secs[m[1]] = { tab: c.tab, group: (c.name === c.tab || c.name === 'Main' || c.name === 'Settings') ? m[3] : c.name };
  }
  for (const r = /(\w+)\s*=\s*(\w+):(?:Section|AddSection|CreateSection)\(\s*\{?\s*(?:Name|Title)?\s*=?\s*["']([^"']+)["']/g; (m = r.exec(src));) {
    if (tabs[m[2]] && !secs[m[1]]) secs[m[1]] = { tab: tabs[m[2]], group: m[3] };
  }
  const hits = [];
  const patterns = [
    /\w+:Create(?:Toggle|Button)\(\s*(\w+)\s*,\s*\{[^}]{0,400}?(?:Name|Text|Title)\s*=\s*["']([^"']+)["']/g,
    /\b(\w+):(?:Toggle|Button|AddToggle|AddButton)\(\s*\{[^}]{0,400}?(?:Name|Text|Title)\s*=\s*["']([^"']+)["']/g,
    /\b(?:toggle|button)\(\s*(\w+)\s*,\s*["']([^"']+)["']/g,
  ];
  for (const r of patterns) for (; (m = r.exec(src));) if (secs[m[1]]) hits.push({ at: m.index, sec: secs[m[1]], item: clean(m[2]) });
  hits.sort((a, b) => a.at - b.at);
  const order = [];
  const out = {};
  for (const h of hits) {
    if (!h.item || h.item.length > 45 || skipItem.test(h.item) || /^settings$/i.test(h.sec.tab)) continue;
    const { tab, group } = h.sec;
    if (!out[tab]) { out[tab] = { order: [], groups: {} }; order.push(tab); }
    const t = out[tab];
    if (!t.groups[group]) { t.groups[group] = []; t.order.push(group); }
    if (!t.groups[group].includes(h.item)) t.groups[group].push(h.item);
  }
  if (order.length) return order.map((tab) => ({ tab, groups: out[tab].order.map((g) => ({ name: g, items: out[tab].groups[g] })) }));

  // Fallback for scripts that use a different UI library: one flat list
  const seen = new Set();
  const items = [];
  for (const r = /(?:Toggle|Button)\s*\(\s*(?:[A-Za-z_][\w.]*\s*,\s*)?\{?[^}\n]{0,200}?(?:Name|Title|Text)?\s*=?\s*["']([^"']{3,40})["']/g; (m = r.exec(src)) && items.length < 40;) {
    const s = clean(m[1]);
    const k = s.toLowerCase();
    if (seen.has(k) || skipItem.test(s) || /^(left|right|center)$/i.test(s)) continue;
    seen.add(k);
    items.push(s);
  }
  return items.length ? [{ tab: 'Features', groups: [{ name: null, items }] }] : [];
}

// ---------- Zentynal hub styles (Calamity / Jujutsu / Stand Out) with free vs premium ----------
const strList = (txt) => [...String(txt).matchAll(/["']([^"']+)["']/g)].map((m) => m[1]);
const lc = (x) => String(x).toLowerCase();

// Window:Page({Name=..}) > :Tab({Name=..}) > :Card({Name=..}) > row("Toggle", card, "flag", { Name = .. })
function parseRowStyle(src) {
  if (!/\brow\(\s*"(?:Toggle|Button)"/.test(src)) return [];
  const clean = (s) => String(s).replace(/\s+/g, ' ').trim();
  const paid = new Set();
  const pm = /PAID_ROWS\s*=\s*\{\}[\s\S]{0,200}?\[\[([\s\S]*?)\]\]/.exec(src);
  if (pm) pm[1].split(/\s+/).filter(Boolean).forEach((f) => paid.add(f));
  const ev = [];
  const add = (re, kind, f) => { let m; for (; (m = re.exec(src));) ev.push(Object.assign({ at: m.index, k: kind }, f(m))); };
  add(/(?:local\s+)?(\w+)\s*=\s*\w+:Page\(\s*\{\s*Name\s*=\s*"([^"]+)"/g, 'page', (m) => ({ v: m[1], name: m[2] }));
  add(/(?:local\s+)?(\w+)\s*=\s*(\w+):Card\(\s*\{\s*Name\s*=\s*"([^"]+)"/g, 'card', (m) => ({ v: m[1], parent: m[2], name: m[3] }));
  add(/(?:local\s+)?(\w+)\s*=\s*(\w+):Tab\(\s*\{\s*Name\s*=\s*"([^"]+)"/g, 'tab', (m) => ({ v: m[1], parent: m[2], name: m[3] }));
  add(/\brow\(\s*"(Toggle|Button)"\s*,\s*(\w+)\s*,\s*"([^"]+)"\s*,\s*\{[^}]{0,500}?\bName\s*=\s*"([^"]+)"/g, 'item', (m) => ({ v: m[2], flag: m[3], name: m[4] }));
  add(/\b(\w+):Button\(\s*\{[^}]{0,300}?\bName\s*=\s*"([^"]+)"[^}]{0,200}?Locked\s*=\s*not\s+PAID/g, 'item', (m) => ({ v: m[1], flag: '', name: m[2], locked: true }));
  ev.sort((a, b) => a.at - b.at);
  const pageOf = {}; const tabParent = {}; const cardOf = {};
  const out = {}; const order = [];
  for (const e of ev) {
    if (e.k === 'page') { pageOf[e.v] = clean(e.name); continue; }
    if (e.k === 'tab') { tabParent[e.v] = { page: pageOf[e.parent] || pageOf[tabParent[e.parent] && tabParent[e.parent].page] || '', name: clean(e.name) }; continue; }
    if (e.k === 'card') { const t = tabParent[e.parent]; cardOf[e.v] = { name: clean(e.name), page: (t && t.page) || pageOf[e.parent] || '' }; continue; }
    const c = cardOf[e.v];
    if (!c) continue;
    const tab = c.page || 'Features';
    const item = clean(e.name);
    if (!item || /^(settings|misc)$/i.test(tab) && /^(unload|destroy)/i.test(item)) continue;
    if (!out[tab]) { out[tab] = { order: [], groups: {} }; order.push(tab); }
    const t = out[tab];
    const g = c.name === tab ? '' : c.name;
    if (!t.groups[g]) { t.groups[g] = []; t.order.push(g); }
    if (!t.groups[g].some((x) => x.name === item)) t.groups[g].push({ name: item, premium: !!e.locked || paid.has(e.flag) });
  }
  return order.map((tab) => ({ tab, groups: out[tab].order.map((g) => ({ name: g || null, items: out[tab].groups[g] })) }));
}

// UI.page("Name") ... page:Section("x") / page:Toggle("Label", "Flag") / page:Button("Label")
// Premium = pages and cards that the FREE edition locks (UI.lockPage / UI.lockCard) and the toggles it removes.
function parsePageStyle(src) {
  if (!/=\s*UI\.page\(\s*"/.test(src)) return [];
  // skip the embedded UI library (its doc comments contain example pages and toggles)
  const lib = src.lastIndexOf('--#endregion');
  if (lib >= 0) src = src.slice(lib);
  const clean = (s) => String(s).replace(/\s+/g, ' ').trim();
  const lockedPages = new Set(); const lockedCards = []; const lockedFlags = new Set();
  let m;
  for (const r = /ipairs\(\s*\{([^}]*)\}\s*\)\s*do\s*pcall\(\s*UI\.lockPage/g; (m = r.exec(src));) strList(m[1]).forEach((x) => lockedPages.add(lc(x)));
  for (const r = /ipairs\(\s*\{((?:\s*\{[^}]*\}\s*,?)+)\s*\}\s*\)\s*do\s*pcall\(\s*UI\.lockCard/g; (m = r.exec(src));) {
    for (const p of m[1].matchAll(/\{\s*"([^"]+)"\s*,\s*"([^"]+)"\s*\}/g)) lockedCards.push([lc(p[1]), lc(p[2])]);
  }
  for (const r = /ipairs\(\s*\{([^}]*)\}\s*\)\s*do\s*if\s+UI\.toggles\[k\]/g; (m = r.exec(src));) strList(m[1]).forEach((x) => lockedFlags.add(x));
  const ev = [];
  const add = (re, kind, f) => { for (; (m = re.exec(src));) ev.push(Object.assign({ at: m.index, k: kind }, f(m))); };
  add(/(?:local\s+)?(\w+)\s*=\s*UI\.page\(\s*"([^"]+)"/g, 'page', (x) => ({ v: x[1], name: x[2] }));
  add(/\b(\w+):Section\(\s*"([^"]+)"/g, 'sec', (x) => ({ v: x[1], name: x[2] }));
  add(/\b(\w+):(Toggle|Button)\(\s*"([^"]+)"(?:\s*,\s*"([^"]+)")?/g, 'item', (x) => ({ v: x[1], name: x[3], flag: x[2] === 'Toggle' ? x[4] : '' }));
  ev.sort((a, b) => a.at - b.at);
  const pageOf = {}; const secOf = {}; const out = {}; const order = [];
  for (const e of ev) {
    if (e.k === 'page') { pageOf[e.v] = clean(e.name); delete secOf[e.v]; continue; }
    const tab = pageOf[e.v];
    if (!tab) continue;
    if (e.k === 'sec') { secOf[e.v] = clean(e.name); continue; }
    const item = clean(e.name);
    if (!item || item.length > 45 || /^(settings|home)$/i.test(tab)) continue;
    const sec = secOf[e.v] || '';
    const premium = lockedPages.has(lc(tab)) || lockedFlags.has(e.flag) || lockedCards.some(([p, w]) => p === lc(tab) && lc(sec).includes(w));
    if (!out[tab]) { out[tab] = { order: [], groups: {} }; order.push(tab); }
    const t = out[tab];
    if (!t.groups[sec]) { t.groups[sec] = []; t.order.push(sec); }
    if (!t.groups[sec].some((x) => x.name === item)) t.groups[sec].push({ name: item, premium });
  }
  return order.map((tab) => ({ tab, groups: out[tab].order.map((g) => ({ name: g || null, items: out[tab].groups[g] })) }));
}

const asObjects = (tabs) => tabs.map((t) => ({ tab: t.tab, groups: t.groups.map((g) => ({ name: g.name, items: g.items.map((i) => (typeof i === 'string' ? { name: i, premium: false } : i)) })) }));

// hand-written list from games.json: { "Tab": ["Free thing", "\uD83D\uDC8E Premium thing"] }
function fromManual(features) {
  return Object.entries(features || {}).map(([tab, items]) => ({
    tab,
    groups: [{ name: null, items: items.map((s) => (/^\s*(\uD83D\uDC8E|\*)/.test(s) ? { name: s.replace(/^\s*(\uD83D\uDC8E|\*)\s*/, ''), premium: true } : { name: s, premium: false })) }],
  }));
}

export function parseFeatures(src, game) {
  if (game && game.features) return fromManual(game.features);
  for (const fn of [parseRowStyle, parsePageStyle]) {
    const r = fn(src);
    if (r.length) return r;
  }
  return asObjects(parseLegacy(src));
}

const PREMIUM = '\uD83D\uDC8E';
const FIELD_MAX = 1024;
const EMBED_BUDGET = 5300;

// Group lines for one tab: "**Group**" then items separated by " \u00b7 " (premium items get a gem)
function tabLines(t, cap) {
  const lines = [];
  let left = cap;
  let hidden = 0;
  for (const g of t.groups) {
    const shown = [];
    for (const it of g.items) {
      if (left <= 0) { hidden++; continue; }
      left--;
      shown.push((it.premium ? PREMIUM + ' ' : '') + it.name.replace(/[`*_~|]/g, ''));
    }
    if (shown.length) lines.push((g.name ? '**' + g.name.replace(/[`*_~|]/g, '') + '**\n' : '') + shown.join(' \u00b7 '));
  }
  if (hidden) lines.push('*+' + hidden + ' more in the script*');
  return lines;
}

function fieldsFor(tabs, cap) {
  const fields = [];
  for (const t of tabs) {
    const count = t.groups.reduce((a, g) => a + g.items.length, 0);
    const prem = t.groups.reduce((a, g) => a + g.items.filter((i) => i.premium).length, 0);
    const title = '\uD83D\uDCC2 ' + t.tab + '  \u2022  ' + count + (prem ? '  (' + PREMIUM + ' ' + prem + ')' : '');
    let value = '';
    let first = true;
    const flush = () => { if (value) fields.push({ name: first ? title.slice(0, 256) : '\u200b', value, inline: false }); first = false; value = ''; };
    for (const line of tabLines(t, cap)) {
      if (line.length > FIELD_MAX) { flush(); fields.push({ name: first ? title.slice(0, 256) : '\u200b', value: line.slice(0, FIELD_MAX - 1) + '\u2026', inline: false }); first = false; continue; }
      if (value && (value + '\n\n' + line).length > FIELD_MAX) flush();
      value = value ? value + '\n\n' + line : line;
    }
    flush();
  }
  return fields;
}

const sizeOf = (fields) => fields.reduce((a, f) => a + f.name.length + f.value.length, 0);

export function buildEmbed(game, tabs, icon) {
  const total = tabs.reduce((a, t) => a + t.groups.reduce((b, g) => b + g.items.length, 0), 0);
  const premium = tabs.reduce((a, t) => a + t.groups.reduce((b, g) => b + g.items.filter((i) => i.premium).length, 0), 0);
  const free = total - premium;
  // shrink the per-tab cap until the whole embed fits Discord's 6000-character limit
  let cap = 80;
  let fields = fieldsFor(tabs, cap);
  while ((sizeOf(fields) > EMBED_BUDGET || fields.length > 22) && cap > 3) { cap = Math.floor(cap * 0.75); fields = fieldsFor(tabs, cap); }
  while ((sizeOf(fields) > EMBED_BUDGET || fields.length > 22) && fields.length > 1) fields.pop();

  const url = 'https://www.roblox.com/games/' + game.place_id;
  const tier = game.premium ? PREMIUM + ' **Premium script**' : premium ? '\u2705 **Free** with ' + PREMIUM + ' **premium features**' : '\u2705 **Free script**';
  const stats = total ? [
    '\uD83D\uDCCA **' + total + '** features across **' + tabs.length + '** tab' + (tabs.length === 1 ? '' : 's'),
    premium ? '\u2705 **' + free + '** free  \u2022  ' + PREMIUM + ' **' + premium + '** premium' : '',
  ].filter(Boolean).join('\n') : '';
  const description = [
    game.description || '',
    '',
    tier,
    stats,
    '',
    '\uD83C\uDFAE [Play on Roblox](' + url + ')  \u2022  \uD83D\uDCE5 Run the Zentynal loader and join the game',
  ].filter((x, i, a) => !(x === '' && (i === 0 || a[i - 1] === ''))).join('\n');

  if (premium && fields.length) fields.push({ name: '\u200b', value: PREMIUM + ' = needs a Zentynal premium key. Everything else is free.', inline: false });
  const embed = {
    author: { name: 'Zentynal Hub  \u2022  New game' },
    title: '\uD83D\uDE80 ' + game.name + ' is now supported',
    url,
    description,
    color: COLOR,
    fields,
    footer: { text: 'Zentynal Hub' + (game.version ? ' \u2022 v' + game.version : '') + '  \u2022  ' + (game.place_ids ? game.place_ids.length + 1 : 1) + ' place' + ((game.place_ids && game.place_ids.length) ? 's' : '') },
    timestamp: new Date().toISOString(),
  };
  if (icon) embed.thumbnail = { url: icon };
  return embed;
}

async function gameIcon(placeId) {
  try {
    const r = await call('https://thumbnails.roblox.com/v1/places/gameicons?placeIds=' + placeId + '&size=512x512&format=Png&isCircular=false', {}, 'Roblox icon');
    return (r.data && r.data[0] && r.data[0].imageUrl) || '';
  } catch (e) {
    console.error(e.message);
    return '';
  }
}

async function scriptText(url) {
  try {
    const r = await fetch(url);
    return r.ok ? await r.text() : '';
  } catch {
    return '';
  }
}

// A short loader wrapper (like scripts/calamity_loader.lua) only fetches the real script: follow it.
async function featureSource(game) {
  let src = await scriptText(game.features_src || game.script);
  if (!game.features_src && src.length < 8000) {
    for (const m of src.matchAll(/["'](https:\/\/raw\.githubusercontent\.com\/[^"']+)["']/g)) {
      if (m[1].endsWith('/') || /loader/i.test(m[1]) || m[1] === game.script) continue;
      const real = await scriptText(m[1]);
      if (real) { src = real; break; }
    }
  }
  return src;
}

async function announce(game) {
  const [src, icon] = await Promise.all([featureSource(game), gameIcon(game.place_id)]);
  const embed = buildEmbed(game, parseFeatures(src, game), icon);
  const body = {
    content: '<@&' + UPDATE_PING_ROLE + '>',
    embeds: [embed],
    allowed_mentions: { roles: [UPDATE_PING_ROLE] },
  };
  if (env.DRY_RUN) return console.log(JSON.stringify(body, null, 2));
  await call('https://discord.com/api/v10/channels/' + UPDATES_CHANNEL + '/messages', {
    method: 'POST',
    headers: { Authorization: 'Bot ' + env.DISCORD_BOT_TOKEN, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }, 'Post release for ' + game.name);
  console.log('Posted release: ' + game.name + ' (' + embed.fields.length + ' field(s))');
}

async function main() {
  if (!env.DISCORD_BOT_TOKEN && !env.DRY_RUN) { console.error('Secret DISCORD_BOT_TOKEN is not set'); process.exit(1); }
  const now = listGames(JSON.parse(readFileSync('games.json', 'utf8')));
  let targets = [];
  const wanted = String(env.GAME_NAME || '').trim().toLowerCase();
  if (wanted) {
    targets = now.filter((g) => g.name.toLowerCase() === wanted);
    if (!targets.length) { console.error('No game named "' + env.GAME_NAME + '" in games.json'); process.exit(1); }
  } else {
    const before = env.BEFORE_SHA || '';
    if (!before || /^0+$/.test(before)) return console.log('No previous commit to compare with, nothing to announce');
    const old = new Set((await gamesAt(before)).map((g) => String(g.place_id)));
    targets = now.filter((g) => !old.has(String(g.place_id)) && g.status !== 'soon');
  }
  if (!targets.length) return console.log('No new games');
  let failed = 0;
  for (const g of targets) {
    try { await announce(g); } catch (e) { console.error(e.message); failed++; }
  }
  if (failed) process.exit(1);
}

if (process.argv[1] && process.argv[1].endsWith('announce-releases.mjs')) main();
