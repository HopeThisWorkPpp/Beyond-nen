-- RoChess!  Chess Assist v1.0.5  (Zentynal Hub)
local PlaceIds = { [130878180532794] = true }

local genv = (type(getgenv) == "function" and getgenv()) or _G

if type(genv.__RCHubStop) == "function" then
	pcall(genv.__RCHubStop)
	genv.__RCHubStop = nil
end

if not PlaceIds[game.PlaceId] then
	warn(("[Zentynal] Wrong game. This hub only runs in RoChess! (current PlaceId: %d)."):format(game.PlaceId))
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local Hub = genv.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()

-- ═══════════════════════════════════════════════════════════════════════
-- Game modules
-- ═══════════════════════════════════════════════════════════════════════
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
	or (fluxus and fluxus.request)
local getgcFn = getgc

local function safeRequire(m)
	if not m then return nil end
	local ok, v = pcall(require, m)
	return ok and v or nil
end

local ChessFolder = ReplicatedStorage:WaitForChild("Chess", 10)
local ClientFolder = ReplicatedStorage:WaitForChild("ChessClient", 10)
local Engine = ChessFolder and safeRequire(ChessFolder:WaitForChild("Engine", 10))
local Session = ClientFolder and safeRequire(ClientFolder:WaitForChild("Session", 10))
local BoardView = ClientFolder and safeRequire(ClientFolder:WaitForChild("BoardView", 10))
local supported = (Engine and Session and BoardView and getgcFn) and true or false

local unsupportedText = not getgcFn and "Executor not supported (needs getgc)"
	or (not Engine or not Session or not BoardView) and "Game modules not found (game updated?)" or nil

local state = {
	hint = true,
	auto = false,
	humanize = false,
	depth = 15,
	delay = 1,
	running = true,
	lastFen = nil,
	lastTime = 0,
	best = nil,
	thinking = false,
}

-- ═══════════════════════════════════════════════════════════════════════
-- Session helpers
-- ═══════════════════════════════════════════════════════════════════════
local function isMyTurn(s)
	local ok, r = pcall(function() return s:isMyTurn() end)
	if ok and r ~= nil then return r end
	return s.engine.side == s.myColor
end

local function getFen(s)
	local ok, r = pcall(function() return s.engine:getFen() end)
	return ok and r or nil
end

local session, board

local function scan()
	local bestScore = -1
	local foundBoard, foundSession
	for _, v in ipairs(getgcFn(true)) do
		if type(v) == "table" then
			local mt = getmetatable(v)
			if mt == Session then
				if rawget(v, "engine") and rawget(v, "ucis") and v.myColor then
					local score = (v.over and 0 or 4) + (#v.ucis > 0 and 1 or 0)
					if score > bestScore then
						foundSession = v
						bestScore = score
					end
				end
			elseif mt == BoardView and rawget(v, "position") and rawget(v, "arrows") then
				foundBoard = v
			end
		end
	end
	session = foundSession
	board = foundBoard or board
end

local lastScan = 0
local function getSession()
	local now = os.clock()
	local interval = (session and not session.over) and 5 or 2
	if now - lastScan > interval then
		lastScan = now
		local ok, err = pcall(scan)
		if not ok then warn("[Zentynal] scan: " .. tostring(err)) end
	end
	return session, board
end

local function myClock(s)
	local ok, r = pcall(function() return s:clockFor(s.myColor) end)
	return ok and tonumber(r) or nil
end

local promo = { n = 2, b = 3, r = 4, q = 5 }
local castleFix = { e1h1 = "e1g1", e1a1 = "e1c1", e8h8 = "e8g8", e8a8 = "e8c8" }

local function sqIndex(sq) return Engine.algToIndex64(sq) end

local function validUci(fen, uci)
	if type(uci) ~= "string" then return nil end
	local function legal(u)
		local ok, r = pcall(function() return Engine.new(fen):moveFromUci(u) end)
		return ok and r ~= nil
	end
	if legal(uci) then return uci end
	if castleFix[uci] and legal(castleFix[uci]) then return castleFix[uci] end
	return nil
end

local function toSan(fen, uci)
	local ok, r = pcall(function()
		local e = Engine.new(fen)
		return e:moveToSan(e:moveFromUci(uci))
	end)
	return ok and r or uci
end

-- ═══════════════════════════════════════════════════════════════════════
-- Engines: Lichess cloud -> Stockfish online -> local search
-- ═══════════════════════════════════════════════════════════════════════
local function httpJson(url, timeout)
	if not httpRequest then return nil end
	local done, result = false, nil
	task.spawn(function()
		local ok, res = pcall(httpRequest, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
			local ok2, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
			if ok2 then result = data end
		end
		done = true
	end)
	local t0 = os.clock()
	while not done and os.clock() - t0 < timeout do task.wait(0.05) end
	return result
end

local function lichess(fen)
	local data = httpJson("https://lichess.org/api/cloud-eval?multiPv=1&fen=" .. HttpService:UrlEncode(fen), 4)
	local pv = type(data) == "table" and type(data.pvs) == "table" and data.pvs[1]
	if type(pv) ~= "table" or type(pv.moves) ~= "string" then return nil end
	local uci = validUci(fen, string.match(pv.moves, "^(%S+)"))
	if not uci then return nil end
	return { uci = uci, eval = tonumber(pv.cp) and tonumber(pv.cp) / 100, mate = tonumber(pv.mate), src = "Lichess cloud", depth = tonumber(data.depth) }
end

local function stockfish(fen)
	local data = httpJson("https://stockfish.online/api/s/v2.php?fen=" .. HttpService:UrlEncode(fen) .. "&depth=" .. state.depth, 10)
	if type(data) ~= "table" or not data.success or type(data.bestmove) ~= "string" then return nil end
	local uci = validUci(fen, string.match(data.bestmove, "bestmove (%S+)"))
	if not uci then return nil end
	return { uci = uci, eval = tonumber(data.evaluation), mate = tonumber(data.mate), src = "Stockfish", depth = state.depth }
end

local pieceValue = { 100, 320, 330, 500, 900, 0 }

local function evaluate(e)
	local total = 0
	local arr = e:boardArray()
	for i = 1, 64 do
		local p = arr[i]
		if p and p ~= 0 then
			local kind = math.abs(p)
			local rank = math.floor((i - 1) / 8)
			local file = (i - 1) % 8
			local bonus = 0
			if kind <= 3 then
				bonus = (3.5 - math.abs(file - 3.5)) * 4 + (3.5 - math.abs(rank - 3.5)) * 4
				if kind == 1 then bonus = bonus + (p > 0 and rank or 7 - rank) * 6 end
			end
			total = total + (p > 0 and 1 or -1) * ((pieceValue[kind] or 0) + bonus)
		end
	end
	return total * e.side
end

local function localSearch(fen)
	local e = Engine.new(fen)
	local nodes = 0
	local deadline = os.clock() + 2.5

	local function negamax(depth, alpha, beta)
		nodes = nodes + 1
		if nodes % 1500 == 0 then task.wait() end
		local moves = e:legalMoves()
		if #moves == 0 then return e:inCheck() and -100000 - depth or 0 end
		if depth == 0 then return evaluate(e) end
		for _, m in ipairs(moves) do
			e:makeMove(m)
			local score = -negamax(depth - 1, -beta, -alpha)
			e:undoMove()
			if score >= beta then return beta end
			if score > alpha then alpha = score end
			if os.clock() > deadline then break end
		end
		return alpha
	end

	local bestScore, bestUci
	for d = 1, 3 do
		local alpha = -math.huge
		local bestMove
		for _, m in ipairs(e:legalMoves()) do
			e:makeMove(m)
			local score = -negamax(d - 1, -math.huge, -alpha)
			e:undoMove()
			if score > alpha then bestMove = m alpha = score end
			if os.clock() > deadline then break end
		end
		if os.clock() > deadline and bestUci then
			break
		elseif bestMove then
			bestUci = e:moveToUci(bestMove)
			bestScore = alpha
		end
	end
	if not bestUci then return nil end
	return { uci = bestUci, eval = bestScore * e.side / 100, src = "Local", depth = 3 }
end

local function findBest(fen)
	local ok, r = pcall(lichess, fen)
	if ok and r then return r end
	ok, r = pcall(stockfish, fen)
	if ok and r then return r end
	ok, r = pcall(localSearch, fen)
	if ok and r then return r end
	return nil
end

-- Humanizer: sometimes swap in a different legal move
local streak, checkCount = 0, 0
local function humanMove(fen, bestUci)
	local ok, inCheck = pcall(function() return Engine.new(fen):inCheck() end)
	if ok and inCheck then
		checkCount = checkCount + 1
		if checkCount <= 5 then return nil end
	end
	checkCount = 0

	local swap
	if streak >= 3 then
		swap = false
		streak = -math.random(1, 2)
	elseif streak <= -2 then
		swap = true
		streak = math.random(1, 3)
	else
		swap = math.random() < 0.6
	end

	if not swap then
		streak = math.min(streak, 0) - 1
		return nil
	end
	streak = math.max(streak, 0) + 1

	local ok2, all = pcall(function()
		local e = Engine.new(fen)
		local list = {}
		for _, m in ipairs(e:legalMoves()) do table.insert(list, e:moveToUci(m)) end
		return list
	end)
	if not ok2 or not all or #all <= 1 then return nil end
	local others = {}
	for _, u in ipairs(all) do if u ~= bestUci then table.insert(others, u) end end
	if #others == 0 then return nil end
	return others[math.random(#others)]
end

local function clearArrow()
	if board then pcall(function() board:setArrow("ca_best", nil) end) end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Stop / cleanup
-- ═══════════════════════════════════════════════════════════════════════
local function stop()
	if not state.running then return end
	state.running = false
	state.auto = false
	clearArrow()
end
genv.__RCHubStop = stop

-- ═══════════════════════════════════════════════════════════════════════
-- Zentynal UI
-- ═══════════════════════════════════════════════════════════════════════
local Window = Hub.Create({ Game = "RoChess!" })

do
	local origDestroy = Window.Destroy
	if type(origDestroy) == "function" then
		Window.Destroy = function(self, ...)
			pcall(stop)
			return origDestroy(self, ...)
		end
	end
end

Window:AddGroup("RoChess!")
local tMain = Window:AddTab("Chess Assist", "Chess")

local sMove = tMain:Section("Best Move", "Left")
local lMove = sMove:Label("Best move: -")
local lEval = sMove:Label("Eval: -")
local lStatus = sMove:Label("Status: waiting for a game...")

local sOpt = tMain:Section("Assist", "Right")
local tAuto, tHuman

sOpt:Toggle({ Text = "Show Best Move", Description = "Draws an arrow on the board", Default = state.hint, Callback = function(v)
	state.hint = v
	state.lastFen = nil
	if not v then clearArrow() end
end })

tAuto = sOpt:Toggle({ Text = "Auto Play", Description = "Plays the best move for you", Default = state.auto, Callback = function(v)
	state.auto = v
	state.lastFen = nil
	if not v and state.humanize then
		state.humanize = false
		if tHuman then tHuman:Set(false, true) end
	end
end })

tHuman = sOpt:Toggle({ Text = "Humanizer", Description = "Mixes in weaker moves at random", Default = state.humanize, Callback = function(v)
	state.humanize = v
	state.lastFen = nil
	if v and not state.auto then
		state.auto = true
		if tAuto then tAuto:Set(true, true) end
	end
end })

local delayMap = { ["1s"] = 1, ["5s"] = 5, ["6-11s"] = "rand" }
sOpt:Segment({ Text = "Auto Play Delay", Options = { "1s", "5s", "6-11s" }, Default = "1s", Callback = function(v)
	state.delay = delayMap[v] or 1
end })

sOpt:Slider({ Text = "Stockfish Depth", Min = 8, Max = 18, Default = state.depth, Format = "%d", Increment = 1, Callback = function(v)
	state.depth = math.floor(v)
end })

local tSet = Hub.AddSettings(Window)
local sInfo = tSet:Section("RoChess!", "Right")
sInfo:Label("Chess Assist v1.0.5  |  Report bugs in the Discord.")
sInfo:Label("Engines: Lichess cloud, then Stockfish online, then local search.")

-- ═══════════════════════════════════════════════════════════════════════
-- Main loop
-- ═══════════════════════════════════════════════════════════════════════
local function showEval(best, myColor)
	if not best then lEval:Set("Eval: -") return end
	local mate, ev = tonumber(best.mate), tonumber(best.eval)
	local text, good
	if mate and mate ~= 0 then
		text = "M" .. math.abs(mate)
		good = (mate > 0) == (myColor ~= -1)
	elseif ev then
		text = (ev > 0 and "+" or "") .. string.format("%.1f", ev)
		good = (ev >= 0) == (myColor ~= -1)
	else
		text = "?"
	end
	local color = good == nil and "" or (good and " (good for you)" or " (bad for you)")
	lEval:Set("Eval: " .. text .. color)
end

local function reset(text)
	lStatus:Set("Status: " .. text)
	lMove:Set("Best move: -")
	showEval(nil)
	clearArrow()
	state.best = nil
	state.lastFen = nil
end

local function tick()
	local s, b = getSession()
	if not s then return reset("waiting for a game...") end
	if s.over then return reset("game over") end
	if not isMyTurn(s) then return reset("opponent's turn") end
	if not (state.hint or state.auto) then
		lStatus:Set("Status: paused, turn on a feature")
		return
	end
	if state.thinking then return end

	local fen = getFen(s)
	if not fen then return end
	if fen == state.lastFen then
		if state.auto and os.clock() - state.lastTime > 6 then
			state.lastFen = nil
		else
			return
		end
	end

	state.lastFen = fen
	state.lastTime = os.clock()
	state.thinking = true
	lStatus:Set("Status: thinking...")
	local best = findBest(fen)
	state.thinking = false
	if not state.running then return end

	if not best then
		lStatus:Set("Status: engine offline, retrying...")
		state.lastFen = nil
		task.wait(1.5)
		return
	end
	if getFen(s) ~= fen or s.over then return end

	best.san = toSan(fen, best.uci)
	state.best = best
	lMove:Set("Best move: " .. best.san)
	showEval(best, s.myColor)
	lStatus:Set("Status: " .. tostring(best.src) .. ", depth " .. tostring(best.depth or "?"))

	local from, to = sqIndex(best.uci:sub(1, 2)), sqIndex(best.uci:sub(3, 4))
	if not (from and to) then return end

	if state.hint and b then
		pcall(function() b:setArrow("ca_best", from, to, Color3.fromRGB(72, 200, 130), 0.15) end)
	end

	if state.auto and b then
		local wait = state.delay == "rand" and (6 + math.random() * 5) or (state.delay + math.random() * 0.3)
		local clock = myClock(s)
		if clock and clock > 0 and clock < wait * 1000 + 15000 then wait = 0.3 end
		task.wait(wait)

		if state.running and state.auto and getFen(s) == fen and isMyTurn(s) and not s.over then
			clearArrow()
			local uci, san = best.uci, best.san
			if state.humanize then
				local alt = humanMove(fen, best.uci)
				local fixed = alt and validUci(fen, alt)
				if fixed then uci, san = fixed, toSan(fen, fixed) end
			end
			local f, t = sqIndex(uci:sub(1, 2)), sqIndex(uci:sub(3, 4))
			local pr = promo[uci:sub(5, 5)] or 0
			if f and t then
				task.spawn(function() pcall(function() b:commit(f, t, pr, false) end) end)
				lStatus:Set("Status: played " .. san)
				state.lastTime = os.clock()
			end
		end
	end
end

if not supported then
	lStatus:Set("Status: " .. (unsupportedText or "not supported"))
	Window:Notify({ Title = "RoChess!", Content = unsupportedText or "Not supported", Duration = 6 })
	return
end

task.spawn(function()
	local lastWarn = 0
	while state.running do
		task.wait(0.25)
		local ok, err = pcall(tick)
		if not ok then
			state.thinking = false
			state.lastFen = nil
			if os.clock() - lastWarn > 5 then
				lastWarn = os.clock()
				warn("[Zentynal] " .. tostring(err))
			end
		end
	end
end)

Window:Notify({ Title = "RoChess!", Content = "Loaded. Best move shows on the board. Auto Play is in the Chess Assist tab.", Duration = 5 })
