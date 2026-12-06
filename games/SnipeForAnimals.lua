-- filename: games/SnipeForAnimals.lua
-- Zentynal Hub | Snipe for Animals
-- Engine based on PuckHub Snipe For Animals v2.8 (place 134649509355224, client build 1079).
-- Native reveal observation, natural continuation, resource verification and independent catch cooldown.
-- Uses ordinary client actions; no premium purchases. Optional protected individual animal sales.
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local CS = game:GetService('CollectionService')
local HS = game:GetService('HttpService')
local RunService = game:GetService('RunService')
local Lighting = game:GetService('Lighting')
local InputService = game:GetService('UserInputService')
local TweenService = game:GetService('TweenService')
local PathfindingService = game:GetService('PathfindingService')
local player = Players.LocalPlayer
if game.PlaceId ~= 134649509355224 then warn('[Zentynal Snipe] Unsupported place'); return end
if not game:IsLoaded() then game.Loaded:Wait() end
local env = type(getgenv)=='function' and getgenv() or _G
local key = '__ZENTYNAL_SNIPE_ANIMALS_V3'
local previous = env[key]
-- Stop the old Zentynal Snipe script if it is still running.
if type(env.SnipeForAnimalsHub)=='table' and type(env.SnipeForAnimalsHub.Destroy)=='function' then pcall(env.SnipeForAnimalsHub.Destroy) end
local shared = RS:WaitForChild('Shared',15)
local remotes = RS:WaitForChild('Remotes',15)
local client = player:WaitForChild('PlayerScripts',15)
client = client and client:WaitForChild('Client',15)
if not shared or not remotes or not client then warn('[Zentynal Snipe] Game modules unavailable'); return end
local function mod(parent,name)
    local obj=parent:FindFirstChild(name)
    if not obj or not obj:IsA('ModuleScript') then return nil end
    local ok,result=pcall(require,obj)
    if ok then return result end
end
local Eggs=mod(shared,'Eggs')
local Farm=mod(shared,'Farm')
local Afk=mod(shared,'AfkStation')
local Guns=mod(shared,'GunShop')
local Reach=mod(shared,'ScopeReach')
local Visuals=mod(shared,'GunVisuals')
local Index=mod(shared,'AnimalIndex')
local Quests=mod(shared,'Quests')
local Config=mod(shared,'Config')
local Tutorial=mod(shared,'Tutorial')
local WorldEvent=mod(shared,'WorldEvent')
local Scope=mod(client,'Scope')
local Inventory=mod(client,'Inventory')
local Cutscene=mod(client,'ShotCutscene')
local Hatch=mod(client,'EggHatch')
local Fade=mod(client,'ScreenFade')
local Takeover=mod(client,'Takeover')
if not (Eggs and Farm and Afk and Guns and Reach and Visuals and Scope and Inventory) then
    warn('[Zentynal Snipe] Core module missing; stopped safely'); return
end
local settings={Enabled=true,AutoFire=true,Adaptive=true,Economy=true,Pathfind=true,TweenTravel=true,TweenSpeed=55,RevealRecovery=true,SellAllWeak=true,RecoveryLimit=4,Payback=900,AutoAim=true,LockAimMouse=true,NoDesktopInput=true,AutoContinue=true,AutoSkipSeen=true,TrainToGoal=true,MaxTrainSeconds=360,Hunt=true,Train=true,Boost=true,Equip=true,Hatch=false,BuyDummy=true,BuyGun=true,BuyFarm=true,Index=true,Bounty=true,Offline=true,Chest=true,Collection=false,AutoSell=false,SellBackups=2,SellKeepSpecies=true,SellProtectSpecial=true,SellMaxPercent=50,MaxScope=true,ProtectLucky=true,TrainSeconds=30,HuntSeconds=35,ShotGap=5,Reserve=10,Improve=15,AntiAfk=true}
local defaults=table.clone(settings)
local running=true
local connections={}
local state={status='Ready',last={},blocked={},failures={},retryAt={},epoch=0,action='Idle',lastError='None',offlineAnswered=false,catchEvents={},phase='Hunt',phaseAt=os.clock(),lastCatch=0,catchCount=0,offline=false,offlineRequested=false,inventoryReady=false,attemptedChest=false,ownTraining=false,ownScope=false}
local controls={}
local aimTarget
local aimBind='ZentynalSnipeAim'
local aimBound=false
local aimPreBind=aimBind..'Pre'
local aimCheckBind=aimBind..'Check'
local aimState={}
local Focus={event=nil}
local catchId,catchAt
local goalLabel,dummyLabel
local activeFeature,activeEpoch
local function cancelled()
    return not running or not settings.Enabled or (activeEpoch~=nil and activeEpoch~=state.epoch) or (activeFeature and settings[activeFeature]~=true)
end
local function fail(k,why)
    local count=(state.failures[k] or 0)+1
    state.failures[k]=count; state.lastError=k..": "..tostring(why)
    state.retryAt[k]=os.clock()+math.min(90,2^math.min(count,6))
    if count>=settings.RecoveryLimit then state.retryAt[k]=os.clock()+90 end
end
local function success(k) state.failures[k]=nil; state.retryAt[k]=nil end
local function permitted(k) return (state.retryAt[k] or 0)<=os.clock() end
local window,statusLabel,statsLabel,phaseLabel
-- Never infer desktop focus from mouse position or a successful input call.
-- A focus-loss event is authoritative until a matching gain; unknown is unsafe.
function Focus.active()
    if Focus.event==false then return false end
    local known=false
    for _,probe in pairs({roblox=isrbxactive,window=iswindowactive,game=isgameactive}) do
        if type(probe)=='function' then
            local ok,value=pcall(probe)
            if ok and type(value)=='boolean' then
                if not value then return false end
                known=true
            end
        end
    end
    return Focus.event==true or known
end
function Focus.attach()
    local function listen(name,value)
        local ok,signal=pcall(function() return InputService[name] end)
        if ok and signal then
            local connected,c=pcall(function() return signal:Connect(function()
                Focus.event=value
            end) end)
            if connected then connections[#connections+1]=c end
        end
    end
    listen('WindowFocused',true); listen('WindowFocusReleased',false)
end
-- Suppress only the native scope's mouse rotation, not desktop input.
-- The native Scope step reads this shared sensitivity every frame.
local mouseSaved,mouseLocked=nil,false
local function releaseAimMouse()
    if not mouseLocked then return end
    local original=mouseSaved
    mouseLocked=false; mouseSaved=nil
    pcall(function() if Visuals.Scope.Sensitivity==0 then Visuals.Scope.Sensitivity=original end end)
end
local function lockAimMouse()
    if not settings.LockAimMouse or not settings.AutoAim then return end
    if mouseLocked then
        -- Reassert before each native scope frame; preserve an external change.
        pcall(function()
            local v=Visuals.Scope.Sensitivity
            if type(v)=='number' and v~=0 then mouseSaved=v; Visuals.Scope.Sensitivity=0 end
        end)
        return
    end
    local ok,original=pcall(function()
        local v=Visuals.Scope.Sensitivity
        assert(type(v)=='number','Invalid scope sensitivity')
        Visuals.Scope.Sensitivity=0
        return v
    end)
    if ok then mouseSaved=original; mouseLocked=true
    end
end
local function clearAim()
    aimTarget=nil
    aimState={}
    releaseAimMouse()
end
local function status(msg)
    if state.status~=msg then state.status=msg end
end
local function attr(name,default)
    local v=player:GetAttribute(name); if v==nil then return default end; return v
end
local function n(v,d) return type(v)=='number' and v==v and v>=0 and v<math.huge and v or d or 0 end
local function connect(name,fn)
    local r=remotes:FindFirstChild(name)
    if r and r:IsA('RemoteEvent') then connections[#connections+1]=r.OnClientEvent:Connect(fn) end
end
local function send(name,...)
    if cancelled() then return false end
    local r=remotes:FindFirstChild(name)
    if not r or not r:IsA('RemoteEvent') then return false end
    local ok,err=pcall(r.FireServer,r,...)
    return ok
end
local function ready(k,seconds)
    return permitted(k) and os.clock()-(state.last[k] or -math.huge)>=seconds
end
local function attempt(k,seconds,name,...)
    if not ready(k,seconds) then return false end
    state.last[k]=os.clock()
    return send(name,...)
end
local function waitFor(fn,timeout)
    local deadline=os.clock()+timeout
    repeat
        if cancelled() then return false end
        local ok,result=pcall(fn)
        if ok and result then return true end
        task.wait(0.1)
    until os.clock()>=deadline
    return false
end
local function inv()
    local s=Inventory.state
    if type(s)=='table' and type(s.Pets)=='table' and n(s.MaxEquipped)>0 then state.inventoryReady=true; return s end
end
local function equipped(s)
    local count,cash=0,0
    for _,p in ipairs(s.Pets) do if p.Equipped==true then count=count+1; cash=cash+n(p.Cash) end end
    return count,cash
end
local function petSignature(s)
    local a={}
    for _,p in ipairs(s.Pets) do a[#a+1]=tostring(p.Id)..':'..tostring(p.Equipped)..':'..tostring(p.Cash) end
    table.sort(a); return table.concat(a,',')
end
local function root()
    local c=player.Character
    local h=c and c:FindFirstChildOfClass('Humanoid')
    local r=c and c:FindFirstChild('HumanoidRootPart')
    if h and r and h.Health>0 then return r,h end
end
local function cancelTravel()
    local tween=state.travelTween; state.travelTween=nil
    if tween then pcall(tween.Cancel,tween) end
end
local function moveImpl(pos,timeout)
    local r,h=root(); if not r or cancelled() then return false end
    local function arrived(p)
        local rr=root(); if not rr then return false end
        local delta=rr.Position-p
        return Vector3.new(delta.X,0,delta.Z).Magnitude<=2.8 and math.abs(delta.Y)<=7
    end
    if arrived(pos) then state.travelMethod='Already at destination'; return true end
    local deadline=os.clock()+(timeout or 12)
    local function walk(p,t)
        if cancelled() or not root() or Scope.isActive() or attr('AfkTraining',false) or attr('CutsceneQuiet') then return false end
        state.travelMethod='Walk'; h:MoveTo(p)
        return waitFor(function() return arrived(p) end,math.max(0.1,math.min(t,deadline-os.clock())))
    end
    -- Grounded tween movement: no anchoring, noclip, forced network ownership or vertical flight.
    -- Abort when the native scope/training transition owns the character.
    local function tweenTo(p)
        local rr,hh=root(); if not rr or rr~=r or cancelled() then return false end
        local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={player.Character}; params.RespectCanCollide=true
        local ground=workspace:Raycast(p+Vector3.new(0,12,0),Vector3.new(0,-32,0),params)
        if not ground then return false end
        local target=Vector3.new(p.X,ground.Position.Y+hh.HipHeight+rr.Size.Y/2,p.Z)
        local delta=target-rr.Position; local distance=delta.Magnitude
        if distance<0.5 then return true end
        if math.abs(delta.Y)>6 or workspace:Raycast(rr.Position,delta,params) then return false end
        -- Sample the ground along the route; avoid tweening across voids or large drops.
        for i=1,math.ceil(distance/5) do
            local sample=rr.Position:Lerp(target,math.min(1,i*5/distance))
            local floor=workspace:Raycast(sample+Vector3.new(0,5,0),Vector3.new(0,-12,0),params)
            if not floor or math.abs(sample.Y-floor.Position.Y-hh.HipHeight-rr.Size.Y/2)>3 then return false end
        end
        local duration=distance/math.clamp(n(settings.TweenSpeed,55),20,90)
        if duration>deadline-os.clock() then return false end
        hh:MoveTo(rr.Position); cancelTravel()
        local cf=CFrame.new(target)*(rr.CFrame-rr.Position)
        local tw=TweenService:Create(rr,TweenInfo.new(math.max(0.08,duration),Enum.EasingStyle.Linear),{CFrame=cf})
        state.travelTween=tw; local start=rr.Position; local began=os.clock(); local initialLine=attr('OnScopeLine',false)
        state.travelMethod='Tween'; tw:Play()
        while os.clock()-began<duration+0.4 do
            local live=root()
            if cancelled() or live~=rr or state.travelTween~=tw then cancelTravel(); return false end
            if Scope.isActive() or attr('AfkTraining',false) or attr('CutsceneQuiet') or (not initialLine and attr('OnScopeLine',false)) or (WorldEvent and WorldEvent.active()) then
                cancelTravel(); return arrived(p) or Scope.isActive() or attr('AfkTraining',false) or attr('OnScopeLine',false)
            end
            if arrived(p) then cancelTravel(); return true end
            local expected=start:Lerp(target,math.clamp((os.clock()-began)/math.max(duration,0.08),0,1))
            if os.clock()-began>0.25 and (rr.Position-expected).Magnitude>9 then cancelTravel(); state.tweenBackoff=os.clock()+15; return false end
            if tw.PlaybackState==Enum.PlaybackState.Completed then break end
            task.wait(0.05)
        end
        cancelTravel(); return arrived(p)
    end
    if settings.TweenTravel and not cancelled() and os.clock()>= (state.tweenBackoff or 0) then
        local ok,reached=pcall(tweenTo,pos)
        if ok and reached then return true end
        cancelTravel()
        if not ok then state.tweenBackoff=os.clock()+15 end
        if cancelled() or Scope.isActive() or attr('AfkTraining',false) or attr('CutsceneQuiet') then return arrived(pos) end
    end
    if walk(pos,math.min(settings.TweenTravel and 1 or 3,timeout or 12)) then return true end
    if settings.Pathfind and not cancelled() and os.clock()<deadline then
        local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=4})
        local ok=pcall(path.ComputeAsync,path,r.Position,pos)
        if ok and path.Status==Enum.PathStatus.Success then
            for _,wp in ipairs(path:GetWaypoints()) do
                if cancelled() or os.clock()>=deadline then break end
                local reached=false
                if wp.Action==Enum.PathWaypointAction.Jump then h.Jump=true
                elseif settings.TweenTravel and os.clock()>=(state.tweenBackoff or 0) then
                    local ok,result=pcall(tweenTo,wp.Position); reached=ok and result
                    if not ok then cancelTravel(); state.tweenBackoff=os.clock()+15 end
                end
                if not reached and not walk(wp.Position,3) then break end
            end
        end
    end
    if not cancelled() and os.clock()<deadline and walk(pos,deadline-os.clock()) then return true end
    local rr,hh=root(); if rr and hh then hh:MoveTo(rr.Position) end
    return arrived(pos)
end
local function move(pos,timeout)
    state.travelMethod='Not started'
    local ok,result=pcall(moveImpl,pos,timeout)
    if not ok then cancelTravel() end
    return ok and result==true
end
local function gui()
    return player:FindFirstChildOfClass('PlayerGui')
end
local function fadeActive()
    local pg=gui(); local screen=pg and pg:FindFirstChild('ScreenFade')
    local black=screen and screen:FindFirstChild('Black')
    return (black and black:IsA('GuiObject') and black.BackgroundTransparency<0.99) or (Fade and Fade.isBlack()) or false
end
local function introActive()
    return attr('CutsceneQuiet')=='intro' or (Takeover and Takeover.active('ScopeLine')) or false
end
local function busy()
    return (WorldEvent and WorldEvent.active()) or (Cutscene and Cutscene.isPlaying()) or (Hatch and Hatch.isPlaying()) or fadeActive() or introActive() or attr('CutsceneQuiet')==true
end
-- Invoke the existing Hunt.Fire.Activated callback, not a separate remote
-- request. The native callback owns the shot snapshot and reveal lifecycle.
local function nativeFire()
    local pg=gui(); local screen=pg and pg:FindFirstChild('Hunt')
    local button=screen and screen:FindFirstChild('Fire',true)
    if not screen or not screen:IsA('ScreenGui') or not screen.Enabled then
        return false,'Native Hunt interface not ready'
    end
    if button and button:IsA('GuiButton') and type(firesignal)=='function' then
        local ok,err=pcall(firesignal,button.Activated)
        return ok,ok and 'Hunt.Fire.Activated' or tostring(err)
    end
    -- Do not fall back to desktop clicks to fire; the native GUI callback is required.
    if not Focus.active() then return false,'Background: native GUI fire unavailable' end
    return false,'Native shooting input unavailable; manual shot required'
end
local function revealPromptVisible(prompt)
    local pg=gui(); local screen=pg and pg:FindFirstChild('ShotCutscene')
    if not screen or not screen:IsA('ScreenGui') or not screen.Enabled then return false end
    for _,obj in ipairs(screen:GetDescendants()) do
        if obj:IsA('TextLabel') and obj.Text==prompt and obj.TextTransparency<0.98 then
            local node=obj; local visible=true
            while node and node~=screen do
                if node:IsA('GuiObject') and not node.Visible then visible=false; break end
                node=node.Parent
            end
            if visible and node==screen then return true end
        end
    end
    return false
end
local function recoverFinalPrompt()
    local pg=gui(); local screen=pg and pg:FindFirstChild('ShotCutscene')
    if not screen or not screen:IsA('ScreenGui') or not screen.Enabled or not Cutscene or not Cutscene.isPlaying() then return false end
    if not revealPromptVisible('TO CONTINUE') or revealPromptVisible('TO SKIP') then return false end
    local found
    for _,obj in ipairs(screen:GetDescendants()) do
        if obj:IsA('TextLabel') and obj.Text=='TO CONTINUE' and obj.TextTransparency<0.98 then
            local frame=obj:FindFirstAncestor('PressLine')
            if frame and frame:IsA('Frame') and frame:IsDescendantOf(screen) and frame.Visible and obj.Visible then
                if found and found~=frame then return false end
                found=frame
            end
        end
    end
    if not found then return false end
    -- Native clickToContinue explicitly breaks on not v1.Parent. Destroying only
    -- this final prompt allows the original coroutine to finish its inner cleanup.
    local ok=pcall(found.Destroy,found)
    return ok and found.Parent==nil
end
local function nativeSkipInput(method)
    if settings.NoDesktopInput or not Focus.active() then return false,'Desktop input suppressed' end
    if method~='Mouse' or type(mouse1click)~='function' then return false,'Mouse click unavailable' end
    local ok,err=pcall(mouse1click)
    return ok,ok and 'Mouse click' or tostring(err)
end
-- The shared Herd.killLockFor function caps the normal catch lock at 12s.
-- Use the upper bound rather than guessing the server's dice/reveal inputs.
-- Keep this deadline independent of the user-configured shot interval.
local function tryPresentationInput(method)
    state.inputUnavailable=state.inputUnavailable or {}
    if state.inputUnavailable[method] then return false,'Previously unavailable' end
    local ok,detail=nativeSkipInput(method)
    if not ok and (string.find(tostring(detail),'capability',1,true) or string.find(tostring(detail),'unavailable',1,true)) then
        state.inputUnavailable[method]=true
        if string.find(tostring(detail),'capability',1,true) then
            if method=='Return' or method=='Space' then state.inputUnavailable.Return=true; state.inputUnavailable.Space=true end
        end
    end
    return ok,detail
end
local function catchRemaining()
    return math.max(0,(state.nextCatchAt or 0)-os.clock())
end
local function holdCatch(seconds)
    state.nextCatchAt=math.max(state.nextCatchAt or 0,os.clock()+seconds)
end
-- Observe native UI changes, not the return value of a synthetic input call.
local function disconnectPresentation(p)
    if not p then return end
    for _,c in ipairs(p.observers or {}) do pcall(c.Disconnect,c) end
    p.observers={}; p.watched={}; p.observerAttached=false
end
local function recordPresentationTime(p,field)
    if p[field] then return end
    p[field]=os.clock()
end
local function inspectPrompt(p,obj)
    if state.presentation~=p or not obj:IsA('TextLabel') then return end
    local line=obj:FindFirstAncestor('PressLine')
    local screen=line and line:FindFirstAncestorWhichIsA('ScreenGui')
    if not screen or screen.Name~='ShotCutscene' then return end
    local text=obj.Text
    if text=='SKIPPING...' then
        if not p.skipConfirmed then
            p.skipConfirmed=true; p.skipAckAt=os.clock()
            state.skipStatus='Acknowledged by native UI'
        end
    elseif text=='TO SKIP' and obj.Visible then
        p.skipOffered=true
        recordPresentationTime(p,'skipOfferAt')
    elseif text=='TO CONTINUE' and obj.Visible then
        recordPresentationTime(p,'continueAt')
        p.continuePrompt=line
    end
end
local function observePresentation(p)
    local pg=gui()
    if not pg then return end
    p.observers=p.observers or {}; p.watched=p.watched or {}
    local function add(c) p.observers[#p.observers+1]=c end
    local function watch(obj)
        if state.presentation~=p or not obj:IsA('TextLabel') or p.watched[obj] then return end
        local screen=obj:FindFirstAncestorWhichIsA('ScreenGui')
        if not screen or screen.Name~='ShotCutscene' or not obj:FindFirstAncestor('PressLine') then return end
        p.watched[obj]=true
        local function check() if running and state.presentation==p then inspectPrompt(p,obj) end end
        add(obj:GetPropertyChangedSignal('Text'):Connect(check))
        add(obj:GetPropertyChangedSignal('Visible'):Connect(check))
        add(obj.AncestryChanged:Connect(function()
            if state.presentation~=p then return end
            if not obj:IsDescendantOf(pg) and obj.Text=='TO CONTINUE' and p.continueAt and not p.continueGoneAt then
                p.continueGoneAt=os.clock()
            end
        end))
        check()
    end
    if not p.observerAttached then
        p.observerAttached=true
        add(pg.DescendantAdded:Connect(watch))
        add(player:GetAttributeChangedSignal('HeldPet'):Connect(function()
            if state.presentation==p and p.held and attr('HeldPet')==p.held then p.heldConfirmed=true end
        end))
        add(InputService.InputBegan:Connect(function(input,processed)
            if state.presentation~=p then return end
            local k=input.KeyCode
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch and k~=Enum.KeyCode.Return and k~=Enum.KeyCode.Space and k~=Enum.KeyCode.ButtonA and k~=Enum.KeyCode.ButtonX and k~=Enum.KeyCode.ButtonR2 then return end
            local stage=revealPromptVisible('TO CONTINUE') and 'continue' or revealPromptVisible('TO SKIP') and 'skip' or nil
            -- The game's listener may change the prompt before our listener runs.
            if not stage and p.lastContinueAttempt and os.clock()-p.lastContinueAttempt<0.25 then stage='continue' end
            if not stage and p.lastSkipAttempt and os.clock()-p.lastSkipAttempt<0.25 then stage='skip' end
            if stage then
                p.inputObserved=p.inputObserved or {}; p.inputObserved[stage]=(p.inputObserved[stage] or 0)+1
            end
        end))
    end
    local screen=pg:FindFirstChild('ShotCutscene')
    if screen then for _,obj in ipairs(screen:GetDescendants()) do watch(obj) end end
end
local function presentationResources()
    local pg=gui(); local cam=workspace.CurrentCamera
    local r,h=root()
    local subject=cam and cam.CameraSubject
    return {gui=pg and pg:FindFirstChild('ShotCutscene')~=nil or false,
        world=workspace:FindFirstChild('ShotCutscene')~=nil,
        lighting=Lighting:FindFirstChild('ShotCutscene')~=nil,
        camera=cam and cam.CameraType~=Enum.CameraType.Scriptable and h~=nil and (subject==h or (subject and player.Character and subject:IsDescendantOf(player.Character))) or false}
end
local function presentationSummary(p,reason)
    if p.skipConfirmed then state.skipStatus='Last reveal: skip acknowledged'
    elseif p.seen==false then state.skipStatus='Last reveal: server ineligible'
    elseif p.skipSent then state.skipStatus='Last reveal: skip input unverified'
    elseif p.skipOffered then state.skipStatus='Last reveal: offered, not applied'
    elseif p.seen then state.skipStatus='Last reveal: eligible, prompt not observed'
    else state.skipStatus='Last reveal: eligibility unknown' end
    disconnectPresentation(p)
end
local function leaveScope()
    clearAim()
    if Scope.isActive() then
        local ok,err=pcall(Scope.exit)
        if not ok or Scope.isActive() then
            return false
        end
    end
    state.ownScope=false; state.scopeEntryStarted=nil; state.scopeReadyAt=nil
    return true
end
local function noteTrainingExit(reason)
    if attr('AfkTraining',false) then
        state.requestedTrainExit={at=os.clock(),reason=reason}
    end
end
local function leaveTraining(reason)
    if attr('AfkTraining',false) then
        if ready('leave',2) then noteTrainingExit(reason or state.action) end
        attempt('leave',2,'AfkLeave')
        if not waitFor(function() return not attr('AfkTraining',false) end,2.5) then return false end
    end
    state.ownTraining=false; state.trainPoints=nil; state.trainProgressAt=nil; state.trainStartedAt=nil; state.trainStartedPoints=nil; return true
end
local function free()
    if busy() then return false end
    if not leaveScope() then return false end
    return leaveTraining()
end
local function trainingStation()
    local folder=workspace:FindFirstChild('AfkStations')
    if not folder then return nil end
    for _,m in ipairs(folder:GetChildren()) do
        if m:GetAttribute('Owner')==player.UserId and not m:GetAttribute('Admin') then return m end
    end
    -- Fallback: nearest unclaimed, non-admin station.
    local r=root(); local best,bestDist
    for _,m in ipairs(folder:GetChildren()) do
        local owner=m:GetAttribute('Owner')
        if (owner==nil or owner==0) and not m:GetAttribute('Admin') and m:FindFirstChild('Zone') then
            local ok,pv=pcall(function() return m:GetPivot().Position end)
            local d=(ok and r) and (r.Position-pv).Magnitude or 0
            if not bestDist or d<bestDist then best,bestDist=m,d end
        end
    end
    return best
end
local seenTaps=setmetatable({},{__mode='k'})
local function boostTraining()
    if not settings.Boost or not ready('boost',2.5) then return end
    local gui=player:FindFirstChildOfClass('PlayerGui')
    local screen=gui and gui:FindFirstChild('AfkStation',true)
    local tap=screen and screen:FindFirstChild('Tap',true)
    local button=tap and tap:FindFirstChild('Button')
    if screen and screen:IsA('ScreenGui') and screen.Enabled and button and button:IsA('GuiButton') and button.Active and button.Visible then
        if not seenTaps[tap] then
            seenTaps[tap]=true
            local before=n(attr(Afk.Boost.Attribute))
            if attempt('boost',2.5,'AfkBoost') and waitFor(function() return n(attr(Afk.Boost.Attribute))>before end,1.5) then success('boost')
            elseif not cancelled() then fail('boost','Boost not confirmed') end
        end
    elseif tap then seenTaps[tap]=nil end
end
local function train()
    if Scope.isActive() then leaveScope(); task.wait(0.25) end
    if cancelled() then return false end
    if attr('AfkTraining',false) then
        state.ownTraining=true; status('Training scope points')
        local points=n(attr('ScopePoints'))
        if not state.trainStartedAt then
            state.trainStartedAt=os.clock(); state.trainStartedPoints=points
        end
        if state.trainPoints~=points then state.trainPoints=points; state.trainProgressAt=os.clock() end
        state.trainProgressAt=state.trainProgressAt or os.clock()
        if os.clock()-state.trainProgressAt>20 and permitted('trainEnter') then
            leaveTraining('Stalled Scope Points for 20s'); fail('trainEnter','No Scope Points gained in 20 seconds'); state.trainProgressAt=nil; return false
        end
        boostTraining(); return true
    end
    state.trainProgressAt=nil; state.trainPoints=nil; state.trainStartedAt=nil; state.trainStartedPoints=nil
    if not ready('trainEnter',4) then return false end
    local m=trainingStation(); if not m then status('Waiting for own training station'); return false end
    local zone=m:FindFirstChild('Zone')
    local pos
    if zone and zone:IsA('BasePart') then pos=zone.Position
    elseif zone and zone:IsA('Model') then pos=zone:GetPivot().Position
    elseif zone then
        local sum,count=Vector3.zero,0
        for _,part in ipairs(zone:GetDescendants()) do if part:IsA('BasePart') then sum=sum+part.Position; count=count+1 end end
        if count>0 then pos=sum/count end
    end
    if not pos and m:GetAttribute('Origin') and typeof(m:GetAttribute('Origin'))=='CFrame' then pos=m:GetAttribute('Origin').Position end
    if not pos then status('Training zone unavailable'); return false end
    state.last.trainEnter=os.clock(); status('Travelling to training circle')
    if not move(pos,12) and not attr('AfkTraining',false) then
        -- Fallback: teleport onto the training circle (old behaviour) when walking/tweening fails.
        cancelTravel()
        local r,h=root()
        if r and h and not cancelled() then
            status('Teleporting to training circle'); state.travelMethod='Teleport'
            h:MoveTo(pos)
            r.CFrame=CFrame.new(pos+Vector3.new(0,3,0))*(r.CFrame-r.Position)
            r.AssemblyLinearVelocity=Vector3.zero
        end
        if not waitFor(function() return attr('AfkTraining',false) end,2) then
            fail('trainEnter','Could not reach training circle'); return false
        end
    end
    if waitFor(function() return attr('AfkTraining',false) end,4) then
        state.ownTraining=true; success('trainEnter'); state.trainStartedAt=os.clock(); state.trainStartedPoints=n(attr('ScopePoints'))
        return true
    end
    if not cancelled() then fail('trainEnter','Training entry not confirmed') end; return false
end
local function enterScope()
    if settings.MaxScope and n(attr('ScopeUse'),1)<0.999 then attempt('scopeUse',4,'ScopeUse',1) end
    if Scope.isActive() then state.ownScope=true; return true end
    if not leaveTraining('Entering shooting line') then return false end
    if attr('HeldPet')~=nil or attr('HeldEgg')~=nil then
        if ready('holdGun',3) then attempt('holdGun',3,'EggAction','Hold',nil) end
        if not waitFor(function() return attr('HeldPet')==nil and attr('HeldEgg')==nil end,3) then status('Waiting for gun to be held'); return false end
    end
    if not ready('scopeEnter',4) then return false end
    local r=root(); if not r then return false end
    local nearest,dist
    for _,part in ipairs(Reach.lines()) do
        local d=(r.Position-part.Position).Magnitude
        if not dist or d<dist then nearest,dist=part,d end
    end
    if not nearest then status('No loaded shooting line'); return false end
    state.last.scopeEnter=os.clock()
    -- ScopeZone is edge-triggered, with 1.5 studs of exit hysteresis.
    -- If still on the line after a catch, wait briefly for the native
    -- transition, then physically leave the zone before re-entering it.
    if attr('OnScopeLine',false) then
        status('Waiting for native scope transition')
        if waitFor(Scope.isActive,2) then state.ownScope=true; success('scopeEnter'); return true end
        if cancelled() or busy() then return false end
        local off1=nearest.CFrame:PointToWorldSpace(Vector3.new(0,nearest.Size.Y/2,nearest.Size.Z/2+7))
        local off2=nearest.CFrame:PointToWorldSpace(Vector3.new(0,nearest.Size.Y/2,-nearest.Size.Z/2-7))
        -- Prefer the side away from the hunting area.
        local _,facing=Reach.lineOf(nearest)
        local off=(off1-nearest.Position):Dot(facing)<(off2-nearest.Position):Dot(facing) and off1 or off2
        status('Resetting shooting line trigger')
        if not move(off,10) and not Scope.isActive() then fail('scopeEnter','Could not leave shooting zone'); return false end
        if Scope.isActive() then state.ownScope=true; success('scopeEnter'); return true end
        if not waitFor(function() return not attr('OnScopeLine',false) end,2) then
            if not cancelled() then fail('scopeEnter','Shooting zone exit not confirmed') end
            return false
        end
    end
    if cancelled() or busy() then return false end
    status('Travelling to shooting line')
    local top=Reach.lineOf(nearest)
    if not move(top,12) and not Scope.isActive() and not attr('OnScopeLine',false) then
        -- A native scope transition can start just after tween arrival.
        if not cancelled() and waitFor(function() return Scope.isActive() or attr('OnScopeLine',false) or introActive() end,1.2) then

        else
            if busy() then status('Waiting for native scope transition'); return false end
            if not cancelled() then fail('scopeEnter','Could not reach shooting line') end; return false
        end
    end
    if waitFor(Scope.isActive,8) then state.ownScope=true; success('scopeEnter'); return true end
    if not cancelled() and not busy() then fail('scopeEnter','Scope entry not confirmed | onLine='..tostring(attr('OnScopeLine',false))) end; return false
end
local function quests()
    if not Quests then return nil end
    local raw=attr(Quests.Attribute,'')
    if type(raw)~='string' then return nil end
    local ok,result=pcall(HS.JSONDecode,HS,raw)
    if ok and type(result)=='table' and type(result.Slots)=='table' then return result end
end
local function questTarget()
    local q=quests(); if not q or not settings.Bounty then return nil end
    for _,v in pairs(q.Slots) do if v.Id=='Target' and n(v.Got)<n(v.Goal) then return v.Animal end end
end
local function tutorialStep()
    local v=attr('Tutorial'); return type(v)=='number' and v==v and v>=1 and math.min(8,math.floor(v)) or 0
end
local function hitbox(m)
    local h=m and m.Parent and m:FindFirstChild('Hitbox')
    return h and h:IsA('BasePart') and h or nil
end
-- Scope updates its camera at Camera+1. Track immediately afterwards, so the
-- crosshair follows the moving hitbox rather than the model's ground pivot.
local function aimActive()
    return running and settings.Enabled and settings.Hunt and settings.AutoAim and settings.AutoFire and aimTarget~=nil and Scope.isActive() and not busy()
end
local function aimPreFrame()
    if aimActive() and settings.LockAimMouse then lockAimMouse() else releaseAimMouse() end
end
local function aimPoint(h)
    local offsets={{0,0},{0,0.22},{-0.23,0},{0.23,0},{0,-0.22}}
    local i=aimState.sample or 1
    local o=offsets[i] or offsets[1]
    return h.CFrame:PointToWorldSpace(Vector3.new(h.Size.X*o[1],h.Size.Y*o[2],0))
end
local function aimFrame()
    if not aimActive() then aimState.frames=0; releaseAimMouse(); return end
    if settings.LockAimMouse then lockAimMouse() else releaseAimMouse() end
    local h=hitbox(aimTarget)
    local cam=workspace.CurrentCamera
    if not h or not cam then clearAim(); return end
    local pos=cam.CFrame.Position
    local now=os.clock()
    if (aimState.frames or 0)==0 and now-(aimState.sampleAt or now)>=0.55 then
        aimState.sample=(aimState.sample or 1)%5+1; aimState.sampleAt=now
    end
    local point=aimPoint(h)
    if (point-pos).Magnitude>0.05 then
        cam.CFrame=CFrame.lookAt(pos,point)
        aimState.drawAt=now
    end
end
-- Hunt's own HoverRarity billboard is updated after our camera callback.
-- Its Adornee identifies the actual animal picked by the native ray.
local function nativeTargetMatches(model)
    local pg=gui(); local marker=pg and pg:FindFirstChild('HoverRarity')
    local h=hitbox(model)
    return h~=nil and marker~=nil and marker:IsA('BillboardGui') and marker.Adornee==h
end
-- Read the game's marker after its Camera+3 callback, not between frames.
local function aimCheckFrame()
    if not aimActive() then aimState.frames=0; return end
    local h=hitbox(aimTarget); local cam=workspace.CurrentCamera
    local dir=h and cam and (aimPoint(h)-cam.CFrame.Position)
    if os.clock()-(aimState.drawAt or -math.huge)<=0.25 and dir and dir.Magnitude>0.05 and cam.CFrame.LookVector:Dot(dir.Unit)>0.9998 and nativeTargetMatches(aimTarget) then
        aimState.frames=(aimState.frames or 0)+1
        aimState.confirmedAt=os.clock()
    else
        if (aimState.frames or 0)>0 then aimState.reacquired=(aimState.reacquired or 0)+1 end
        aimState.frames=0
    end
end
local function selectAnimal()
    local herd=workspace:FindFirstChild('HerdView'); if not herd then return nil end
    local target=questTarget()
    local q=quests()
    local discovered=settings.Collection and Index and Index.unlocked(player) or {}
    local best,bestScore
    for _,m in ipairs(herd:GetChildren()) do
        if m:IsA('Model') and type(m:GetAttribute('HerdId'))=='number' and m:FindFirstChild('Hitbox') and Eggs.isAnimal(m.Name) then
            local id=m:GetAttribute('HerdId')
            if (state.blocked[id] or 0)<os.clock() then
                local pos=m:GetPivot().Position
                if Reach.canShoot(player,pos.Z) then
                    local value=n(Eggs.petCash(m.Name))
                    local score=value
                    if target==m.Name then score=score*5+100 end
                    if settings.Bounty and q then
                        for _,quest in pairs(q.Slots) do
                            if n(quest.Got)<n(quest.Goal) then
                                if quest.Id=='Tier' and (Eggs.TierRank[Eggs.tierOf(m.Name)] or 0)>=(Eggs.TierRank[quest.Tier] or math.huge) then score=score*1.6 end
                                if quest.Id=='Kinds' and not table.find(quest.Seen or {},m.Name) then
                                    local stage=select(1,Reach.stageAt(pos.Z))
                                    if stage and stage:GetAttribute('StageName')==quest.Stage then score=score*1.6 end
                                end
                            end
                        end
                    end
                    if settings.Collection and not discovered[m.Name] then score=score*2.5+10 end
                    local step=tutorialStep()
                    if step==1 and Tutorial then
                        local _,stageNumber=Reach.stageAt(pos.Z)
                        local allowed=stageNumber and Tutorial.firstAnimals(stageNumber) or {}
                        if not allowed[m.Name] then score=-1 end
                    end
                    if score>0 and (not bestScore or score>bestScore) then best,bestScore=m,score end
                end
            end
        end
    end
    return best
end
local function hunt()
    if not permitted('hunt') then status('Hunting recovery cooldown'); return false end
    if not settings.AutoFire then status('Auto fire disabled'); clearAim(); return false end
    local current=inv()
    local shotStep=tutorialStep()
    local first=shotStep==1
    -- A fresh account may not yet have received EggState. Do not prevent its
    -- required first catch simply because the inventory snapshot is absent.
    if not current and not first then status('Waiting for inventory data'); return false end
    if current and #current.Pets>=1000 then status(settings.AutoSell and 'Inventory full; waiting for safe sale or manual cleanup' or 'Inventory full; manual cleanup required'); return false end
    -- Never walk back to the shooting zone just to wait out a catch lock.
    if catchRemaining()>0 or not ready('shot',math.max(4,n(settings.ShotGap,5))) then
        clearAim(); status('Waiting for catch cooldown'); return true
    end
    if not Scope.isActive() then state.scopeEntryStarted=state.scopeEntryStarted or os.clock(); state.scopeReadyAt=nil end
    if state.scopeEntryStarted and os.clock()-state.scopeEntryStarted>60 then state.scopeEntryStarted=not Scope.isActive() and os.clock() or nil end
    local entryAt=state.scopeEntryStarted
    if not enterScope() then clearAim(); return false end
    if not state.scopeReadyAt then state.scopeReadyAt=os.clock() end
    local scopeAt=state.scopeReadyAt
    if busy() or catchRemaining()>0 then clearAim(); return true end
    local m=selectAnimal()
    local h=hitbox(m)
    if not h then
        clearAim(); status(first and 'Tutorial: waiting for a reachable starter animal' or 'Waiting for reachable animals')
        return false
    end
    local id=m:GetAttribute('HerdId')
    if not id then return false end
    if settings.ProtectLucky and n(attr('LuckySnipes'))>0 and attr('LuckySnipeOff')~=true then
        clearAim()
        if ready('luckySwitch',3) then attempt('luckySwitch',3,'LuckySnipeSwitch',false) end
        status('Preserving Lucky Snipes; waiting for confirmation'); return true
    end
    local aimAt=os.clock()
    aimTarget=m
    aimState={frames=0,reacquired=0,sample=1,sampleAt=os.clock()}
    lockAimMouse()
    status((first and 'Tutorial: aiming at ' or 'Aiming at ')..m.Name)
    if settings.AutoAim then
        -- Allow a transient lost marker or a mouse movement to reacquire.
        -- A fresh post-hover confirmation is required before firing.
        local deadline=os.clock()+3.2
        local aligned=false
        repeat
            if cancelled() or not settings.AutoAim or not hitbox(m) or not Scope.isActive() then break end
            local box=hitbox(m); local cam=workspace.CurrentCamera
            local dir=cam and box and (aimPoint(box)-cam.CFrame.Position)
            if not busy() and (aimState.frames or 0)>=2 and os.clock()-(aimState.confirmedAt or -math.huge)<=0.25 and dir and dir.Magnitude>0.05 and cam.CFrame.LookVector:Dot(dir.Unit)>0.9998 and nativeTargetMatches(m) then
                aligned=true; break
            end
            task.wait(0.035)
        until os.clock()>=deadline
        if not aligned then
            local resets=aimState.reacquired or 0
            local sample=aimState.sample or 1
            clearAim(); state.blocked[id]=os.clock()+3
            status('Reacquiring a reachable animal'); return false
        end
    end
    h=hitbox(m)
    if cancelled() or not settings.AutoFire or not h or not Scope.isActive() or busy() or not Reach.canShoot(player,m:GetPivot().Position.Z) then clearAim(); return false end
    local cam=workspace.CurrentCamera
    if not cam then clearAim(); return false end
    local direction=aimPoint(h)-cam.CFrame.Position
    if direction.Magnitude<0.05 or cam.CFrame.LookVector:Dot(direction.Unit)<0.9998 or not nativeTargetMatches(m) then clearAim(); status('Reacquiring native target alignment'); return false end
    local start=os.clock()
    state.pendingShot={id=id,at=start,step=shotStep,animal=m.Name,entryAt=entryAt,scopeAt=scopeAt,aimAt=aimAt}
    state.catchEvents[id]=nil
    state.last.shot=start
    status('Shooting '..m.Name)
    local animalName=m.Name
    local fired,method=nativeFire()
    if fired then
        local confirmed=waitFor(function()
            local event=state.catchEvents[id]
            return (event and event.at>=start) or (state.pendingShot and state.pendingShot.result~=nil)
        end,7)
        clearAim()
        local pending=state.pendingShot
        local event=(pending and pending.result) or state.catchEvents[id]
        if event and event.animal then animalName=event.animal end
        if confirmed then state.pendingShot=nil end
        if confirmed and event and event.ok then
            success('hunt'); state.lastCatch=os.clock()
            -- Confirmation accounting is owned by HerdKill, including late replies.
        elseif not cancelled() then
            local why=event and event.reason or 'timeout'
            state.lastError='Hunt: '..tostring(why)
            local delays={Wait=5,Gone=30,Yours=60,Far=12,Event=15,Line=5,Tutorial=30,Loading=5}
            state.blocked[id]=os.clock()+(delays[why] or 8)
            if why=='Line' then leaveScope(); state.last.scopeEnter=nil end
            if why=='Wait' then
                holdCatch(12.5)
            end
            if why=='Loading' then fail('hunt',why) end
        end
    else
        clearAim(); state.pendingShot=nil
        fail('hunt','Native fire unavailable: '..tostring(method))
    end
    return true
end
local function equipNeeded(s)
    local count=equipped(s)
    local spare,bestSpare,weakest=0,0,math.huge
    for _,p in ipairs(s.Pets) do
        if p.Equipped==true then weakest=math.min(weakest,n(p.Cash))
        else spare=spare+1; bestSpare=math.max(bestSpare,n(p.Cash)) end
    end
    return spare>0 and (count<s.MaxEquipped or bestSpare>weakest*(1+n(settings.Improve,15)/100))
end
local function plotPosition(plot)
    local area=plot and plot:GetAttribute('Area')
    if typeof(area)~='CFrame' then return nil end
    -- Use the surface of the actual tagged pen, not the centre's Y value.
    for _,part in ipairs(CS:GetTagged(Eggs.AreaTag)) do
        if part:IsA('BasePart') and part:IsDescendantOf(plot) then
            local pos=(part.CFrame*CFrame.new(0,part.Size.Y/2,0)).Position
            if Farm.inside(player.UserId,pos) then return pos end
        end
    end
    return nil
end
local function equippedId(s,id)
    if not s then return false end
    for _,p in ipairs(s.Pets) do if p.Id==id then return p.Equipped==true end end
    return false
end
local function tutorialPlace(s)
    if not ready('placeTutorial',4) then return false end
    if equipped(s)>0 then status('Waiting for tutorial placement acknowledgement'); return false end
    local p; for _,animal in ipairs(s.Pets) do if not animal.Equipped then p=animal; break end end
    if not p then status('Waiting for tutorial animal'); return false end
    if not free() then return false end
    local pos=plotPosition(Farm.plotOf(player.UserId))
    if not pos then status('Waiting for own farm'); return false end
    state.last.placeTutorial=os.clock(); status('Placing tutorial animal')
    if not move(pos,12) then if not cancelled() then fail('placeTutorial','Farm unreachable') end; return false end
    if not send('EggAction','HoldPet',p.Id) or not waitFor(function() return attr('HeldPet')==p.Id end,3) then
        if not cancelled() then fail('placeTutorial','Hold not confirmed') end; return false
    end
    if not send('EggAction','PlacePet',pos) or not waitFor(function() return equippedId(inv(),p.Id) or tutorialStep()>2 end,4) then
        if not cancelled() then fail('placeTutorial','Placement not confirmed') end; return false
    end
    success('placeTutorial'); return true
end
local function equipBest(s)
    if not ready('equip',5) or not equipNeeded(s) then return false end
    if not free() then return false end
    local beforeCount,beforeCash=equipped(s); status('Equipping best animals')
    if not attempt('equip',5,'EggAction','EquipBest') then return false end
    local confirmed=waitFor(function()
        local x=inv(); if not x then return false end
        local count,cash=equipped(x)
        return count>beforeCount or cash>beforeCash
    end,3)
    if confirmed then
        success('equip'); local count,cash=equipped(inv() or s)
    elseif not cancelled() then fail('equip','No confirmed income or capacity improvement') end
    return true
end
-- Sale planner is read-only; it never changes the native inventory snapshot.
-- Native PetRow confirms individual Sell requests; never call SellAll.
local function salePlan(s,held,opts)
    local candidates={}
    if type(s)~='table' or type(s.Pets)~='table' or type(s.Equipped)~='table' then return candidates,'Inventory incomplete' end
    if n(s.MaxEquipped)<=0 or #s.Equipped~=s.MaxEquipped then return candidates,'Fill farm first' end
    local equippedIds,ids,spares,species={},{},{},{}
    local weakest,count=math.huge,0
    local function finite(v) return type(v)=='number' and v==v and v>=0 and v<math.huge end
    local function stronger(a,b)
        if a.Cash~=b.Cash then return a.Cash>b.Cash end
        return a.Id>b.Id
    end
    for _,id in ipairs(s.Equipped) do
        if not finite(id) or equippedIds[id] then return candidates,'Equipped IDs invalid' end
        equippedIds[id]=true
    end
    for _,p in ipairs(s.Pets) do
        if type(p)~='table' or not finite(p.Id) or ids[p.Id] or not finite(p.Cash) or p.Cash<=0 or type(p.Animal)~='string' or type(p.Equipped)~='boolean' then
            return candidates,'Inventory fields incomplete'
        end
        ids[p.Id]=true
        if p.Equipped~= (equippedIds[p.Id]==true) then return candidates,'Equipped state inconsistent' end
        if p.Equipped then count=count+1; weakest=math.min(weakest,p.Cash) else spares[#spares+1]=p end
        if not species[p.Animal] or stronger(p,species[p.Animal]) then species[p.Animal]=p end
    end
    if count~=s.MaxEquipped then return candidates,'Fill farm first' end
    table.sort(spares,stronger)
    local keep=opts.SellAllWeak and 0 or math.max(1,math.floor(n(opts.SellBackups,2)))
    local threshold=weakest*(opts.SellAllWeak and 1 or math.clamp(n(opts.SellMaxPercent,50),10,90)/100)
    for i,p in ipairs(spares) do
        if i>keep and p.Id~=held and p.NoSell~=true and not p.NoSell and p.Boost==nil and not p.Locked and not p.Favorite and not p.Favourite and finite(p.Sell) and p.Sell>0 and p.Cash<threshold then
            local ok,info=pcall(Eggs.info,p.Animal)
            local tier=ok and type(info)=='table' and info.tier or nil
            local rank=tier and Eggs.TierRank[tier]
            -- Unknown, event, premium/scaled and mystery animals are never sold.
            local permanent=not rank or tier=='Event' or tier=='Scaled' or tier=='Mystery'
            local special=opts.SellProtectSpecial and (p.Mutation~=nil and p.Mutation~='' or n(p.Scale,1)>=4 or rank and rank>=(Eggs.TierRank.Mythic or 6))
            if not permanent and not special and (opts.SellAllWeak or not opts.SellKeepSpecies or species[p.Animal].Id~=p.Id) then candidates[#candidates+1]=p end
        end
    end
    table.sort(candidates,function(a,b) if a.Cash~=b.Cash then return a.Cash<b.Cash end return a.Id<b.Id end)
    return candidates,#candidates>0 and 'Eligible' or 'No safe surplus'
end
-- A failed request is isolated by animal ID; no sale is counted from a generic result message.
local function salePresent(s,id)
    for _,pet in ipairs(s.Pets) do if pet.Id==id then return true end end
    return false
end
local function saleQuarantineCount()
    local count=0
    for _,r in pairs(state.saleDeferred or {}) do if r.retryAt>os.clock() then count=count+1 end end
    return count
end
local function confirmSale(record,s,late)
    local count,income=equipped(s)
    state.soldCount=(state.soldCount or 0)+1
    state.soldQuoted=(state.soldQuoted or 0)+record.price
    -- A capacity or income decrease may have another cause; require manual review.
    if count<record.beforeCount or income<record.beforeIncome then
        state.saleSafetyStop=true
    end
end
local function reconcileSales(current)
    if not current then return end
    for id,r in pairs(state.saleDeferred or {}) do
        if current~=r.snapshot and not salePresent(current,id) then
            state.saleDeferred[id]=nil; confirmSale(r,current,true)
        end
    end
end
local function resolveSale(current)
    reconcileSales(current)
    if state.saleSafetyStop then return false end
    local r=state.sellUncertain
    if not r then return true end
    if current and current~=r.snapshot and not salePresent(current,r.id) then
        state.sellUncertain=nil; confirmSale(r,current,true); success('sell'); return not state.saleSafetyStop
    end
    if not current then return false end
    -- Wait for an actual new EggState snapshot after requesting Sync. If the
    -- animal remains, the request is unconfirmed, not a successful sale.
    if r.syncSnapshot and current~=r.syncSnapshot then
        state.sellUncertain=nil
        state.saleDeferred=state.saleDeferred or {}
        local prior=state.saleDeferred[r.id]
        r.attempts=math.max(r.attempts or 0,prior and prior.attempts or 0)+1
        r.retryAt=os.clock()+math.min(120,15*2^math.min(r.attempts-1,3))
        r.snapshot=current; state.saleDeferred[r.id]=r
        success('sell')
        return true
    end
    if ready('saleSync',6) then
        r.syncSnapshot=current
        local sent=attempt('saleSync',6,'EggAction','Sync')
        if not sent then r.syncSnapshot=nil end
    end
    return false
end
local function saleCandidate(list)
    for _,p in ipairs(list) do
        local r=state.saleDeferred and state.saleDeferred[p.Id]
        if not r or os.clock()>=r.retryAt then return p end
    end
end
local function sellOne(s)
    if not settings.AutoSell or not permitted('sell') or busy() or state.presentation or state.pendingShot or Scope.isActive() or attr('OnScopeLine',false) or attr('AfkTraining',false) then return false end
    if not resolveSale(s) or not ready('sell',state.saleInterval or 1.25) then return false end
    local list=salePlan(s,attr('HeldPet'),settings)
    local chosen=saleCandidate(list); if not chosen then return false end
    local current=inv(); local fresh=salePlan(current,attr('HeldPet'),settings)
    local verified=saleCandidate(fresh)
    if not verified or verified.Id~=chosen.Id or cancelled() or busy() or Scope.isActive() or attr('OnScopeLine',false) or attr('AfkTraining',false) then return false end
    chosen=verified
    local beforeCount,beforeIncome=equipped(current)
    local record={id=chosen.Id,animal=chosen.Animal,price=chosen.Sell,snapshot=current,beforeCount=beforeCount,beforeIncome=beforeIncome,at=os.clock()}
    -- Remove prior quarantine when retrying; carry its failure history forward.
    local prior=state.saleDeferred and state.saleDeferred[chosen.Id]
    record.attempts=prior and prior.attempts or 0
    if state.saleDeferred then state.saleDeferred[chosen.Id]=nil end
    status('Selling surplus '..chosen.Animal)
    state.last.sell=os.clock(); state.sellUncertain=record
    if not send('EggAction','Sell',chosen.Id) then
        return true
    end
    local confirmed=waitFor(function()
        local latest=inv(); return latest and latest~=current and not salePresent(latest,chosen.Id)
    end,3)
    if confirmed then
        state.sellUncertain=nil; success('sell'); confirmSale(record,inv(),false)
        state.saleInterval=math.max(1.25,(state.saleInterval or 1.25)*0.9)
    elseif not cancelled() then
        state.saleInterval=math.min(5,(state.saleInterval or 1.25)*1.6)
    end
    return true
end
local function sellSurplus(s)
    if not settings.AutoSell or state.saleSafetyStop then return false end
    local start=os.clock(); local before=state.soldCount or 0; local acted=false
    while not cancelled() and os.clock()-start<12 do
        local current=inv(); if not current then break end
        if not resolveSale(current) then
            if state.sellUncertain and state.sellUncertain.syncSnapshot and not state.saleSafetyStop then
                local ok=waitFor(function() return resolveSale(inv()) end,math.min(2.5,math.max(0.1,12-(os.clock()-start))))
                if not ok then break end
                current=inv(); if not current then break end
            else break end
        end
        if not sellOne(current) then break end
        acted=true
        if state.saleSafetyStop then break end
        task.wait(math.max(0.1,(state.saleInterval or 1.25)-(os.clock()-(state.last.sell or 0))))
    end
    return acted
end
local function hatchEgg(s)
    if not settings.Hatch or not ready('egg',15) or type(s.Eggs)~='table' then return false end
    local egg
    for k,v in pairs(s.Eggs) do if type(k)=='string' and type(v)=='number' and v>0 then egg=k; break end end
    if not egg then return false end
    local plot=Farm.plotOf(player.UserId)
    local pos=plotPosition(plot)
    if not pos then return false end
    if equipped(s)>=s.MaxEquipped then return false end
    if not free() then return false end
    state.last.egg=os.clock(); status('Opening owned egg: '..egg)
    if not move(pos,12) then return true end
    if not send('EggAction','HoldEgg',egg) or not waitFor(function() return attr('HeldEgg')==egg end,2) then return true end
    local quantity=s.Eggs[egg]; local beforeIds={}
    for _,p in ipairs(s.Pets) do beforeIds[p.Id]=true end
    if Farm.inside(player.UserId,pos) then send('EggAction','PlaceEgg',pos) end
    local confirmed=waitFor(function()
        local x=inv(); if not x then return false end
        if n(x.Eggs and x.Eggs[egg])>=quantity then return false end
        for _,p in ipairs(x.Pets) do if not beforeIds[p.Id] then return true end end
        return false
    end,20)
    if confirmed then success('egg') elseif not cancelled() then fail('egg','Hatch not fully confirmed') end
    return true
end
local function gunShopReady()
    if not free() then return false end
    local r=root(); if not r then return false end
    local best,dist
    for _,part in ipairs(CS:GetTagged(Guns.PadTag)) do
        if part:IsA('BasePart') and part:IsDescendantOf(workspace) then
            local d=(r.Position-part.Position).Magnitude
            if not dist or d<dist then best,dist=part,d end
        end
    end
    if not best then status('Waiting for gun shop'); return false end
    if dist<=math.min(Guns.ServerReach or 20,10) then return true end
    status('Travelling to gun shop'); return move(best.Position,15)
end
local function dummyDecision()
    local money=attr('Money')
    local loaded=type(money)=='number' and type(attr(Afk.LevelAttribute))=='number'
    money=n(money)
    local level=Afk.level(player)
    local nextDummy=Afk.after(level)
    local reserve=math.clamp(n(settings.Reserve,10),0,90)/100
    local budget=money*(1-reserve)
    if attr('Tutorial',8)==6 or level==0 then budget=money end
    local price=nextDummy and n(nextDummy.Price) or nil
    local reason
    if not loaded then reason='Waiting for player data'
    elseif not settings.Enabled then reason='Paused'
    elseif not settings.BuyDummy then reason='Auto upgrade off'
    elseif attr('Tutorial',8)==6 then reason='Tutorial gun required'
    elseif not nextDummy then reason='Maximum dummy level'
    elseif not price or price<=0 then reason='Invalid price'
    elseif money<price then reason='Insufficient cash'
    elseif budget<price then reason='Cash reserve'
    elseif not permitted('dummy') then reason='Retry backoff'
    elseif not ready('dummy',3) then reason='Purchase interval'
    elseif tutorialStep()<8 and tutorialStep()~=3 then reason='Tutorial in progress'
    else reason='Eligible' end
    return {money=money,loaded=loaded,level=level,next=nextDummy,price=price,budget=budget,reason=reason,
        shortfall=price and math.max(0,price/(level==0 and 1 or (1-reserve))-money) or 0}
end
-- Economy policy: no extra remotes, no changes to sale or movement code.
local Economy={}
function Economy.forecast(remaining,money,income,level,rate,reserve,allow,levels)
    if remaining<=0 then return 0,{} end
    if rate<=0 then return math.huge,{} end
    local elapsed,plan=0,{}
    local base=levels[level]
    if not allow or not base or n(base.Points)<=0 then return remaining/rate,plan end
    local keep=math.clamp(reserve,0,0.9)
    for i=level+1,math.min(#levels,level+5) do
        local item=levels[i]; local prior=levels[i-1]
        if not item or not prior or n(item.Price)<=0 or n(prior.Points)<=0 or n(item.Points)<=prior.Points then break end
        local need=math.max(0,item.Price/(1-keep)-money)
        local wait=need<=0 and 0 or (income>0 and need/income or math.huge)
        local overhead=0.5 -- conservative native purchase confirmation allowance
        if wait+overhead>=remaining/rate then break end
        local nextRate=rate*item.Points/prior.Points
        local after=math.max(0,remaining-(wait+overhead)*rate)
        if wait+overhead+after/nextRate>=remaining/rate then break end
        elapsed=elapsed+wait+overhead
        money=math.max(0,money+income*(wait+overhead)-item.Price)
        remaining=after; rate=nextRate
        plan[#plan+1]={name=item.Name,at=elapsed,level=i,rate=rate}
    end
    return elapsed+remaining/rate,plan
end
function Economy.rate(points)
    local level=Afk.level(player); local dummy=Afk.Levels[level]
    local rate=dummy and n(Afk.gain(player,dummy.Points))*2 or 0
    local now=os.clock()
    if attr('AfkTraining',false)==true and state.trainObservedLevel==level and state.trainObservedAt and now-state.trainObservedAt>=12 then
        local measured=(points-(state.trainObservedPoints or points))/(now-state.trainObservedAt)
        if measured>0 then rate=measured end
    elseif state.lastMeasuredTrainLevel==level and n(state.lastMeasuredTrainRate)>0 and now-(state.lastMeasuredTrainAt or 0)<600 then
        rate=state.lastMeasuredTrainRate
    end
    return rate
end
function Economy.estimate(goal,points,money,income,rate)
    if not goal or rate<=0 then return math.huge,{} end
    return Economy.forecast(math.max(0,goal-points),money,income,Afk.level(player),rate,n(settings.Reserve,10)/100,settings.BuyDummy,Afk.Levels)
end
function Economy.reason(reason)
    if state.economyReason~=reason then state.economyReason=reason end
end
function Economy.farm(s,money,income,budget)
    local fl=n(attr('FarmLevel'),1); local price=Farm.Prices[fl+1]
    local count=equipped(s)
    if not settings.BuyFarm or not price or budget<price or count<s.MaxEquipped or #s.Pets<=s.MaxEquipped or not ready('farmBuy',5) then return nil end
    local spares={}; for _,p in ipairs(s.Pets) do if not p.Equipped then spares[#spares+1]=n(p.Cash) end end
    table.sort(spares,function(a,b) return a>b end)
    local gain=(spares[1] or 0)+(spares[2] or 0)
    if gain<=0 then return nil end
    return {price=price,gain=gain,payback=price/gain,level=fl}
end
function Economy.buyFarm(f)
    status('Expanding profitable farm'); attempt('farmBuy',5,'FarmUpgrade')
    if waitFor(function() return n(attr('FarmLevel'))>f.level end,3) then success('farmBuy') elseif not cancelled() then fail('farmBuy','Capacity unchanged') end
    return true
end
function Economy.invest(s,money,income,budget)
    local f=Economy.farm(s,money,income,budget)
    if not settings.Economy or not settings.Adaptive or not f or not settings.Equip or income<=0 then return false end
    local points=n(attr('ScopePoints')); local goal=state.goal or state.economyGoal or state.previewGoal
    local rate=Economy.rate(points)
    local normal=Economy.estimate(goal,points,money,income,rate)
    local expanded=Economy.estimate(goal,points,money-f.price,income+f.gain,rate)
    -- A directly measurable farm investment can outrank a dummy when it
    -- pays back quickly and materially improves the next milestone estimate.
    if f.payback<=settings.Payback and (expanded+15<normal or f.payback<=60) then
        return Economy.buyFarm(f)
    end
    return false
end
function Economy.deferGun(candidate,money,income)
    if not settings.Economy or not settings.Adaptive or not settings.Train or not settings.BuyDummy or income<=0 then return false end
    local d=dummyDecision(); if not d.next or not d.loaded then return false end
    local points=n(attr('ScopePoints')); local goal=state.goal or state.economyGoal or state.previewGoal
    local rate=Economy.rate(points)
    local nowEta=Economy.estimate(goal,points,money,income,rate)
    local afterEta=Economy.estimate(goal,points,money-candidate.Price,income,rate)
    local delay=afterEta-nowEta
    local saving=d.shortfall/income
    -- Gun ROI cannot be known from price alone; keep the next useful dummy
    -- funded when a gun would impose a material scope delay, but allow guns
    -- after a successful income hunt or when the dummy is far away.
    if saving<=180 and delay>45 and not (state.phase=='Hunt' and (state.economyHuntGain or 0)>=0.20) then
        return true
    end
    return false
end
local function upgrade(s)
    local money=n(attr('Money'))
    local count,cash=equipped(s)
    local level=Afk.level(player)
    local nextDummy=Afk.after(level)
    local reserve=math.clamp(n(settings.Reserve,10),0,90)/100
    local budget=money*(1-reserve)
    local tutorialStep=attr('Tutorial',8)
    if tutorialStep==6 then budget=money end
    local owned=Guns.owned(player)
    local best=Guns.best(player)
    if settings.BuyGun and best and attr('GunId')~=best.Id and ready('gunEquip',4) then
        if not gunShopReady() then if not cancelled() then fail('gunEquip','Shop unreachable') end; return false end
        status('Equipping owned '..best.Name); attempt('gunEquip',4,'GunShopEquip',best.Id)
        if waitFor(function() return attr('GunId')==best.Id end,3) then success('gunEquip') elseif not cancelled() then fail('gunEquip','Equipment unchanged') end; return true
    end
    if tutorialStep==8 and Economy.invest(s,money,cash,budget) then return true end
    -- Starter dummy is a tutorial prerequisite. Later investments favour training.
    if settings.BuyDummy and tutorialStep~=6 and nextDummy and n(nextDummy.Price)>0 and (level==0 and money>=nextDummy.Price or level>0 and budget>=nextDummy.Price) and ready('dummy',3) then
        status('Buying '..nextDummy.Name..' dummy')
        attempt('dummy',3,'AfkUpgrade')
        if waitFor(function() return n(attr(Afk.LevelAttribute))>level end,3) then success('dummy') elseif not cancelled() then fail('dummy','Level unchanged') end; return true
    end
    if settings.BuyGun and ready('gunBuy',4) then
        local candidate
        for _,g in pairs(Guns.ById) do
            if not owned[g.Id] and g.Id~=Guns.StartGun and n(g.Price)>0 and g.Price<=budget and (not best or g.Order>best.Order) then
                if not candidate or g.Order>candidate.Order then candidate=g end
            end
        end
        if candidate and not Economy.deferGun(candidate,money,cash) then
            if not gunShopReady() then if not cancelled() then fail('gunBuy','Shop unreachable') end; return false end
            status('Buying '..candidate.Name); attempt('gunBuy',4,'GunShopBuy',candidate.Id)
            if waitFor(function() return Guns.owned(player)[candidate.Id] end,3) then
                success('gunBuy')
                if not cancelled() and settings.BuyGun and attr('GunId')~=candidate.Id and ready('gunEquip',4) then
                    if attempt('gunEquip',4,'GunShopEquip',candidate.Id) and waitFor(function() return attr('GunId')==candidate.Id end,3) then
                        success('gunEquip')
                    elseif not cancelled() then fail('gunEquip','Same-visit equip unconfirmed') end
                end
            elseif not cancelled() then fail('gunBuy','Ownership unchanged') end; return true
        end
    end
    local fl=n(attr('FarmLevel'),1); local price=Farm.Prices[fl+1]
    if settings.BuyFarm and price and budget>=price and count>=s.MaxEquipped and #s.Pets>s.MaxEquipped and ready('farmBuy',5) then
        local spares={}; for _,p in ipairs(s.Pets) do if not p.Equipped then spares[#spares+1]=n(p.Cash) end end
        table.sort(spares,function(a,b) return a>b end)
        local gain=(spares[1] or 0)+(spares[2] or 0)
        if gain>0 and (price/gain<=settings.Payback or (not (settings.Economy and settings.Adaptive) and price<=cash*120)) then
            status('Expanding farm'); attempt('farmBuy',5,'FarmUpgrade')
            if waitFor(function() return n(attr('FarmLevel'))>fl end,3) then success('farmBuy') elseif not cancelled() then fail('farmBuy','Capacity unchanged') end; return true
        end
    end
    return false
end
local function rewards()
    if settings.Offline then
        if state.offline and ready('offlineClaim',10) then
            status('Claiming offline earnings'); attempt('offlineClaim',10,'OfflineEarnings','claim')
            if not waitFor(function() return not state.offline end,3) and not cancelled() then fail('offlineClaim','Claim unconfirmed') end; return true
        elseif not state.offlineAnswered and ready('offlineAsk',20) then attempt('offlineAsk',20,'OfflineEarnings','ask') end
    end
    if settings.Index and Index and ready('index',3) then
        local claimable=Index.claimable(player)
        for name,yes in pairs(claimable) do if yes then
            status('Claiming '..name..' collection'); attempt('index',3,'ClaimTrail',name)
            if waitFor(function() return Index.claimed(player)[name]==true end,3) then success('index') elseif not cancelled() then fail('index','Claim unconfirmed') end; return true
        end end
    end
    if settings.Bounty and Quests and n(attr('ReachStage'),1)>=Quests.UnlockStage and ready('bounty',4) then
        local q=quests()
        if q then
            local complete=0
            for _,v in pairs(q.Slots) do if n(v.Goal)>0 and n(v.Got)>=n(v.Goal) then complete=complete+1 end end
            local claimed=n(q.Claimed)
            if complete>claimed then
                status('Claiming bounty reward'); attempt('bounty',4,'Bounty','Reward',claimed+1)
                if waitFor(function() local x=quests(); return x and n(x.Claimed)>claimed end,3) then success('bounty') elseif not cancelled() then fail('bounty','Claim unconfirmed') end; return true
            end
        end
    end
    if settings.Chest and not attr('FreeChestClaimed',false) and ready('chest',60) then
        state.last.chest=os.clock()
        local id=Config and Config.FreeChest and Config.FreeChest.CommunityId
        if id then
            local ok,member=pcall(player.IsInGroup,player,id)
            if ok and member then
                status('Claiming eligible community chest'); send('FreeChestClaim')
                if waitFor(function() return attr('FreeChestClaimed',false) end,4) then success('chest') elseif not cancelled() then fail('chest','Claim unconfirmed') end; return true
            end
        end
    end
    return false
end
local function nextScopeGoal()
    local folder=workspace:FindFirstChild('Stages')
    if not folder then return nil end
    local points=n(attr('ScopePoints'))
    local current=Reach.edge(Visuals.scopeZoom(points))
    if not current then return nil end
    local goalZ
    for _,stage in ipairs(folder:GetChildren()) do
        local a,b=stage:GetAttribute('StartZ'),stage:GetAttribute('EndZ')
        if Reach.isOpen(stage) and type(a)=='number' and type(b)=='number' then
            local z=math.min(a,b)+12
            if z>current and (not goalZ or z<goalZ) then goalZ=z end
        end
    end
    if not goalZ then return nil end
    local hi=math.ceil(Visuals.scopePoints(Visuals.Scope.MaxZoom))+1
    local edge=Reach.edge(Visuals.scopeZoom(hi))
    if not edge or edge<goalZ then return nil end
    -- Cache by fixed stage threshold, not by current scope zoom.
    local cached=state.scopeGoalCache
    if cached and cached.z==goalZ and cached.goal>points then return cached.goal end
    local lo=0
    while lo<hi do
        local mid=math.floor((lo+hi)/2)
        if (Reach.edge(Visuals.scopeZoom(mid)) or -math.huge)>=goalZ then hi=mid else lo=mid+1 end
    end
    local goal=math.max(math.floor(points)+1,lo)
    state.scopeGoalCache={z=goalZ,goal=goal}
    return goal
end
function Economy.phase(s,goal,points,rate,now)
    local count,income=equipped(s)
    local remaining=math.max(0,goal-points)
    local eta=remaining/rate
    local money=n(attr('Money'))
    local predicted,plan=Economy.estimate(goal,points,money,income,rate)
    state.economyGoal=goal; state.economyETA=predicted; state.economyPlan=plan
    if count<s.MaxEquipped then Economy.reason('Fill available pen slots'); return 'Hunt' end
    local age=math.max(0,now-state.phaseAt)
    if state.phase=='Hunt' then
        local h=state.economyHunt
        if not h or h.token~=state.phaseAt then
            h={token=state.phaseAt,at=now,income=income,catches=state.catchCount,lastIncome=income,lastCount=state.catchCount,poor=0,good=0}
            state.economyHunt=h; state.economyHuntGain=0
        end
        local catches=math.max(0,state.catchCount-h.catches)
        if state.catchCount>h.lastCount then
            local delta=(income-h.lastIncome)/math.max(1,h.lastIncome)
            h.latest=delta
            h.smoothed=h.smoothed and (0.65*delta+0.35*h.smoothed) or delta
            local interval=math.max(5,now-(h.resultAt or h.at))
            h.cycle=h.cycle and (0.5*h.cycle+0.5*interval) or interval
            h.resultAt=now
            if delta>=0.04 then h.good=h.good+1; h.poor=0 else h.poor=h.poor+1 end
            h.lastIncome=income; h.lastCount=state.catchCount
            state.economyHuntGain=math.max(0,(income-h.income)/math.max(1,h.income))
        end
        local huntAge=now-h.at
        local minTime=math.max(15,settings.HuntSeconds)
        local maxTime=math.min(360,math.max(180,minTime*6))
        -- Review early; only keep hunting past the ordinary review window
        -- when measured marginal income still justifies the opportunity cost.
        local productive=h.latest and h.latest>=0.04 and h.poor==0
        local reviewTime=productive and maxTime or math.max(90,minTime*3)
        local function trainNext(reason)
            state.economyLastGain=state.economyHuntGain or 0
            state.economyLastPoor=h.poor
            state.economyLastMarginal=h.smoothed or 0
            state.economyLastCycle=h.cycle or 25
            state.economyLastHuntAt=now
            Economy.reason(reason); return 'Train'
        end
        if eta<=90 and (catches>=1 or huntAge>=12) then return trainNext('Finish nearby scope milestone') end
        if huntAge>=reviewTime or catches>=14 then return trainNext('Bounded hunting review; resume training') end
        if catches>=2 and h.poor>=2 then return trainNext('Diminishing income returns; train instead') end
        if huntAge>=minTime then
            if catches==0 then return trainNext('No confirmed catch during hunting window') end
            if h.good==0 or h.poor>=1 and catches>=2 then return trainNext('Limited income gains; resume training') end
            -- Estimate the benefit of another 30s hunting window using half
            -- the observed per-catch income gain, not an assumed rare catch.
            local recent=math.clamp((h.smoothed or 0)*0.5,0,0.40)
            local horizon=math.clamp(h.cycle or 25,15,60)
            local future=Economy.estimate(goal,points,money+income*horizon,income*(1+recent),rate)
            local saving=predicted-(horizon+future)
            -- Even if the next dummy cannot help this particular milestone,
            -- a proven material income gain can be useful for future goals.
            if saving<=10 and (eta<=480 or recent<0.035) then return trainNext('Extra hunting has low projected value') end
            Economy.reason('Income gains justify another short hunt'); return 'Hunt'
        end
        Economy.reason('Sample reachable animals for income improvements'); return 'Hunt'
    end
    if state.phase~='Train' then Economy.reason('Initial hunting assessment'); return 'Hunt' end
    local d=dummyDecision()
    local save=income>0 and d.shortfall/income or math.huge
    local upgradeUseful=d.next and settings.BuyDummy and #plan>0
    local actualAge=attr('AfkTraining',false)==true and state.trainSessionAt and math.max(0,now-state.trainSessionAt) or age
    local minTrain=math.max(30,settings.TrainSeconds)
    local probe=math.max(minTrain,math.min(settings.MaxTrainSeconds,180))
    local lastGain=state.economyLastGain
    local marginal=state.economyLastMarginal or 0
    if lastGain and lastGain>=0.15 and marginal>=0.04 then
        probe=math.max(minTrain,math.min(settings.MaxTrainSeconds,120))
    elseif lastGain and (lastGain<0.04 or marginal<0.025) then
        probe=math.max(minTrain,math.min(settings.MaxTrainSeconds,360))
    end
    if eta<240 then probe=math.max(probe,eta) end
    if eta<=90 then Economy.reason('Finish scope milestone before hunting'); return 'Train' end
    if upgradeUseful and (d.reason=='Eligible' or save<=60) and actualAge<settings.MaxTrainSeconds+120 then Economy.reason('Stay training for imminent useful dummy upgrade'); return 'Train' end
    if state.lastDummyUpgradeAt and now-state.lastDummyUpgradeAt<45 then Economy.reason('Measure new dummy training speed'); return 'Train' end
    if actualAge>=probe then Economy.reason('Recheck hunting income before long scope grind'); return 'Hunt' end
    Economy.reason('Train and accumulate cash between income checks'); return 'Train'
end
local function nextPhase(s)
    local count,cash=equipped(s)
    if not settings.Hunt or not settings.AutoFire or #s.Pets>=1000 then return settings.Train and 'Train' or 'Idle' end
    if not settings.Train or count==0 or cash<=0 then return 'Hunt' end
    local goal=(state.phase=='Train' and state.goal) or nextScopeGoal()
    if not goal then return 'Hunt' end
    local points=n(attr('ScopePoints'))
    local dummy=Afk.Levels[Afk.level(player)]
    local gain=dummy and math.max(1,Afk.gain(player,dummy.Points))*2 or 0
    if gain<=0 then return 'Hunt' end
    local now=os.clock()
    if state.trainObservedLevel==Afk.level(player) and state.trainObservedAt and now-state.trainObservedAt>=8 then
        local observed=(points-(state.trainObservedPoints or points))/(now-state.trainObservedAt)
        if observed>0 then gain=observed end
    elseif state.lastMeasuredTrainLevel==Afk.level(player) and state.lastMeasuredTrainRate and now-(state.lastMeasuredTrainAt or 0)<600 then
        gain=state.lastMeasuredTrainRate
    end
    local eta=math.max(0,goal-points)/gain
    local age=now-state.phaseAt
    if state.phase=='Train' and state.goal and points>=state.goal then state.huntUntil=os.clock()+math.max(15,settings.HuntSeconds); return 'Hunt' end
    if settings.Adaptive and settings.Economy and settings.TrainToGoal then
        local stableRate=Economy.rate(points); return Economy.phase(s,goal,points,stableRate>0 and stableRate or gain,now)
    end
    if state.phase=='Hunt' and (state.huntUntil or 0)>os.clock() then return 'Hunt' end
    if settings.Adaptive then
        if count<s.MaxEquipped then return 'Hunt' end
        if state.phase=='Train' then
            local limit=settings.TrainSeconds
            if settings.TrainToGoal and state.goal and points<state.goal then
                -- Do not repeatedly interrupt a productive training session
                -- merely because its initial 30-second timer expired.
                limit=math.max(limit,settings.MaxTrainSeconds)
                -- Preserve the existing soft cap; finish a nearby milestone or
                -- allow a short useful window after a confirmed dummy upgrade.
                local d=dummyDecision()
                local upgradeWait=cash>0 and d.shortfall/cash or math.huge
                local grace=0
                if eta<=90 then grace=math.max(grace,math.min(90,eta+5)) end
                if d.reason=='Eligible' or (d.next and settings.BuyDummy and upgradeWait<=60) then grace=math.max(grace,90) end
                if state.lastDummyUpgradeAt and now-state.lastDummyUpgradeAt<120 then grace=math.max(grace,120) end
                if grace>0 then
                    state.trainExtensionUntil=math.max(state.trainExtensionUntil or 0,math.min(state.phaseAt+limit+120,now+grace))
                end
                limit=math.max(limit,math.min(settings.MaxTrainSeconds+120,(state.trainExtensionUntil or state.phaseAt)-state.phaseAt))
            elseif state.goal and points<state.goal and eta<=math.max(0,settings.TrainSeconds*2-age) then
                limit=settings.TrainSeconds*2
            end
            if age>=limit then
                if state.lastCapPhase~=state.phaseAt then state.lastCapPhase=state.phaseAt end
                return 'Hunt'
            end
            return 'Train'
        end
        if state.phase=='Hunt' and age>=8 and eta<=settings.TrainSeconds*2 then return 'Train' end
    end
    local duration=state.phase=='Train' and settings.TrainSeconds or settings.HuntSeconds
    if state.phase~='Hunt' and state.phase~='Train' then return 'Hunt' end
    if age>=duration then return state.phase=='Hunt' and 'Train' or 'Hunt' end
    return state.phase
end
local function perform(feature,action,fn,...)
    if feature and not settings[feature] then status(action..' disabled'); return false end
    activeFeature=feature; activeEpoch=state.epoch; state.action=action
    local ok,result=pcall(fn,...)
    local wasCancelled=cancelled()
    if feature=='Hunt' or mouseLocked then clearAim() end
    activeFeature=nil; activeEpoch=nil; state.action='Idle'
    if not ok and not wasCancelled then fail('controller',result); return false end
    return ok and result or false
end
local function tutorial(s,t)
    if t==1 or t==7 then state.phase='Hunt'; return perform('Hunt','Tutorial hunt',hunt) end
    if t==2 then state.phase='Place'; return perform('Equip','Tutorial placement',tutorialPlace,s) end
    if t==3 then
        state.phase='Dummy'; if not ready('tutorialDummy',4) then return end
        return perform('BuyDummy','Tutorial dummy',function()
            local level=Afk.level(player); local d=Afk.after(level)
            if level>=1 then status('Waiting for tutorial dummy acknowledgement'); return end
            if not d or n(attr('Money'))<d.Price then status('Saving for first dummy'); return end
            attempt('tutorialDummy',4,'AfkUpgrade')
            if waitFor(function() return n(attr(Afk.LevelAttribute))>=1 end,4) then success('tutorialDummy') elseif not cancelled() then fail('tutorialDummy','Purchase unconfirmed') end
        end)
    end
    if t==4 then state.phase='Train'; return perform('Train','Tutorial training',train) end
    if t==5 then state.phase='Leave'; return perform(nil,'Tutorial leave',leaveTraining) end
    if t==6 then
        state.phase='Gun'; if not ready('tutorialGun',4) then return end
        return perform('BuyGun','Tutorial gun',function()
            local id=Tutorial and Tutorial.Gun or 2; local g=Guns.ById[id]
            if Guns.owned(player)[id] then status('Waiting for tutorial gun acknowledgement'); return end
            if not g or n(attr('Money'))<g.Price then status('Saving for tutorial gun'); return end
            if not gunShopReady() then if not cancelled() then fail('tutorialGun','Shop unreachable') end; return end
            attempt('tutorialGun',4,'GunShopBuy',id)
            if waitFor(function() return Guns.owned(player)[id] end,4) then success('tutorialGun') elseif not cancelled() then fail('tutorialGun','Ownership unconfirmed') end
        end)
    end
end
-- Finish tutorial catches before starting another activity. Never set the
-- server-owned tutorial attribute or infer completion from a catch alone.
local function finishTutorialCatch(t)
    local pending=state.postTutorialCatch
    if not pending then return false end
    if not leaveScope() then
        status('Waiting for scope exit after tutorial catch')
        return true
    end
    if t<=pending.step then
        status('Waiting for server tutorial acknowledgement ('..pending.step..')')
        if os.clock()-pending.at>=15 then
            state.postTutorialCatch=nil
            fail('hunt','Tutorial step '..pending.step..' still unconfirmed after '..pending.animal)
        end
        return true
    end
    state.postTutorialCatch=nil
    success('hunt')
    state.phase='Hunt'; state.phaseAt=os.clock(); state.goal=nil
    if pending.step==7 and attr('OnScopeLine',false) then
        local front=Farm.frontOf(player.UserId)
        if typeof(front)=='CFrame' then
            status('Leaving shooting line after final tutorial catch')
            perform(nil,'Tutorial return to farm',function()
                if not move(front.Position,12) and not cancelled() then

                end
            end)
        end
    end
    return true
end
-- A confirmed catch and its presentation are different transactions.
-- Let the original Hunt handler finish first; never move during a fade or
-- takeover. Recover a stranded scope only when no native sequence is active.
local function finishPresentation()
    local p=state.presentation
    if not p then return false end
    clearAim(); observePresentation(p)
    local elapsed=os.clock()-p.at
    if WorldEvent and WorldEvent.active() then
        p.eventInterrupted=true; p.clearAt=nil; status('Catch interrupted by world event'); return true
    end
    if introActive() or (Hatch and Hatch.isPlaying()) then p.clearAt=nil; status('Waiting for native transition'); return true end
    if Cutscene and Cutscene.isPlaying() then
        p.clearAt=nil; p.returnGraceAt=nil
        if not p.sawReveal then p.sawReveal=true; p.revealAt=os.clock() end
        status(settings.Enabled and 'Native catch reveal' or 'Paused: native reveal awaiting player')
        local skipVisible=revealPromptVisible('TO SKIP')
        local continueVisible=revealPromptVisible('TO CONTINUE')
        if skipVisible then p.skipOffered=true; recordPresentationTime(p,'skipOfferAt') end
        if continueVisible then p.continueWasVisible=true
        elseif p.continueWasVisible and not p.continueGoneAt then p.continueGoneAt=os.clock() end
        if continueVisible then recordPresentationTime(p,'continueAt') end
        if not p.skipConfirmed and revealPromptVisible('SKIPPING...') then
            p.skipConfirmed=true; p.skipAckAt=os.clock(); state.skipStatus='Acknowledged by native UI'
        end
        local foreground=not settings.NoDesktopInput and Focus.active()
        -- Background: no mouse/keyboard injection, even if the game renders.
        -- Seen-animal animation skip has no verified non-input path.
        local methods={'Mouse','Mouse'}
        if state.inputUnavailable and state.inputUnavailable.Mouse then methods={} end
        if os.clock()<(state.skipInputBackoff or 0) then methods={} end
        if skipVisible and not foreground and settings.AutoSkipSeen then
            state.skipStatus='Desktop-safe: native skip deferred'
            if not p.backgroundSkip then p.backgroundSkip=true end
        end
        if foreground and settings.Enabled and settings.AutoSkipSeen and skipVisible and not continueVisible and not p.skipConfirmed and (p.skipAttempts or 0)<#methods and os.clock()-(p.lastSkipAttempt or -math.huge)>=0.8 then
            p.skipAttempts=(p.skipAttempts or 0)+1; p.lastSkipAttempt=os.clock()
            local method=methods[p.skipAttempts]; local ok,detail=tryPresentationInput(method)
            p.skipSent=p.skipSent or ok
            if not p.skipConfirmed then state.skipStatus=ok and ('Awaiting acknowledgement ('..method..')') or ('Input unavailable ('..method..')') end
        elseif skipVisible and not settings.AutoSkipSeen then state.skipStatus='Offered; disabled' end
        if foreground and skipVisible and not p.skipConfirmed and (p.skipAttempts or 0)>=2 and os.clock()-(p.lastSkipAttempt or 0)>=1 and not p.skipFailedLogged then
            p.skipFailedLogged=true; state.skipInputBackoff=os.clock()+60
            state.skipStatus='Native skip unacknowledged; normal reveal'
        end
        -- Normal input lets the native inner reveal finish its audio and
        -- animation cleanup. Never cancel a successful reveal to save time.
        if continueVisible and settings.Enabled and settings.AutoContinue and not foreground then
            p.finalPromptAt=p.finalPromptAt or os.clock()
            if settings.RevealRecovery and not p.promptRecoveryAttempted and os.clock()-p.finalPromptAt>=0.15 then
                p.promptRecoveryAttempted=true
                p.promptRecovered=recoverFinalPrompt()
            end
            if not settings.RevealRecovery or (p.promptRecoveryAttempted and not p.promptRecovered) then
                status('Desktop-safe: waiting for manual continuation')
            end
            return true
        end
        if not p.continueMethods then
            p.continueMethods={}
            for _,method in ipairs({'Mouse','Mouse'}) do
                if not (state.inputUnavailable and state.inputUnavailable[method]) then p.continueMethods[#p.continueMethods+1]=method end
            end
        end
        local cm=p.continueMethods
        if continueVisible then p.finalPromptAt=p.finalPromptAt or os.clock() end
        local attemptLimit=settings.RevealRecovery and math.min(2,#cm) or #cm
        if foreground and settings.Enabled and settings.AutoContinue and continueVisible and (p.continueAttempts or 0)<attemptLimit and os.clock()-(p.lastContinueAttempt or -math.huge)>=0.65 then
            p.continueAttempts=(p.continueAttempts or 0)+1; p.lastContinueAttempt=os.clock()
            local method=cm[p.continueAttempts]; local ok,detail=tryPresentationInput(method)
            p.continueSent=p.continueSent or ok
        elseif settings.Enabled and settings.AutoContinue and continueVisible and (p.continueAttempts or 0)>=attemptLimit then
            if settings.RevealRecovery and not p.promptRecoveryAttempted and os.clock()-(p.lastContinueAttempt or p.finalPromptAt or 0)>=0.8 then
                p.promptRecoveryAttempted=true
                p.promptRecovered=recoverFinalPrompt()
            elseif not p.continueWarn and (not settings.RevealRecovery or (p.promptRecoveryAttempted and not p.promptRecovered)) then
                p.continueWarn=true
            end
        end
        if continueVisible and p.continueWarn then status('Manual continuation needed') end
        if elapsed>75 and not p.timeoutReported then p.timeoutReported=true end
        return true
    end
    if p.sawReveal and not p.revealEndAt then
        p.revealEndAt=os.clock()
    end
    if p.held and attr('HeldPet')==p.held then p.heldConfirmed=true end
    if fadeActive() or attr('CutsceneQuiet')==true then p.clearAt=nil; p.returnGraceAt=nil; status('Waiting for native fade / return'); return true end
    if elapsed<1.5 then status('Waiting for native catch presentation'); return true end
    if Scope.isActive() then
        p.clearAt=nil; status('Waiting for scope cleanup')
        if not settings.Enabled or elapsed<2.5 then return true end
        if not p.exitAt or os.clock()-p.exitAt>3 then
            p.exitAt=os.clock()
            leaveScope()
        end
        return true
    end
    if attr('OnScopeLine',false) then
        status('Waiting for native farm return'); p.clearAt=nil
        p.returnGraceAt=p.returnGraceAt or os.clock()
        if not settings.Enabled or elapsed<4 or os.clock()-p.returnGraceAt<1.5 then return true end
        if not p.returnAt or os.clock()-p.returnAt>=5 then
            p.returnAt=os.clock()
            local front=Farm.frontOf(player.UserId)
            if typeof(front)=='CFrame' then
                perform(nil,'Catch return recovery',function() return move(front.Position,12) end)
            end
        end
        return true
    end
    local pg=gui(); local huntGui=pg and pg:FindFirstChild('Hunt')
    local resources=presentationResources()
    if (huntGui and huntGui:IsA('ScreenGui') and huntGui.Enabled) or resources.gui or resources.world or resources.lighting or not resources.camera then
        p.clearAt=nil; status('Waiting for native presentation resources')
        if elapsed>25 and not p.uiWarn then
            p.uiWarn=true
        end
        return true
    end
    if not p.clearAt then p.clearAt=os.clock(); return true end
    if os.clock()-p.clearAt<0.8 then return true end
    local reason=p.eventInterrupted and 'World event interruption' or p.sawReveal and 'Native presentation ended' or 'Presentation not observed; resources clear'
    presentationSummary(p,reason)
    state.presentation=nil; state.ownScope=false
    if state.pendingShot and state.pendingShot.result and state.pendingShot.result.id==p.id then state.pendingShot=nil end
    status('Catch presentation complete')
    return true
end
local function step()
    state.lastTick=os.clock()
    if finishPresentation() then return end
    if not settings.Enabled then status('Paused'); return end
    if not permitted('controller') then status('Controller recovery cooldown'); return end
    if not root() then status('Waiting for character'); return end
    if state.pendingShot then
        local pending=state.pendingShot
        if pending.result then
            state.pendingShot=nil
            if not pending.result.ok then
                state.blocked[pending.id]=os.clock()+8
                if pending.result.reason=='Wait' then holdCatch(12.5) end
            end
        elseif os.clock()-pending.at<12 then status('Waiting for native shot confirmation'); return
        else
            state.expiredShot=pending; state.pendingShot=nil
            state.blocked[pending.id]=os.clock()+8
            fail('hunt','No confirmation after 12s')
        end
    end
    if busy() then
        clearAim(); state.lastBusyAt=os.clock(); status('Waiting for game sequence'); return
    end
    -- Presentation is already cleared above. The independent catch lock
    -- remains enforced by hunt(); unrelated progression may now continue.
    if catchRemaining()>0 and tutorialStep()<8 then
        clearAim(); status('Waiting for tutorial catch cooldown'); return
    end
    if os.clock()-(state.lastBusyAt or -math.huge)<0.6 then
        clearAim(); status('Waiting for game sequence to settle'); return
    end
    local t=tutorialStep()
    if t==0 then status('Waiting for tutorial state'); return end
    if finishTutorialCatch(t) then return end
    if t==1 then tutorial(nil,t); return end
    if attr('Money')==nil or attr(Afk.LevelAttribute)==nil then status('Waiting for player data'); return end
    local s=inv()
    if not s then status('Synchronising inventory'); attempt('sync',5,'EggAction','Sync'); return end
    if t<8 then tutorial(s,t); return end
    reconcileSales(s)
    if settings.Economy and settings.Adaptive and os.clock()-(state.economyGoalAt or -math.huge)>=3 then
        state.economyGoal=state.goal or nextScopeGoal(); state.economyGoalAt=os.clock()
    end
    if attr('AfkTraining',false)==true and state.phase=='Train' and settings.Train and nextPhase(s)=='Train' then
        local d=dummyDecision()
        if d.reason=='Eligible' then
            perform('BuyDummy','Training upgrade',function()
                local old=d.level
                if attempt('dummy',3,'AfkUpgrade') and waitFor(function() return Afk.level(player)>old end,3) then success('dummy')
                elseif not cancelled() then fail('dummy','Level unchanged') end
            end)
            return
        end
        perform('Train','Training',train); return
    end
    if perform(nil,'Rewards',rewards) then return end
    if settings.Equip and perform('Equip','Farm optimisation',equipBest,s) then return end
    if perform(nil,'Upgrades',upgrade,s) then return end
    if settings.AutoSell and perform('AutoSell','Animal sales',sellSurplus,s) then return end
    if settings.Hatch and perform('Hatch','Owned egg hatch',hatchEgg,s) then return end
    local next=nextPhase(s)
    if next~=state.phase then
        local prev=state.phase
        if prev=='Train' and next=='Hunt' then state.huntUntil=os.clock()+math.max(15,settings.HuntSeconds) end
        state.phase=next; state.phaseAt=os.clock(); state.trainExtensionUntil=nil; state.goal=next=='Train' and nextScopeGoal() or nil
        if next=='Hunt' then local _,income=equipped(s); state.economyHunt={token=state.phaseAt,at=state.phaseAt,income=income,catches=state.catchCount,lastIncome=income,lastCount=state.catchCount,poor=0,good=0}; state.economyHuntGain=0 end
    end
    if next=='Train' then perform('Train','Training',train)
    elseif next=='Hunt' then perform('Hunt','Hunting',hunt)
    else status('No enabled activity') end
end
connect('HerdKill',function(id,userId,animal,scale,mutation,mystery,held,dice,snipe,seen,odds)
    if userId==player.UserId then
        local previousEvent=state.catchEvents[id]
        if previousEvent and previousEvent.ok and os.clock()-previousEvent.at<30 then return end
        catchId=id; catchAt=os.clock(); clearAim(); state.scopeEntryStarted=nil; state.scopeReadyAt=nil
        local result={ok=true,at=catchAt,animal=animal,id=id}
        state.catchEvents[id]=result
        local pending=state.pendingShot
        if (not pending or pending.id~=id) and state.expiredShot and state.expiredShot.id==id and catchAt-state.expiredShot.at<=30 then
            pending=state.expiredShot; state.expiredShot=nil
        end
        if pending and not (pending.result and pending.result.ok) then
            pending.result=result
            state.catchCount=state.catchCount+1; success('hunt')
            if pending.step==1 or pending.step==7 then
                state.postTutorialCatch={step=pending.step,at=catchAt,animal=animal}
            end
            if state.presentation then disconnectPresentation(state.presentation) end
            state.presentation={at=catchAt,id=id,animal=animal,step=pending.step,scale=scale,mutation=mutation,mystery=mystery==true,held=type(held)=='number' and held or nil,dice=type(dice)=='table' and dice or nil,snipe=snipe==true,seen=seen,odds=odds,shotAt=pending.at,entryAt=pending.entryAt,scopeAt=pending.scopeAt,aimAt=pending.aimAt}
            state.skipStatus=seen==true and 'Eligible; awaiting native prompt' or seen==false and 'Server ineligible' or 'Eligibility unknown'
            observePresentation(state.presentation)
        end
        state.lastCatch=os.clock(); holdCatch(12.5)
    end
end)
connect('HerdRefused',function(id,reason)
    if type(id)=='number' then
        local result={ok=false,at=os.clock(),reason=reason,id=id}
        if state.catchEvents[id] and state.catchEvents[id].ok then return end
        state.catchEvents[id]=result
        if state.pendingShot and id==state.pendingShot.id then state.pendingShot.result=result end
    end
end)
connect('OfflineEarnings',function(a,b)
    if a=='claimed' then state.offline=false; state.offlineAnswered=true; success('offlineClaim') elseif type(a)=='number' and type(b)=='number' then state.offline=a>0; state.offlineAnswered=true end
end)
local function onTrainingChanged()
    if not running or not state.observationReady then return end
    local active=attr('AfkTraining',false)==true
    local now=os.clock()
    local points=n(attr('ScopePoints'))
    if active then
        state.trainSessionAt=now
        state.trainObservedAt=now; state.trainObservedPoints=points
        state.trainObservedLevel=Afk.level(player)
        state.requestedTrainExit=nil
    else
        local observedDuration=state.trainObservedAt and now-state.trainObservedAt or nil
        local observedGain=state.trainObservedPoints and math.max(0,points-state.trainObservedPoints) or nil
        state.trainSessionAt=nil
        if observedDuration and observedDuration>=5 and observedGain and observedGain>0 and state.trainObservedLevel==Afk.level(player) then
            state.lastMeasuredTrainRate=observedGain/observedDuration; state.lastMeasuredTrainLevel=state.trainObservedLevel; state.lastMeasuredTrainAt=now
        end
        -- A fresh attempt should not inherit a stale movement/progress timer.
        state.trainStartedAt=nil; state.trainStartedPoints=nil; state.trainProgressAt=nil; state.trainPoints=nil
        state.trainObservedAt=nil; state.trainObservedPoints=nil; state.requestedTrainExit=nil
    end
end
connections[#connections+1]=player:GetAttributeChangedSignal('AfkTraining'):Connect(function()
    pcall(onTrainingChanged)
end)
connections[#connections+1]=player.CharacterAdded:Connect(function()
    state.requestedTrainExit=nil; state.trainObservedAt=nil; state.trainObservedPoints=nil
    state.lastMeasuredTrainRate=nil
    cancelTravel(); clearAim(); catchId=nil; catchAt=nil; state.pendingShot=nil; state.expiredShot=nil
    if state.presentation then presentationSummary(state.presentation,'Character respawn; presentation interrupted'); state.presentation=nil end
    state.trainStartedAt=nil; state.trainStartedPoints=nil; state.trainProgressAt=nil; state.trainPoints=nil; state.huntUntil=nil
    state.economyHunt=nil; state.economyLastGain=nil; state.economyLastMarginal=nil; state.economyLastCycle=nil; state.scopeGoalCache=nil; state.economyReason=nil; state.economyGoal=nil; state.economyETA=nil; state.economyPlan=nil
    state.epoch=state.epoch+1; state.phase='Hunt'; state.phaseAt=os.clock(); state.goal=nil; state.last={}; state.blocked={}; state.retryAt={}; state.failures={}; state.catchEvents={}; state.lastBusyAt=os.clock(); state.lastCatch=0; state.postTutorialCatch=nil; state.ownTraining=false; state.ownScope=false
end)
local function prettyTime(seconds)
    if type(seconds)~='number' or seconds~=seconds or seconds==math.huge or seconds<0 then return 'Unavailable' end
    seconds=math.ceil(seconds)
    if seconds>=3600 then return string.format('%dh %02dm',math.floor(seconds/3600),math.floor(seconds%3600/60)) end
    return string.format('%dm %02ds',math.floor(seconds/60),seconds%60)
end
local function trainingEstimate()
    local points=n(attr('ScopePoints'))
    local active=attr('AfkTraining',false)==true
    local goal=state.goal
    if not goal and os.clock()-(state.previewGoalAt or -math.huge)>=3 then
        state.previewGoal=nextScopeGoal(); state.previewGoalAt=os.clock()
    end
    goal=goal or state.previewGoal
    local dummy=Afk.Levels[Afk.level(player)]
    local nominal=dummy and n(Afk.gain(player,dummy.Points))*2 or 0
    local elapsed=state.trainObservedAt and os.clock()-state.trainObservedAt or 0
    local gained=state.trainObservedPoints and math.max(0,points-state.trainObservedPoints) or 0
    local rate,source=nominal,'base estimate'
    local level=Afk.level(player)
    if active and elapsed>=5 and gained>0 and state.trainObservedLevel==level then
        rate=gained/elapsed; source='measured'
    elseif state.lastMeasuredTrainLevel==level and state.lastMeasuredTrainRate and os.clock()-(state.lastMeasuredTrainAt or 0)<600 then
        rate=state.lastMeasuredTrainRate; source='last session'
    end
    local eta=goal and rate>0 and math.max(0,goal-points)/rate or nil
    -- One-upgrade forecast, explicitly an estimate: continuous training,
    -- constant earnings, no other spending, and unchanged multipliers.
    local projected,saveTime
    local d=dummyDecision(); local invState=inv()
    if eta and dummy and d.next and settings.BuyDummy and d.loaded and invState and rate>0 and dummy.Points>0 then
        local _,income=equipped(invState)
        if income>0 then
            saveTime=d.shortfall/income
            local nextRate=rate*d.next.Points/dummy.Points
            if nextRate>rate and saveTime<eta then projected=saveTime+math.max(0,goal-points-saveTime*rate)/nextRate end
        end
    end
    local multi,plan
    if settings.Economy and settings.Adaptive and goal and invState and rate>0 then
        local _,income=equipped(invState)
        multi,plan=Economy.estimate(goal,points,d.money,income,rate)
    end
    return points,goal,rate,source,eta,projected,saveTime,multi,plan
end
connections[#connections+1]=player:GetAttributeChangedSignal(Afk.LevelAttribute):Connect(function()
    state.lastDummyUpgradeAt=os.clock()
    state.lastMeasuredTrainRate=nil; state.lastMeasuredTrainLevel=nil; state.lastMeasuredTrainAt=nil
    if attr('AfkTraining',false)==true then
        state.trainObservedAt=os.clock(); state.trainObservedPoints=n(attr('ScopePoints')); state.trainObservedLevel=Afk.level(player)
        state.trainStartedAt=state.trainObservedAt; state.trainStartedPoints=state.trainObservedPoints
    end
end)
local function displayState()
    if not settings.Enabled then return state.presentation and 'Paused: native presentation' or 'Paused','Paused' end
    if state.presentation then return state.status,'Catch presentation' end
    if state.pendingShot then return state.status,'Shot pending' end
    if attr('AfkTraining',false)==true and (state.action=='Idle' or state.action=='Training') then return 'Training scope points','Training (active)' end
    if state.action~='Idle' then return state.status,state.action end
    if catchRemaining()>0 then return 'Waiting for catch cooldown','Cooldown' end
    if state.phase=='Train' and settings.Train and (state.status=='Training scope points' or state.status=='Travelling to training circle') then return 'Waiting to enter training','Training (pending)' end
    return state.status,state.action
end
local function stopMovement()
    cancelTravel()
    local r,h=root(); if r and h then pcall(h.MoveTo,h,r.Position) end
end
local function unload()
    if not running then return end
    settings.Enabled=false; running=false; state.epoch=state.epoch+1; clearAim(); stopMovement()
    if aimBound then
        for _,name in ipairs({aimPreBind,aimBind,aimCheckBind}) do pcall(RunService.UnbindFromRenderStep,RunService,name) end
        aimBound=false
    end
    disconnectPresentation(state.presentation); state.presentation=nil
    if state.ownScope and Scope.isActive() and not busy() then pcall(Scope.exit) end
    if state.ownTraining and attr('AfkTraining',false) then local r=remotes:FindFirstChild('AfkLeave'); if r then pcall(r.FireServer,r) end end
    for _,c in ipairs(connections) do pcall(c.Disconnect,c) end
    if window then pcall(window.Destroy,window) end
    if env[key] and env[key].Unload==unload then env[key]=nil end
    if type(env.SnipeForAnimalsHub)=='table' and env.SnipeForAnimalsHub.Destroy==unload then env.SnipeForAnimalsHub=nil end
end

-- ───────────── Zentynal hub UI ─────────────
local HUB_URL = 'https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua'
local function loadHub()
    local src
    local ok, body = pcall(function() return game:HttpGet(HUB_URL .. '?t=' .. tostring(math.floor(os.time() / 60)), true) end)
    if ok and type(body) == 'string' and not body:find('^404') then src = body end
    if not src then pcall(function() src = request and request({ Url = HUB_URL, Method = 'GET' }).Body end) end
    if type(src) ~= 'string' or src:find('^404') then error('[Zentynal Snipe] Could not download ZentynalHub.lua') end
    local fn, err = loadstring(src, '@ZentynalHub')
    if not fn then error('[Zentynal Snipe] ZentynalHub failed to compile: ' .. tostring(err)) end
    return fn()
end
local hubOk, Hub = pcall(loadHub)
if not hubOk or type(Hub) ~= 'table' or type(Hub.Create) ~= 'function' then warn('[Zentynal Snipe] Could not load interface: ' .. tostring(Hub)); unload(); return end
if type(previous) == 'table' and type(previous.Unload) == 'function' then pcall(previous.Unload) end
env[key] = { Unload = unload }
env.SnipeForAnimalsHub = { Destroy = unload }

-- Remove any leftover hub windows from an earlier run.
for _, parentName in ipairs({ 'CoreGui', 'PlayerGui' }) do
    pcall(function()
        local parent = parentName == 'CoreGui' and game:GetService('CoreGui') or player:FindFirstChildOfClass('PlayerGui')
        local roots = { parent }
        if parentName == 'CoreGui' and type(gethui) == 'function' then local h = gethui(); if h and h ~= parent then roots[#roots + 1] = h end end
        for _, r in ipairs(roots) do
            for _, g in ipairs(r:GetChildren()) do
                if g.Name == 'ZentynalWindow' or g.Name == 'SnipeForAnimalsHub' or g.Name == 'PuckHubSnipeAnimals' then pcall(g.Destroy, g) end
            end
        end
    end)
end

-- Settings persistence (Zentynal has no config system, so save a small JSON file).
local CONFIG_DIR, CONFIG_FILE = 'Zentynal', 'Zentynal/SnipeForAnimals.json'
local canSave = type(writefile) == 'function' and type(readfile) == 'function' and type(isfile) == 'function'
local loadingConfig = false
local function saveConfig()
    if not canSave or loadingConfig then return end
    pcall(function()
        if type(isfolder) == 'function' and type(makefolder) == 'function' and not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
        local out = {}
        for k, v in pairs(settings) do if type(v) == 'boolean' or type(v) == 'number' then out[k] = v end end
        writefile(CONFIG_FILE, HS:JSONEncode(out))
    end)
end
local saveQueued = false
local function queueSave()
    if saveQueued then return end
    saveQueued = true
    task.delay(1, function() saveQueued = false; saveConfig() end)
end
if canSave then
    pcall(function()
        if isfile(CONFIG_FILE) then
            local data = HS:JSONDecode(readfile(CONFIG_FILE))
            if type(data) == 'table' then
                for k, v in pairs(data) do
                    if defaults[k] ~= nil and type(v) == type(defaults[k]) then settings[k] = v end
                end
            end
        end
    end)
end

-- The native scope hides ordinary PlayerGui screens. Mark only our own
-- screen as persistent, leaving every native interface unchanged.
local function markOwnGui(obj)
    if obj:IsA('ScreenGui') and obj.Name == 'ZentynalWindow' then
        obj:SetAttribute('UiRole', 'Always')
    end
end
local pg = player:FindFirstChildOfClass('PlayerGui')
if pg then
    connections[#connections + 1] = pg.DescendantAdded:Connect(markOwnGui)
    for _, obj in ipairs(pg:GetDescendants()) do markOwnGui(obj) end
end

local built, err = pcall(function()
    window = Hub.Create({
        Game = 'Snipe for Animals',
        Supported = true,
        Size = UDim2.fromOffset(820, 560),
        ToggleKey = Enum.KeyCode.RightShift,
    })
    local function applyToggle(k, v)
        local old = settings[k]; settings[k] = v == true
        if old ~= settings[k] and not v then state.epoch = state.epoch + 1; clearAim(); stopMovement() end
        if k == 'Enabled' and old ~= settings[k] then state.phaseAt = os.clock(); state.economyHunt = nil; state.huntUntil = nil; state.trainExtensionUntil = nil end
        if k == 'Economy' and old ~= settings[k] then state.phaseAt = os.clock(); state.economyHunt = nil; state.economyLastGain = nil end
        if k == 'LockAimMouse' and not v then releaseAimMouse() end
        if (k == 'Hunt' or k == 'AutoAim' or k == 'AutoFire') and not v and state.ownScope and not state.presentation and not busy() then leaveScope() end
        if k == 'Train' and not v and state.ownTraining and attr('AfkTraining', false) then noteTrainingExit('Auto Train disabled'); local r = remotes:FindFirstChild('AfkLeave'); if r then pcall(r.FireServer, r) end; state.ownTraining = false end
        if k == 'Enabled' and not v then clearAim(); stopMovement(); if state.ownScope and not state.presentation and not busy() then leaveScope() end; if state.ownTraining and attr('AfkTraining', false) then noteTrainingExit('Smart Autofarm paused'); local r = remotes:FindFirstChild('AfkLeave'); if r then pcall(r.FireServer, r) end; state.ownTraining = false end end
        queueSave()
    end
    local function toggle(sec, name, k)
        controls[k] = sec:Toggle({ Text = name, Default = settings[k] == true, Flag = 'Snipe_' .. k, Callback = function(v) applyToggle(k, v) end })
    end
    local function slider(sec, name, k, min, max, increment, suffix)
        local fmt = '%d' .. (suffix or ''):gsub('%%', '%%%%')
        controls[k] = sec:Slider({ Text = name, Min = min, Max = max, Increment = increment, Default = settings[k], Format = fmt, Flag = 'Snipe_' .. k,
            Callback = function(v) settings[k] = math.clamp(n(v, defaults[k]), min, max); queueSave() end })
    end

    window:AddGroup('Snipe for Animals')
    local tSnipe = window:AddTab('Snipe', 'Combat')
    local tTrain = window:AddTab('Training', 'Farm')
    local tAuto = window:AddTab('Automation', 'Stats')

    -- Snipe tab
    local farm = tSnipe:Section('Autofarm', 'Left')
    toggle(farm, 'Smart autofarm', 'Enabled')
    toggle(farm, 'Smart progression', 'Adaptive')
    toggle(farm, 'Prioritise income', 'Economy')
    local st = tSnipe:Section('Status', 'Right')
    statusLabel = st:Label('Status: Ready')
    statsLabel = st:Label('Cash / Income: Loading')
    phaseLabel = st:Label('Farm: Loading')
    goalLabel = st:Label('Scope: Loading')
    local hunt = tSnipe:Section('Hunting', 'Left')
    toggle(hunt, 'Auto hunt', 'Hunt')
    toggle(hunt, 'Auto aim', 'AutoAim')
    toggle(hunt, 'Auto fire', 'AutoFire')
    toggle(hunt, 'Max scope power', 'MaxScope')
    toggle(hunt, 'Prioritise discoveries', 'Collection')
    toggle(hunt, 'Preserve Lucky Snipes', 'ProtectLucky')
    local aim = tSnipe:Section('Aim & reveals', 'Right')
    toggle(aim, 'Lock aim while shooting', 'LockAimMouse')
    toggle(aim, 'Desktop-safe mode', 'NoDesktopInput')
    toggle(aim, 'Auto continue reveal', 'AutoContinue')
    toggle(aim, 'Recover stuck reveals', 'RevealRecovery')
    toggle(aim, 'Skip seen animals (foreground)', 'AutoSkipSeen')

    -- Training tab
    local tr = tTrain:Section('Training', 'Left')
    toggle(tr, 'Auto train', 'Train')
    toggle(tr, 'Training boost', 'Boost')
    toggle(tr, 'Auto upgrade dummy', 'BuyDummy')
    toggle(tr, 'Train to next scope', 'TrainToGoal')
    dummyLabel = tr:Label('Next dummy: Loading')
    local timing = tTrain:Section('Timing', 'Right')
    slider(timing, 'Catch interval', 'ShotGap', 4, 12, 1, 's')
    slider(timing, 'Hunt duration', 'HuntSeconds', 15, 180, 5, 's')
    slider(timing, 'Training duration', 'TrainSeconds', 10, 180, 5, 's')
    slider(timing, 'Maximum session', 'MaxTrainSeconds', 60, 900, 30, 's')

    -- Automation tab
    local animals = tAuto:Section('Animals', 'Left')
    toggle(animals, 'Equip best animals', 'Equip')
    toggle(animals, 'Auto hatch owned eggs', 'Hatch')
    toggle(animals, 'Auto expand farm', 'BuyFarm')
    slider(animals, 'Minimum income gain', 'Improve', 0, 100, 5, '%')
    local sell = tAuto:Section('Selling', 'Right')
    toggle(sell, 'Auto sell weak animals', 'AutoSell')
    toggle(sell, 'Sell all weak unequipped', 'SellAllWeak')
    toggle(sell, 'Protect special animals', 'SellProtectSpecial')
    toggle(sell, 'Keep best of each species', 'SellKeepSpecies')
    slider(sell, 'Backup animals', 'SellBackups', 1, 12, 1, '')
    slider(sell, 'Income threshold', 'SellMaxPercent', 10, 90, 5, '%')
    state.saleLabel = sell:Label('Auto sell: Off')
    sell:Paragraph('Permanent sales', 'Fast clear ignores backup, species and threshold settings. Equipped, held, locked and non-sellable animals are protected. Enable special protection to keep rare, mutated and large animals.')
    local rewards = tAuto:Section('Free rewards', 'Left')
    toggle(rewards, 'Claim collections', 'Index')
    toggle(rewards, 'Auto bounties', 'Bounty')
    toggle(rewards, 'Offline earnings', 'Offline')
    toggle(rewards, 'Community chest', 'Chest')
    local buy = tAuto:Section('Purchases', 'Right')
    toggle(buy, 'Auto buy / equip guns', 'BuyGun')
    slider(buy, 'Cash reserve', 'Reserve', 0, 90, 5, '%')

    -- Hub settings tab (must be last), plus this game's extra settings.
    local cfg = Hub.AddSettings(window)
    local mv = cfg:Section('Movement', 'Left')
    toggle(mv, 'Tween travel', 'TweenTravel')
    toggle(mv, 'Avoid obstacles', 'Pathfind')
    slider(mv, 'Travel speed', 'TweenSpeed', 20, 90, 5, ' studs/s')
    local adv = cfg:Section('Advanced', 'Left')
    slider(adv, 'Recovery limit', 'RecoveryLimit', 2, 8, 1, '')
    slider(adv, 'Farm payback limit', 'Payback', 60, 1800, 60, 's')
    local ctl = cfg:Section('Controls', 'Left')
    ctl:Button({ Text = 'Recommended defaults', Callback = function()
        for k, v in pairs(defaults) do
            if controls[k] and controls[k].Set then
                if settings[k] ~= v then pcall(controls[k].Set, controls[k], v) end
            else
                settings[k] = v
            end
        end
        queueSave()
        pcall(function() window:Notify({ Title = 'Snipe for Animals', Content = 'Recommended defaults restored.', Duration = 4 }) end)
    end })
    ctl:Button({ Text = 'Unload script', Callback = unload })
    if not canSave then ctl:Label('Your executor has no file access, so settings reset each run.') end
end)
if not built then warn('[Zentynal Snipe] Could not create interface: ' .. tostring(err)); unload(); return end
if pg then
    for _, obj in ipairs(pg:GetDescendants()) do
        markOwnGui(obj)
        if obj:IsA('ScreenGui') and obj.Name == 'ZentynalWindow' then
            local uiState = mod(client, 'UiState')
            if uiState and type(uiState.show) == 'function' then pcall(uiState.show, obj, true) end
        end
    end
end
Focus.attach()
aimBound=true
RunService:BindToRenderStep(aimPreBind,Enum.RenderPriority.Camera.Value,aimPreFrame)
RunService:BindToRenderStep(aimBind,Enum.RenderPriority.Camera.Value+2,aimFrame)
RunService:BindToRenderStep(aimCheckBind,Enum.RenderPriority.Camera.Value+4,aimCheckFrame)
state.observationReady=true
if attr('AfkTraining',false)==true then pcall(onTrainingChanged) end
local function compactAmount(value)
    value=tonumber(value) or 0
    for _,entry in ipairs({{1e18,'Qi'},{1e15,'Qa'},{1e12,'T'},{1e9,'B'},{1e6,'M'},{1e3,'K'}}) do
        if math.abs(value)>=entry[1] then
            return (string.format('%.2f',value/entry[1]):gsub('0+$',''):gsub('%.$',''))..entry[2]
        end
    end
    return string.format('%.0f',value)
end
-- Single worker: no conflicting farming, purchase or inventory loops.
task.spawn(function()
    while running do
        local pass,why=pcall(step)
        if not pass then status('Recovering from error'); fail('controller',why); activeFeature=nil; activeEpoch=nil; clearAim(); stopMovement(); task.wait(2) end
        if not running then break end
        pcall(function()
            local displayStatus=displayState()
            statusLabel:Set('Status: '..displayStatus)
            local s=inv(); local count,income=0,0
            if s then count,income=equipped(s) end
            statsLabel:Set('Cash: '..compactAmount(n(attr('Money')))..' | Income: '..compactAmount(income)..'/s')
            phaseLabel:Set(string.format('Farm: %d/%d | Catches: %d',count,s and s.MaxEquipped or 0,state.catchCount))
            local points,goal,_,_,eta=trainingEstimate()
            goalLabel:Set('Scope: '..compactAmount(points)..(goal and (' / '..compactAmount(goal)..' | '..prettyTime(eta)) or ''))
            local d=dummyDecision()
            dummyLabel:Set(d.next and ('Next: '..d.next.Name..' | '..compactAmount(d.price or 0)) or 'Dummy: '..d.reason)
            if state.saleLabel then
                local mode=not settings.AutoSell and 'Off' or state.saleSafetyStop and 'Safety stop' or state.sellUncertain and 'Refreshing inventory' or 'On'
                state.saleLabel:Set('Auto sell: '..mode..' | Sold: '..tostring(state.soldCount or 0))
            end
        end)
        for id,t in pairs(state.blocked) do if t<os.clock() then state.blocked[id]=nil end end
        for id,event in pairs(state.catchEvents) do if os.clock()-event.at>30 then state.catchEvents[id]=nil end end
        task.wait(0.35)
    end
end)
