import sys

def edit(p, pairs):
    s = open(p, encoding="utf-8", newline="").read()
    for old, new in pairs:
        if (new and new in s) or (not new and old not in s):
            print(p, "already patched:", old[:40].strip())
            continue
        n = s.count(old)
        assert n == 1, "%s: anchor found %d times: %r" % (p, n, old[:60])
        s = s.replace(old, new, 1)
    open(p, "w", encoding="utf-8", newline="").write(s)
    print("patched", p)

# Lib: no GetKeyUrl -> hide Get Key, Discord button takes the full row
edit("ZentynalLib.lua", [(
    '\tlabel(dcBtn, { Text = "Join Discord", Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "white" })\n',
    '\tlabel(dcBtn, { Text = "Join Discord", Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "white" })\n'
    '\t-- no GetKeyUrl: keys come from the Discord, so hide Get Key and widen the Discord button\n'
    '\tif o.GetKeyUrl == nil then\n'
    '\t\tgetBtn.Visible = false\n'
    '\t\tdcBtn.Size = UDim2.fromScale(1, 1)\n'
    '\tend\n',
)])

# Loader: drop the Get Key link, point users to the Discord for keys
edit("loader.lua", [
    (
        '\tGetKeyUrl = getKeyUrl,\n',
        '\tNote = "1. Join the Discord\\n2. Get your key in the Discord\\n3. Paste your key below",\n',
    ),
    (
        '-- Get Key link: asks the key server for a one-time ticket the first time the\n'
        '-- user taps Get Key. The link only contains that ticket, never the device id.\n'
        'local keyTicket\n'
        'local function getKeyUrl()\n'
        '\tif not HWID then return nil end\n'
        '\tif not keyTicket then\n'
        '\t\tlocal data = decode((httpPostJson(API .. "/start", { hwid = HWID })))\n'
        '\t\tif data and data.ok and type(data.ticket) == "string" and data.ticket:match("^[a-z0-9]+$") then\n'
        '\t\t\tkeyTicket = data.ticket\n'
        '\t\tend\n'
        '\tend\n'
        '\tif not keyTicket then return nil end\n'
        '\treturn GETKEY .. "?t=" .. keyTicket\n'
        'end\n\n',
        '',
    ),
    ('ZT_PROTECTED[getKeyUrl] = true\n', ''),
    ('local GETKEY   = "https://key.robloxscriptvault.org/getkey"\n', ''),
    (
        '-- Free keys: the device id is sent only in POST bodies. The Get Key link holds a\n'
        '-- one-time ticket from POST /start, never the device id.\n',
        '-- Free keys: users get them in the Discord. The device id is sent only in POST bodies.\n',
    ),
])

edit("README.md", [(
    'Run it, press **Get Key** in the key screen, finish the steps in your browser, then paste the key.\n\n'
    '## Get a free key\n\n'
    'Key site: https://key.robloxscriptvault.org\n',
    'Run it, tap **Join Discord** in the key screen to copy the invite, get your key in the Discord, then paste it.\n\n'
    '## Get a free key\n\n'
    'Join the Discord: https://discord.gg/8nsm67njG\n',
)])
