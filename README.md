# Zentynal Hub

Mobile + PC script hub with a key system.

## Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua"))()
```

## Files

- `loader.lua` - key screen. Sends key + device id + `game.PlaceId` to the key server, then runs the script the server returns.
- `ZentynalLib.lua` - UI library v2 (sidebar groups, breadcrumb, two-column cards, search, profile box with Free/Premium, key screen).
- `games/BeyondNen.lua` - Beyond Nen features. Served by the key server only after a valid key.
- `BeyondNenHub.lua` - old entry point, now just runs `loader.lua`.

## Key flow

1. Player taps **Get Key** on the key screen. A link with their device id is copied.
2. The link page asks them to join the Discord, then sends them through the LootLabs ad link.
3. LootLabs calls the n8n postback when the ad is done. n8n creates a 24h free key bound to that device.
4. LootLabs sends the player to the claim page, which shows the key.
5. Player pastes the key. The loader saves it in `Zentynal/key.txt` so they don't paste it again until it expires.

Premium keys (tier `premium` in the `zentynal_keys` table) skip the ad and don't expire.

## Backend (n8n)

Workflow **Zentynal Key System**, base `https://zentynal.app.n8n.cloud/webhook/zentynal`:

- `GET /getkey?hwid=` - steps page (Discord + ad link)
- `GET /claim` - shows the key after the ad
- `GET /check?key=&hwid=&place_id=` - returns `{ ok, tier, expires_at, game, script }` or `{ ok:false, reason }`
- LootLabs postback - private URL, set only in the LootLabs Advanced tab

Data tables: `zentynal_sessions`, `zentynal_keys`, `zentynal_games`.

## Add a game

1. Add `games/<Game>.lua` (build the UI with `ZentynalLib.lua`).
2. Add a row to `zentynal_games`: `place_id`, `game_name`, `script_url` (raw GitHub URL of the file), `enabled = true`.
