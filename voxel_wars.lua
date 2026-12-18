-- Voxel Bench 1.1.1 Christmas. Public game identity verified 2026-12-19.
-- Silent Aim uses the public Voxel.Remotes firing contract. Live testing pending.
if game.GameId ~= 10773416193 and game.PlaceId ~= 78884249003161 then
    warn("[voxel] Join Voxel Wars by Voxel Front first.")
    return
end
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
if not player then warn("[voxel] Local player unavailable");return end
local environment=type(getgenv)=="function" and getgenv() or _G
if environment.VoxelBench and environment.VoxelBench.unload then environment.VoxelBench.unload() end
local config={esp=false,bots=false,vehicles=false,aim=false,aimMode="Toggle",silent=false,wall=true,teams=false,crosshair=true,fov=140,smoothing=12,head=true}
local state={alive=true,connections={},targets={},visuals={},aimPoint=nil,status="Ready",silentShots=0,observedShots=0,invalidShots=0,eligible=0,inFov=0,occluded=0,totalCalls=0,lastRemote="none"}
local function track(connection) state.connections[#state.connections+1]=connection end
state.aimLatched=false
state.focused=true
local function aimActive(enabled,mode,latched,held,focused)
    if not enabled or not focused then return false end
    if mode=="Always" then return true end
    if mode=="Toggle" then return latched end
    return held
end
local parent=player:FindFirstChildOfClass("PlayerGui")
if type(gethui)=="function" then local ok,result=pcall(gethui);if ok and result then parent=result end end
if not parent then warn("[voxel] GUI parent unavailable");return end
local function make(class,owner,properties)
    local instance=Instance.new(class)
    for key,value in pairs(properties) do instance[key]=value end
    instance.Parent=owner
    return instance
end
local gui=make("ScreenGui",parent,{Name="VoxelBench",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=12000})
local colors={background=Color3.fromRGB(13,29,26),card=Color3.fromRGB(26,49,43),text=Color3.fromRGB(245,240,222),accent=Color3.fromRGB(228,192,114),muted=Color3.fromRGB(154,179,163),red=Color3.fromRGB(142,43,57),on=Color3.fromRGB(35,83,63)}
local panel=make("Frame",gui,{Name="Panel",Size=UDim2.fromOffset(360,525),Position=UDim2.fromOffset(35,90),BackgroundColor3=colors.background,BorderSizePixel=0})
make("UICorner",panel,{CornerRadius=UDim.new(0,14)})
make("UIStroke",panel,{Color=colors.accent,Transparency=0.55,Thickness=1})
make("UIGradient",panel,{Rotation=110,Color=ColorSequence.new(Color3.fromRGB(30,55,45),Color3.fromRGB(12,24,24))})
local scale=make("UIScale",panel,{Scale=0.88})
local snowfall=make("Frame",panel,{Name="HeaderSnow",BackgroundTransparency=1,Size=UDim2.fromOffset(360,73),ClipsDescendants=true})
local flakes={}
for index=1,12 do
    local size=index%3+2
    local flake=make("Frame",snowfall,{Size=UDim2.fromOffset(size,size),Position=UDim2.fromOffset((index*79)%360,(index*23)%73),BackgroundColor3=colors.text,BackgroundTransparency=0.35+index%3*0.15,BorderSizePixel=0})
    make("UICorner",flake,{CornerRadius=UDim.new(1,0)})
    flakes[index]={object=flake,x=(index*79)%360,y=(index*23)%73,speed=7+index%4*3}
end
local ornament=make("Frame",panel,{Position=UDim2.fromOffset(17,22),Size=UDim2.fromOffset(24,25),BackgroundColor3=colors.red,BorderSizePixel=0})
make("UICorner",ornament,{CornerRadius=UDim.new(1,0)})
make("UIStroke",ornament,{Color=colors.accent,Thickness=1})
make("Frame",panel,{Position=UDim2.fromOffset(28,7),Size=UDim2.fromOffset(1,15),BackgroundColor3=colors.accent,BorderSizePixel=0})
make("Frame",panel,{Position=UDim2.fromOffset(14,70),Size=UDim2.fromOffset(332,1),BackgroundColor3=colors.accent,BackgroundTransparency=0.65,BorderSizePixel=0})
local function text(owner,caption,x,y,width,height,size)
    if owner==panel and y>=49 then y=y+32 end
    return make("TextLabel",owner,{Text=caption,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(width,height),BackgroundTransparency=1,TextColor3=colors.text,Font=Enum.Font.Gotham,TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(owner,caption,x,y,width,height,callback)
    if owner==panel and y>=49 then y=y+32 end
    local control=make("TextButton",owner,{Text=caption,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(width,height),BackgroundColor3=colors.card,TextColor3=colors.text,Font=Enum.Font.Gotham,TextSize=13,BorderSizePixel=0})
    make("UICorner",control,{CornerRadius=UDim.new(0,6)})
    make("UIStroke",control,{Color=colors.accent,Transparency=0.87,Thickness=1})
    track(control.MouseEnter:Connect(function() control.BackgroundTransparency=0.15 end))
    track(control.MouseLeave:Connect(function() control.BackgroundTransparency=0 end))
    track(control.Activated:Connect(function() if state.alive then local ok,err=pcall(callback);if not ok then state.status=tostring(err) end end end))
    return control
end
local heading=text(panel,"VOXEL BENCH",54,12,240,26,18)
heading.Font=Enum.Font.GothamBold
local subtitle=text(panel,"CHRISTMAS EDITION  ·  1.1.1",54,38,245,18,10)
subtitle.TextColor3=colors.accent
heading.Active=true
local reopen=button(gui,"Open Voxel [Right Shift]",16,16,185,30,function() panel.Visible=true end)
reopen.Visible=false
local function visible(value) panel.Visible=value;reopen.Visible=not value end
track(reopen.Activated:Connect(function() visible(true) end))
button(panel,"−",310,10,34,26,function() visible(false) end)
local rows={}
local function toggle(key,caption,y)
    rows[key]=button(panel,"",14,y,332,29,function()
        config[key]=not config[key]
        if key=="aim" then state.aimLatched=false end
        if key=="silent" then
            state.status=config.silent and (state.silentAvailable and "Silent Aim enabled" or state.silentReason or "Checking compatibility") or "Silent Aim disabled"
            print("[voxel:diagnostic] "..state.status.." | targets="..#state.targets.." enemies="..state.eligible.." shots="..state.observedShots.." redirected="..state.silentShots)
        end
    end)
    rows[key]:SetAttribute("Caption",caption)
end
-- Every input and overlay connection is owned by this loaded instance.
toggle("esp","Player ESP",49)
toggle("bots","Bot ESP",82)
toggle("vehicles","Vehicle ESP",115)
toggle("aim","Aim assist",148)
toggle("silent","Silent Aim",181)
toggle("wall","Wall check",214)
toggle("teams","Show teammates in ESP",247)
toggle("crosshair","Crosshair & FOV circle",280)
for _,row in pairs(rows) do
    row.TextXAlignment=Enum.TextXAlignment.Left
    row.TextSize=12
    make("UIPadding",row,{PaddingLeft=UDim.new(0,13),PaddingRight=UDim.new(0,13)})
end
local fovOptions={80,140,200,280}
local smoothOptions={6,12,20,32}
local fovIndex,smoothIndex=2,2
local fovButton=button(panel,"",14,317,104,30,function() fovIndex=fovIndex%#fovOptions+1;config.fov=fovOptions[fovIndex] end)
local smoothButton=button(panel,"",128,317,104,30,function() smoothIndex=smoothIndex%#smoothOptions+1;config.smoothing=smoothOptions[smoothIndex] end)
local activationModes={"Toggle","Hold","Always"}
local activationIndex=1
local activationButton=button(panel,"",242,317,104,30,function()
    activationIndex=activationIndex%#activationModes+1
    config.aimMode=activationModes[activationIndex]
    state.aimLatched=false
    state.status="Aim activation: "..config.aimMode
end)
activationButton.TextSize=11
local partButton=button(panel,"",14,354,160,30,function() config.head=not config.head end)
button(panel,"Refresh targets",184,354,162,30,function() state.nextScan=0 end)
local statusLabel=text(panel,"",14,394,332,42,11)
local unload
local terminate=button(panel,"Terminate [End]",14,444,270,28,function() unload() end)
terminate.BackgroundColor3=colors.red
local grip=button(panel,"◢",316,450,28,25,function() end)
local circle=make("Frame",gui,{Name="FOV",AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Size=UDim2.fromOffset(280,280)})
make("UICorner",circle,{CornerRadius=UDim.new(1,0)})
make("UIStroke",circle,{Color=colors.accent,Thickness=1,Transparency=0.4})
local crosshair=text(gui,"+",0,0,20,20,21)
crosshair.AnchorPoint=Vector2.new(0.5,0.5);crosshair.TextXAlignment=Enum.TextXAlignment.Center
local drag,resize
track(heading.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag={input=input,start=input.Position,position=panel.Position};resize=nil end
end))
track(grip.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then resize={input=input,start=input.Position,scale=scale.Scale};drag=nil end
end))
track(Input.InputChanged:Connect(function(input)
    if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
    if resize then scale.Scale=math.clamp(resize.scale+math.max((input.Position.X-resize.start.X)/360,(input.Position.Y-resize.start.Y)/525),0.6,1.3)
    elseif drag then
        local delta=input.Position-drag.start
        panel.Position=UDim2.fromOffset(math.max(0,drag.position.X.Offset+delta.X),math.max(0,drag.position.Y.Offset+delta.Y))
    end
end))
track(Input.InputEnded:Connect(function(input)
    if resize and input.UserInputType==resize.input.UserInputType then resize=nil end
    if drag and input.UserInputType==drag.input.UserInputType then drag=nil end
end))
track(Input.WindowFocusReleased:Connect(function() drag=nil;resize=nil;state.aimPoint=nil;state.aimLatched=false;state.focused=false end))
track(Input.WindowFocused:Connect(function() state.focused=true end))
local function rootOf(model)
    return model and (model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChild("Head"))
end
local function faction(model,owner)
    if owner and owner.Team then return tostring(owner.Team) end
    local team=model and (model:GetAttribute("Team") or model:GetAttribute("TeamName") or model:GetAttribute("Faction"))
    return team and tostring(team) or nil
end
local function enemy(target)
    local ours=faction(player.Character,player)
    local theirs=faction(target.model,target.owner)
    if ours~=nil and theirs~=nil then return ours~=theirs end
    return true
end
local function living(model)
    if not model.Parent then return false end
    if model:GetAttribute("Alive")==false then return false end
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    if humanoid then return humanoid.Health>0 end
    local health=model:GetAttribute("Health")
    return type(health)=="number" and health>0
end
local scanBusy=false
local function scan()
    if scanBusy then return end
    scanBusy=true
    task.spawn(function()
        local ok,err=pcall(function()
            local found,known={},{}
            for _,other in ipairs(Players:GetPlayers()) do
                if other~=player and other.Character then
                    found[#found+1]={model=other.Character,owner=other,kind="Player"};known[other.Character]=true
                end
            end
            local botRigs=Workspace:FindFirstChild("BotRigs")
            if botRigs then
                for _,model in ipairs(botRigs:GetChildren()) do
                    if model:IsA("Model") and not known[model] then
                        found[#found+1]={model=model,kind="Bot"};known[model]=true
                    end
                end
            end
            local queue,index={Workspace},1
            while index<=#queue and index<=4000 and state.alive do
                local node=queue[index];index=index+1
                if node:IsA("Model") and node~=player.Character and not known[node] then
                    local name=node.Name:lower()
                    local vehicle=name:find("tank",1,true) or name:find("helicopter",1,true) or name:find("jeep",1,true) or name:find("gunship",1,true)
                    if rootOf(node) and (node:FindFirstChildOfClass("Humanoid") or type(node:GetAttribute("Health"))=="number" or vehicle) then
                        found[#found+1]={model=node,kind=vehicle and "Vehicle" or "Bot"};known[node]=true
                    end
                end
                if #found>=100 then break end
                for _,child in ipairs(node:GetChildren()) do if #queue<4000 then queue[#queue+1]=child end end
                if index%80==0 then task.wait() end
            end
            if state.alive then state.targets=found end
        end)
        if not ok then state.status="Scan failed: "..tostring(err) end
        scanBusy=false
    end)
end
local function clearVisual(model)
    local entry=state.visuals[model]
    if entry then entry.highlight:Destroy();entry.billboard:Destroy();state.visuals[model]=nil end
end
local function updateVisuals()
    local localRoot=rootOf(player.Character)
    local kept,count={},0
    for _,target in ipairs(state.targets) do
        local root=rootOf(target.model)
        local enabled=(target.kind=="Player" and config.esp) or (target.kind=="Bot" and config.bots) or (target.kind=="Vehicle" and config.vehicles)
        if enabled and root and localRoot and count<45 and (target.kind=="Vehicle" or living(target.model))
            and (config.teams or enemy(target)) and (root.Position-localRoot.Position).Magnitude<=5000 then
            count=count+1;kept[target.model]=true
            local entry=state.visuals[target.model]
            if not entry then
                local highlight=make("Highlight",gui,{Adornee=target.model,FillTransparency=0.8,OutlineTransparency=0,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
                local billboard=make("BillboardGui",gui,{Adornee=root,AlwaysOnTop=true,Size=UDim2.fromOffset(180,42),StudsOffset=Vector3.new(0,3,0),MaxDistance=5000})
                local caption=text(billboard,"",0,0,180,42,11);caption.TextXAlignment=Enum.TextXAlignment.Center
                entry={highlight=highlight,billboard=billboard,caption=caption};state.visuals[target.model]=entry
            end
            entry.billboard.Adornee=root
            entry.highlight.FillColor=target.kind=="Vehicle" and Color3.fromRGB(255,191,83) or Color3.fromRGB(255,100,110)
            local humanoid=target.model:FindFirstChildOfClass("Humanoid")
            entry.caption.Text=target.model.Name.." · "..math.floor((root.Position-localRoot.Position).Magnitude).." studs"..(humanoid and ("\n"..math.ceil(humanoid.Health).." HP") or "")
        end
    end
    for model in pairs(state.visuals) do if not kept[model] then clearVisual(model) end end
end
local function pickTarget(camera)
    local selected,best=nil,config.fov*config.fov
    state.eligible=0;state.inFov=0;state.occluded=0
    local centre=camera.ViewportSize/2
    for _,target in ipairs(state.targets) do
        if target.kind~="Vehicle" and enemy(target) and living(target.model) then
            state.eligible=state.eligible+1
            local part=config.head and target.model:FindFirstChild("Head") or rootOf(target.model)
            part=part or rootOf(target.model)
            if part then
                local screen,onScreen=camera:WorldToViewportPoint(part.Position)
                local distance=(screen.X-centre.X)^2+(screen.Y-centre.Y)^2
                if onScreen and screen.Z>0 and distance<best then
                    state.inFov=state.inFov+1
                    local parameters=RaycastParams.new()
                    parameters.FilterType=Enum.RaycastFilterType.Exclude
                    local excluded={camera,target.model}
                    if player.Character then excluded[#excluded+1]=player.Character end
                    parameters.FilterDescendantsInstances=excluded
                    parameters.RespectCanCollide=true
                    local hit=config.wall and Workspace:Raycast(camera.CFrame.Position,part.Position-camera.CFrame.Position,parameters)
                    if not hit or hit.Instance:IsDescendantOf(target.model) then selected=part;best=distance
                    else state.occluded=state.occluded+1 end
                end
            end
        end
    end
    return selected
end
local fireRemotes={}
local function discoverFireRemotes()
    local names={FireRifle=true,FireSMG=true,FireLMG=true,FirePistol=true,FireDMR=true,FireSniper=true,FireShotgun=true}
    local storage=game:GetService("ReplicatedStorage")
    local voxel=storage:FindFirstChild("Voxel")
    local weaponFolder=voxel and voxel:FindFirstChild("Remotes")
    if weaponFolder then
        for name in pairs(names) do
            local remote=weaponFolder:FindFirstChild(name)
            if remote and remote:IsA("RemoteEvent") then fireRemotes[remote]=name end
        end
    end
    local queue,index={storage},1
    while index<=#queue and index<=2000 and state.alive do
        local node=queue[index];index=index+1
        if names[node.Name] and node:IsA("RemoteEvent") then fireRemotes[node]=node.Name end
        for _,child in ipairs(node:GetChildren()) do if #queue<2000 then queue[#queue+1]=child end end
        if index%100==0 then task.wait() end
    end
end
local bridge=environment.VoxelBenchFireBridge or {handler=nil}
local hookInstalled=environment.VoxelBenchFireBridge~=nil
local hookError
local function installBridge()
    if hookInstalled then return end
    local sample=next(fireRemotes)
    if not sample then return end
    local function attempt(mode)
        local previous
        local callback=function(remote,...)
            local intercept=mode=="Direct" or getnamecallmethod()=="FireServer"
            if intercept and bridge.handler then
                local arguments=table.pack(...)
                local success,rewritten=pcall(bridge.handler,remote,arguments)
                if success and rewritten then return previous(remote,table.unpack(rewritten,1,rewritten.n)) end
            end
            return previous(remote,...)
        end
        local ok,err=pcall(function()
            local wrapped=type(newcclosure)=="function" and newcclosure(callback) or callback
            previous=mode=="Direct" and hookfunction(sample.FireServer,wrapped) or hookmetamethod(game,"__namecall",wrapped)
            assert(type(previous)=="function","Hook API did not return the original function")
        end)
        if ok then
            bridge.mode=mode
            environment.VoxelBenchFireBridge=bridge
            hookInstalled=true
        else hookError=tostring(err) end
    end
    if type(hookfunction)=="function" then attempt("Direct") end
    if not hookInstalled and type(hookmetamethod)=="function" and type(getnamecallmethod)=="function" then attempt("Namecall") end
end
local function updateSilentAvailability()
    installBridge()
    state.silentAvailable=hookInstalled and next(fireRemotes)~=nil
    if not hookInstalled then
        state.silentReason=hookError and ("Hook installation failed: "..hookError:sub(1,130))
            or (type(hookfunction)=="function" and not next(fireRemotes) and "Waiting for gun remotes to install hook")
            or "Executor lacks working namecall/FireServer hook support"
    elseif not next(fireRemotes) then state.silentReason="Waiting for weapon remotes · spawn and equip a gun"
    else state.silentReason="Ready" end
end
updateSilentAvailability()
if bridge then
    bridge.handler=function(remote,arguments)
        if not state.alive then return nil end
        state.totalCalls=(state.totalCalls or 0)+1
        state.lastRemote=tostring(remote.Name or "unknown")
        if not fireRemotes[remote] then return nil end
        state.observedShots=(state.observedShots or 0)+1
        if not config.silent or not state.aimPoint then return nil end
        if typeof(arguments[1])~="Vector3" or typeof(arguments[2])~="Vector3" then state.invalidShots=(state.invalidShots or 0)+1;return nil end
        local delta=state.aimPoint-arguments[1]
        if delta.Magnitude<0.01 then return nil end
        local direction=delta.Unit
        arguments[2]=direction
        if fireRemotes[remote]=="FireShotgun" then
            for index=3,arguments.n do if typeof(arguments[index])=="Vector3" then arguments[index]=direction end end
        elseif typeof(arguments[4])=="Vector3" then arguments[4]=direction end
        state.silentShots=state.silentShots+1
        return arguments
    end
end
local ownedHandler=bridge and bridge.handler
unload=function()
    if not state.alive then return end
    state.alive=false;state.aimPoint=nil
    if bridge and bridge.handler==ownedHandler then bridge.handler=nil end
    for _,connection in ipairs(state.connections) do connection:Disconnect() end
    for model in pairs(state.visuals) do clearVisual(model) end
    gui:Destroy()
    if environment.VoxelBench and environment.VoxelBench.state==state then environment.VoxelBench=nil end
end
track(Input.InputBegan:Connect(function(input,processed)
    if processed or Input:GetFocusedTextBox() then return end
    if input.UserInputType==Enum.UserInputType.MouseButton2 and config.aim and config.aimMode=="Toggle" then
        state.aimLatched=not state.aimLatched
        state.status="Aim tracking "..(state.aimLatched and "ON" or "OFF")
    elseif input.KeyCode==Enum.KeyCode.RightShift then visible(not panel.Visible)
    elseif input.KeyCode==Enum.KeyCode.End then unload() end
end))
local visualClock,targetClock=0,0
state.nextScan=0
track(RunService.RenderStepped:Connect(function(dt)
    local camera=Workspace.CurrentCamera
    if not state.alive or not camera then return end
    targetClock=targetClock+dt;visualClock=visualClock+dt
    if panel.Visible then
        for _,flake in ipairs(flakes) do
            flake.y=(flake.y+flake.speed*math.min(dt,0.1))%73
            flake.object.Position=UDim2.fromOffset(flake.x,flake.y)
        end
    end
    local centre=camera.ViewportSize/2
    circle.Position=UDim2.fromOffset(centre.X,centre.Y);circle.Size=UDim2.fromOffset(config.fov*2,config.fov*2)
    circle.Visible=config.crosshair;crosshair.Visible=config.crosshair
    crosshair.Position=UDim2.fromOffset(centre.X,centre.Y)
    if targetClock>=0.04 then
        targetClock=0
        local target=(config.aim or config.silent) and not Input:GetFocusedTextBox() and pickTarget(camera)
        state.aimPoint=target and target.Position or nil
    end
    if state.aimPoint and aimActive(config.aim,config.aimMode,state.aimLatched,Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2),state.focused) then
        camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,state.aimPoint),1-math.exp(-config.smoothing*dt))
    end
    if visualClock>=0.2 then
        visualClock=0
        local ok,err=pcall(updateVisuals)
        if not ok then state.status=tostring(err) end
        for key,row in pairs(rows) do
            local mode=config[key] and "ON" or "OFF"
            if key=="silent" and config.silent and not state.silentAvailable then
                mode=hookInstalled and "WAITING FOR GUN" or "UNSUPPORTED"
            end
            row.Text=row:GetAttribute("Caption").."     "..mode
            row.TextColor3=mode=="ON" and colors.accent or (mode=="OFF" and colors.text or Color3.fromRGB(255,190,90))
            row.BackgroundColor3=mode=="ON" and colors.on or colors.card
        end
        fovButton.Text="FOV · "..config.fov.." px";smoothButton.Text="Speed · "..config.smoothing
        activationButton.Text=config.aimMode=="Toggle" and ("Toggle · "..(state.aimLatched and "ON" or "OFF")) or config.aimMode
        partButton.Text="Target · "..(config.head and "Head" or "Torso")
        if config.silent then
            statusLabel.Text=state.silentAvailable and string.format("Enemies %d · FOV %d · blocked %d\nCalls %d · shots %d · redirected %d · %s",state.eligible,state.inFov,state.occluded,state.totalCalls,state.observedShots,state.silentShots,bridge.mode or "hook")
                or state.silentReason
            if (state.reports or 0)<12 and os.clock()>=(state.nextReport or 0) then
                state.reports=(state.reports or 0)+1;state.nextReport=os.clock()+5
                print("[voxel:live] "..statusLabel.Text:gsub("\n"," | ").." | last remote="..state.lastRemote)
            end
        else statusLabel.Text=state.status.." · "..#state.targets.." targets\nSilent Aim "..(state.silentAvailable and "ready" or state.silentReason) end
    end
end))
task.spawn(function()
    while state.alive do
        if os.clock()>=state.nextScan then
            state.nextScan=os.clock()+3
            discoverFireRemotes();updateSilentAvailability();scan()
        end
        task.wait(0.25)
    end
end)
environment.VoxelBench={config=config,state=state,unload=unload}
print("[voxel] v1.1.1 Christmas loaded. Right Shift: menu. End: terminate. Aim assist defaults to right-click toggle.")
