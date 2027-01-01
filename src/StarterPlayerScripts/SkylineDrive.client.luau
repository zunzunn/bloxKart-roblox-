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
local focus=Instance.new("DepthOfFieldEffect")
focus.FocusDistance=16 focus.InFocusRadius=6 focus.FarIntensity=.37 focus.NearIntensity=0 focus.Parent=cam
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
 a.BackgroundColor3=Color3.fromHex(color) a.TextColor3=Color3.new(1,1,1) a.Text=t a.Font=Enum.Font.GothamBlack a.TextScaled=true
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
local title=label("BLOXKART",.5,.085,.32,.123,"1353d4")
local play=label("▶  PLAY",.5,.82,.31,.13,"ff870d",true)
local hint=label("FALL ARENA   /   BLOXKART",.5,.94,.48,.06,"172653")
local weapon=label("",.5,.84,.28,.08,"6633c7") weapon.Visible=false
local meter=label("",.5,.795,.126,.036,"127ac7") meter.Visible=false
local colors={"548fc4","05cee9","ff8d18","ed4570","ffb02e"}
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
title.BackgroundTransparency=1 title.UIStroke:Destroy()
title.UITextSizeConstraint.MaxTextSize=112
title.Font=Enum.Font.GothamBlack title.Rotation=-5
local outline=Instance.new("UIStroke",title) outline.Thickness=5 outline.Color=Color3.fromHex("101c40")
local grad=Instance.new("UIGradient",title) grad.Rotation=90
grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("ffffff")),ColorSequenceKeypoint.new(.53,Color3.fromHex("a8fbff")),ColorSequenceKeypoint.new(.54,Color3.fromHex("48cfff")),ColorSequenceKeypoint.new(1,Color3.fromHex("1184ff"))})
play.Size=UDim2.fromScale(.24,.105) play.UIStroke.Thickness=4
play.UIStroke.Color=Color3.fromHex("fff4b7")
play.BackgroundColor3=Color3.fromHex("fa7819")
hint.BackgroundTransparency=.09
title.Visible=false hint.Visible=false
local fx=require(script.Parent:WaitForChild("InterfaceFX"))
local show,hide=require(script.Parent:WaitForChild("Paddock"))(p,gui,label,play,cam)
local mix=require(script.Parent:WaitForChild("RaceAudio"))(p,arena,event)
local panel=require(script.Parent.RaceOverlay)(gui,p,arena,fx)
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
 if p:GetAttribute("Full") then fx.deny(play) return end
 hide(function()
 playing=true
 focus:Destroy() event:FireServer("Play",play:GetAttribute("MapChoice"))
 local mode=play:GetAttribute("ModeChoice") or 1
 if mode~=1 and not arena:GetAttribute("MapLocked") then event:FireServer("Vote",mode) end
 play.Visible=false title.Visible=false showTools()
 hint.Text="WASD / RT   •   Fire: Space / X   •   Auto drift"
 hint.Visible=false
 task.delay(9,function() hint.Visible=false end)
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
local activatePlay=fx.bind(play,start,false,0)
u.InputBegan:Connect(function(i,g)
 if not g and not playing and not game:GetService("GuiService").SelectedObject and (i.KeyCode==Enum.KeyCode.Return or i.KeyCode==Enum.KeyCode.ButtonA) then activatePlay() end end)
local function key(a,b)
 return (held[a] or u:IsKeyDown(Enum.KeyCode[a]) or u:IsKeyDown(Enum.KeyCode[b])) and 1 or 0
end
local timer,angle=0,.62
local skins={}
local templates=rs:WaitForChild("Ordnance")
local kick,flash,zoom=0,0,68
local bursts={}
local queued=false
local ABILITY_THEMES={
 Rocket={top="ffd43b",bot="e86300",rim="fff09e",badge="f57c00",stroke="8c3800"},
 Mine  ={top="ff6e3a",bot="b71c1c",rim="ffb499",badge="d9381e",stroke="6e1008"},
 Homing={top="2ce6d9",bot="00796b",rim="a6fff8",badge="009688",stroke="004a42"},
 Shield={top="4ab0ff",bot="1256b8",rim="b3e2ff",badge="1976d2",stroke="082f6e"},
 Nitro ={top="d454ff",bot="6a1b9a",rim="f1baff",badge="9c27b0",stroke="420d66"},
 Cannon={top="ffd859",bot="c46a00",rim="fff0b5",badge="e08600",stroke="704000"},
 Lob   ={top="6bf04d",bot="246e24",rim="c0ffb2",badge="389e2e",stroke="124510"},
 Pulse ={top="ae5eff",bot="3d1682",rim="e0c2ff",badge="7c3aed",stroke="280b5c"},
 Empty ={top="3b82d6",bot="16488f",rim="9cd4ff",badge="156dcc",stroke="082b5e"},
}
weapon.Position=UDim2.fromScale(.905,.795)
weapon.BackgroundTransparency=1
weapon.ClipsDescendants=false
weapon.UICorner.CornerRadius=UDim.new(0,18)
weapon.UIStroke.Thickness=4 weapon.UIStroke.Color=Color3.fromHex("fff09e")
Instance.new("UIAspectRatioConstraint",weapon).AspectRatio=1

local cardBG=Instance.new("Frame",weapon)
cardBG.Name="CardBG" cardBG.Size=UDim2.fromScale(1,1) cardBG.BorderSizePixel=0
cardBG.BackgroundColor3=Color3.fromHex("ffffff") cardBG.ClipsDescendants=true cardBG.ZIndex=weapon.ZIndex
Instance.new("UICorner",cardBG).CornerRadius=UDim.new(0,18)
local cardGrad=Instance.new("UIGradient",cardBG) cardGrad.Rotation=90
-- Glossy inner bevel ring
local innerRim=Instance.new("Frame",cardBG)
innerRim.Name="InnerRim" innerRim.BackgroundTransparency=1
innerRim.Position=UDim2.fromScale(.06,.06) innerRim.Size=UDim2.fromScale(.88,.88) innerRim.ZIndex=cardBG.ZIndex+1
Instance.new("UICorner",innerRim).CornerRadius=UDim.new(0,13)
local irStroke=Instance.new("UIStroke",innerRim) irStroke.Color=Color3.fromHex("ffffff") irStroke.Transparency=.55 irStroke.Thickness=2.5
-- Upper glass highlight dome
local topGlass=Instance.new("Frame",cardBG) topGlass.BorderSizePixel=0
topGlass.Position=UDim2.fromScale(.06,.05) topGlass.Size=UDim2.fromScale(.88,.38)
topGlass.BackgroundColor3=Color3.fromHex("ffffff") topGlass.BackgroundTransparency=.89 topGlass.ZIndex=cardBG.ZIndex+1
Instance.new("UICorner",topGlass).CornerRadius=UDim.new(0,12)

-- Sparkle star corners
for _,sp in {{.14,.14},{.84,.18}} do
 local dot=Instance.new("TextLabel",cardBG) dot.BackgroundTransparency=1 dot.Text="✦"
 dot.Position=UDim2.fromScale(sp[1],sp[2]) dot.AnchorPoint=Vector2.new(.5,.5)
 dot.Size=UDim2.fromScale(.18,.18) dot.TextScaled=true dot.Font=Enum.Font.FredokaOne
 dot.TextColor3=Color3.fromHex("ffffff") dot.TextTransparency=.15 dot.ZIndex=cardBG.ZIndex+2
end

local function illustrate(w)
 local C=Color3.fromHex
 local canvas=Instance.new("Frame",weapon)
 canvas.Name="Illustration" canvas.BackgroundTransparency=1 canvas.Size=UDim2.fromScale(.88,.88)
 canvas.Position=UDim2.fromScale(.06,.015) canvas.ZIndex=weapon.ZIndex+3
 local function shape(x,y,a,b,c,r,edge,round)
  local f=Instance.new("Frame",canvas)
  f.BorderSizePixel=0 f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(x,y)
  f.Size=UDim2.fromScale(a,b) f.Rotation=r or 0 f.ZIndex=canvas.ZIndex
  f.BackgroundColor3=C(c)
  Instance.new("UICorner",f).CornerRadius=UDim.new(round or .5,0)
  if edge then
   local st=Instance.new("UIStroke",f) st.Color=C(edge) st.Thickness=1.6
   local g=Instance.new("UIGradient",f) g.Rotation=80
   g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(162,155,182))
  end
  return f
 end
 local ink="282039"
 local function ring(x,y,s,c,t)
  local f=shape(x,y,s,s,c) f.BackgroundTransparency=1
  local st=Instance.new("UIStroke",f) st.Color=C(c) st.Thickness=t
 end
 local function line(x,y,u,v,c,t)
  shape((x+u)/2,(y+v)/2,math.sqrt((x-u)^2+(y-v)^2)+t*.5,t,c,math.deg(math.atan2(v-y,u-x)))
 end
 local function spark(x,y)
  shape(x,y,.21,.05,"FF7A15",45) shape(x,y,.21,.05,"FF7A15",-45)
  shape(x,y,.18,.045,"FFF390") shape(x,y,.18,.045,"FFF390",90)
 end
 if w=="Rocket" or w=="Homing" or w=="Nitro" then
  local nit=w=="Nitro"
  shape(.23,.79,.41,.17,"FF7817",-45,"C14A19")
  shape(.25,.77,.32,.095,"FFF890",-45)
  shape(.36,.65,.57,.16,nit and "EE424F" or "FFB529",-45,ink,.22)
  shape(.36,.65,.54,.135,nit and "EE424F" or "FFB529",45,ink,.24)
  shape(.34,.67,.13,.28,"8989A2",-45,ink,.2)
  if nit then
   shape(.78,.24,.22,.09,"8795B4",-45,ink)
   shape(.86,.16,.21,.08,"2885DC",45,ink,.2)
  end
  shape(.55,.46,.69,.32,nit and "32BCFF" or w=="Homing" and "F9F9FF" or "FF5241",-45,ink)
  shape(.65,.285,.17,.038,"FFECE0",-45)
  if nit then
   shape(.53,.48,.44,.14,"FF6827",-45,ink,.12)
   local l=Instance.new("TextLabel",canvas) l.Size=UDim2.fromScale(.4,.13) l.AnchorPoint=Vector2.new(.5,.5) l.Position=UDim2.fromScale(.53,.48) l.Rotation=-45 l.BackgroundTransparency=1 l.Text="NITRO" l.Font=Enum.Font.FredokaOne l.TextScaled=true l.TextColor3=C("FFFFFF") l.ZIndex=canvas.ZIndex
  else
   shape(.665,.345,.30,.047,"FFCA48",45)
   shape(.49,.52,.20,.20,"C7DEFF",0,ink)
   shape(.49,.52,.14,.14,"429BDC",0,"243047") shape(.47,.495,.048,.038,"FFFFFF")
  end
  if w=="Homing" then
   ring(.5,.5,.58,"176337",5) ring(.5,.5,.58,"82FF68",2.5)
   for i=0,3 do local a=i*math.pi/2 line(.5+.21*math.cos(a),.5+.21*math.sin(a),.5+.4*math.cos(a),.5+.4*math.sin(a),"83FF62",.045) end
  end
 elseif w=="Mine" then
  for i=0,7 do shape(.5,.55,.84,.07,"B9C0D5",i*45,ink) end
  shape(.5,.55,.67,.6,"616173",0,ink)
  shape(.5,.49,.66,.17,"FFCB29",0,ink)
  for i=-1,1 do shape(.5+i*.18,.49,.085,.19,"292736",30,nil,.04) end
  shape(.5,.63,.74,.092,"8991A2",0,ink)
  shape(.5,.30,.34,.105,"A3A4B7",0,ink)
  shape(.5,.23,.19,.15,"FF2738",0,ink,.34) shape(.47,.2,.066,.035,"FFFFFF")
  for i=-1,1 do shape(.5+.14*i,.095+math.abs(i)*.035,.03,.08,"FFEB9A",-i*40) end
 elseif w=="Shield" then
  shape(.5,.5,.79,.73,"48DFFA",0,"AFFBFF").BackgroundTransparency=.25
  ring(.5,.5,.65,"A1F7FF",1.5)
  shape(.5,.51,.4,.4,"D4FBFF",45,"1256AA",.2)
  shape(.5,.47,.33,.32,"349EFF",45,"1963C2",.2)
  shape(.44,.4,.14,.046,"C6FFFF",-35)
 elseif w=="Cannon" then
  shape(.39,.74,.49,.18,"C87837",10,ink,.12)
  shape(.44,.51,.62,.34,"6D7285",-26,ink)
  shape(.34,.56,.085,.36,"FFC54D",-26,ink,.15)
  shape(.665,.4,.14,.39,"BFC7DB",-26,ink)
  shape(.36,.71,.29,.29,"CA8548",0,ink) shape(.36,.71,.13,.13,"8495B2",0,ink)
  spark(.74,.37) shape(.835,.24,.23,.23,"464863",0,ink) shape(.8,.2,.06,.04,"FFFFFF")
 elseif w=="Lob" then
  for i=0,7 do local x=i/8 shape(.1+.8*x,.48-.28*math.sin(x*math.pi),.063,.03,"E2FFAC",-45+90*x) end
  line(.48,.5,.57,.32,"804226",.065) line(.57,.32,.73,.31,"AA6232",.065)
  shape(.49,.45,.22,.16,"777B90",27,ink,.18)
  shape(.39,.65,.52,.51,"46465C",0,ink) shape(.31,.56,.15,.076,"B2B1BE",-32) spark(.74,.31)
 elseif w=="Pulse" then
  for _,s in {.82,.62,.42} do ring(.5,.5,s,"F591FF",2) end
  for i=0,5 do
   local a=i*math.pi/3
   local function pt(r,h) return .5+r*math.cos(a)-h*math.sin(a),.5+r*math.sin(a)+h*math.cos(a) end
   local x,y=pt(.13,0)
   for _,v in {{.28,.06},{.32,-.04},{.48,0}} do local u,b=pt(v[1],v[2]) line(x,y,u,b,"93F9FF",.044) x,y=u,b end
  end
  shape(.5,.5,.32,.32,"483378",0,ink) shape(.5,.5,.21,.21,"3AFFFD",0,"B2FCFF") shape(.5,.5,.11,.11,"FFFFFF")
 end
 return canvas
end


local caption=label("",.905,.885,.118,.038,"156dcc") caption.Visible=false
caption.Parent=weapon caption.AnchorPoint=Vector2.new(.5,.5)
caption.Position=UDim2.fromScale(.5,.98) caption.Size=UDim2.fromScale(.87,.285)
pad(caption,.06,.1) caption.ZIndex=weapon.ZIndex+4 caption.Font=Enum.Font.FredokaOne
caption.UICorner.CornerRadius=UDim.new(0,10)
caption.UIStroke.Thickness=3 caption.UIStroke.Color=Color3.fromHex("ffffff")
caption.TextColor3=Color3.fromHex("ffffff") caption.TextStrokeTransparency=.15

local function applyCardTheme(wName)
 local th=ABILITY_THEMES[wName] or ABILITY_THEMES.Empty
 cardGrad.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromHex(th.top)),
  ColorSequenceKeypoint.new(.55,Color3.fromHex(th.top):Lerp(Color3.fromHex(th.bot),.42)),
  ColorSequenceKeypoint.new(1,Color3.fromHex(th.bot)),
 })
 weapon.UIStroke.Color=Color3.fromHex(th.rim)
 caption.BackgroundColor3=Color3.fromHex(th.badge)
 caption.UIStroke.Color=Color3.fromHex(th.rim)
 caption.TextStrokeColor3=Color3.fromHex(th.stroke)
end
applyCardTheme(nil)

local preview
local function equip()
 if preview then preview:Destroy() preview=nil end
 local w=p:GetAttribute("Weapon")
 applyCardTheme(w and w~="" and w or nil)
 local source=w and templates:FindFirstChild(w)
 if not source then return end
 preview=illustrate(w)
 flash=.32
end
p:GetAttributeChangedSignal("Weapon"):Connect(equip) equip()
u.InputBegan:Connect(function(i,g)
 if playing and not g and (i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.ButtonX) then queued=true end
end)
for _,button in touch do
 if button.Text=="FIRE" then button.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then queued=true end end) end
end
event.OnClientEvent:Connect(function(kind,value,radius)
 if kind=="Launch" then kick=value=="Rocket" and 1 or .4
 elseif kind=="Impact" or kind=="Shock" then
  impact.blast(value,radius and .9 or .55)
  burst(value,"ff9628",radius and 29 or 18,26)
  local b=Instance.new("Part")
  b.Name="Blast" b.Shape=Enum.PartType.Ball b.Material=Enum.Material.Neon
  b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false b.CastShadow=false
  b.Position=value b.Size=Vector3.one b.Color=Color3.fromRGB(255,190,40)
  if radius then b.Shape=Enum.PartType.Cylinder b.CFrame=CFrame.new(value)*CFrame.Angles(0,0,math.pi/2) b:SetAttribute("Radius",radius) end
  b.Parent=workspace bursts[b]=0
 elseif not playing then return
 elseif kind=="Hit" then impact.hit(value,radius)
 elseif kind=="Elim" then impact.eliminated(value) burst(value.position,"ffd34d",34,34)
 end
end)
local function illuminate(model)
 model.PrimaryPart=model.Root
 local missile=model.Name=="Rocket"
 local bulb=Instance.new("PointLight",missile and model.Jet or model.Beacon)
 bulb.Range=missile and 13 or 7 bulb.Brightness=2.5
 bulb.Color=missile and Color3.fromRGB(255,155,35) or Color3.fromRGB(255,38,42)
 if not missile then return end
 model:ScaleTo(1.32)
 local trail=Instance.new("Trail")
 for j=0,1 do
  local a=Instance.new("Attachment",model.Root)
  a.Position=Vector3.new(0,j*1.55-.775,2.6)
  trail["Attachment"..j]=a
 end
 trail.FaceCamera=true trail.Lifetime=.22 trail.LightEmission=1
 trail.Color=ColorSequence.new(Color3.fromRGB(255,250,138),Color3.fromRGB(255,57,12))
 trail.Transparency=NumberSequence.new(0,1) trail.WidthScale=NumberSequence.new(1,0)
 trail.Parent=model.Root
 local rim=Instance.new("Highlight",model)
 rim.Adornee=model rim.DepthMode=Enum.HighlightDepthMode.Occluded
 rim.FillTransparency=.86 rim.FillColor=Color3.fromRGB(255,130,30)
 rim.OutlineColor=Color3.fromRGB(255,245,165)
end
local function skin(b)
 if not b:IsA("BasePart") or not templates:FindFirstChild(b.Name) then return end
 local model=templates[b.Name]:Clone()
 if b.Name=="Mine" or b.Name=="Rocket" then illuminate(model) end
 if b:GetAttribute("Guided") then model.Hull.Color=Color3.fromHex("5defff") model.Tip.Color=Color3.fromHex("065cff") end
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
local arrow=label("▲",.5,.175,.029,.042,"ff9427") arrow.Visible=false
local V=Vector3.new
local gates=currentCfg.gates
arena:GetAttributeChangedSignal("MapId"):Connect(function()
 currentCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default
 gates=currentCfg.gates
 task.defer(rebuildBoxes)
 if playing then
  mapToast.Text=currentCfg.name.."  ("..currentCfg.index.."/"..#MapConfig.Maps..")"
  fx.present(mapToast,true)
  mapToastTimer=2.2
 end
end)
arena:GetAttributeChangedSignal("Ready"):Connect(function()
 if arena:GetAttribute("Ready") then rebuildBoxes() end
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
local function objectives(m)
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
 fx.present(info,not voting and mode~="Free-for-all")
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
 arrow.Visible=target~=nil and m~=nil
 if arrow.Visible then local d=cam.CFrame:VectorToObjectSpace((target-m:GetPivot().Position)*V(1,0,1)) arrow.Rotation=math.deg(math.atan2(d.X,-d.Z)) end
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
 local bubble = decor(V(9,9,9),"40edff",Enum.PartType.Ball)
 bubble.Name = "Bubble"
 bubble.Transparency = .72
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
   state.cf=state.cf:Lerp(goal,1-math.exp(-32*dt))
   kart.PrimaryPart.CFrame=state.cf
   updateShield(kart)
  end
 end
end
game:GetService("RunService").RenderStepped:Connect(function(dt)
 renderKarts(dt)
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
  if b.Name~="Mine" then model:PivotTo(b.CFrame*CFrame.Angles(0,0,elapsed*8))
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
 objectives(m)
 local stage=m and m:GetAttribute("Drift") or 0
 fx.present(meter,stage>=4)
 if stage>=4 then
  meter.Text=stage==5 and "TURBO" or "NITRO"
  meter.BackgroundColor3=Color3.fromHex(colors[stage])
 end
 mix(m,dt)
 panel(m,dt)
 local w=p:GetAttribute("Weapon")
 fx.present(weapon,not p:GetAttribute("Down"))
 caption.Visible=true
 caption.Text=w and w~="" and string.upper(w) or "GET A BOX"
 weapon.Text=w and w~="" and "" or "?"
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
 if not playing then show(dt) return end
 local shakeOffset,punch=impact.step(dt)
 local down=p:GetAttribute("Down")==true
 if down and not wasDown then deathHold=.7 end
 wasDown=down
 local serial=m and m:GetAttribute("SpawnSerial")
 if serial and spawnSerial and serial~=spawnSerial then impact.respawned() last=nil end
 spawnSerial=serial or spawnSerial
 -- Stay on the explosion for a beat before cutting to the winner.
 if down and deathHold>0 and last then
  deathHold-=dt
  cam.CFrame=last*shakeOffset return
 end
 local target=down and p:GetAttribute("Killer") or p.UserId
 if target~=previous then previous=target last=nil end
 if target~=p.UserId then
  m=arena:FindFirstChild("Kart_"..tostring(target))
  if not m then cam.CFrame=CFrame.lookAt(Vector3.new(0,149,87),Vector3.new(0,71,0)) return end
 end
 if not m or not m.PrimaryPart then return end
 local cf=m:GetPivot()
 local pos=cf.Position
 if playing then
 local dir=(cf.LookVector*Vector3.new(1,0,1)).Unit
 local goal=CFrame.lookAt(pos-dir*18+Vector3.new(0,10.6,0),pos+dir*12)
 if not last or (pos-focusPos).Magnitude>22 then
  last=goal
 else
  -- Translate immediately with the chassis, ease only the chase angle.
  last=(last+(pos-focusPos)):Lerp(goal,1-math.exp(-13*dt))
 end
 if focusPos then pace+=(math.min(1,(pos-focusPos).Magnitude/math.max(dt,.001)/60)-pace)*(1-math.exp(-5*dt)) end
 focusPos=pos
 local boost=m:GetAttribute("Drift")
 zoom+=((boost==4 and 84 or boost==5 and 78 or 66+5*pace)-zoom)*(1-math.exp(-7*dt))
 cam.CFrame=clearSight(last,pos,dt)*CFrame.new(0,.11*kick,.48*kick)*shakeOffset
 cam.FieldOfView=math.clamp(zoom+kick*2+punch,50,100)
 end
 cam.Focus=CFrame.new(pos)
end)