# Zentynal Hub (Beyond-nen)

Roblox script hub with a free (ad-gated key) tier and a paid Premium tier sold through Discord.

> HANDOFF DOC: written so a new AI/engineer can continue the work. Read "Status" and "Next steps" first.

## Repo files
- `loader.lua`: entry point. Calls `premium-key-check` first. A valid premium key skips the free key server and loads the game script straight from this repo. A free key on a premium game is blocked with a notice (via `Hub.Unsupported`).
- `ZentynalHub.lua` (v3.2.0): the hub shell. Loads `ZentynalLib.lua`, applies the navy + cyan "Zentynal" theme, and builds the Games tab (see "UI" below).
- `ZentynalLib.lua` (v3.0.0): the UI library (window, tabs, sections, controls, notifications, dialogs, key screen). Every game script uses it, so a visual change here changes every game.
- `games.json`: list of games. Fields: `name`, `place_id`, `status` (`online` / `coming soon`), `description`, `premium` (bool), script path.
  - Current entries: Beyond Nen, Snipe for Animals, Practical Basketball (`premium: true`, `coming soon`, no script yet), More games soon.
- `games/BeyondNen.lua`, `games/SnipeForAnimals.lua`: game scripts.
- `BeyondNenHub.lua`: old entry point. It only forwards to `loader.lua`.

## UI
### Library v3 look (`ZentynalLib.lua`)
- Theme has a second accent colour, `accent2`. Brand mark, section icons, primary buttons, slider fills, switch fills, the selected tab and the stat-tile strips use an `accent` to `accent2` gradient.
- `Library.SetTheme(patch)` repaints gradients live. If a patch sets `accent` without `accent2`, the library derives `accent2` by shifting the hue. Old custom presets keep working.
- Presets: Midnight, Mint, Crimson, Ocean, Sunset, Aurora, Gold, Mono. The hub adds Zentynal (cyan, with `accent2` derived as a blue). The Settings theme dropdown defaults to Zentynal when it exists.
- Window: soft drop shadow, gradient glow line on the top edge, shaded sidebar, tinted top bar, gradient ring on the avatar and on the mobile float button.
- Sidebar tabs: the selected tab gets a gradient wash, a gradient bar and bold text.
- Section cards: rounder corners, vertical shading, gradient icon tile, accent hairline under the header, stroke highlight on hover.
- Toggles are now pill switches with a sliding knob. The API (`Toggle{...}`, `:Set`, `:Get`, flags) is unchanged.
- Sliders: thicker gradient track, white knob with an accent ring, value shown in the accent colour.
- Dropdowns, text boxes, keybinds: shading and hover/focus strokes. A keybind shows "press a key" while it listens.
- Notifications: tinted border by type (info/success/warn/error) and a gradient progress bar.
- Dialogs and key screen: gradient primary buttons and a gradient border. The key screen border rotates slowly.
- The shadow uses image asset `rbxassetid://6014261993` (a common 9-slice shadow). If the asset fails to load, the window just has no shadow.

### Games tab (`ZentynalHub.lua`)
- All / Free / Premium filter chips. They only show when at least one game is premium.
- Premium cards use gold styling and a PREMIUM badge (PREMIUM · LOCKED for free-key users).
- The detail panel shows the game description and its position in the list.
- Get Premium button copies the Discord invite. An empty filter shows a message.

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
The free (LootLabs) key flow uses separate tables `zentkey_keys`, `zentkey_sessions`, `zentkey_games` in the same Supabase project (RLS on; do not change them casually). An earlier version of this README described an n8n-based key server at `zentynal.app.n8n.cloud`. RISK: if that server lives on an n8n Cloud trial, it stops when the trial ends. Verify where the free key server actually runs and migrate it to Edge Functions if needed. This has not been verified.

## Superseded
n8n workflow "Zentynal - Discord Interactions" (id `tUrz7BKoqlVLZJpZ`, unpublished draft) was the first attempt at the Discord bot. The Edge Functions replaced it. It does nothing and can be archived. The one-off workflow "Zentynal - Post Premium Buttons (one-off)" (id `TTU1VQ4B9STBuuyR`) already ran once to post the buttons; it can be deleted. To repost buttons, rerun it or send a message with components that have custom ids above.

## Status (as of 2026-12-04)
- Premium payments verified by the owner: Interactions Endpoint saved in Discord, real $ test on 1-week plan, key DM received, redeemed, Premium role granted.
- UI overhaul (library v3.0.0, hub v3.2.0) and the Games tab rework are on branch `games-ui-v3.2`, PR #1. They go live for everyone when PR #1 is merged, because the hub and every game load `ZentynalLib.lua` from `main`.
- All Lua files pass a syntax check. None of the UI work has been run in Roblox yet.
- `premium-expiry-cleanup` is deployed and returns ok with 0 expired keys. It has not yet processed a real expiry.
- Practical Basketball is listed as premium / coming soon. It has no script.

## Next steps
1. Test the hub, the key screen and one game script in Roblox (PC and mobile), then merge PR #1.
2. Premium game lock is client-side only. Anyone can load scripts in the public `games/` folder directly. For a real lock, move premium game scripts to private Supabase Storage and serve them from an Edge Function only after `premium-key-check` succeeds.
3. Check where the free key server runs (see above).
4. Owner to delete the old embeds in buy-premium and redeem-key by hand.

## Rules for the next AI
- Do not ask the owner to paste secrets in chat. Secrets go in Supabase secrets or n8n credentials.
- Do not change `zentkey_*` tables without asking.
- Premium is per whole game. A premium key bypasses the free key system and unlocks all premium games.
- `ZentynalLib.lua` is shared by every game script. Keep its public API backward compatible.
