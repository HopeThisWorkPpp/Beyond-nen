// Zentynal Hub - announce newly added games in the Discord #updates channel.
// Runs from .github/workflows/announce-releases.yml when games.json changes on main, or by hand.
// Compares games.json before and after the push. For each new game it reads the game's script,
// lists the features per tab, and posts one "[RELEASE] <Game> - RELEASED" embed with an Update Ping.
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
const FENCE = '```';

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
export function parseFeatures(src) {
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

// One embed field per tab (split when longer than Discord's 1024 characters per field)
export function buildEmbed(game, tabs, icon) {
  const fields = [];
  let budget = 5200;
  const push = (name, lines) => {
    if (!lines.length || fields.length >= 24) return;
    const value = FENCE + 'diff\n' + lines.join('\n') + '\n' + FENCE;
    if (value.length > budget) return;
    budget -= value.length + name.length;
    fields.push({ name, value, inline: false });
  };
  const size = (arr) => arr.join('\n').length + 20;
  for (const t of tabs) {
    let lines = [];
    let first = true;
    const flush = () => { push(first ? t.tab : '\u200b', lines); first = false; lines = []; };
    for (const g of t.groups) {
      const block = [...(g.name ? [g.name + ':'] : []), ...g.items.map((f) => '+ ' + f.replace(/`/g, "'"))];
      if (lines.length && size([...lines, ...block]) > 1000) flush();
      for (const line of block) {
        if (lines.length && size([...lines, line]) > 1000) flush();
        lines.push(line);
      }
    }
    flush();
  }
  const embed = {
    title: '[RELEASE] ' + game.name + ' \u2014 RELEASED',
    url: 'https://www.roblox.com/games/' + game.place_id,
    description: (game.description ? game.description + '\n' : '') + (game.premium ? '\uD83D\uDC8E Premium' : '\u2705 Free & keyless'),
    color: COLOR,
    fields,
    footer: { text: '[RELEASE] ' + game.name + (game.version ? ' \u2022 v' + game.version : '') },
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

async function announce(game) {
  const [src, icon] = await Promise.all([scriptText(game.script), gameIcon(game.place_id)]);
  const embed = buildEmbed(game, parseFeatures(src), icon);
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
