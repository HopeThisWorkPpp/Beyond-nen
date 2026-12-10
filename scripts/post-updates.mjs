// Zentynal Hub - post script updates to the Discord #updates channel.
// Runs from .github/workflows/post-updates.yml every 15 minutes, on pushes to main, and by hand.
// Watches new commits in both script repos and posts one "Latest Update" embed per game.
// The last posted commit per repo is kept in Supabase table zent_update_state, so nothing posts twice.
//
// Repo secrets needed (Settings > Secrets and variables > Actions):
//   DISCORD_BOT_TOKEN     - bot token of the Zentynal Hub bot (needs Send Messages in #updates)
//   SUPABASE_SERVICE_KEY  - Supabase service_role key
// GITHUB_TOKEN is provided by Actions and only raises the GitHub API rate limit.

import { readFileSync } from 'node:fs';

const SUPABASE_URL = 'https://phmyoevpgzcgbwuvvtok.supabase.co';
const UPDATES_CHANNEL = '1530408850426040452';
const FALLBACK_LINKS = '**Community Links**\n<#1556058676970786967>\n';
const FALLBACK_COLOR = 0x7c5cff;

const HUB_FILES = { 'loader.lua': 'Loader', 'ZentynalHub.lua': 'Hub', 'ZentynalLib.lua': 'UI Library', 'BeyondNenHub.lua': 'Loader' };

const REPOS = [
  {
    repo: 'HopeThisWorkPpp/Beyond-nen',
    // Hub files only. Game scripts are posted from the zen repo, which the loader serves.
    pick: (f) => (HUB_FILES[f] ? f : null),
  },
  {
    repo: 'zen56399-oss/Beyondnen',
    pick: (f) => (!f.includes('/') && !f.startsWith('.') && !/test|readme/i.test(f) ? f : null),
  },
];

const env = process.env;

function gameNames() {
  // Script file name -> game name, from games.json script URLs
  const map = {};
  try {
    const data = JSON.parse(readFileSync('games.json', 'utf8'));
    for (const g of data.games || []) {
      if (!g || !g.name || !g.script) continue;
      map[String(g.script).split('/').pop().replace(/\.lua$/, '').toLowerCase()] = g.name;
    }
  } catch (e) {
    console.error('games.json: ' + e.message);
  }
  return map;
}

export function labelFor(file, names) {
  if (HUB_FILES[file]) return { title: HUB_FILES[file], footer: HUB_FILES[file] };
  const base = file.split('/').pop().replace(/\.lua$/, '');
  return { title: names[base.toLowerCase()] || base, footer: base };
}

async function call(url, init, label) {
  const r = await fetch(url, init);
  const text = await r.text();
  if (!r.ok) throw new Error(label + ' failed: ' + r.status + ' ' + text.slice(0, 300));
  return text ? JSON.parse(text) : null;
}

const gh = (path) =>
  call('https://api.github.com/' + path, {
    headers: Object.assign(
      { Accept: 'application/vnd.github+json', 'User-Agent': 'zentynal-updates' },
      env.GITHUB_TOKEN ? { Authorization: 'Bearer ' + env.GITHUB_TOKEN } : {}
    ),
  }, 'GitHub ' + path);

const sbHeaders = () => ({
  apikey: env.SUPABASE_SERVICE_KEY,
  Authorization: 'Bearer ' + env.SUPABASE_SERVICE_KEY,
  'Content-Type': 'application/json',
});

async function getState(repo) {
  const rows = await call(SUPABASE_URL + '/rest/v1/zent_update_state?repo=eq.' + encodeURIComponent(repo) + '&select=*', { headers: sbHeaders() }, 'Read state');
  return rows[0] || { repo, last_sha: null, last_date: new Date().toISOString() };
}

async function saveState(repo, sha, date) {
  await call(SUPABASE_URL + '/rest/v1/zent_update_state?on_conflict=repo', {
    method: 'POST',
    headers: Object.assign(sbHeaders(), { Prefer: 'resolution=merge-duplicates,return=minimal' }),
    body: JSON.stringify({ repo, last_sha: sha, last_date: date, updated_at: new Date().toISOString() }),
  }, 'Save state');
}

const discordHeaders = () => ({ Authorization: 'Bot ' + env.DISCORD_BOT_TOKEN, 'Content-Type': 'application/json' });

async function embedStyle() {
  // Reuse the Community Links block and colour from the last update post, so new posts match.
  try {
    const msgs = await call('https://discord.com/api/v10/channels/' + UPDATES_CHANNEL + '/messages?limit=50', { headers: discordHeaders() }, 'Read #updates');
    for (const m of msgs) {
      for (const e of m.embeds || []) {
        const d = e.description || '';
        const i = d.indexOf('Changes');
        if (d.includes('Community Links') && i > 0) {
          return { links: d.slice(0, i).replace(/\*\*$/, ''), color: e.color || FALLBACK_COLOR };
        }
      }
    }
  } catch (e) {
    console.error(e.message);
  }
  return { links: FALLBACK_LINKS, color: FALLBACK_COLOR };
}

export function buildEmbed(label, lines, style) {
  const changes = [...new Set(lines)].map((l) => '+ ' + l.replace(/`/g, "'")).join('\n').slice(0, 3500);
  return {
    title: 'Latest Update  -  ' + label.title,
    description: style.links + 'Changes:\n```diff\n' + changes + '\n```',
    color: style.color,
    footer: { text: 'Beyond Nen Hub | ' + label.footer },
    timestamp: new Date().toISOString(),
  };
}

async function newCommits(repo, state) {
  const list = await gh('repos/' + repo + '/commits?per_page=50&since=' + encodeURIComponent(state.last_date));
  return list.filter((c) => c.sha !== state.last_sha).reverse(); // oldest first
}

async function runRepo(cfg, names, style) {
  const state = await getState(cfg.repo);
  const commits = await newCommits(cfg.repo, state);
  if (!commits.length) return console.log(cfg.repo + ': no new commits');
  const groups = new Map();
  for (const c of commits) {
    const full = await gh('repos/' + cfg.repo + '/commits/' + c.sha);
    const msg = String(full.commit.message || '').split('\n')[0].trim();
    for (const f of full.files || []) {
      if (f.status === 'removed') continue;
      const file = cfg.pick(f.filename);
      if (!file) continue;
      const label = labelFor(file, names);
      const key = label.footer;
      if (!groups.has(key)) groups.set(key, { label, lines: [] });
      groups.get(key).lines.push(msg || 'Update ' + label.title);
    }
  }
  for (const { label, lines } of groups.values()) {
    await call('https://discord.com/api/v10/channels/' + UPDATES_CHANNEL + '/messages', {
      method: 'POST',
      headers: discordHeaders(),
      body: JSON.stringify({ embeds: [buildEmbed(label, lines, style)], allowed_mentions: { parse: [] } }),
    }, 'Post update for ' + label.title);
    console.log(cfg.repo + ': posted ' + label.title + ' (' + lines.length + ' change(s))');
  }
  const last = commits[commits.length - 1];
  await saveState(cfg.repo, last.sha, last.commit.committer.date);
  if (!groups.size) console.log(cfg.repo + ': ' + commits.length + ' commit(s), none touched a script');
}

async function main() {
  for (const s of ['DISCORD_BOT_TOKEN', 'SUPABASE_SERVICE_KEY']) {
    if (!env[s]) { console.error('Secret ' + s + ' is not set'); process.exit(1); }
  }
  const names = gameNames();
  const style = await embedStyle();
  let failed = 0;
  for (const cfg of REPOS) {
    try { await runRepo(cfg, names, style); } catch (e) { console.error(cfg.repo + ': ' + e.message); failed++; }
  }
  if (failed) process.exit(1);
}

if (process.argv[1] && process.argv[1].endsWith('post-updates.mjs')) main();
