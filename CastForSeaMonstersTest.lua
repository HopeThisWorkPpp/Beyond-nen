-- Zentynal | Cast For Sea Monsters v0.1.11
-- Progression controller. Uses the native cast/reel lifecycle.
local VERSION = '0.1.11'
local HUB_URL = 'https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua'
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local Run = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local UIS = game:GetService('UserInputService')
local player = Players.LocalPlayer
local gui = player:WaitForChild('PlayerGui', 20)
local env = type(getgenv) == 'function' and getgenv() or _G
if env.ZentCastForSea and type(env.ZentCastForSea.Unload) == 'function' then
    pcall(env.ZentCastForSea.Unload)
end
if game.PlaceId ~= 92217196997060 and not Run:IsStudio() then
    return
end
local function module(name)
    local obj = RS:WaitForChild(name, 15)
    if not obj then return nil end
    local ok, result = pcall(require, obj)
    return ok and result or nil
end
local Config, State = module('FishConfig'), module('FishState')
local Events = module('FishEvents')
local remotes = RS:WaitForChild('Remotes', 15)
if not (Config and State and remotes and gui) then
    return
end
local settings = {Enabled=false,Fishing=true,Training=true,Aquarium=true,Upgrades=true,
    Food=true,Index=true,FreeReward=true,Offline=true,Group=true,Events=true,
    Sell=true,ProtectMutations=true,Reserve=0,TrainingSeconds=35,Payback=180,
    CashReserve=5,CastThreshold=95,AutoBonus=true,Discovery=true,TweenSpeed=65,Secret=true,Lucky=true,Eggs=true}
local alive, generation = true, 0
local connections, pending, cooldowns = {}, nil, {}
local activity, detail = 'INITIALIZING', 'Waiting for game data'
local revision, lastDataAt = 0, os.clock()
local stats = {casts=0,catches=0,failures=0,upgrades=0,claims=0,trainSeconds=0,sales=0,saleValue=0}
local labelStatus,labelStats,labelEconomy
local window, master, holding = nil,nil,false
local focus = true
-- Only use synthetic held input while the Roblox window is focused.
local function focused()
    local probe=env.isrbxactive or env.isgameactive or isrbxactive or isgameactive
    if type(probe)=='function' then
        local ok,v=pcall(probe); if ok and type(v)=='boolean' then return focus and v end
    end
    return focus
end
local leavingAt, castIdleAt, castSnapshot = nil,nil,nil
local reelBinding, reelScanAt, reelPulseAt = nil,0,0
local reelUnboundAt, reelBlocked = nil,false
local reelRetryAt, reelFailures, reelReason = 0,0,nil
local reelResponseAt, reelResponseCenter, reelPrimeUntil = nil,nil,nil
local reelVerified=false
local reelNeedsFocus=false
local reelRejected={}
local reelRearms=0
local reelDiscovery={baseline=nil, pair=nil, scanCount=0, nextSnapshot=0}
local function canFish() return settings.Fishing and not reelBlocked and os.clock()>=reelRetryAt end
local trainingStart, trainingPower, trainingLevel = nil, nil, nil
local trainingRate, lastTrainSample, lastTrainPower = nil,nil,nil
local castAt, castCount, lastCastTime, castCycle = nil,nil,0,26.24
local lastState, lastStateAt = nil,os.clock()
local lastBonus, lastReveal, lastOffline = 0,0,0
local movement, busyRemote = nil,false
local remoteToken, groupToken = nil,nil
local collisionCharacter, collisionParts, collisionAdded = nil,{},nil
local idleHeight, lastArrival, ledgeReset = nil,nil,false
local trainingApproach = 0
local castIntent=false
local lastTrainingEnd=0
local trainIntentUntil=0
local lastDecision='fish'; local lastCatchPlan=0
local groupEligibility=nil
local progression={secretGui=nil,secretAt=0,secretTapAt=0,secretTracked=false,secretRunAt=-math.huge,unexpectedTraining=false,fishExitUntil=0,lastTrainLog=0,barFailures=0,sellBatch=false,routePad=9,planInitialized=false,sellUntil=0,sellReason=nil,sellFunding=nil,eggWait=nil}
-- Native callbacks preferred; focus-guarded held input fallback.
local function n(value, fallback)
    local x=tonumber(value)
    if x and x==x and x<math.huge and x>-math.huge then return x end
    return fallback or 0
end
local function log(...) end -- Silent release; retain call sites for gameplay compatibility.

local function status(a,b)
    if a~=activity or b~=detail then
        local changed=a~=activity; activity,detail=a,b
        if a~='TRAIN' or changed or os.clock()-progression.lastTrainLog>=5 then
            if a=='TRAIN' then progression.lastTrainLog=os.clock() end
            log(a,b)
        end
    end
end
local function attr(k, default)
    local v=player:GetAttribute(k); if v==nil then return default end; return v
end
local function data() return State.Data end
local function fmt(v)
    v=n(v); if v>=1e15 then return string.format('%.2e',v) end
    if type(Config.format)=='function' then local ok,r=pcall(Config.format,v); if ok then return tostring(r) end end
    return string.format('%.0f',v)
end
local function globals(key)
    if type(getrenv)=='function' then
        local ok,e=pcall(getrenv); if ok and type(e)=='table' and type(e._G)=='table' and e._G[key]~=nil then return e._G[key] end
    end
    return _G[key] or env[key]
end
local function nativeState()
    local f=globals('FishThrowState'); if type(f)=='function' then local ok,r=pcall(f); if ok then return r end end
    local g=gui:FindFirstChild('FishCatch'); if g and g.Enabled then return 'flight' end
    local t=gui:FindFirstChild('FishThrow'); local bar=t and t:FindFirstChild('Bar')
    if t and t.Enabled and bar and bar.Visible then return 'bar' end
    return 'idle'
end
local function secretBusy()
    local sc=globals('FishSecretCast'); if type(sc)=='table' and type(sc.Busy)=='function' then local ok,v=pcall(sc.Busy); return ok and v end
    return false
end
local function isTraining() return attr('Training',false)==true end
local function ready() return alive and settings.Enabled end
local function callbackLocation(fn)
    if type(fn)~='function' then return nil,nil end
    if debug and type(debug.info)=='function' then
        local ok,src,line=pcall(debug.info,fn,'sl'); if ok then return src,line end
    end
    if debug and type(debug.getinfo)=='function' then
        local ok,info=pcall(debug.getinfo,fn); if ok and type(info)=='table' then return info.source,info.linedefined end
    end
end
local function nativeCallback(signal,line)
    if type(getconnections)~='function' then return nil end
    local source=callbackLocation(globals('FishThrowNow'))
    local ok,list=pcall(getconnections,signal); if not ok or type(list)~='table' then return nil end
    local match,count=nil,0
    for _,conn in pairs(list) do
        local good,fn=pcall(function() return conn.Function end)
        if good and type(fn)=='function' then
            local src,ln=callbackLocation(fn)
            local own=type(src)=='string' and (src:find('FishThrowClient',1,true)~=nil or (type(source)=='string' and src==source))
            if own and type(ln)=='number' and math.abs(ln-line)<=1 then match=fn; count=count+1 end
        end
    end
    if count==1 then return match end
end
local function keyInput(code)
    return {KeyCode=code,UserInputType=Enum.UserInputType.Keyboard}
end
local function release()
    if holding and reelBinding then
        local ok,err=pcall(reelBinding.up,keyInput(Enum.KeyCode.Space),false)
        if not ok then log('REEL_RELEASE_ERROR',err) end
    end
    holding=false
end
local function hold(want)
    local binding=reelBinding
    if not binding then return false end
    if binding.focusOnly and not focused() then release(); return false end
    -- A real hold is one down transition followed by one up transition, not click spam.
    if want==holding then return true end
    local ok,err=pcall(want and binding.down or binding.up,keyInput(Enum.KeyCode.Space),false)
    if ok then holding=want; reelPulseAt=os.clock() else
        -- A failed down can still have partially reached the input backend.
        if want then pcall(binding.up,keyInput(Enum.KeyCode.Space),false) end
        release(); reelRejected[binding.id or 'native']=true; reelBinding=nil; log('REEL_INPUT_ERROR',err)
    end
    return ok
end
local function fallbackBinding()
    if not focused() then return nil end
    -- Space is explicitly handled as a sustained hold by the game's native minigame.
    local ok,vim=pcall(function() return game:GetService('VirtualInputManager') end)
    if ok and vim and not reelRejected['virtual-space'] then
        return {id='virtual-space',method='Focused virtual Space hold',focusOnly=true,
            down=function() vim:SendKeyEvent(true,Enum.KeyCode.Space,false,game) end,
            up=function() vim:SendKeyEvent(false,Enum.KeyCode.Space,false,game) end}
    end
    local kp,kr=env.keypress or keypress,env.keyrelease or keyrelease
    if type(kp)=='function' and type(kr)=='function' and not reelRejected['key-space'] then
        return {id='key-space',method='Focused Space key hold',focusOnly=true,
            down=function() kp(0x20) end,up=function() kr(0x20) end}
    end
    -- Mouse fallback is a true press/release at the current pointer location.
    local mp,mr=env.mouse1press or mouse1press,env.mouse1release or mouse1release
    if type(mp)=='function' and type(mr)=='function' and not reelRejected['mouse-hold'] then
        return {id='mouse-hold',method='Focused left mouse hold',focusOnly=true,down=function() mp() end,up=function() mr() end}
    end
    return nil
end
-- Decompiler line metadata is not a stable runtime identifier. Identify the actual
-- catch-local pair by its input constants and the shared touch-state table.
local function inspect(fn)
    local src,line=callbackLocation(fn)
    local flags,ups={},{}
    local const=(debug and debug.getconstants) or env.getconstants or getconstants
    local up=(debug and debug.getupvalues) or env.getupvalues or getupvalues
    if type(const)=='function' then
        local ok,values=pcall(const,fn)
        if ok and type(values)=='table' then
            for _,v in pairs(values) do if type(v)=='string' then flags[v]=true elseif typeof and typeof(v)=='EnumItem' then flags[v.Name]=true end end
        end
    end
    if type(up)=='function' then
        local ok,values=pcall(up,fn); if ok and type(values)=='table' then ups=values end
    end
    local one=(debug and debug.getupvalue) or env.getupvalue or getupvalue
    if next(ups)==nil and type(one)=='function' then
        for i=1,12 do
            local result=table.pack(pcall(one,fn,i)); if not result[1] or result[2]==nil then break end
            if result.n>=3 then ups[i]=result[3] else ups[i]=result[2] end
        end
    end
    local owner=false
    if type(src)=='string' and src:find('FishThrowClient',1,true) then owner=true end
    local castSource=callbackLocation(globals('FishThrowNow'))
    if type(src)=='string' and src==castSource and src~='[C]' and src~='?' then owner=true end
    if type(getfenv)=='function' then
        local ok,e=pcall(getfenv,fn)
        if ok and type(e)=='table' then
            local good,name=pcall(function() return e.script.Name end)
            if good and name=='FishThrowClient' then owner=true end
        end
    end
    local strong=flags.MouseButton1 and flags.Touch and flags.Space and flags.ButtonR2 and flags.ButtonA
    local shape={['function']=0,['table']=0,['boolean']=0,other=0}
    for _,v in pairs(ups) do local t=type(v); if shape[t]~=nil then shape[t]=shape[t]+1 else shape.other=shape.other+1 end end
    return {fn=fn,src=src,line=line,flags=flags,ups=ups,owner=owner,strong=strong,shape=shape}
end
local function scanInput(signal)
    local out,counts={}, {total=0,functions=0,strong=0}
    local gc=getconnections or env.getconnections
    if type(gc)~='function' then return out,counts,'getconnections unavailable' end
    local ok,list=pcall(gc,signal)
    if not ok or type(list)~='table' then return out,counts,'connection enumeration failed' end
    local seen={}
    for _,conn in pairs(list) do
        counts.total=counts.total+1
        local good,fn=pcall(function() return conn.Function end)
        if good and type(fn)=='function' and not seen[fn] then
            seen[fn]=true; counts.functions=counts.functions+1
            local c=inspect(fn); c.conn=conn; if c.strong then counts.strong=counts.strong+1 end
            out[#out+1]=c
        end
    end
    return out,counts,nil
end
local function sharedTouchState(a,b)
    for _,x in pairs(a.ups) do
        if type(x)=='table' then
            for _,y in pairs(b.ups) do if rawequal(x,y) then return true end end
        end
    end
    return false
end
local function selectReelPair(downs,ups)
    local best,top,ties=nil,0,0
    for _,a in ipairs(downs) do for _,b in ipairs(ups) do
        local shared=sharedTouchState(a,b)
        local same=a.owner and b.owner
        local line=same and type(a.line)=='number' and type(b.line)=='number' and math.abs(a.line-2051)<=1 and math.abs(b.line-2062)<=1
        local semantic=a.strong and b.strong and a.flags.ButtonB and a.flags.X and not b.flags.ButtonB
        local ad,bu=a.shape,b.shape
        local structural=shared and ad['function']==2 and ad['table']==1 and ad['boolean']==1 and ad.other==0 and bu['function']==0 and bu['table']==1 and bu['boolean']==1 and bu.other==0
        local score=0
        if semantic and shared then score=100+(same and 10 or 0)
        elseif semantic and same then score=80
        elseif semantic then score=70
        elseif structural then score=65
        elseif line then score=60 end
        if score>top then best={down=a.fn,up=b.fn,method=score>=100 and 'shared touch state + input signature' or score>=70 and 'input signature' or score==65 and 'shared state + closure structure' or 'source/line',downConn=a.conn,upConn=b.conn}; top=score; ties=1
        elseif score>0 and score==top then ties=ties+1 end
    end end
    if ties==1 then return best end
    return nil
end
-- A cast installs exactly one catch-local InputBegan/InputEnded pair. Keep a
-- snapshot of the pre-cast callbacks, then compare identities during the catch.
-- Never broadcast an entire input signal or send desktop input while unfocused.
local function snapshotSignal(signal)
    local gc=getconnections or env.getconnections
    if type(gc)~='function' then return nil end
    local ok,list=pcall(gc,signal)
    if not ok or type(list)~='table' then return nil end
    local set,count={},0
    for _,conn in pairs(list) do
        local good,fn=pcall(function() return conn.Function end)
        if good and type(fn)=='function' and not set[fn] then set[fn]=true; count=count+1 end
    end
    return {set=set,count=count}
end
-- Some executors return proxy functions for getconnections. Inspect actual
-- Lua closures separately; require ownership, correct paired structure and a
-- new pair relative to the cast snapshot. Never invoke unidentified callbacks.
function reelDiscovery.heapSnapshot()
    local getter=env.getgc or getgc
    if type(getter)~='function' then return nil,'getgc unavailable' end
    local ok,objects=pcall(getter,false)
    if not ok or type(objects)~='table' then return nil,'closure enumeration unavailable' end
    local found={down={},up={},set={},count=0}
    local castSource=callbackLocation(globals('FishThrowNow'))
    local getEnv=env.getfenv or getfenv
    for _,fn in pairs(objects) do
        if type(fn)=='function' and not found.set[fn] then
            local owned=false
            if type(getEnv)=='function' then
                local good,e=pcall(getEnv,fn)
                if good and type(e)=='table' then
                    local success,name=pcall(function() return e.script.Name end)
                    owned=success and name=='FishThrowClient'
                end
            end
            if not owned then
                local src=callbackLocation(fn)
                owned=type(src)=='string' and (src:find('FishThrowClient',1,true)~=nil or (src==castSource and src~='[C]' and src~='?'))
            end
            if owned then
                local c=inspect(fn); c.owner=true
                local q=c.shape
                local down=q['function']==2 and q['table']==1 and q['boolean']==1 and q.other==0
                local up=q['function']==0 and q['table']==1 and q['boolean']==1 and q.other==0
                if down or up then
                    found.set[fn]=true; found.count=found.count+1
                    local bucket=down and found.down or found.up; bucket[#bucket+1]=c
                end
            end
        end
    end
    return found,nil
end
function reelDiscovery.heapPair()
    local base=reelDiscovery.heapBase
    if not base then return nil,'no pre-cast closure snapshot' end
    local snap,why=reelDiscovery.heapSnapshot()
    if not snap then return nil,why end
    local d,u={},{}
    for _,c in ipairs(snap.down) do if not base.set[c.fn] then d[#d+1]=c end end
    for _,c in ipairs(snap.up) do if not base.set[c.fn] then u[#u+1]=c end end
    local pair=selectReelPair(d,u)
    if pair then pair.method='owned catch-session Lua closures'; return pair,'unique new pair' end
    return nil,string.format('owned down=%d up=%d | new down=%d up=%d',#snap.down,#snap.up,#d,#u)
end
local function captureReelBaseline(atCast)
    local down,up=snapshotSignal(UIS.InputBegan),snapshotSignal(UIS.InputEnded)
    reelDiscovery.baseline=down and up and {down=down,up=up,t=os.clock()} or nil
    reelDiscovery.pair=nil; reelDiscovery.scanCount=0
    if atCast then
        reelDiscovery.heapBase,reelDiscovery.heapError=reelDiscovery.heapSnapshot()
        reelDiscovery.heapAttempts=0
        log('REEL_HEAP_BASE',reelDiscovery.heapBase and ('Owned candidate closures '..reelDiscovery.heapBase.count) or tostring(reelDiscovery.heapError))
    end
end
local function diffInput(current,base)
    local added,common={},0
    if not base then return added,0,false end
    for _,c in ipairs(current) do
        if base.set[c.fn] then common=common+1 else added[#added+1]=c end
    end
    -- Reject executors that return fresh wrapper identities on every scan.
    local stable=base.count>=1 and common>=math.max(1,math.ceil(base.count*0.70))
    return added,common,stable
end
local function selectSessionPair(downs,ups)
    local base=reelDiscovery.baseline
    if not base then return nil,'no pre-cast snapshot' end
    local d,dc,ds=diffInput(downs,base.down)
    local u,uc,us=diffInput(ups,base.up)
    local detail=string.format('new down=%d up=%d | retained=%d/%d, %d/%d',#d,#u,dc,base.down.count,uc,base.up.count)
    if not ds or not us then return nil,detail..' | unstable identities' end
    local semantic=selectReelPair(d,u)
    if semantic then return semantic,detail end
    -- Only accept an unambiguous fresh pair. Do not guess between unrelated
    -- handlers. If owner metadata exists on either candidate it must agree.
    if #d==1 and #u==1 then
        local x,y=d[1],u[1]
        if x.owner~=y.owner then return nil,detail..' | inconsistent ownership' end
        return {down=x.fn,up=y.fn,downConn=x.conn,upConn=y.conn,method='catch-session connection delta'},detail
    end
    -- When several callbacks appeared, require exactly one source-owned pair.
    local od,ou={},{}
    for _,x in ipairs(d) do if x.owner then od[#od+1]=x end end
    for _,x in ipairs(u) do if x.owner then ou[#ou+1]=x end end
    if #od==1 and #ou==1 then
        return {down=od[1].fn,up=ou[1].fn,downConn=od[1].conn,upConn=ou[1].conn,method='catch-session source-owned delta'},detail
    end
    return nil,detail..' | ambiguous pair'
end
local function targetedFire(pair)
    if not pair or not pair.downConn or not pair.upConn then return nil end
    local ok,df,uf=pcall(function() return pair.downConn.Fire,pair.upConn.Fire end)
    if not ok or type(df)~='function' or type(uf)~='function' then return nil end
    return {id='native-fire',method='targeted catch-session connection Fire',
        down=function(input,processed) return df(pair.downConn,input,processed) end,
        up=function(input,processed) return uf(pair.upConn,input,processed) end}
end
local function bindReel()
    if reelBinding then return true end
    if os.clock()<reelScanAt then return false end
    reelScanAt=os.clock()+0.65
    if not reelRejected.native then
        local pair=reelDiscovery.pair
        if not pair then
            local downs,dc,de=scanInput(UIS.InputBegan)
            local ups,uc,ue=scanInput(UIS.InputEnded)
            local delta,why=selectSessionPair(downs,ups)
            pair=selectReelPair(downs,ups) or delta
            if not pair and (reelDiscovery.heapAttempts or 0)<2 then
                reelDiscovery.heapAttempts=(reelDiscovery.heapAttempts or 0)+1
                local heapPair,heapWhy=reelDiscovery.heapPair()
                pair=heapPair
                log('REEL_HEAP',tostring(heapWhy))
            end
            reelDiscovery.scanCount=reelDiscovery.scanCount+1
            if pair then reelDiscovery.pair=pair
            else
                log('REEL_SCAN',string.format('%s | %s | down %d/%d (%d signatures) | up %d/%d (%d signatures)',de or ue or 'No unique native catch pair',why or '',dc.functions,dc.total,dc.strong,uc.functions,uc.total,uc.strong))
                if reelDiscovery.scanCount>=5 then reelRejected.native=true end
            end
        end
        if pair then
            if not reelRejected['native-direct'] then
                reelBinding={id='native-direct',method=pair.method,down=pair.down,up=pair.up}
            elseif not reelRejected['native-fire'] then
                reelBinding=targetedFire(pair)
                if not reelBinding then reelRejected['native-fire']=true end
            end
            if not reelBinding then reelRejected.native=true end
        end
    end
    -- Try the native methods before choosing a focus-only fallback.
    if not reelBinding and reelRejected.native then
        reelNeedsFocus=true
        reelBinding=fallbackBinding()
    end
    if reelBinding then
        if not reelBinding.focusOnly then reelNeedsFocus=false end
        reelPulseAt=0; reelPrimeUntil=os.clock()+0.16; reelResponseAt=nil; reelResponseCenter=nil; reelVerified=false; reelRearms=0; reelDiscovery.watch=nil
        log('REEL_BIND',reelBinding.method); return true
    end
    return false
end
local function blockFishing(reason)
    if reelBlocked then return end
    release(); reelBlocked=true; castIntent=false; reelFailures=reelFailures+1
    reelRetryAt=os.clock()+math.min(300,45*2^math.min(3,reelFailures-1))
    log('REEL_FALLBACK',reason..'; train/economy until retry in '..math.floor(reelRetryAt-os.clock())..'s')
end
local function visible(obj)
    if not obj or not obj.Parent then return false end
    local x=obj
    while x and x~=gui do
        if x:IsA('GuiObject') and not x.Visible then return false end
        if x:IsA('ScreenGui') and not x.Enabled then return false end
        x=x.Parent
    end
    return true
end
local function click(obj)
    if not ready() or not visible(obj) or not obj:IsA('GuiButton') or not obj.Active then return false end
    -- Only activate the specific native button, never broadcast global input.
    if type(firesignal)=='function' then
        local ok=pcall(firesignal,obj.Activated); if ok then return true end
    end
    if type(getconnections)=='function' then
        local ok,list=pcall(getconnections,obj.Activated)
        if ok and type(list)=='table' then
            local fired=false
            for _,conn in pairs(list) do
                local good,fn=pcall(function() return conn.Function end)
                if good and type(fn)=='function' then local done=pcall(fn); fired=fired or done end
            end
            return fired
        end
    end
    return false
end
local function skipReveal()
    local fn=nativeCallback(UIS.InputBegan,2972)
    if fn then return pcall(fn,keyInput(Enum.KeyCode.Space)) end
    return false
end
local function character()
    local c=player.Character; if not c then return end
    local h=c:FindFirstChildOfClass('Humanoid'); local r=c:FindFirstChild('HumanoidRootPart')
    if h and r and h.Health>0 then return c,h,r end
end
-- Only character collision is changed; map geometry and touch/query flags are untouched.
local function restoreCollision()
    if collisionAdded then collisionAdded:Disconnect(); collisionAdded=nil end
    for part,original in pairs(collisionParts) do
        if part.Parent then pcall(function() part.CanCollide=original end) end
    end
    collisionParts={}; collisionCharacter=nil; idleHeight=nil
end
local function trackPart(part)
    if part:IsA('BasePart') then
        if collisionParts[part]==nil then collisionParts[part]=part.CanCollide end
        part.CanCollide=false
    end
end
local function noclip(c)
    if collisionCharacter~=c then
        restoreCollision(); collisionCharacter=c
        for _,part in ipairs(c:GetDescendants()) do trackPart(part) end
        collisionAdded=c.DescendantAdded:Connect(trackPart)
        log('NOCLIP','Character collision disabled while farm is active')
    end
    for part in pairs(collisionParts) do
        if not part:IsDescendantOf(c) then
            if part.Parent then pcall(function() part.CanCollide=collisionParts[part] end) end
            collisionParts[part]=nil
        elseif part.CanCollide then part.CanCollide=false end
    end
end
local function cancelMove()
    local m=movement; movement=nil
    if m then
        if m.tween then m.tween:Cancel(); m.tween:Destroy() end
        if m.value then m.value:Destroy() end
    end
end
local function allowed(key) return (cooldowns[key] or 0)<=os.clock() end
local function backoff(key,delay) cooldowns[key]=os.clock()+(delay or 3) end
local function cancelThread(token)
    if token and token.thread and task.cancel then pcall(task.cancel,token.thread) end
end
local function expireRequests()
    local now=os.clock()
    if remoteToken and now>=remoteToken.deadline then
        local token=remoteToken; remoteToken=nil; busyRemote=false
        cancelThread(token); backoff(token.key,60)
        log('REMOTE_WATCHDOG',token.key..' timed out; released coordinator lock (server outcome unknown)')
        if pending==token.req then pending=nil; stats.failures=stats.failures+1 end
    end
    if groupToken and now>=groupToken.deadline then
        local token=groupToken; groupToken=nil; cancelThread(token)
        backoff('group-state',180); log('GROUP_TIMEOUT','Eligibility query timed out; other activities continue')
    end
end
local function send(key, reason, remoteName, args, confirm, timeout)
    if not ready() or pending or busyRemote or not allowed(key) then return false end
    local remote=remotes:FindFirstChild(remoteName)
    if not remote or not (remote:IsA('RemoteFunction') or remote:IsA('RemoteEvent')) then
        backoff(key,30); log('UNAVAILABLE',remoteName); return false
    end
    castIntent=false
    local req={key=key,reason=reason,started=os.clock(),deadline=os.clock()+(timeout or 7),confirm=confirm,revision=revision,epoch=generation}
    pending=req; status('ACTION',reason); cancelMove()
    if remote:IsA('RemoteFunction') then
        busyRemote=true
        local token={key=key,req=req,deadline=req.deadline}; remoteToken=token
        token.thread=task.spawn(function()
            local ok,result=pcall(function() return remote:InvokeServer(table.unpack(args)) end)
            if remoteToken~=token then return end
            remoteToken=nil; busyRemote=false
            if not alive or req.epoch~=generation or pending~=req then return end
            req.returned=true; req.ok=ok; req.result=result
            if not ok then log('REMOTE_ERROR',key..': '..tostring(result)) end
        end)
    else
        local ok,err=pcall(function() remote:FireServer(table.unpack(args)) end)
        if not ok then pending=nil; backoff(key,10); log('REMOTE_ERROR',key..': '..tostring(err)); return false end
    end
    return true
end
local function action(key, reason, args, confirm, timeout)
    return send(key,reason,'Action',args,confirm,timeout)
end
local function pendingTick()
    local req=pending; if not req then return false end
    local ok,done=pcall(req.confirm,data(),req)
    if ok and done then
        if string.find(req.key,'buy',1,true) then stats.upgrades=stats.upgrades+1 end
        if string.find(req.key,'claim',1,true) then stats.claims=stats.claims+1 end
        if req.key=='sell-one' then
            stats.sales=stats.sales+1; stats.saleValue=stats.saleValue+n(req.saleValue)
            log('SALE_CONFIRMED','Sold '..tostring(req.saleName or 'fish')..' | estimated $'..fmt(req.saleValue)..' | session sales '..stats.sales)
        end
        log('CONFIRMED',req.reason..' in '..string.format('%.2fs',os.clock()-req.started)); pending=nil; backoff(req.key,1); if req.key=='buy-bar' then progression.barFailures=0; trainingRate=nil end; return false
    end
    if (req.returned and req.ok==false) or os.clock()>=req.deadline then
        stats.failures=stats.failures+1; log('TIMEOUT',req.reason..' not confirmed'); pending=nil
        if req.key=='buy-bar' then
            progression.barFailures=progression.barFailures+1
            local delay=math.min(180,30*2^(progression.barFailures-1))
            backoff(req.key,delay); log('BAR_RETRY','Unconfirmed cash upgrade; retry in '..delay..'s')
        else backoff(req.key,12) end
        return false
    end
    return true
end
local function ownedPlot()
    local map=workspace:FindFirstChild('FishMap'); local bases=map and map:FindFirstChild('Bases')
    local props=map and map:FindFirstChild('BaseProps'); if not bases or not props then return end
    local idx=attr('BaseIndex'); local aq=idx and bases:FindFirstChild('Aquarium'..tostring(idx))
    if not aq or aq:GetAttribute('Owner')~=player.UserId then
        aq=nil
        for _,v in ipairs(bases:GetChildren()) do if v:GetAttribute('Owner')==player.UserId then aq=v; idx=v:GetAttribute('BaseIndex') or tonumber(v.Name:match('%d+')); break end end
    end
    if not aq or not idx then return end
    return aq,props:FindFirstChild('Base'..tostring(idx)),idx
end
local function nativeOwnsMovement(r)
    local state=nativeState()
    return r.Anchored or isTraining() or state~='idle' or secretBusy()
        or attr('EggHatching',false) or (gui:FindFirstChild('FishCatch') and gui.FishCatch.Enabled)
end
local function zeroVelocity(r)
    r.AssemblyLinearVelocity=Vector3.zero
    r.AssemblyAngularVelocity=Vector3.zero
end
function progression.segmentHits(a,b,box)
    local lo,hi=0,1
    for _,axis in ipairs({'X','Z'}) do
        local delta=b[axis]-a[axis]; local mn,mx=box.min[axis],box.max[axis]
        if math.abs(delta)<1e-7 then
            if a[axis]<mn or a[axis]>mx then return false end
        else
            local t1,t2=(mn-a[axis])/delta,(mx-a[axis])/delta
            lo=math.max(lo,math.min(t1,t2)); hi=math.min(hi,math.max(t1,t2))
            if lo>hi then return false end
        end
    end
    return true
end
function progression.routePoints(start,goal,box)
    if not box or not progression.segmentHits(start,goal,box) then return {goal} end
    local function inside(p) return p.X>=box.min.X and p.X<=box.max.X and p.Z>=box.min.Z and p.Z<=box.max.Z end
    local escape=nil; local margin=2
    if inside(goal) then return {goal} end
    if inside(start) then
        local candidates={Vector3.new(box.min.X-margin,start.Y,start.Z),Vector3.new(box.max.X+margin,start.Y,start.Z),Vector3.new(start.X,start.Y,box.min.Z-margin),Vector3.new(start.X,start.Y,box.max.Z+margin)}
        local best,bestCost=nil,math.huge
        for _,candidate in ipairs(candidates) do
            local tail=progression.routePoints(candidate,goal,box)
            local cost=(candidate-start).Magnitude; local prev=candidate
            for _,point in ipairs(tail) do cost=cost+(point-prev).Magnitude; prev=point end
            if cost<bestCost then bestCost=cost; best={candidate}; for _,point in ipairs(tail) do best[#best+1]=point end end
        end
        if best then return best end
    end
    local nodes={start,goal,
        Vector3.new(box.min.X-margin,start.Y,box.min.Z-margin),Vector3.new(box.min.X-margin,start.Y,box.max.Z+margin),
        Vector3.new(box.max.X+margin,start.Y,box.min.Z-margin),Vector3.new(box.max.X+margin,start.Y,box.max.Z+margin)}
    local dist,prev,done={[1]=0},{},{}
    for _=1,#nodes do
        local u=nil; for i=1,#nodes do if not done[i] and dist[i] and (not u or dist[i]<dist[u]) then u=i end end
        if not u or u==2 then break end; done[u]=true
        for v=1,#nodes do
            if v~=u and not done[v] and not progression.segmentHits(nodes[u],nodes[v],box) then
                local cost=dist[u]+(nodes[u]-nodes[v]).Magnitude
                if not dist[v] or cost<dist[v] then dist[v]=cost; prev[v]=u end
            end
        end
    end
    if not prev[2] then return {goal} end
    local route={}; local i=2
    while i~=1 do table.insert(route,1,nodes[i]); i=prev[i] end
    if escape then table.insert(route,1,escape) end
    return route
end
function progression.trainingBounds()
    local _,props=ownedPlot(); local bar=props and props:FindFirstChild('PullUpBar')
    local part=bar and bar:FindFirstChild('Bar')
    if not part or not part:IsA('BasePart') then return nil end
    local cf,sz=part.CFrame,part.Size
    if bar:IsA('Model') then
        local ok,bcf,bsz=pcall(function() return bar:GetBoundingBox() end)
        if ok and bcf and bsz then cf,sz=bcf,bsz end
    end
    local h=sz/2; local pad=progression.routePad or 9
    local x=math.abs(cf.RightVector.X)*h.X+math.abs(cf.UpVector.X)*h.Y+math.abs(cf.LookVector.X)*h.Z+pad
    local z=math.abs(cf.RightVector.Z)*h.X+math.abs(cf.UpVector.Z)*h.Y+math.abs(cf.LookVector.Z)*h.Z+pad
    local center=cf.Position
    return {min=Vector3.new(center.X-x,0,center.Z-z),max=Vector3.new(center.X+x,0,center.Z+z)}
end
function progression.startLeg(m,r)
    local pos=m.route[m.leg]; local dist=(r.Position-pos).Magnitude
    local rotation=r.CFrame-r.Position
    local duration=math.max(0.12,dist/math.clamp(settings.TweenSpeed,20,100))
    local value=Instance.new('CFrameValue'); value.Value=r.CFrame
    local tween=TweenService:Create(value,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Value=CFrame.new(pos)*rotation})
    m.value,m.tween,m.at,m.duration=value,tween,os.clock(),duration
    zeroVelocity(r); tween:Play()
    log('TWEEN',string.format('%s | %.1f studs | %.2fs',m.name,dist,duration))
end
local function travel(pos,name,radius)
    local c,h,r=character(); if not r then return false end
    if nativeOwnsMovement(r) then cancelMove(); return false end
    local dist=(r.Position-pos).Magnitude
    if dist<=(radius or 1) then
        cancelMove(); idleHeight=pos.Y
        if not lastArrival or lastArrival.name~=name then
            lastArrival={name=name,at=os.clock()}; log('MOVE_ARRIVED',name..' | '..string.format('%.1f studs',dist))
        end
        return true
    end
    if not allowed('travel:'..name) then return false end
    if movement and movement.name==name and (movement.goal-pos).Magnitude<0.75 then return false end
    cancelMove(); idleHeight=nil; lastArrival=nil
    local route={pos}
    if name=='Fishing ledge' or name=='Ledge reset' then
        route=progression.routePoints(r.Position,pos,progression.trainingBounds())
        if #route>1 then log('ROUTE','Training clearance detour | '..#route..' segments') end
    end
    movement={name=name,goal=pos,root=r,route=route,leg=1,epoch=generation}
    status('TRAVEL',name); progression.startLeg(movement,r)
    return false
end
local function movementTick()
    if not ready() then cancelMove(); restoreCollision(); return end
    local c,h,r=character(); if not r then cancelMove(); restoreCollision(); return end
    noclip(c)
    if nativeOwnsMovement(r) then
        if movement then
            if isTraining() and (movement.name=='Fishing ledge' or movement.name=='Ledge reset') then
                progression.unexpectedTraining=true; progression.routePad=math.min(22,(progression.routePad or 9)+3); log('MOVE_MISMATCH','Fishing travel triggered training; exit before resuming fishing')
            end
            log('MOVE_HANDOFF',movement.name..' -> native state'); cancelMove()
        end
        idleHeight=nil; return
    end
    local m=movement
    if m then
        if m.root~=r or m.epoch~=generation then cancelMove(); idleHeight=nil; return end
        if os.clock()-m.at>m.duration+3 then
            log('MOVE_TIMEOUT',m.name); backoff('travel:'..m.name,2); cancelMove(); idleHeight=r.Position.Y; return
        end
        if m.tween.PlaybackState==Enum.PlaybackState.Cancelled then cancelMove(); idleHeight=r.Position.Y; return end
        r.CFrame=m.value.Value; zeroVelocity(r)
        if m.tween.PlaybackState==Enum.PlaybackState.Completed then
            if m.leg<#m.route then
                m.tween:Destroy(); m.value:Destroy(); m.leg=m.leg+1
                progression.startLeg(m,r)
            else
                local name=m.name; idleHeight=m.goal.Y; lastArrival={name=name,at=os.clock()}
                cancelMove(); log('MOVE_ARRIVED',name)
            end
        end
        return
    end
    -- Noclip removes floor collision as well. Hold the idle standing height,
    -- but never interfere with native anchored training/cast/catch animations.
    if idleHeight==nil then idleHeight=r.Position.Y end
    if math.abs(r.Position.Y-idleHeight)>12 then idleHeight=r.Position.Y end
    if math.abs(r.Position.Y-idleHeight)>0.03 then
        r.CFrame=r.CFrame+Vector3.new(0,idleHeight-r.Position.Y,0)
    end
    zeroVelocity(r)
end
local function standingHeight(h,r)
    return math.max(1,h.HipHeight+r.Size.Y/2)+0.15
end
local function groundAt(part)
    local c,h,r=character(); if not r then return part.Position end
    local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c,part.Parent}; params.RespectCanCollide=true
    local hit=workspace:Raycast(part.Position+Vector3.new(0,2,0),Vector3.new(0,-25,0),params)
    return hit and (hit.Position+Vector3.new(0,standingHeight(h,r),0)) or Vector3.new(part.Position.X,r.Position.Y,part.Position.Z)
end
local function income(f)
    local ok,x=pcall(Config.Income,f); return ok and math.max(0,n(x)) or 0
end
local function inventory(d)
    local fish,eq,bag,total={},0,{},0
    for _,f in ipairs(d.Fish or {}) do
        if type(f)=='table' and f.Id then
            local x={f=f,inc=income(f)}; fish[#fish+1]=x
            if f.Eq and not f.EggItem then eq=eq+1; total=total+x.inc elseif not f.EggItem then bag[#bag+1]=x end
        end
    end
    table.sort(bag,function(a,b) return a.inc>b.inc end)
    table.sort(fish,function(a,b) return a.inc>b.inc end)
    return fish,eq,bag,total,math.max(1,n(attr('EquipSlots',Config.AQUARIUM_BASE_SLOTS or 6),6))
end
local function fishBy(d,id)
    for _,f in ipairs(d and d.Fish or {}) do if f.Id==id then return f end end
end
local function protected(f)
    if f.Eq or f.Fav or f.EggItem or f.Inc~=nil then return true end
    if f.Mutation=='Void' then return true end
    if settings.ProtectMutations and f.Mutation and f.Mutation~='' and f.Mutation~='Normal' then return true end
    local info=Config.Fish and Config.Fish[f.F]
    if not info or info.EggOnly or info.Event or info.Titan or info.Christmas or info.Rain or info.Rarity=='Celestial' or info.Rarity=='Secret' then return true end
    return not tostring(f.F):match('^Z%d+_%d+$')
end
local function numUnclaimed(d)
    local count=0; for k,v in pairs(d.Index or {}) do if v and not (d.Claimed or {})[k] then count=count+1 end end; return count
end
local function claimIndex(d)
    local count=numUnclaimed(d)
    if settings.Index and count>0 then
        return send('claim-index','Claim '..count..' discovery rewards','ClaimIndexAll',{},function(now) return now and numUnclaimed(now)<count end,10)
    end
    return false
end
local function reward(d)
    if claimIndex(d) then return true end
    if settings.FreeReward and not attr('FreeItemClaimed',false) and not (d.Flags or {}).FreeItem and allowed('claim-free') then
        return send('claim-free','Claim available free item','FreeItemRF',{'claim'},function(now) return attr('FreeItemClaimed',false) or (now and (now.Flags or {}).FreeItem) end,10)
    end
    if settings.Group and not attr('GroupRewardClaimed',false) then
        if groupEligibility and groupEligibility.inGroup and groupEligibility.fav and not groupEligibility.claimed then
            if send('claim-group','Claim already eligible group reward','GroupRewardRF',{'claim'},function(now,req) return attr('GroupRewardClaimed',false)==true or (req.returned and type(req.result)=='table' and req.result.claimed==true) end,8) then groupEligibility=nil; backoff('group-state',60); return true end
        elseif allowed('group-state') and not groupToken then
            backoff('group-state',60)
            local rf=remotes:FindFirstChild('GroupRewardRF')
            if rf and rf:IsA('RemoteFunction') then
                local token={deadline=os.clock()+8,epoch=generation}; groupToken=token
                token.thread=task.spawn(function()
                    local ok,r=pcall(function() return rf:InvokeServer('state') end)
                    if groupToken~=token then return end
                    groupToken=nil
                    if alive and token.epoch==generation and ok and type(r)=='table' then groupEligibility=r end
                end)
                -- A read-only eligibility check never blocks progression.

            end
        end
    end
    if settings.Offline and n(attr('OfflineEarned',0))>0 and os.clock()-lastOffline>8 then
        local off=gui:FindFirstChild('OfflinePopupEPC'); local b=off and off:FindFirstChild('Collect',true)
        if b and b:IsA('GuiButton') and visible(b) then lastOffline=os.clock(); click(b); status('REWARD','Collect offline earnings (normal)'); return true end
    end
    return false
end
local function manageAquarium(d,fish,eq,bag,slots)
    if not settings.Aquarium then return false end
    local best=bag[1]; if not best or best.inc<=0 then return false end
    local weakest=math.huge
    for _,x in ipairs(fish) do if x.f.Eq then weakest=math.min(weakest,x.inc) end end
    if eq<slots or best.inc>weakest*1.001 then
        local old=0; for _,x in ipairs(fish) do if x.f.Eq then old=old+x.inc end end
        return action('equip-best','Improve aquarium income',{'EquipBest'},function(now)
            if not now then return false end; local _,e,_,total=inventory(now); return e>eq or total>old
        end,7)
    end
    return false
end
local function mult(d,rod)
    local x=n((Config.Rods[rod or d.Rod or 1] or {}).Mult,1)
    if rod==nil then x=n(attr('RodMult',x),x) end
    if Events and type(Events.Mult)=='function' then local ok,v=pcall(Events.Mult,'ThrowPower'); if ok then x=x*math.max(1e-6,n(v,1)) end end
    if attr('Pass_DoublePower',false) then x=x*2 end
    if attr('Pass_VIP',false) then x=x*1.5 end
    return math.max(x,1e-6)
end
local function zoneInfo(d,rod)
    local p=n(attr('Power',d.Power),n(d.Power)); local m=mult(d,rod)
    local ok,z=pcall(Config.ZoneFloat,p*m); z=ok and n(z,1) or 1
    local zi=math.clamp(math.floor(z),1,#Config.Zones)
    local cap=8; local fraction=z-math.floor(z); if fraction<1/3 then cap=4 elseif fraction<2/3 then cap=6 end
    local nextP=math.huge; local req=Config.ZoneRequirement or {}; local base=math.max(100,n(req[zi]))
    local nxt=n(req[zi+1]); if nxt>base then
        local nextFrac=fraction<1/3 and 1/3 or fraction<2/3 and 2/3 or 1
        nextP=math.ceil((base*(nxt/base)^nextFrac)/m)
        if nextP<=p then nextP=math.ceil(nxt/m) end
    end
    return zi,z,cap,nextP,p
end
local function foodRank(zi,food)
    if not food then return 1 end
    -- FishConfig.FoodTarget(foodOrder, zoneIndex), not the reverse.
    local order=tonumber(food.Order) or tonumber(food.Tier)
    if not order then return 1 end
    local ok,r=pcall(Config.FoodTarget,order,zi)
    return ok and math.clamp(n(r,1),1,8) or 1
end
local function chooseFood(d,zi,cap,buy,budgetOverride)
    local foods=d.Foods or {}; local current=(Config.FoodById or {})[d.Food]
    local currentRank=math.min(cap,foodRank(zi,current))
    local ownedRank=currentRank; local bestOwned=nil
    local cash=n(attr('Cash',d.Cash),n(d.Cash)); local spend=math.max(0,budgetOverride or cash*(1-settings.CashReserve/100))
    -- First establish the best free improvement; never pay for an equal target.
    for _,f in ipairs(Config.Foods or {}) do
        if foods[f.Id] then
            local rank=math.min(cap,foodRank(zi,f))
            if rank>ownedRank or (rank==ownedRank and bestOwned and foodRank(zi,f)>foodRank(zi,bestOwned)) then
                bestOwned,ownedRank=f,rank
            end
        end
    end
    if not buy then
        if bestOwned and bestOwned.Id~=d.Food then return bestOwned,ownedRank-currentRank,ownedRank end
        return nil
    end
    local best,bestRank,bestCost=nil,ownedRank,math.huge
    for _,f in ipairs(Config.Foods or {}) do
        local cost=n(f.Price,math.huge)
        if not foods[f.Id] and f.Id~=d.Food and cost>0 and cost<=spend then
            local rank=math.min(cap,foodRank(zi,f))
            if rank>bestRank or (best and rank==bestRank and cost<bestCost) then
                best,bestRank,bestCost=f,rank,cost
            end
        end
    end
    if best then return best,bestRank-ownedRank,bestRank end
end
local function selectOwnedFood(d,zi,cap)
    if not settings.Food then return false end
    local f,gain,rank=chooseFood(d,zi,cap,false)
    if f and allowed('equip-food') then
        local desc='Equip '..tostring(f.Name or f.Id)
        if action('equip-food',desc,{'EquipFood',f.Id},function(now) return now and now.Food==f.Id end) then
            log('FOOD_EQUIP',desc..' | zone '..zi..' | target rank '..rank..'/'..cap..' | +'..gain); return true
        end
    end
    return false
end
local function upgrades(d,bag,eq,slots,ips,zi,z,cap,nextP,power,preview)
    if not settings.Upgrades then return false end
    local cash=n(attr('Cash',d.Cash),n(d.Cash)); local budget=cash*(1-settings.CashReserve/100)
    local options={}; local function offer(score,cost,key,desc,fn)
        if cost>0 and cost<=budget and allowed(key) then options[#options+1]={score=score,key=key,desc=desc,fn=fn} end
    end
    local aq,props,idx=ownedPlot()
    -- Cash bar purchases are handled during native training, as in FishBarOffer.
    local current=n(d.Rod,1); local maxOwned=n(d.RodMax,current)
    if maxOwned>current and Config.Rods[maxOwned] and allowed('equip-rod') then if preview then return true end; return action('equip-rod','Equip strongest owned rod',{'Rod',maxOwned},function(now) return now and n(now.Rod)==maxOwned end) end
    for i=maxOwned+1,#(Config.Rods or {}) do
        local rod=Config.Rods[i]; local cost=n(rod.Price,math.huge)
        if cost<=budget then
            local nz,nf=zoneInfo(d,i); local gain=math.max(0,nf-z)
            offer(16+gain*55+(nz>zi and 30 or 0)-math.min(18,cost/math.max(ips,1)/40),cost,'buy-rod','Buy '..tostring(rod.Name),function()
                return action('buy-rod','Buy '..tostring(rod.Name),{'Rod',i},function(now) return now and n(now.RodMax,now.Rod)>=i end)
            end)
        end
    end
    local food,gain,rank=chooseFood(d,zi,cap,true)
    if settings.Food and food and not (d.Foods or {})[food.Id] then
        local cost=n(food.Price,math.huge)
        offer(65+gain*15-math.min(20,cost/math.max(ips,1)/40),cost,'buy-food','Buy '..tostring(food.Name or food.Id),function()
            local desc='Buy '..tostring(food.Name or food.Id)
            if action('buy-food',desc,{'BuyFood',food.Id},function(now) return now and (now.Foods or {})[food.Id]==true end) then
                log('FOOD_BUY',desc..' | zone '..zi..' | target rank '..rank..'/'..cap..' | +'..gain..' over best owned | $'..fmt(cost)); return true
            end
            return false
        end)
    end
    local cost=n(aq and aq:GetAttribute('NextCost'),math.huge); local extra=bag[1] and bag[1].inc or 0
    if settings.Aquarium and eq>=slots and extra>0 and idx and cost/extra<=settings.Payback then
        local old=n(d.BaseLevel)
        offer(65-cost/extra/settings.Payback*30,cost,'buy-aquarium','Expand aquarium',function()
            return send('buy-aquarium','Expand aquarium','UpgradeBase',{idx},function(now) return now and (n(now.BaseLevel)>old or n(attr('EquipSlots',slots))>slots) end)
        end)
    end
    table.sort(options,function(a,b) return a.score>b.score end)
    if options[1] and options[1].score>0 then if preview then return true end; return options[1].fn() end
    return false
end
-- Sell only individually validated ordinary fish; never use the native SellAll.
function progression.saleValue(f)
    if type(Config.SellValue)~='function' then return 0 end
    local ok,v=pcall(Config.SellValue,f)
    return ok and math.max(0,n(v)) or 0
end
function progression.saleFundingGoal(d,total,ips,zi,cap)
    if not settings.Upgrades or total<=0 or not zi or not cap then return nil end
    local cash=math.max(0,n(attr('Cash',d.Cash),n(d.Cash)))
    local fraction=1-settings.CashReserve/100
    if fraction<=0 then return nil end
    local budget=cash*fraction; local expanded=(cash+total)*fraction
    local best=nil
    local function consider(cost,key,name)
        if cost<=budget or cost>expanded or not allowed(key) then return end
        local gap=cost/fraction-cash
        -- Do not liquidate fish for an upgrade that passive income will fund almost immediately.
        if gap<=math.max(0,ips or 0)*10 then return end
        if not best or gap<best.gap then best={cost=cost,key=key,name=name,gap=gap} end
    end
    if settings.Food then
        local food=chooseFood(d,zi,cap,true,expanded)
        if food then consider(n(food.Price,math.huge),'buy-food',tostring(food.Name or food.Id)) end
    end
    local current=n(d.Rod,1); local owned=n(d.RodMax,current)
    local _,baseZ=zoneInfo(d,current)
    for i=owned+1,#(Config.Rods or {}) do
        local rod=Config.Rods[i]; local nz,z=zoneInfo(d,i)
        if nz>zi or z-baseZ>=0.15 then consider(n(rod.Price,math.huge),'buy-rod',tostring(rod.Name or i)) end
    end
    if settings.Training then
        local aq,props=ownedPlot(); local bar=props and props:FindFirstChild('PullUpBar'); local pad=bar and bar:FindFirstChild('UpgradePad')
        local level=math.max(n(attr('BarLevel',d.BarLevel)),n(d.BarLevel))
        if aq and pad and level<#(Config.BarPower or {}) then
            consider(n(pad:GetAttribute('Cost'),math.huge),'buy-bar','training bar '..(level+1))
        end
    end
    return best
end
function progression.sellCandidate(d,bag,eq,slots,ips,zi,cap)
    if not settings.Sell or eq<slots or type(d.Fish)~='table' then return nil end
    local limit=Config.INV_MAX or 200
    local reserve=math.max(0,math.floor(n(settings.Reserve,0)))
    -- If the aquarium is full but a better fish is waiting, equip it before selling anything.
    local weakest=math.huge
    for _,f in ipairs(d.Fish) do if f.Eq and not f.EggItem then weakest=math.min(weakest,income(f)) end end
    if bag[1] and bag[1].inc>weakest*1.001 then return nil end
    local count,candidate,total=0,nil,0
    for i=#bag,reserve+1,-1 do
        local x=bag[i]; local v=progression.saleValue(x.f)
        if x.f.Id~=nil and x.inc>0 and v>0 and not protected(x.f) then
            count=count+1; total=total+v; candidate=candidate or x
        end
    end
    if not candidate then return nil end
    local pressure=#d.Fish>=limit-10
    local funding=progression.saleFundingGoal(d,total,ips,zi,cap)
    local reason=pressure and 'inventory capacity' or count>=6 and 'surplus batch' or funding and ('fund '..funding.name)
    if progression.sellBatch then
        -- A funding-only batch stops as soon as its original purchase is affordable.
        if progression.sellFunding then
            local cash=n(attr('Cash',d.Cash),n(d.Cash))
            if cash*(1-settings.CashReserve/100)>=progression.sellFunding.cost then return nil end
            reason=progression.sellReason
        elseif count<=1 and not pressure then return nil
        else reason=progression.sellReason or reason end
    end
    if not reason then return nil end
    return candidate.f,reason,count,total,(not pressure and count<6) and funding or nil
end
function progression.endSaleBatch(reason)
    if progression.sellBatch then log('SELL_BATCH',reason or 'Inventory review complete') end
    progression.sellBatch=false; progression.sellUntil=0; progression.sellReason=nil; progression.sellFunding=nil
end
local function sell(d,bag,eq,slots,preview,ips,zi,cap)
    local f,reason,count,total,funding=progression.sellCandidate(d,bag,eq,slots,ips,zi,cap)
    if not f then
        if not preview then progression.endSaleBatch() end
        return false
    end
    if preview then return allowed('sell-one') end
    if progression.sellBatch and os.clock()>=(progression.sellUntil or 0) then
        progression.endSaleBatch('Batch time limit reached'); backoff('sell-one',30); return false
    end
    if not allowed('sell-one') then
        if progression.sellBatch and (cooldowns['sell-one'] or 0)-os.clock()<=1.1 then status('ECONOMY','Finishing surplus sale batch'); return true end
        progression.endSaleBatch('Sale retry cooldown'); return false
    end
    local id=f.Id; local name=tostring(((Config.Fish or {})[f.F] or {}).Name or f.F or id)
    local value=progression.saleValue(f)
    if not progression.sellBatch then
        progression.sellUntil=os.clock()+25; progression.sellReason=reason; progression.sellFunding=funding
        log('SELL_BATCH',reason..' | '..count..' eligible | estimated $'..fmt(total))
    end
    progression.sellBatch=true
    if action('sell-one','Sell surplus '..name,{'Sell',id},function(now) return now and type(now.Fish)=='table' and not fishBy(now,id) end) then
        if pending and pending.key=='sell-one' then pending.saleValue=value; pending.saleName=name end
        return true
    end
    progression.endSaleBatch('Sale request not started'); return false
end
function progression.barOffer(d)
    local aq,props=ownedPlot(); local bar=props and props:FindFirstChild('PullUpBar'); local pad=bar and bar:FindFirstChild('UpgradePad')
    local level=math.max(n(attr('BarLevel',d.BarLevel)),n(d.BarLevel)); local cost=n(pad and pad:GetAttribute('Cost'),math.huge)
    local cash=n(attr('Cash',d.Cash),n(d.Cash))
    if not (settings.Upgrades and settings.Training and aq and pad and level<#(Config.BarPower or {}) and cost>0 and cost<=cash*(1-settings.CashReserve/100) and allowed('buy-bar')) then return end
    return level,cost
end
function progression.buyBar(d)
    if not isTraining() or attr('TutorialActive',false) or d.Tut==false then return false end
    local level,cost=progression.barOffer(d); if not level then return false end
    log('BAR_OFFER','Cash upgrade Lv '..level..' -> '..(level+1)..' | cost '..fmt(cost))
    return send('buy-bar','Upgrade training bar during training','ShopUpgradeBar',{},function(now)
        return n(attr('BarLevel',0))>level or (now and n(now.BarLevel)>level)
    end,4)
end
local function train(d)
    local aq,props=ownedPlot(); local bar=props and props:FindFirstChild('PullUpBar'); local part=bar and bar:FindFirstChild('Bar')
    if not aq or not part or not part:IsA('BasePart') then status('WAIT','Owned training bar not streamed'); return end
    if not allowed('train-start') then return end
    local _,h,r=character(); if not r then return end
    -- Try the actual bar contact point if a normal-height arrival does not start training.
    local name='Training bar'
    if lastArrival and lastArrival.name==name and os.clock()-lastArrival.at>2.5 then
        trainingApproach=(trainingApproach+1)%3; lastArrival=nil
        log('TRAIN_RETRY','Native training not active; approach '..trainingApproach)
    end
    local target=groundAt(part)
    if trainingApproach==1 then target=part.Position-Vector3.new(0,1,0)
    elseif trainingApproach==2 then target=part.Position end
    if travel(target,name,0.6) then status('TRAIN','Waiting for native bar contact') end
end
local function trainingTick(d,zi,z,cap,nextP,power,eq,slots)
    if not trainingStart then trainingApproach=0; lastArrival=nil; trainingStart=os.clock(); trainIntentUntil=0; trainingPower=power; trainingLevel=n(d.TrainLevel); lastTrainSample=os.clock(); lastTrainPower=power; cancelMove(); log('TRAIN','Training started') end
    local dt=os.clock()-lastTrainSample
    if dt>=3 then local rate=(power-lastTrainPower)/dt; if rate>0 then trainingRate=trainingRate and trainingRate*0.7+rate*0.3 or rate end; lastTrainSample=os.clock(); lastTrainPower=power end
    local t=gui:FindFirstChild('FishTrain'); local tap=t and t:FindFirstChild('Tap')
    if settings.AutoBonus and tap and visible(tap) and os.clock()-lastBonus>1.2 then if click(tap) then lastBonus=os.clock(); log('BONUS','Native training bonus tap') end end
    local elapsed=os.clock()-trainingStart; local tutorial=attr('TutorialActive',false)==true or d.Tut==false
    if not tutorial and progression.unexpectedTraining then
        if not pending then action('stop-train','Exit unintended training',{'StopTrain'},function() return not isTraining() end,5) end
        return
    end
    if not tutorial and elapsed>=0.6 and progression.buyBar(d) then return end
    local need=n(attr('TrainNeed',1),1); local xp=n(attr('TrainXP',d.TrainXP)); local nearLevel=xp>=need*0.8
    local ok,initial=pcall(Config.ZoneFloat,trainingPower*mult(d)); initial=ok and n(initial,z) or z
    local milestone=math.floor(initial*3)<math.floor(z*3)
    local stop=tutorial and n(attr('TrainLevel',d.TrainLevel))>=3 or (not tutorial and ((not settings.Training) or (canFish() and ((eq<slots and elapsed>=6) or (milestone and elapsed>=8))) or (not reelBlocked and (elapsed>=settings.TrainingSeconds and not nearLevel or elapsed>=settings.TrainingSeconds*1.7))))
    if stop then
        if pending then return end
        action('stop-train','Finish training block',{'StopTrain'},function() return not isTraining() end,5)
    else status('TRAIN','Power '..fmt(power)..' | '..string.format('%.1f',trainingRate or 0)..'/s') end
end
local function finishTraining()
    if trainingStart then
        stats.trainSeconds=stats.trainSeconds+os.clock()-trainingStart; trainingStart=nil; lastTrainSample=nil; trainIntentUntil=0
        if progression.unexpectedTraining then
            progression.unexpectedTraining=false; progression.fishExitUntil=os.clock()+0.4; log('MOVE_RECOVERY','Resume fishing after unintended training')
        else lastTrainingEnd=os.clock() end
        log('TRAIN','Training session ended')
    end
end
local function ledge()
    local m=workspace:FindFirstChild('FishMap'); local l=m and m:FindFirstChild('Lobby'); return l and (l:FindFirstChild('ThrowZone') or l:FindFirstChild('ThrowLedge'))
end
local function leaveLedge()
    castIntent=false; release()
    if not leavingAt then leavingAt=os.clock(); log('LEAVE','Exclusive leave requested; casting blocked') end
    status('LEAVE','Leave fishing ledge for next objective')
    local t=gui:FindFirstChild('FishThrow'); local b=t and t:FindFirstChild('LeaveBtn',true)
    if allowed('leave-ledge') then
        backoff('leave-ledge',1.5)
        local protectedState=attr('TutorialActive',false) or attr('SecretCastReady',false) or attr('LuckArmed',false) or secretBusy() or gui:FindFirstChild('FishSecretCast')~=nil
        if protectedState then log('LEAVE_BLOCKED','Tutorial/special cast active; manual completion required'); return end
        local nativeLeave=globals('FishLeaveLedge')
        if type(nativeLeave)=='function' then
            local ok,err=pcall(nativeLeave)
            if ok then log('LEAVE_INPUT','Native FishLeaveLedge called'); return end
            log('LEAVE_ERROR',err)
        end
        if b and click(b) then log('LEAVE_INPUT','Native leave activated')
        else log('LEAVE_BLOCKED','Native leave unavailable; no cast will be issued') end
    end
end
local function cast(d)
    if not ready() or not castIntent or leavingAt or castAt or not canFish() or pending or busyRemote or nativeState()~='bar' then return end
    local t=gui:FindFirstChild('FishThrow'); local bar=t and t:FindFirstChild('Bar'); local tube=bar and bar:FindFirstChild('Tube'); local marker=tube and tube:FindFirstChild('Marker')
    if not marker or not visible(marker) or tube.AbsoluteSize.Y<=0 then return end
    if attr('SecretCastReady',false) or (attr('LuckArmed',false) and (not settings.Lucky or n(attr('LuckBoostThrows',0))<=0)) then status('WAIT','Special cast armed; manual confirmation required'); return end
    local fraction=1-(marker.AbsolutePosition.Y+marker.AbsoluteSize.Y/2-tube.AbsolutePosition.Y)/tube.AbsoluteSize.Y
    if fraction<settings.CastThreshold/100 or os.clock()-lastCastTime<1.2 then return end
    local f=globals('FishThrowNow')
    if type(f)~='function' then if allowed('cast-api') then log('CAST_BLOCKED','Native FishThrowNow unavailable'); backoff('cast-api',5) end; return end
    local zi,_,cap=zoneInfo(d); local food=(Config.FoodById or {})[d.Food]
    local signature=tostring(d.Food)..':'..zi..':'..cap
    if progression.foodSignature~=signature then
        progression.foodSignature=signature
        log('FOOD_ACTIVE',tostring(food and food.Name or d.Food)..' | zone '..zi..' | target rank '..math.min(cap,foodRank(zi,food))..'/'..cap)
    end
    captureReelBaseline(true)
    lastCastTime=os.clock(); castIntent=false
    castAt=lastCastTime; castCount=n(d.Caught); castIdleAt=nil; castSnapshot={}
    for _,fish in pairs(d.Fish or {}) do if type(fish)=='table' and fish.Id~=nil then castSnapshot[fish.Id]=true end end
    local ok,err=pcall(f)
    if ok then stats.casts=stats.casts+1; log('CAST','Native cast requested at '..string.format('%.1f%%',fraction*100))
    else castAt=nil; castSnapshot=nil; log('CAST_ERROR',err); backoff('cast-api',3) end
end
local reelLastX,reelLastT,reelVelocity,reelLastCenter,reelZoneVelocity=nil,nil,0,nil,0
local reelSeen=false
function reelDiscovery.motionWatch(now,center,half,down)
    local w=reelDiscovery.watch
    if not w then w={direction=down,anchor=center,at=now,rearms=0}; reelDiscovery.watch=w end
    local sign=down and 1 or -1
    if w.direction~=down then w.direction=down; w.anchor=center; w.at=now end
    local delta=(center-w.anchor)*sign
    local atEdge=down and center>=1-half-0.025 or not down and center<=half+0.025
    if delta>=0.025 then
        w.anchor=center; w.at=now; w.rearms=0
        return 'moving'
    end
    if atEdge then w.anchor=center; w.at=now; return 'edge' end
    if now-w.at>=0.85 then
        w.anchor=center; w.at=now
        if w.rearms<2 then w.rearms=w.rearms+1; return 'rearm' end
        return 'failed'
    end
    return 'waiting'
end
local function reelTick()
    local g=gui:FindFirstChild('FishCatch'); local root=g and g:FindFirstChild('Root'); local slot=root and root:FindFirstChild('BarSlot'); local bar=slot and slot:FindFirstChild('Bar'); local zone=bar and bar:FindFirstChild('Zone'); local fish=bar and bar:FindFirstChild('Fish')
    if not (g and g.Enabled and zone and fish and bar.AbsoluteSize.X>0 and visible(zone) and visible(fish)) then
        if reelSeen then log('REEL_END','Native catch interface closed'); reelDiscovery.pair=nil; reelDiscovery.baseline=nil; reelDiscovery.heapBase=nil end
        release(); reelBinding=nil; reelScanAt=0; reelLastX=nil; reelLastCenter=nil; reelSeen=false; reelDiscovery.watch=nil; reelUnboundAt=nil; reelResponseAt=nil; reelResponseCenter=nil; reelPrimeUntil=nil; reelVerified=false; reelRejected={}; reelRearms=0; return false
    end
    if reelBlocked then release(); return true end
    if not reelSeen then reelDiscovery.pair=nil; reelDiscovery.scanCount=0; reelSeen=true; reelDiscovery.watch=nil; reelReason=nil; reelResponseAt=nil; reelResponseCenter=nil; reelVerified=false; reelRejected={}; reelRearms=0; log('REEL_START','Native catch interface visible; binding held input') end
    local width=bar.AbsoluteSize.X; local x=(fish.AbsolutePosition.X+fish.AbsoluteSize.X/2-bar.AbsolutePosition.X)/width
    local center=(zone.AbsolutePosition.X+zone.AbsoluteSize.X/2-bar.AbsolutePosition.X)/width
    local now=os.clock()
    if reelLastX and reelLastCenter and now>reelLastT and now-reelLastT<0.5 then
        local dt=now-reelLastT
        reelVelocity=reelVelocity*0.72+math.clamp((x-reelLastX)/dt,-4,4)*0.28
        reelZoneVelocity=reelZoneVelocity*0.72+math.clamp((center-reelLastCenter)/dt,-4,4)*0.28
    else reelVelocity=0; reelZoneVelocity=0 end
    reelLastX,reelLastCenter,reelLastT=x,center,now
    local error=x-center+reelVelocity*0.12-reelZoneVelocity*0.18
    local dead=math.max(0.012,zone.AbsoluteSize.X/width*0.045)
    local want=holding; if error>dead then want=true elseif error< -dead then want=false end
    if reelBinding and reelBinding.focusOnly and not focused() then
        release(); reelBinding=nil; reelResponseAt=nil; reelResponseCenter=nil; reelUnboundAt=nil
    end
    if bindReel() and hold((reelPrimeUntil and now<reelPrimeUntil) or want) then
        reelUnboundAt=nil
        local half=zone.AbsoluteSize.X/width/2
        local result=reelDiscovery.motionWatch(now,center,half,holding)
        if result=='moving' and holding and not reelVerified then
            reelVerified=true; reelFailures=0; log('REEL_RESPONSE','Capture zone moved right during sustained hold')
        elseif result=='rearm' then
            local binding=reelBinding; local wasHolding=holding
            -- Explicit up followed by down on the next frame if the controller still wants to hold.
            if wasHolding then release() else pcall(binding.up,keyInput(Enum.KeyCode.Space),false) end
            log('REEL_REARM','No meaningful '..(wasHolding and 'right' or 'left')..' movement; reassert input')
        elseif result=='failed' then
            local id=reelBinding.id or 'native'; release(); reelRejected[id]=true; reelBinding=nil; reelScanAt=0; reelResponseAt=nil; reelResponseCenter=nil; reelUnboundAt=nil; reelVerified=false; reelDiscovery.watch=nil
            if id=='native-direct' or id=='native-fire' then reelNeedsFocus=false end
            log('REEL_MODE_FAIL',id..' stalled after rearming; trying next input mode')
        end
    elseif reelNeedsFocus and not focused() then
        reelUnboundAt=reelUnboundAt or now
        if allowed('reel-focus') then log('REEL_WAIT_FOCUS','No verified background input; no desktop input sent'); backoff('reel-focus',3) end
        if now-reelUnboundAt>=6 then blockFishing('Background input backend unavailable') end
    else
        reelUnboundAt=reelUnboundAt or now
        if now-reelUnboundAt>=6 then blockFishing('No usable held-input backend') end
    end
    if allowed('reel-telemetry') then
        local progress=root:FindFirstChild('Progress'); local fill=progress and progress:FindFirstChild('Fill')
        local pct=fill and progress.AbsoluteSize.X>0 and 100*fill.AbsoluteSize.X/progress.AbsoluteSize.X or -1
        log('REEL',string.format('fish %.3f | zone %.3f | progress %s | hold=%s | bound=%s | focus=%s',x,center,(pct>=99.9 and not reelVerified) and 'initializing' or string.format('%.0f%%',pct),tostring(holding),tostring(reelBinding~=nil),tostring(focused())))
        backoff('reel-telemetry',1)
    end
    return true
end
function progression.secretTick(d,state)
    local screen=gui:FindFirstChild('FishSecretCast')
    local sc=globals('FishSecretCast')
    local busy=secretBusy()
    local armed=attr('SecretCastReady',false)==true
    local catchGui=gui:FindFirstChild('FishCatch')
    if not screen and catchGui and catchGui.Enabled then return false end
    if not screen and not busy and not (armed and state=='bar') then
        progression.secretGui=nil; progression.secretTracked=false; return false
    end
    castIntent=false; cancelMove(); release(); leavingAt=nil
    if not settings.Secret then status('WAIT','Secret Cast active; automatic stop disabled'); return true end
    if not progression.secretTracked then
        progression.secretTracked=true; progression.secretAt=os.clock(); log('SECRET_START','Native special cast detected')
        if not castAt then
            captureReelBaseline(true)
            castAt=os.clock(); castCount=n(d.Caught); castIdleAt=nil; castSnapshot={}
            for _,fish in pairs(d.Fish or {}) do if type(fish)=='table' and fish.Id~=nil then castSnapshot[fish.Id]=true end end
        end
    end
    if screen then
        if progression.secretGui~=screen then progression.secretGui=screen; progression.secretTapAt=0; progression.secretAt=os.clock() end
        if type(sc)=='table' and sc._wheelStopping then status('SECRET','Native reels stopping'); return true end
        if os.clock()-progression.secretAt>=0.8 and os.clock()-progression.secretTapAt>=2 then
            local match,count=nil,0
            for _,obj in ipairs(screen:GetChildren()) do
                if obj:IsA('TextButton') and obj.Text=='' and obj.BackgroundTransparency==1 and obj.ZIndex==0 and obj.Size==UDim2.fromScale(1,1) and visible(obj) and obj.Active then match=obj; count=count+1 end
            end
            progression.secretTapAt=os.clock()
            if count==1 and click(match) then log('SECRET_TAP','Native stop control activated; no result selection')
            else log('SECRET_WAIT','Unique native stop control unavailable; awaiting manual action') end
        end
        status('SECRET','Waiting for native reel results'); return true
    end
    if armed and not busy and state=='bar' and type(sc)=='table' and type(sc.Run)=='function' and os.clock()-progression.secretRunAt>=10 then
        progression.secretRunAt=os.clock(); task.spawn(function() local ok,err=pcall(sc.Run); if not ok then log('SECRET_ERROR',err) end end)
        log('SECRET_RUN','Continue already armed native cast')
    end
    status('SECRET','Complete native special cast sequence'); return true
end
local function fishingTick(d,state)
    if castAt or (state=='bar' and leavingAt) then return end
    if os.clock()<progression.fishExitUntil then status('WAIT','Waiting for training exit to settle'); return end
    if not canFish() then castIntent=false; status('WAIT','Fishing unavailable; manual catch or training fallback'); return end
    if state=='bar' then ledgeReset=false; lastArrival=nil; cancelMove(); castIntent=true; status('FISH','Waiting for high-power cast'); cast(d); return end
    if state=='locked' or state=='flight' or secretBusy() then status('FISH','Native cast / catch in progress'); return end
    local l=ledge(); if not l or not l:IsA('BasePart') then status('WAIT','Fishing ledge not streamed'); return end
    local _,h,r=character(); if not r then return end
    local half=l.Size/2
    -- Matches the native onLedge bounds, including the root standing height.
    local center=l.CFrame:PointToWorldSpace(Vector3.new(0,half.Y+standingHeight(h,r),0))
    if lastArrival and lastArrival.name=='Fishing ledge' and os.clock()-lastArrival.at>3 then
        ledgeReset=true; lastArrival=nil; log('LEDGE_RETRY','No native cast meter; exit and re-enter zone')
    end
    if ledgeReset then
        local outside=l.CFrame:PointToWorldSpace(Vector3.new(0,half.Y+standingHeight(h,r),-half.Z-7))
        if travel(outside,'Ledge reset',0.6) then ledgeReset=false; lastArrival=nil; backoff('travel:Fishing ledge',0.6) end
        return
    end
    if travel(center,'Fishing ledge',0.6) then status('FISH','Waiting for native cast meter at ledge') end
end
function progression.eggCandidate(d)
    if not settings.Eggs or attr('EggHatching',false) then return nil end
    local aq=ownedPlot(); if not aq then return nil end
    local eggs=aq:FindFirstChild('Eggs'); local active=false
    for _,egg in ipairs(eggs and eggs:GetChildren() or {}) do
        if egg:IsA('BasePart') and egg:GetAttribute('Owner')==player.UserId then
            active=true
            local start,dur=egg:GetAttribute('Start'),egg:GetAttribute('Dur') or 300
            local prompt=egg:FindFirstChild('HatchPrompt',true)
            if type(start)=='number' and type(dur)=='number' and dur>0 and workspace:GetServerTimeNow()>=start+dur and not egg:GetAttribute('Hatching') and prompt and prompt:IsA('ProximityPrompt') and prompt.Enabled and type(fireproximityprompt)=='function' and allowed('hatch-egg') then return 'hatch',egg,prompt end
        end
    end
    if active or not allowed('place-egg') then return nil end
    for _,f in ipairs(d.Fish or {}) do if f.EggItem and f.Id and not f.Eq and n(f.Count,1)>0 then
        local water=aq:FindFirstChild('Water'); if water and water:IsA('BasePart') then return 'place',f,water end
    end end
end
function progression.eggTick(d)
    if attr('EggHatching',false) then status('EGG','Native hatch animation'); cancelMove(); return true end
    local wait=progression.eggWait
    if wait then
        if not wait.egg.Parent or wait.egg:GetAttribute('Hatching') then progression.eggWait=nil; backoff('hatch-egg',8); log('EGG','Native hatch confirmed'); return true end
        if os.clock()<wait.deadline then status('EGG','Waiting for hatch confirmation'); return true end
        progression.eggWait=nil; backoff('hatch-egg',60); log('EGG','Hatch not confirmed; continue normal progression'); return false
    end
    local kind,obj,target=progression.eggCandidate(d); if not kind then return false end
    local _,h,r=character(); if not r then return false end
    if kind=='hatch' then
        local parent=target.Parent; local pos=parent:IsA('Attachment') and parent.WorldPosition or parent:IsA('BasePart') and parent.Position or obj.Position
        if (r.Position-pos).Magnitude>math.max(2,target.MaxActivationDistance-2) then travel(groundAt(obj),'Egg hatch',1); return true end
        local ok=pcall(fireproximityprompt,target)
        if ok then progression.eggWait={egg=obj,deadline=os.clock()+8}; status('EGG','Hatch owned ready egg'); return true end
        backoff('hatch-egg',60); return false
    end
    local rel=target.CFrame:PointToObjectSpace(r.Position); local half=target.Size/2
    local edge=Vector3.new(math.max(math.abs(rel.X)-half.X,0),0,math.max(math.abs(rel.Z)-half.Z,0)).Magnitude
    if edge>20 then travel(groundAt(target),'Egg placement',1); return true end
    local id,count=obj.Id,n(obj.Count,1)
    return send('place-egg','Place owned egg','PlaceEgg',{id},function(now)
        local f=fishBy(now,id); return now and (not f or n(f.Count,1)<count)
    end,8)
end
local function eventSummary(zi)
    local active={}; if not settings.Events then return '' end
    local now=workspace:GetServerTimeNow()
    if workspace:GetAttribute('XmasActive')==true and n(workspace:GetAttribute('XmasEnd'))>now then active[#active+1]='Christmas' end
    local rain=workspace:GetAttribute('RainType'); if type(rain)=='string' and rain~='' and n(workspace:GetAttribute('RainEnd'))>now then active[#active+1]=rain end
    if (zi or 1)>=11 and workspace:GetAttribute('EventActive')==true and n(workspace:GetAttribute('EventEnd'))>now then active[#active+1]='Titan' end
    return table.concat(active,', ')
end
local function planner(d,eq,slots,zi,z,cap,nextP,power)
    if not canFish() then return settings.Training and 'train' or 'idle' end
    if not settings.Training then return 'fish' end
    if eq<slots then return 'fish' end
    local discovered=0; local zone=Config.Zones[zi]
    for _,f in ipairs(zone and zone.fish or {}) do if (d.Index or {})[f.Id] then discovered=discovered+1 end end
    if trainIntentUntil>os.clock() then return 'train' end
    if os.clock()-lastTrainingEnd>=12 and progression.barOffer(d) then return 'train' end
    if settings.Events and eventSummary(zi)~='' then return 'fish' end
    local gap=nextP-power; local rate=trainingRate or math.max(1,n((Config.BarPower or {})[n(d.BarLevel)],1)*0.8)
    local eta=gap>0 and gap/rate or math.huge
    local catches=math.max(0,n(d.Caught)-lastCatchPlan)
    if os.clock()-lastTrainingEnd<12 then return 'fish' end
    if eta<=math.min(settings.TrainingSeconds,math.max(8,castCycle*0.7)) then return 'train' end
    if settings.Discovery and cap>=6 and discovered<(Config.UNLOCK_SPECIES or 5) and catches<5 then return 'fish' end
    if eta<=settings.TrainingSeconds*1.5 and catches>=1 then return 'train' end
    if catches>=3 or (lastDecision=='train' and not trainingStart and lastTrainingEnd==0) then return 'train' end
    return 'fish'
end
local function setLabel(l,text)
    if not l then return end
    if type(l)=='table' or typeof(l)=='table' then
        for _,m in ipairs({'Set','SetText','SetValue','Update'}) do
            if type(l[m])=='function' then if pcall(l[m],l,text) then return end end
        end
    end
end
local function updateLabels(d,eq,slots,ips,zi)
    setLabel(labelStatus,activity..' | '..detail)
    setLabel(labelEconomy,'$'..fmt(attr('Cash',d.Cash))..' | +'..fmt(ips)..'/s | '..eq..'/'..slots..' fish')
    setLabel(labelStats,'Zone '..zi..' | Power '..fmt(attr('Power',d.Power))..' | Catches '..stats.catches..' | Sold '..stats.sales)
end
local function tick()
    if not ready() then release(); return end
    expireRequests()
    if reelBlocked and os.clock()>=reelRetryAt and nativeState()~='flight' then
        reelBlocked=false; reelUnboundAt=nil; reelScanAt=0; trainIntentUntil=0; log('REEL_RETRY','Retry window opened')
    end
    local d=data(); if not d or type(d.Fish)~='table' then status('WAIT','Waiting for FishState'); return end
    if not progression.planInitialized then lastCatchPlan=n(d.Caught); progression.planInitialized=true end
    local c,h,r=character(); if not r then release(); status('WAIT','Character unavailable'); return end
    local fish,eq,bag,ips,slots=inventory(d)
    local zi,z,cap,nextP,power=zoneInfo(d)
    updateLabels(d,eq,slots,ips,zi)
    local state=nativeState(); if state~=lastState then log('NATIVE',tostring(lastState)..' -> '..tostring(state)); lastState=state; lastStateAt=os.clock() end
    if progression.secretTick(d,state) then return end
    if attr('EggHatching',false) then castIntent=false; cancelMove(); status('EGG','Native hatch animation'); return end
    if leavingAt then
        castIntent=false
        if state=='bar' then
            if os.clock()-leavingAt>12 and allowed('leave-warning') then log('LEAVE_TIMEOUT','Native leave has not completed; keeping cast blocked'); backoff('leave-warning',15) end
            leaveLedge(); return
        end
        log('LEAVE_CONFIRMED','Native state '..tostring(state)); leavingAt=nil
    end
    if castAt then
        local delta=n(d.Caught)-n(castCount)
        local fresh=0
        for _,fish in pairs(d.Fish or {}) do if type(fish)=='table' and fish.Id~=nil and castSnapshot and not castSnapshot[fish.Id] then fresh=fresh+1 end end
        if delta>0 or fresh>0 then
            stats.catches=stats.catches+math.max(delta,fresh); local dur=os.clock()-castAt
            castCycle=castCycle*0.8+dur*0.2; log('CATCH','Confirmed '..math.max(delta,fresh)..' new fish in '..string.format('%.2fs',dur)); castAt=nil; castSnapshot=nil; castIdleAt=nil
        elseif state=='idle' or (state=='bar' and os.clock()-castAt>2.5) then
            castIdleAt=castIdleAt or os.clock()
            if os.clock()-castIdleAt<2 then castIntent=false; status('WAIT','Waiting for catch synchronization'); return end
            stats.failures=stats.failures+1; log('CATCH','Cast ended without confirmed catch; state='..state)
            local fail=globals('FishLastThrowFail'); local recover=globals('FishLastRecover')
            if type(fail)=='table' and n(fail.t)>=castAt then log('CAST_REJECT',tostring(fail.why)) end
            if type(recover)=='table' and n(recover.t)>=castAt then log('NATIVE_RECOVER',tostring(recover.why)) end
            castAt=nil; castSnapshot=nil; castIdleAt=nil
        else castIdleAt=nil end
    end
    local reveal=gui:FindFirstChild('FishReveal')
    if reveal and reveal.Enabled then
        castIntent=false
        if os.clock()-lastReveal>2 then lastReveal=os.clock(); if skipReveal() then log('REVEAL','Native reveal continue') end end
        return
    end
    if state~='bar' or pending or busyRemote or isTraining() then castIntent=false end
    if pendingTick() then return end
    if isTraining() then
        if not trainingStart and lastDecision=='fish' and not (attr('TutorialActive',false) or d.Tut==false) and canFish() then
            progression.unexpectedTraining=true; progression.routePad=math.min(22,progression.routePad+2); log('MOVE_MISMATCH','Unexpected training after fishing or travel')
        end
        trainingTick(d,zi,z,cap,nextP,power,eq,slots); return
    else finishTraining() end
    if state=='locked' or state=='flight' or secretBusy() or (gui:FindFirstChild('FishCatch') and gui.FishCatch.Enabled) then
        cancelMove(); status('FISH','Complete native fishing sequence'); if os.clock()-lastStateAt>120 then status('RECOVERY','Native fishing stalled; waiting for client recovery') end; return
    end
    if castAt then castIntent=false; status('WAIT','Waiting for native cast transition'); return end
    if busyRemote then status('WAIT','Previous request still in progress'); return end
    if movement and state=='idle' then return end
    local tut=attr('TutorialActive',false)==true or d.Tut==false
    if tut then
        if eq==0 and #bag>0 and manageAquarium(d,fish,eq,bag,slots) then return end
        if n(d.Caught)==0 then
            if canFish() then fishingTick(d,state) else status('WAIT','Tutorial requires first catch; manual catch or automatic retry') end
            return
        end
        if n(d.TrainLevel)<3 then
            if state=='bar' then leaveLedge(); return end
            train(d); return
        end
        -- Native tutorial shop gates determine required purchases. Do not guess premium steps.
        if state=='bar' then fishingTick(d,state); return end
        if n(d.Rod,1)<2 or not (d.Foods or {}).Carrot then
            local want=not (d.Foods or {}).Carrot and (Config.FoodById or {}).Carrot or nil
            if want and n(want.Price,math.huge)<=n(d.Cash) and action('buy-tutorial-food','Tutorial food',{'BuyFood',want.Id},function(now) return now and (now.Foods or {})[want.Id] end) then return end
            local rod=Config.Rods[2]
            if n(d.Rod,1)<2 and rod and n(rod.Price,math.huge)<=n(d.Cash) and action('buy-tutorial-rod','Tutorial rod',{'Rod',2},function(now) return now and n(now.Rod)>=2 end) then return end
        end
        fishingTick(d,state); return
    end
    if state=='bar' then
        if attr('LuckArmed',false) then
            if settings.Lucky and n(attr('LuckBoostThrows',0))>0 then fishingTick(d,state) else castIntent=false; status('WAIT','Lucky cast armed; complete it manually') end
            return
        end
        local plan=planner(d,eq,slots,zi,z,cap,nextP,power)
        local weakest=math.huge; for _,x in ipairs(fish) do if x.f.Eq then weakest=math.min(weakest,x.inc) end end
        local equipNeeded=settings.Aquarium and bag[1] and (eq<slots or bag[1].inc>weakest*1.001) and allowed('equip-best')
        local economyNeeded=false
        if allowed('review-economy') then
            backoff('review-economy',3)
            economyNeeded=upgrades(d,bag,eq,slots,ips,zi,z,cap,nextP,power,true)
                or (settings.Food and allowed('equip-food') and chooseFood(d,zi,cap,false)~=nil)
                or sell(d,bag,eq,slots,true,ips,zi,cap)
                or progression.eggCandidate(d)~=nil
                or (settings.FreeReward and not attr('FreeItemClaimed',false) and not (d.Flags or {}).FreeItem and allowed('claim-free'))
                or (settings.Group and groupEligibility and groupEligibility.inGroup and groupEligibility.fav and not groupEligibility.claimed and not attr('GroupRewardClaimed',false) and allowed('claim-group'))
            if not economyNeeded and settings.Offline and n(attr('OfflineEarned',0))>0 and os.clock()-lastOffline>8 then
                local off=gui:FindFirstChild('OfflinePopupEPC'); local b=off and off:FindFirstChild('Collect',true)
                economyNeeded=b and b:IsA('GuiButton') and visible(b) or false
            end
        end
        if (numUnclaimed(d)>0 and settings.Index and allowed('claim-index')) or equipNeeded or plan=='train' or #fish>=(Config.INV_MAX or 200)-3 or economyNeeded then
            castIntent=false; leaveLedge(); return end
        if canFish() and #fish<(Config.INV_MAX or 200)-3 then fishingTick(d,state) else leaveLedge() end; return
    end
    if reward(d) then return end
    if manageAquarium(d,fish,eq,bag,slots) then return end
    if progression.sellBatch and sell(d,bag,eq,slots,false,ips,zi,cap) then return end
    if progression.eggTick(d) then return end
    if selectOwnedFood(d,zi,cap) then return end
    if upgrades(d,bag,eq,slots,ips,zi,z,cap,nextP,power) then return end
    if sell(d,bag,eq,slots,false,ips,zi,cap) then return end
    if #fish>=(Config.INV_MAX or 200)-3 then
        if settings.Training then lastDecision='train'; train(d) else status('WAIT','Inventory nearly full; review protected fish') end; return
    end
    backoff('review-economy',3)
    local plan=planner(d,eq,slots,zi,z,cap,nextP,power)
    if plan=='train' then
        if lastDecision~='train' or trainIntentUntil<=os.clock() then lastCatchPlan=n(d.Caught); lastDecision='train'; trainIntentUntil=os.clock()+25 end
        train(d)
    elseif plan=='fish' then lastDecision='fish'; fishingTick(d,state)
    else status('IDLE',reelNeedsFocus and not focused() and 'Focus Roblox for fishing' or reelBlocked and 'Fishing retry cooldown; training disabled' or 'No activity selected'); cancelMove() end
end
local function stop()
    progression.secretGui=nil; progression.secretTracked=false; progression.unexpectedTraining=false; progression.fishExitUntil=0; progression.endSaleBatch(); progression.eggWait=nil; progression.routePad=9; progression.planInitialized=false; lastDecision='fish'; lastCatchPlan=n(data() and data().Caught)
    settings.Enabled=false; castIntent=false; reelBlocked=false; reelUnboundAt=nil; reelRetryAt=0; reelFailures=0; reelResponseAt=nil; reelResponseCenter=nil; reelPrimeUntil=nil; reelVerified=false; reelReason=nil; leavingAt=nil; castIdleAt=nil; castSnapshot=nil; trainIntentUntil=0; generation=generation+1; pending=nil; reelDiscovery.heapBase=nil; release(); cancelMove(); restoreCollision(); lastArrival=nil; ledgeReset=false; trainingApproach=0; finishTraining(); castAt=nil; reelBinding=nil; reelScanAt=0
    status('DISABLED','No automated input or actions')
end
local function unload()
    if not alive then return end
    stop(); alive=false
    local rt,gt=remoteToken,groupToken; remoteToken=nil; groupToken=nil; busyRemote=false; cancelThread(rt); cancelThread(gt)
    for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end; table.clear(connections)
    if window then pcall(function() window:Destroy() end) end
    if env.ZentCastForSea and env.ZentCastForSea.Unload==unload then env.ZentCastForSea=nil end
end
env.ZentCastForSea={Unload=unload,Settings=settings,Stats=stats}
local function connect(signal,fn) local c=signal:Connect(fn); connections[#connections+1]=c; return c end
if State.Changed then connect(State.Changed,function() revision=revision+1; lastDataAt=os.clock() end) end
connect(player.CharacterAdded,function() progression.eggWait=nil; progression.endSaleBatch(); progression.secretGui=nil; progression.secretTracked=false; progression.unexpectedTraining=false; progression.fishExitUntil=0; reelDiscovery.heapBase=nil; release(); cancelMove(); restoreCollision(); lastArrival=nil; ledgeReset=false; trainingApproach=0; pending=nil; generation=generation+1; castAt=nil; castSnapshot=nil; castIdleAt=nil; leavingAt=nil; reelBinding=nil; reelScanAt=0; reelResponseAt=nil; reelResponseCenter=nil; reelPrimeUntil=nil; trainingStart=nil; log('RESPAWN','Rebind character') end)
connect(UIS.WindowFocusReleased,function() focus=false; if reelBinding and reelBinding.focusOnly then release(); reelBinding=nil; reelScanAt=0; reelResponseAt=nil; reelResponseCenter=nil end; log('FOCUS','Window unfocused; held input released, native coordinator continues') end)
connect(UIS.WindowFocused,function() focus=true; reelScanAt=0; log('FOCUS','Window focused; held input available, no movement reset') end)

-- Zentynal hub UI
local hubOk,Hub=pcall(function() return loadstring(game:HttpGet(HUB_URL))() end)
if not hubOk or type(Hub)~='table' then unload(); return end
local winOk,win=pcall(function() return Hub.Create({Game='Cast For Sea Monsters'}) end)
if not winOk or not win then unload(); return end
window=win
window:AddGroup('Cast For Sea Monsters')
local function toggle(sec,name,key,noConfig)
    return sec:Toggle({Text=name,Default=settings[key],Callback=function(v)
        settings[key]=v==true
        if key=='Fishing' and not v then release(); reelBinding=nil; castIntent=false end
        if key=='Enabled' then if not v then stop() else generation=generation+1; reelRejected={}; reelDiscovery.scanCount=0; reelDiscovery.pair=nil; reelNeedsFocus=false; reelBlocked=false; reelUnboundAt=nil; reelRetryAt=0; reelFailures=0; status('START','Smart progression enabled') end end
    end})
end
local function slider(sec,name,key,min,max,inc,fmtStr)
    return sec:Slider({Text=name,Min=min,Max=max,Default=settings[key],Increment=inc,Format=fmtStr or '%d',Callback=function(v) settings[key]=n(v,settings[key]) end})
end
local tMain=window:AddTab('Farm','Farm')
local sFarm=tMain:Section('Autofarm','Left')
master=toggle(sFarm,'Smart Farm','Enabled',true); toggle(sFarm,'Fishing','Fishing'); toggle(sFarm,'Training','Training'); toggle(sFarm,'Aquarium','Aquarium'); toggle(sFarm,'Smart upgrades','Upgrades')
local sStatus=tMain:Section('Status','Right')
labelStatus=sStatus:Label('Disabled'); labelEconomy=sStatus:Label('Waiting for data'); labelStats=sStatus:Label('Waiting for data')
local tEcon=window:AddTab('Economy','Economy')
local sEcon=tEcon:Section('Economy','Left')
toggle(sEcon,'Best useful food','Food'); toggle(sEcon,'Discovery priority','Discovery'); toggle(sEcon,'Smart surplus sales','Sell'); toggle(sEcon,'Protect mutations','ProtectMutations')
local sEcon2=tEcon:Section('Limits','Right')
slider(sEcon2,'Reserve fish','Reserve',0,12,1,'%d'); slider(sEcon2,'Expansion payback','Payback',30,600,15,'%d s'); slider(sEcon2,'Cash reserve','CashReserve',0,50,5,'%d%%')
local tRew=window:AddTab('Rewards','Rewards')
local sRew=tRew:Section('Rewards & events','Left')
toggle(sRew,'Index claims','Index'); toggle(sRew,'Free shop fish','FreeReward'); toggle(sRew,'Offline cash','Offline'); toggle(sRew,'Group reward','Group'); toggle(sRew,'Event awareness','Events')
local sRew2=tRew:Section('Special casts','Right')
toggle(sRew2,'Armed Secret Cast','Secret'); toggle(sRew2,'Armed Lucky Cast','Lucky'); toggle(sRew2,'Use owned eggs','Eggs')
local tOpt=window:AddTab('Tuning','Settings')
local sOpt=tOpt:Section('Tuning','Left')
slider(sOpt,'Tween speed','TweenSpeed',20,100,5,'%d studs/s'); slider(sOpt,'Training block','TrainingSeconds',10,120,5,'%d s'); slider(sOpt,'Cast power target','CastThreshold',80,99,1,'%d%%'); toggle(sOpt,'Training bonus input','AutoBonus')
sOpt:Button({Text='Unload',Callback=unload})
sOpt:Label('Noclip and background mode: automatic.')
Hub.AddSettings(window)
settings.Enabled=false
-- High-frequency work is restricted to the visible native minigame; the economic planner runs at 5 Hz.
connect(Run.Heartbeat,function(dt)
    local moveOk,moveErr=pcall(movementTick)
    if not moveOk then cancelMove(); restoreCollision(); if allowed('move-error') then log('MOVE_ERROR',moveErr); backoff('move-error',3) end end
    if not ready() then release(); return end
    local ok,err=pcall(function() if settings.Fishing then reelTick() else release(); reelBinding=nil end end); if not ok then release(); if allowed('reel-error') then log('REEL_ERROR',err); backoff('reel-error',5) end end
    if castIntent and not leavingAt and not castAt and nativeState()=='bar' and not pending and data() and canFish() and not movement then
        -- Planner controls whether casting is currently appropriate; do not race pending requests.
        if activity=='FISH' and not attr('SecretCastReady',false) and (not attr('LuckArmed',false) or (settings.Lucky and n(attr('LuckBoostThrows',0))>0)) then pcall(cast,data()) end
    end
end)
task.spawn(function()
    while alive do
        if not ready() then pcall(expireRequests) end
        if ready() then local ok,err=pcall(tick); if not ok then release(); cancelMove(); if allowed('tick-error') then log('ERROR',err,true); backoff('tick-error',5) end end end
        task.wait(0.2)
    end
end)
