# Zentynal Hub (Beyond-nen)

Roblox script hub with a free (ad-gated key) tier and a paid Premium tier sold through Discord.

> HANDOFF DOC: written so a new AI/engineer can continue the work. Read "Status" and "Next steps" first.

## Repo files
- `ZentynalHub.lua`: the hub UI. Games tab shows a PREMIUM pill for games with `"premium": true`. Free-key users see a "Premium only" button that shows a "Premium required" notice pointing to the buy-premium channel.
- `loader.lua`: entry point. Calls `premium-key-check` first. A valid premium key skips the free key server and loads the game script straight from this repo. A free key on a premium game is blocked with a notice (via `Hub.Unsupported`).
- `games.json`: list of games and their script paths. Fields include `premium` (bool). Currently both games are `premium: false`.
- `games/BeyondNen.lua`, `games/SnipeForAnimals.lua`: game scripts.

## Premium system (Supabase, project id `phmyoevpgzcgbwuvvtok`, us-east-1)
Everything premium runs on Supabase Edge Functions (free, always on). All have `verify_jwt=false`.

| Function | URL | Purpose |
|---|---|---|
| `discord-interactions` | `https://phmyoevpgzcgbwuvvtok.supabase.co/functions/v1/discord-interactions` | Discord Interactions Endpoint. Verifies ed25519 signature, handles buttons `buy_1week` ($2), `buy_1month` ($5), `buy_lifetime` ($15), `redeem_key` (opens modal `key_input`). Creates NOWPayments invoices (sends `ipn_callback_url` = nowpayments-ipn with every invoice). On redeem it marks the key redeemed and gives the Premium role. |
| `nowpayments-ipn` | `.../functions/v1/nowpayments-ipn` | NOWPayments payment confirmation. Generates the key after payment and DMs it to the buyer. |
| `premium-key-check` | `.../functions/v1/premium-key-check` | GET/POST with `key` and `hwid`. Returns `{valid, tier, plan, expires_at}`. Locks a key to the first HWID that uses it. Errors: `invalid_key`, `expired`, `hwid_mismatch`, `missing_params`. |
| `premium-expiry-cleanup` | `.../functions/v1/premium-expiry-cleanup` | Removes the Premium role from users whose 1-week/1-month keys expired (keeps it if they have another active key). Runs every 15 min via pg_cron + pg_net (job `zent-premium-expiry-cleanup`). Sets `role_removed_at`. |

### Secrets (Supabase > Edge Functions > Secrets)
`DISCORD_PUBLIC_KEY`, `DISCORD_BOT_TOKEN`, `NOWPAYMENTS_API_KEY`, `NOWPAYMENTS_IPN_SECRET`. Optional overrides: `DISCORD_GUILD_ID` (default 1516295259733364746), `PREMIUM_ROLE_ID` (default 1577883730121465946). Never commit secrets.

### Database
`public.zent_premium_keys`: `key` (unique), `plan` (1week/1month/lifetime), `status` (unused/redeemed/revoked), `duration_days`, `order_id` (unique), `buyer_discord_id`, `redeemed_by`, `redeemed_at`, `expires_at`, `hwid`, `created_at`, `role_removed_at`.
To revoke a key: set `status='revoked'`.

### Discord
Guild `1516295259733364746`. Buy buttons live in the buy-premium channel (`1577879802797359176`), message `1577898855176077434`. Redeem button lives in redeem-key (`1577879872318087268`), message `1577898855247253639`. Bot user: "Zentynal Hub". Interactions Endpoint URL is set in the Discord Developer Portal to the `discord-interactions` URL above.

## Free key system (legacy, NOT migrated)
The free (LootLabs) key flow uses separate tables `zentkey_keys`, `zentkey_sessions`, `zentkey_games` in the same Supabase project (RLS on; do not change them casually). An earlier version of this README described an n8n-based key server at `zentynal.app.n8n.cloud`. RISK: if that server lives on an n8n Cloud trial, it stops when the trial ends. Verify where the free key server actually runs and migrate it to Edge Functions if needed. I did not verify this.

## Superseded
n8n workflow "Zentynal - Discord Interactions" (id `tUrz7BKoqlVLZJpZ`, unpublished draft) was the first attempt at the Discord bot. The Edge Functions replaced it. It does nothing and can be archived. The one-off workflow "Zentynal - Post Premium Buttons (one-off)" (id `TTU1VQ4B9STBuuyR`) already ran once to post the buttons; it can be deleted. To repost buttons, rerun it or send a message with components that have custom ids above.

## Status (as of 2026-12-03)
- Verified by the owner: Interactions Endpoint saved in Discord, real $ test on 1-week plan, key DM received, redeemed, Premium role granted.
- Not tested in Roblox: updated `loader.lua` and `ZentynalHub.lua` (PREMIUM pill / premium-only button).
- `premium-expiry-cleanup` deployed and returns ok with 0 expired keys. It has not yet processed a real expiry.

## Next steps
1. Premium game lock is client-side only. Anyone can load scripts in the public `games/` folder directly. For a real lock, move premium game scripts to private Supabase Storage and serve them from an Edge Function only after `premium-key-check` succeeds. Do this when the owner names the first premium game, then set `"premium": true` in `games.json`.
2. Test the loader and hub in Roblox.
3. Check where the free key server runs (see above).
4. Owner to delete the old embeds in buy-premium and redeem-key by hand.

## Rules for the next AI
- Do not ask the owner to paste secrets in chat. Secrets go in Supabase secrets or n8n credentials.
- Do not change `zentkey_*` tables without asking.
- Premium is per whole game. A premium key bypasses the free key system and unlocks all premium games.
