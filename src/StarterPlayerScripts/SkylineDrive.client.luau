local p=game.Players.LocalPlayer
local u=game:GetService("UserInputService")
local rs=game.ReplicatedStorage
local event=rs:WaitForChild("KartInput")
local MapConfig=require(rs:WaitForChild("MapConfig"))
local arena=workspace:WaitForChild("FallArena")
local currentCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default
while not arena:GetAttribute("Ready") do arena:GetAttributeChangedSignal("Ready"):Wait() end
local name="Kart_"..p.UserId
local gui=Instance.new("ScreenGui") gui.Name="BloxKart" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.Parent=p.PlayerGui
local cam=workspace.CurrentCamera
local playing=false
-- A kart is re-added to the arena after every knockout, so each effect marks the karts it has handled.
-- The mark is a local child: re-adding a kart resets its attributes but keeps children made on this client.
local function first(m,tag)
 if m:FindFirstChild(tag) then return false end
 Instance.new("Folder",m).Name=tag return true
end
local function watch(m)
 if m.Name==name or not m.Name:match("^Kart_") or not first(m,"Watched") then return end
 local function update(o)
 if o:IsA("BasePart") then o.LocalTransparencyModifier=m:GetAttribute("Entered") and 0 or 1 end end
 local function refresh() for _,o in m:GetDescendants() do update(o) end end
 refresh() m.DescendantAdded:Connect(update) m:GetAttributeChangedSignal("Entered"):Connect(refresh)
end
arena.ChildAdded:Connect(watch)
for _,m in arena:GetChildren() do watch(m) end
local function hideDefaultTouch(child)
 if child.Name=="TouchGui" and child:IsA("ScreenGui") then child.Enabled=false end
end
p.PlayerGui.ChildAdded:Connect(hideDefaultTouch)
for _,child in p.PlayerGui:GetChildren() do hideDefaultTouch(child) end
local function label(t,x,y,w,h,color,button)
 local a=Instance.new(button and "TextButton" or "TextLabel")
 a.AnchorPoint=Vector2.new(.5,.5) a.Position=UDim2.fromScale(x,y) a.Size=UDim2.fromScale(w,h)
 a.BackgroundColor3=Color3.fromHex(color) a.TextColor3=Color3.new(1,1,1) a.Text=t a.Font=Enum.Font.FredokaOne a.TextScaled=true
 Instance.new("UICorner",a).CornerRadius=UDim.new(.22,0)
 local stroke=Instance.new("UIStroke",a) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border stroke.Color=Color3.fromHex("bcfaff") stroke.Thickness=2
 Instance.new("UITextSizeConstraint",a).MaxTextSize=52
 a.Parent=gui return a
end
-- Keeps scaled text off the rounded edges of plain HUD labels.
local function pad(a,x,y)
 local inset=Instance.new("UIPadding",a)
 inset.PaddingLeft=UDim.new(x,0) inset.PaddingRight=UDim.new(x,0)
 inset.PaddingTop=UDim.new(y,0) inset.PaddingBottom=UDim.new(y,0)
end
local weapon=label("",.5,.84,.28,.08,"6633c7") weapon.Visible=false
local meter=label("",.5,.795,.126,.036,"127ac7") meter.Visible=false
local colors={"548fc4","05cee9","ff8d18","ed4570"}
local function effects(m)
 if not m.Name:match("^Kart_") then return end
 local wheel=m:WaitForChild("Chassis",5)
 if not wheel or not first(m,"TrailsFitted") then return end
 local trails={}
 for _,side in {-1,1} do
  local trail=Instance.new("Trail")
  for i=0,1 do
   local a=Instance.new("Attachment",wheel)
   a.Position=Vector3.new(side*2.25+(i-.5)*.64,-.6,1.65)
   trail["Attachment"..i]=a
  end
  trail.Enabled=false trail.Lifetime=.32 trail.LightEmission=.75
  trail.Transparency=NumberSequence.new(.12,1) trail.Parent=wheel table.insert(trails,trail)
 end
 local function update()
  local stage=m:GetAttribute("Drift") or 0
  for _,v in trails do
   v.Enabled=stage>0
   if stage>0 then v.Color=ColorSequence.new(Color3.fromHex(colors[stage])) end
  end
 end
 m:GetAttributeChangedSignal("Drift"):Connect(update) update()
end
arena.ChildAdded:Connect(effects)
for _,m in arena:GetChildren() do if m.Name:match("^Kart_") then task.spawn(effects,m) end end
local fx=require(script.Parent:WaitForChild("InterfaceFX"))
local lobby=require(script.Parent:WaitForChild("Paddock"))(p,gui,cam)
local applyLighting=require(rs:WaitForChild("MapLighting"))
local mix=require(script.Parent:WaitForChild("RaceAudio"))(p,arena,event)
local race=require(script.Parent:WaitForChild("RaceHUD"))(gui,p,arena,fx)
local panel=require(script.Parent.RaceOverlay)(gui,p,arena,fx,race)
local impact=require(script.Parent:WaitForChild("ImpactFX"))(gui,p,arena,fx)
local Audio=require(script.Parent:WaitForChild("AudioManager"))
local burst,showTools=require(script.Parent.KartParticles)(arena,gui,fx)
local held={}
local touch={}
for _,a in {{"Left","◀",.08,.8},{"Right","▶",.225,.8},{"Up","GO",.746,.78},{"Down","REV",.746,.575},{"Fire","FIRE",.91,.785}} do
 local b=label(a[2],a[3],a[4],.126,.155,a[1]=="Fire" and "ff5933" or "186ada",true)
 if a[1]=="Fire" then b.BackgroundTransparency=1 b.TextTransparency=1 b.UIStroke.Enabled=false b.ZIndex=10 end
 b.Visible=false
 -- A full-screen holder slides the button in without fighting its press animation.
 local holder=Instance.new("Frame",gui) holder.Name="Touch"..a[1] holder.BackgroundTransparency=1 holder.Size=UDim2.fromScale(1,1)
 b.Parent=holder pad(b,.12,.12)
 fx.bind(b,nil,true) table.insert(touch,b)
 b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then held[a[1]]=i end end)
end
u.InputEnded:Connect(function(i) for k,v in held do if v==i then held[k]=nil end end end)
local function start()
 if playing then return end
 if p:GetAttribute("Full") then lobby.deny() return end
 lobby.close(function()
 playing=true
 local choice=lobby.choice
 event:FireServer("Kart",choice.kart) event:FireServer("Paint",choice.paint)
 event:FireServer("Play",choice.map)
 local mode=choice.mode
 if choice.kind~="buggy" and mode~=1 and not arena:GetAttribute("MapLocked") then event:FireServer("Vote",mode) end
 showTools()
 if u.TouchEnabled then
  for i,b in touch do
   b.Visible=true
   local home=b.Parent.Position
   b.Parent.Position=home+UDim2.fromScale(0,.4)
   task.delay(.05*i,function() fx.tween(b.Parent,.4,{Position=home},Enum.EasingStyle.Exponential) end)
  end
 end
 end)
end
lobby.onStart=start
u.InputBegan:Connect(function(i,g)
 if not g and not playing and not game:GetService("GuiService").SelectedObject and (i.KeyCode==Enum.KeyCode.Return or i.KeyCode==Enum.KeyCode.ButtonA) and lobby.canStart() then start() end end)
local function key(a,b)
 return (held[a] or u:IsKeyDown(Enum.KeyCode[a]) or u:IsKeyDown(Enum.KeyCode[b])) and 1 or 0
end
local timer,angle=0,.62
local skins={}
local Abilities=require(rs:WaitForChild("Abilities"))
local kick,flash,zoom=0,0,68
local bursts={}
local queued=false
-- Item card: a themed tile holding the ability's 3D model, its name and the key that fires it.
local EMPTY={top="4f7fc4",bottom="1c3c78",rim="9cc8ff"}
weapon.Position=UDim2.fromScale(.905,.795) weapon.BackgroundTransparency=1 weapon.Text=""
weapon.UICorner.CornerRadius=UDim.new(.16,0)
weapon.UIStroke.Thickness=4
Instance.new("UIAspectRatioConstraint",weapon).AspectRatio=1
local function layer(name,class,position,size,z)
 local o=Instance.new(class,weapon) o.Name=name o.BorderSizePixel=0 o.AnchorPoint=Vector2.new(.5,.5)
 o.Position=position o.Size=size o.ZIndex=weapon.ZIndex+z return o
end
local centre=UDim2.fromScale(.5,.5)
local face=layer("Face","Frame",centre,UDim2.fromScale(1,1),0) face.BackgroundColor3=Color3.new(1,1,1)
Instance.new("UICorner",face).CornerRadius=UDim.new(.16,0)
local faceGradient=Instance.new("UIGradient",face) faceGradient.Rotation=90
local halo=layer("Halo","Frame",UDim2.fromScale(.5,.45),UDim2.fromScale(.78,.78),1)
halo.BackgroundColor3=Color3.new(1,1,1) halo.BackgroundTransparency=.82
Instance.new("UICorner",halo).CornerRadius=UDim.new(1,0)
local question=layer("Question","TextLabel",UDim2.fromScale(.5,.43),UDim2.fromScale(.6,.6),2)
question.BackgroundTransparency=1 question.Text="?" question.Font=Enum.Font.FredokaOne question.TextScaled=true
question.TextColor3=Color3.new(1,1,1) question.TextTransparency=.35
local iconHolder=layer("IconHolder","Frame",UDim2.fromScale(.5,.44),UDim2.fromScale(1.02,1.02),2) iconHolder.BackgroundTransparency=1
local iconScale=Instance.new("UIScale",iconHolder)
local icons={}
for _,w in Abilities.Order do
 local frame,turn=Abilities.icon(iconHolder,w,weapon.ZIndex+3)
 frame.Visible=false icons[w]={frame=frame,turn=turn}
end
local caption=layer("Caption","TextLabel",UDim2.fromScale(.5,.97),UDim2.fromScale(.9,.25),5)
caption.Font=Enum.Font.FredokaOne caption.TextScaled=true caption.TextColor3=Color3.new(1,1,1)
Instance.new("UITextSizeConstraint",caption).MaxTextSize=26
Instance.new("UICorner",caption).CornerRadius=UDim.new(.5,0)
local captionEdge=Instance.new("UIStroke",caption) captionEdge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border captionEdge.Thickness=3
pad(caption,.08,.13)
local keyHint=layer("Key","TextLabel",UDim2.fromScale(.5,.02),UDim2.fromScale(.5,.17),5)
keyHint.BackgroundColor3=Color3.new(1,1,1) keyHint.TextColor3=Color3.fromHex("1b2140")
keyHint.Font=Enum.Font.FredokaOne keyHint.TextScaled=true
Instance.new("UITextSizeConstraint",keyHint).MaxTextSize=17
Instance.new("UICorner",keyHint).CornerRadius=UDim.new(.35,0) pad(keyHint,.08,.12)
local function updateKeyHint()
 local kind=u:GetLastInputType()
 local pad1=kind==Enum.UserInputType.Gamepad1
 keyHint.Text=pad1 and "X" or "SPACE"
 keyHint.Visible=(p:GetAttribute("Weapon") or "")~="" and kind~=Enum.UserInputType.Touch
end
u.LastInputTypeChanged:Connect(updateKeyHint)
local equipped,spin=nil,0
local function equip()
 local w=p:GetAttribute("Weapon")
 local theme=w and Abilities.Info[w]
 if equipped then icons[equipped].frame.Visible=false end
 equipped=theme and w or nil
 question.Visible=not equipped
 theme=theme or EMPTY
 faceGradient.Color=ColorSequence.new(Color3.fromHex(theme.top),Color3.fromHex(theme.bottom))
 weapon.UIStroke.Color=Color3.fromHex(theme.rim)
 caption.BackgroundColor3=Color3.fromHex(theme.bottom) captionEdge.Color=Color3.fromHex(theme.rim)
 caption.Text=equipped and string.upper(Abilities.label(equipped)) or "GET A BOX"
 updateKeyHint()
 if not equipped then return end
 icons[equipped].frame.Visible=true
 flash=.32 spin=1 iconScale.Scale=.35
 fx.tween(iconScale,.38,{Scale=1},Enum.EasingStyle.Back)
end
p:GetAttributeChangedSignal("Weapon"):Connect(equip) equip()
u.InputBegan:Connect(function(i,g)
 if playing and not g and (i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.ButtonX) then queued=true end
end)
for _,button in touch do
 if button.Text=="FIRE" then button.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then queued=true end end) end
end
event.OnClientEvent:Connect(function(kind,value,radius,tint)
 if kind=="Launch" then kick=value=="Rocket" and 1 or .4
 elseif kind=="Impact" or kind=="Shock" then
  impact.blast(value,radius and .9 or .55)
  burst(value,tint or "ff9628",radius and 29 or 18,26)
  local b=Instance.new("Part")
  b.Name="Blast" b.Shape=Enum.PartType.Ball b.Material=Enum.Material.Neon
  b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false b.CastShadow=false
  b.Position=value b.Size=Vector3.one b.Color=Color3.fromHex(tint or "ffbe28")
  if radius then b.Shape=Enum.PartType.Cylinder b.CFrame=CFrame.new(value)*CFrame.Angles(0,0,math.pi/2) b:SetAttribute("Radius",radius) end
  b.Parent=workspace bursts[b]=0
 elseif kind=="Warp" then burst(value,"a04dff",30,24) burst(radius,"4de6ff",30,24)
 elseif not playing then return
 elseif kind=="Hit" then impact.hit(value,radius)
 elseif kind=="Elim" then impact.eliminated(value) burst(value.position,"ffd34d",34,34)
 end
end)
-- Glow and trail for a shot in flight, tinted to match the ability that fired it.
local TRAILS={Rocket={"ffb52e","ff3a0a"},Homing={"8dff5a","0a9a7c"},CannonBall={"ffd166","e07a1a"},Lob={"b6ff5c","2fa31a"},PulseBolt={"c77dff","6a1be0"},
 Carrot={"ffb04d","4fc24a"},MonsterHead={"d8ff4d","6a28c9"},BeachBall={"ffffff","35c9e6"}}
local function dress(model)
 if not TRAILS[model.Name] and model.Name~="Mine" then return end
 local glow=Instance.new("PointLight",model:FindFirstChild("Jet") or model:FindFirstChild("Beacon") or model.Root)
 glow.Brightness=2.5
 local colors=TRAILS[model.Name]
 if not colors then glow.Range=7 glow.Color=Color3.fromHex("ff262a") return end
 glow.Range=13 glow.Color=Color3.fromHex(colors[2])
 local missile=model.Name=="Rocket" or model.Name=="Homing"
 if missile then model:ScaleTo(1.32) end
 local trail=Instance.new("Trail")
 local width=missile and .775 or model.Name=="PulseBolt" and .5 or 1.1
 for j=0,1 do
  local a=Instance.new("Attachment",model.Root)
  a.Position=Vector3.new(0,(j*2-1)*width,missile and 2.6 or 0)
  trail["Attachment"..j]=a
 end
 trail.FaceCamera=true trail.Lifetime=.36 trail.LightEmission=.25 trail.LightInfluence=0
 trail.Color=ColorSequence.new(Color3.fromHex(colors[1]),Color3.fromHex(colors[2]))
 trail.Transparency=NumberSequence.new(.05,1) trail.WidthScale=NumberSequence.new(1,0)
 trail.Parent=model.Root
 if not missile then return end
 local rim=Instance.new("Highlight",model)
 rim.Adornee=model rim.DepthMode=Enum.HighlightDepthMode.Occluded
 rim.FillTransparency=1 rim.OutlineColor=Color3.fromHex(colors[1])
end
local function skin(b)
 if not b:IsA("BasePart") then return end
 local model=Abilities.createShot(b.Name,b:GetAttribute("Guided"))
 if not model then return end
 dress(model)
 b.LocalTransparencyModifier=1
 model:PivotTo(b.CFrame) model.Parent=workspace
 skins[b]=model
end
arena.ChildAdded:Connect(skin)
arena.ChildRemoved:Connect(function(b)
 if skins[b] then skins[b]:Destroy() skins[b]=nil end
end)
for _,b in arena:GetChildren() do skin(b) end
local template=rs:WaitForChild("AbilityBox")
local boxes={}
local boxAge={} -- 0 to 1 while a respawned box pops in
local boxScale=template:GetScale()
local function rebuildBoxes()
 for pad,model in boxes do
  if not pad:IsDescendantOf(arena) then model:Destroy() boxes[pad]=nil boxAge[pad]=nil end
 end
 local folder=arena:FindFirstChild("Drops")
 if not folder then return end
 for _,pad in folder:GetChildren() do
  if pad:IsA("BasePart") and not boxes[pad] then boxes[pad]=template:Clone() end
 end
end
arena.DescendantAdded:Connect(function(x)
 if x.Name=="Drops" or (x.Parent and x.Parent.Name=="Drops") then task.defer(rebuildBoxes) end
end)
rebuildBoxes()
local elapsed=0
local modes={"Free-for-all","Team Battle","Crown Chase","Combat Race"}
local options={}
local selected
local function vote(i)
 if playing and (arena:GetAttribute("Practice") or arena:GetAttribute("Voting")) then
  selected=i event:FireServer("Vote",i)
 end
end
for i,titleText in modes do
 local b=label(titleText,.5,(i-1)*.119+.31,.37,.095,"1957bc",true)
 b.Visible=false
 local holder=Instance.new("Frame",gui) holder.Name="Vote"..i holder.BackgroundTransparency=1 holder.Size=UDim2.fromScale(1,1)
 b.Parent=holder pad(b,.06,.14)
 fx.bind(b,function() vote(i) end) options[i]=b
end
local votingShown=false
local function showVotes(on)
 if votingShown==on then return end
 votingShown=on
 for i,b in options do
  local holder=b.Parent
  local away=UDim2.fromScale(i%2==0 and 1 or -1,0)
  if on then
   b.Visible=true holder.Position=away
   task.delay((i-1)*.06,function()
    if votingShown then fx.tween(holder,.5,{Position=UDim2.new()},Enum.EasingStyle.Exponential) end
   end)
  else
   fx.tween(holder,.2,{Position=away},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Once(function()
    if not votingShown then b.Visible=false end
   end)
  end
 end
end
local swap=label("MODE",.85,.045,.094,.044,"1473c9",true) swap.Visible=false
swap.Position=UDim2.new(1,-109,0,26) swap.AnchorPoint=Vector2.new(1,.5) swap.Size=UDim2.fromOffset(70,35) swap.Font=Enum.Font.FredokaOne swap.UITextSizeConstraint.MaxTextSize=16
fx.bind(swap,function() vote((table.find(modes,arena:GetAttribute("Mode")) or 1)%4+1) end)
local mapToast=label("",.5,.165,.28,.042,"0e5cb8") mapToast.Visible=false pad(mapToast,.05,.12)
local mapToastTimer=0
u.InputBegan:Connect(function(i,g)
 if g or not playing then return end
 if i.KeyCode==Enum.KeyCode.ButtonY or i.KeyCode==Enum.KeyCode.M then
  vote((arena:GetAttribute("Voting") and selected or table.find(modes,arena:GetAttribute("Mode")) or 1)%4+1)
 end
 for j,k in {Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four} do if i.KeyCode==k then vote(j) end end
end)
local info=label("",.5,.112,.294,.038,"2255ab") info.Visible=false pad(info,.05,.12)
local pointTo=require(script.Parent:WaitForChild("ObjectiveArrow"))(gui,fx)
local powerFX=require(script.Parent:WaitForChild("PowerFX"))(gui,p,arena)
local rollWheels=require(script.Parent:WaitForChild("Wheels"))
local V=Vector3.new
local gates=currentCfg.gates
arena:GetAttributeChangedSignal("MapId"):Connect(function()
 currentCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default
 gates=currentCfg.gates
 task.defer(rebuildBoxes)
 if playing then task.defer(applyLighting,arena,currentCfg) end
 if playing then
  mapToast.Text=currentCfg.name.."  ("..currentCfg.index.."/"..#(currentCfg.track and MapConfig.Tracks or MapConfig.Maps)..")"
  fx.present(mapToast,true)
  mapToastTimer=2.2
 end
end)
arena:GetAttributeChangedSignal("Ready"):Connect(function()
 if arena:GetAttribute("Ready") then
  rebuildBoxes()
  if playing then applyLighting(arena,currentCfg) end
 end
end)
local function decor(size,col,shape)
 local b=Instance.new("Part") b.Size=size b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false b.CastShadow=false
 b.Color=Color3.fromHex(col) b.Material=Enum.Material.Neon b.Shape=shape or Enum.PartType.Block return b
end
local gold="ffb21b"
local ring=decor(V(.12,25,25),gold,Enum.PartType.Cylinder) ring.Transparency=.64
local posts={decor(V(.55,10,.55),gold),decor(V(.55,10,.55),gold)}
local crown=Instance.new("Model") crown.Name="SkyCrown"
local band=decor(V(1,4.5,4.5),gold,Enum.PartType.Cylinder) band.CFrame=CFrame.Angles(0,0,math.pi/2) band.Parent=crown
for i=1,6 do
 local tip=decor(V(1.05,1.7,1.05),gold)
 tip.CFrame=CFrame.Angles(0,i*math.pi/3,0)*CFrame.new(0,.88,1.7)*CFrame.Angles(.3,0,0) tip.Parent=crown
 local gem=decor(V(.76,.76,.76),"fff6b7",Enum.PartType.Ball) gem.Position=tip.CFrame:PointToWorldSpace(V(0,.93,0)) gem.Parent=crown
end
crown.WorldPivot=CFrame.identity
local function styleKart(m)
 if not m.Name:match("^Kart_") then return end
 local body=m:WaitForChild("Chassis",5) if not body or not first(m,"Styled") then return end
 local line=Instance.new("Highlight") line.Adornee=m line.FillTransparency=.91 line.OutlineTransparency=.1 line.DepthMode=Enum.HighlightDepthMode.Occluded
 local function refresh()
  local side=m:GetAttribute("Side")
  line.Enabled=m:GetAttribute("Entered")==true and (side=="Red" or side=="Blue")
  line.OutlineColor=Color3.fromHex(side=="Red" and "ff293c" or "2baeff") line.FillColor=line.OutlineColor
 end
 line.Parent=m refresh()
 m:GetAttributeChangedSignal("Side"):Connect(refresh) m:GetAttributeChangedSignal("Entered"):Connect(refresh)
end
arena.ChildAdded:Connect(styleKart)
for _,m in arena:GetChildren() do task.spawn(styleKart,m) end
local function objectives(m,dt)
 local mode=arena:GetAttribute("Mode")
 local voting=arena:GetAttribute("Voting")==true
 swap.Visible=arena:GetAttribute("Practice")==true
 swap.Text="MODE ›"
 for i,b in options do
  if voting then
   b.Text=i.."  "..modes[i].."   •   "..(arena:GetAttribute("Votes"..i) or 0)
   b.BackgroundColor3=Color3.fromHex(selected==i and "f68712" or "1957bc")
  end
 end
 showVotes(voting)
 if not voting then selected=nil end
 local race=mode=="Combat Race" and not voting
 local king=mode=="Crown Chase" and not voting
 local target
 ring.Parent=race and workspace or nil
 for _,post in posts do post.Parent=ring.Parent end
 crown.Parent=king and workspace or nil
 fx.present(info,not voting and mode~="Free-for-all" and mode~="Buggy Race")
 if race then
  local n=p:GetAttribute("Gates") or 0
  local i=n%8+1 target=gates[i]
  ring.CFrame=CFrame.new(target-V(0,.69,0))*CFrame.Angles(0,0,math.pi/2)
  local dir=(target-gates[(i+6)%8+1]).Unit
  for j,post in posts do post.Position=target+V(0,4,0)+V(dir.Z,0,-dir.X)*(j==1 and 12 or -12) end
  info.Text="LAP  "..math.min(3,math.floor(n/8)+1).."/3    •    GATE  "..i.."/8"
  if swap.Visible then
   local best=p:GetAttribute("Best")
   info.Text..=string.format("   %.1fs",arena:GetAttribute("Trial") or 0)..(best and string.format("   BEST %.1fs",best) or "")
  end
 elseif king then
  local id=arena:GetAttribute("Crown") or 0
  local kart=arena:FindFirstChild("Kart_"..id)
  local pos=kart and kart:GetPivot().Position+V(0,6,0) or (currentCfg.crownPos+V(0,3,0))
  crown:PivotTo(CFrame.new(pos)*CFrame.Angles(0,elapsed*1.8,0))
  if id~=p.UserId then target=pos end
  info.Text=(id==p.UserId and "KEEP THE CROWN" or id==0 and "GRAB THE CROWN" or "CHASE THE LEADER").."  •  "..(p:GetAttribute("Held") or 0).."s"
 elseif mode=="Team Battle" then
  info.Text=(p:GetAttribute("Side") or "").." team   •   Red "..(arena:GetAttribute("Red") or 0).."   :   "..(arena:GetAttribute("Blue") or 0).." Blue"
 end
 local chasing=king and (arena:GetAttribute("Crown") or 0)~=0
 pointTo(dt,cam,m and m:GetPivot().Position or Vector3.zero,m and target or nil,chasing and "ff5a3c" or "ffb21b")
end

local last,previous,focusPos
local spawnSerial,deathHold,wasDown,reach,pace=nil,0,false,1,0
local sightParams=RaycastParams.new()
sightParams.FilterType=Enum.RaycastFilterType.Include sightParams.FilterDescendantsInstances={arena}
sightParams.RespectCanCollide=true sightParams.IgnoreWater=true
-- Pulls the camera in front of any solid map part between it and the kart.
local function clearSight(eye,pos,dt)
 local focus=pos+Vector3.new(0,4.5,0)
 local line=eye.Position-focus
 local hit=workspace:Spherecast(focus,.7,line,sightParams)
 local wanted=hit and math.max(.28,hit.Distance/line.Magnitude) or 1
 reach=wanted<reach and wanted or reach+(wanted-reach)*(1-math.exp(-6*dt))
 return eye.Rotation+focus+line*reach
end
local poses = setmetatable({}, {__mode="k"})
-- A single local visual attached to the chassis follows both network and rendered movement.
local bubbles = {}
local function removeBubble(kart)
 local bubble = bubbles[kart]
 if bubble then
  bubbles[kart] = nil
  bubble:Destroy()
 end
end
arena.ChildRemoved:Connect(removeBubble)
local function updateShield(kart)
 if not kart:GetAttribute("Shield") then
  removeBubble(kart)
  return
 end
 local body = kart.PrimaryPart
 local previous = bubbles[kart]
 if previous and previous.Parent and previous.ShieldJoint.Part0 == body then return end
 removeBubble(kart)
 local bubble = decor(V(9,9,9),"c9f5ff",Enum.PartType.Ball)
 bubble.Name = "Bubble"
 bubble.Transparency = -.6 -- below zero strengthens the ForceField rim
 bubble.Material = Enum.Material.ForceField
 bubble.Anchored = false
 bubble.Massless = true
 local joint = Instance.new("Weld")
 joint.Name = "ShieldJoint"
 joint.C0 = CFrame.new(0,1.5,0)
 bubble.CFrame = body.CFrame * joint.C0
 joint.Part0, joint.Part1 = body, bubble
 joint.Parent = bubble
 bubbles[kart] = bubble
 local glow = Instance.new("PointLight", bubble)
 glow.Color = Color3.fromHex("40cfff") glow.Range = 14 glow.Brightness = 1.6
 bubble.Size = Vector3.one * 3
 fx.tween(bubble, .35, {Size = V(9.6,9.6,9.6)}, Enum.EasingStyle.Back)
 bubble.Parent = workspace
end
local function renderKarts(dt)
 for _,kart in arena:GetChildren() do
  local goal=kart:GetAttribute("DrivePose")
  if goal and kart.PrimaryPart then
   local state=poses[kart]
   local serial=kart:GetAttribute("SpawnSerial")
   if not state or state.serial~=serial or (goal.Position-state.cf.Position).Magnitude>22 then
    state={cf=goal,serial=serial}
    poses[kart]=state
   end
   local from=state.cf.Position
   state.cf=state.cf:Lerp(goal,1-math.exp(-32*dt))
   kart.PrimaryPart.CFrame=state.cf
   if (from-cam.CFrame.Position).Magnitude<260 then rollWheels(kart,(state.cf.Position-from):Dot(state.cf.LookVector)) end
   updateShield(kart)
  end
 end
end
game:GetService("RunService").RenderStepped:Connect(function(dt)
 renderKarts(dt)
 local effect,effectColor=powerFX(dt,playing)
 elapsed+=dt
 if mapToastTimer>0 then mapToastTimer-=dt if mapToastTimer<=0 then fx.present(mapToast,false) end end
 kick*=math.exp(-10*dt)
 flash=math.max(0,flash-dt)
 weapon.Size=UDim2.fromScale(.15,.166+flash*.06)
 for part,t in bursts do
  t+=dt*4
  if t>=1 then bursts[part]=nil part:Destroy()
  else bursts[part]=t local d=part:GetAttribute("Radius") part.Size=d and Vector3.new(.6,d*t*2,d*t*2) or Vector3.one*(2+7*t) part.Transparency=d and .45+.55*t or t end
 end
 for b,model in skins do
  if b.Name=="Lob" or b.Name=="Cannon" then model:PivotTo(b.CFrame*CFrame.Angles(-elapsed*9,0,0))
  elseif b.Name=="BeachBall" then model:PivotTo(b.CFrame*CFrame.Angles(-elapsed*7,0,0))
  elseif b.Name=="Tiki" then model:PivotTo(b.CFrame*CFrame.new(0,.35*math.sin(elapsed*2.4+b.Position.X),0)*CFrame.Angles(0,elapsed*1.4,0))
  elseif b.Name=="MonsterHead" then model:PivotTo(b.CFrame*CFrame.Angles(0,0,.35*math.sin(elapsed*13)))
  elseif b:GetAttribute("Quiet") and b.Name~="Carrot" then model:PivotTo(b.CFrame*CFrame.Angles(0,math.pi,0)) -- faces the karts behind
  elseif b.Name~="Mine" then model:PivotTo(b.CFrame*CFrame.Angles(0,0,elapsed*8))
  else model:PivotTo(b.CFrame) model.Beacon.Color=Color3.fromRGB(255,65+math.sin(elapsed*12)*60,40) end
 end
 for pad,model in boxes do
  if pad.Parent and pad.Transparency<1 then
   local pos=pad.Position
   if not model.Parent then
    boxAge[pad]=boxAge[pad] and 0 or 1
    if boxAge[pad]==0 and playing then Audio.playAt("BoxReady",pos,90) end
   end
   if boxAge[pad]<1 then
    local age=math.min(1,boxAge[pad]+dt*3) boxAge[pad]=age
    model:ScaleTo(boxScale*math.max(.05,game.TweenService:GetValue(age,Enum.EasingStyle.Back,Enum.EasingDirection.Out)))
   end
   model:PivotTo(CFrame.new(pos+Vector3.new(0,3.75+.32*math.sin(elapsed*2+pos.X),0))*CFrame.Angles(0,elapsed*.92+.4,0))
   if not model.Parent then model.Parent=workspace end
  elseif model.Parent then model.Parent=nil end
 end
 cam.CameraType=Enum.CameraType.Scriptable
 local m=arena:FindFirstChild(name)
 if playing then
 objectives(m,dt)
 local stage=m and m:GetAttribute("Drift") or 0
 local watching=race.watched()
 fx.present(meter,not watching and (stage==4 or effect~=nil))
 if stage==4 or effect then
  meter.Text=effect or "NITRO"
  meter.BackgroundColor3=Color3.fromHex(effectColor or colors[stage])
 end
 mix(m,dt)
 panel(m,dt)
 race.step(dt,true)
 fx.present(weapon,not watching and not p:GetAttribute("Down"))
 for _,b in touch do b.Parent.Visible=not watching end
 spin*=math.exp(-6*dt)
 if equipped then icons[equipped].turn(spin*math.pi*2+(game:GetService("GuiService").ReducedMotionEnabled and 0 or .22*math.sin(elapsed*1.9))) end
 timer+=dt
 if timer>=.033 then
 timer=timer%.033
 local s=key("Right","D")-key("Left","A")
 local t=key("Up","W")-key("Down","S")
 local fire=queued or held.Fire~=nil or u:IsKeyDown(Enum.KeyCode.Space)
 queued=false
 if u.GamepadEnabled then
 for _,i in u:GetGamepadState(Enum.UserInputType.Gamepad1) do
 if i.KeyCode==Enum.KeyCode.Thumbstick1 and math.abs(i.Position.X)>.15 then s=i.Position.X
 elseif i.KeyCode==Enum.KeyCode.ButtonR2 then t+=i.Position.Z
 elseif i.KeyCode==Enum.KeyCode.ButtonL2 then t-=i.Position.Z
 elseif i.KeyCode==Enum.KeyCode.ButtonX and i.UserInputState==Enum.UserInputState.Begin then fire=true end end end
 event:FireServer(math.clamp(t,-1,1),math.clamp(s,-1,1),fire)
 end end
 if not playing then lobby.step(dt) return end
 local shakeOffset,punch=impact.step(dt)
 local watched=race.watched()
 local down=p:GetAttribute("Down")==true and not watched
 if down and not wasDown then deathHold=currentCfg.track and 9 or .7 end -- a race never cuts away from your own kart
 wasDown=down
 local serial=m and m:GetAttribute("SpawnSerial")
 if serial and spawnSerial and serial~=spawnSerial then impact.respawned() last=nil focusPos=nil end
 spawnSerial=serial or spawnSerial
 -- Stay on the explosion for a beat before cutting to the winner.
 if down and deathHold>0 and last then
  deathHold-=dt
  cam.CFrame=last*shakeOffset return
 end
 local target=watched or down and p:GetAttribute("Killer") or p.UserId
 if target~=previous then previous=target last=nil end
 if target~=p.UserId then
  m=arena:FindFirstChild("Kart_"..tostring(target))
 if watched and not m then return end -- knocked out: hold the view until it is back
  if not m then cam.CFrame=CFrame.lookAt(Vector3.new(0,149,87),Vector3.new(0,71,0)) return end
 end
 if not m or not m.PrimaryPart then return end
 local cf=m:GetPivot()
 local pos=cf.Position
 if playing then
 local dir=(cf.LookVector*Vector3.new(1,0,1)).Unit
 local goal=CFrame.lookAt(pos-dir*18+Vector3.new(0,10.6,0),pos+dir*12)
 if not last or not focusPos or (pos-focusPos).Magnitude>22 then
  last=goal
 else
  -- Translate immediately with the chassis, ease only the chase angle.
  last=(last+(pos-focusPos)):Lerp(goal,1-math.exp(-13*dt))
 end
 if focusPos then pace+=(math.min(1,(pos-focusPos).Magnitude/math.max(dt,.001)/60)-pace)*(1-math.exp(-5*dt)) end
 focusPos=pos
 local boost=m:GetAttribute("Drift")
 zoom+=((boost==4 and 84 or 66+5*pace)-zoom)*(1-math.exp(-7*dt))
 cam.CFrame=clearSight(last,pos,dt)*CFrame.new(0,.11*kick,.48*kick)*shakeOffset
 cam.FieldOfView=math.clamp(zoom+kick*2+punch,50,100)
 end
 cam.Focus=CFrame.new(pos)
end)