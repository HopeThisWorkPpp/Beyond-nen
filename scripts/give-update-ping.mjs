// Zentynal Hub - give every member of the Zentynal server the "Update Ping" role.
// Runs from .github/workflows/give-update-ping.yml every 30 minutes (catches new joiners) and by hand.
// Members who already have the role and bots are skipped.
//
// Needs:
//   DISCORD_BOT_TOKEN secret (same bot as post-updates.yml)
//   The bot needs "Manage Roles", and its own role must sit ABOVE "Update Ping" in Server Settings > Roles.
//   "Server Members Intent" must be on for the bot (Discord Developer Portal > Bot > Privileged Gateway Intents).

const GUILD = '1516295259733364746';
const ROLE = '1579196889994367076'; // Update Ping
const env = process.env;
const API = 'https://discord.com/api/v10';
const headers = () => ({ Authorization: 'Bot ' + env.DISCORD_BOT_TOKEN, 'Content-Type': 'application/json', 'X-Audit-Log-Reason': 'Auto-give Update Ping' });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function call(method, path, label) {
  for (let attempt = 0; attempt < 6; attempt++) {
    const r = await fetch(API + path, { method, headers: headers() });
    if (r.status === 429) {
      const b = await r.json().catch(() => ({}));
      await sleep(Math.ceil((b.retry_after || 1) * 1000) + 250);
      continue;
    }
    const text = await r.text();
    if (!r.ok) throw new Error(label + ' failed: ' + r.status + ' ' + text.slice(0, 300));
    if (r.headers.get('x-ratelimit-remaining') === '0') await sleep(Math.ceil(Number(r.headers.get('x-ratelimit-reset-after') || 1) * 1000));
    return text ? JSON.parse(text) : null;
  }
  throw new Error(label + ' failed: rate limited too many times');
}

async function main() {
  if (!env.DISCORD_BOT_TOKEN) { console.error('Secret DISCORD_BOT_TOKEN is not set'); process.exit(1); }
  let after = '0';
  let total = 0, given = 0, had = 0, bots = 0, failed = 0;
  for (;;) {
    const page = await call('GET', '/guilds/' + GUILD + '/members?limit=1000&after=' + after, 'List members');
    if (!page.length) break;
    for (const m of page) {
      total++;
      if (m.user && m.user.bot) { bots++; continue; }
      if ((m.roles || []).includes(ROLE)) { had++; continue; }
      try {
        await call('PUT', '/guilds/' + GUILD + '/members/' + m.user.id + '/roles/' + ROLE, 'Give role to ' + m.user.id);
        given++;
      } catch (e) {
        failed++;
        console.error(e.message);
        if (/ 403 /.test(e.message)) { console.error('Missing permission: check Manage Roles and that the bot role is above Update Ping.'); process.exit(1); }
      }
    }
    after = page[page.length - 1].user.id;
    if (page.length < 1000) break;
  }
  console.log('Members: ' + total + ' | given now: ' + given + ' | already had: ' + had + ' | bots skipped: ' + bots + ' | failed: ' + failed);
  if (failed) process.exit(1);
}

main().catch((e) => {
  console.error(e.message);
  if (/List members failed: 403/.test(e.message)) console.error('Turn on "Server Members Intent" for the bot in the Discord Developer Portal.');
  process.exit(1);
});
