return function(p,gui,label,play,cam)
 local fx=require(script.Parent:WaitForChild("InterfaceFX"))
 local bind,tween=fx.bind,fx.tween
 local Audio=require(script.Parent:WaitForChild("AudioManager"))
 local hex=Color3.fromHex
 local U=UDim2.fromScale
 local bg=Instance.new("ScreenGui",p.PlayerGui)
 bg.Name="LobbyBackdrop" bg.ScreenInsets=Enum.ScreenInsets.None bg.DisplayOrder=-2 bg.ResetOnSpawn=false
 local function frame(parent,x,y,w,h,c)
  local f=Instance.new("Frame",parent) f.Position=U(x,y) f.Size=U(w,h) f.BackgroundColor3=hex(c) f.BorderSizePixel=0 return f
 end
 local function gradient(f,a,b,rot)
  local g=Instance.new("UIGradient",f) g.Color=ColorSequence.new(hex(a),hex(b)) g.Rotation=rot or 90 return g
 end
 local sky=frame(bg,0,0,1,1,"ffffff")
 gradient(sky,"204da7","1b4ea9").Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex("1b49a8")),ColorSequenceKeypoint.new(.55,hex("699fd8")),ColorSequenceKeypoint.new(1,hex("1547ad"))})
 for i=0,15 do for j=0,8 do if (i+j)%2==0 then frame(sky,i/16,j/9,1/16,1/9,"ffffff").BackgroundTransparency=.946 end end end
 local lobby=frame(gui,0,0,1,1,"ffffff") lobby.BackgroundTransparency=1 lobby.Name="Paddock"
 local compact=gui.AbsoluteSize.Y<460
 local function item(t,x,y,w,h,c,button)
  local l=label(t,x,y,w,h,c,button) l.Parent=lobby
  l.Font=Enum.Font.FredokaOne l.UIStroke.Color=hex("92dbff")
  return l
 end
 local function logo(t,y,w,h,a,b)
  local l=item(t,.5,y,w,h,"ffffff")
  l.BackgroundTransparency=1 l.UIStroke:Destroy() l.UITextSizeConstraint.MaxTextSize=180
  l.FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json",Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
  l.Rotation=-4
  local stroke=Instance.new("UIStroke",l) stroke.Color=hex("081734") stroke.Thickness=math.clamp(cam.ViewportSize.Y*.007,2,9)
  gradient(l,a,b)
  return l
 end
 local word1=logo("BLOX",.108,.26,.129,"e0ffff","009aff")
 local word2=logo("KART",.214,.31,.151,"ffbe44","ff4211")
 local view=Instance.new("ViewportFrame",lobby)
 view.Name="Showroom" view.BackgroundTransparency=1 view.Size=U(.52,compact and .39 or .442) view.Position=U(.24,compact and .245 or .285)
 view.Ambient=hex("dadcf7") view.LightColor=hex("fff5eb") view.LightDirection=Vector3.new(-.5,-1,-.7)
 local lens=Instance.new("Camera",view) lens.FieldOfView=33 view.CurrentCamera=lens
 -- Podium under the kart, in the same 3D space so it moves with the camera.
 for _,disc in {{9.9,.5,-1.02,"0f2f6b"},{9.6,.12,-.76,"55d8ff"},{9,.14,-.74,"2a63bd"},{6,.15,-.73,"3b7bd9"}} do
  local o=Instance.new("Part") o.Name="Podium" o.Shape=Enum.PartType.Cylinder o.Anchored=true
  o.Size=Vector3.new(disc[2],disc[1],disc[1]) o.CFrame=CFrame.new(0,disc[3]-.06,0)*CFrame.Angles(0,0,math.pi/2)
  o.Color=hex(disc[4]) o.Material=Enum.Material.SmoothPlastic o.Parent=view
 end
 local Liveries=require(game.ReplicatedStorage:WaitForChild("Liveries"))
 local livery=1
 local source,clone,parts
 local function refresh()
  local kart=p:FindFirstChild("Kart_"..p.UserId)
  if not kart or not kart.PrimaryPart then return end
  local n=#kart:GetDescendants()
  if kart==source and n==parts then return end
  source=kart parts=n
  if clone then clone:Destroy() end
  clone=kart:Clone()
  -- Paint locally so the preview never waits for the server's copy.
  if livery~=1 then Liveries.apply(clone,livery) end
  clone:PivotTo(CFrame.identity) clone.Parent=view
 end
 -- Keep interactive controls below Roblox's top bar, including after a resize.
 local function round(obj,r)
  local c=obj:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",obj)
  c.CornerRadius=UDim.new(r,0)
 end
 local function panel(parent,name,x,y,w,h,z)
  local box=frame(parent,x,y,w,h,"ffffff")
  box.Name=name box.ZIndex=z or 1
  round(box,.095)
  gradient(box,"144c93","082954")
  local edge=Instance.new("UIStroke",box)
  edge.Color=hex("83d7ff") edge.Thickness=2 edge.Transparency=.12
  return box
 end
 local function copy(parent,name,t,x,y,w,h,cap,color,left)
  local o=Instance.new("TextLabel")
  o.Name=name o.BackgroundTransparency=1 o.Position=U(x,y) o.Size=U(w,h)
  o.ZIndex=parent.ZIndex+1 o.Text=t o.TextColor3=hex(color or "ffffff")
  o.TextScaled=true o.Font=Enum.Font.FredokaOne
  o.TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
  local limit=Instance.new("UITextSizeConstraint",o)
  limit.MinTextSize=1 limit.MaxTextSize=cap
  o.Parent=parent return o
 end
 local function slot(parent,name,x,y,w,h)
  local f=frame(parent,x,y,w,h,"ffffff") f.BackgroundTransparency=1 f.Name=name
  return f
 end
 local function mount(b,parent,maxSize)
  b.Parent=parent b.Position=U(.5,.5) b.Size=U(1,1)
  b.Font=Enum.Font.FredokaOne b.UITextSizeConstraint.MaxTextSize=maxSize
  b.UITextSizeConstraint.MinTextSize=1
 end
 local function style(b,warm)
  b.BackgroundTransparency=1 b.AutoButtonColor=false b.TextTransparency=1
  round(b,.27)
  local border=b.UIStroke
  border.Color=hex(warm and "fff3bd" or "b1e9ff")
  border.Thickness=2 border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  local base=frame(b,0,0,1,1,warm and "ba5108" or "093e8e")
  round(base,.27)
  local face=frame(base,0,0,1,.906,"ffffff")
  round(face,.285)
  gradient(face,warm and "ffdc50" or "44c6ff",warm and "ff8811" or "1671ec")
  local gloss=frame(face,.055,.055,.89,.33,"ffffff")
  round(gloss,.5) gloss.BackgroundTransparency=.84
  local txt=copy(b,"BtnText",b.Text,.065,.112,.87,.686,b.UITextSizeConstraint.MaxTextSize)
  txt.TextStrokeColor3=hex(warm and "984209" or "082e6e") txt.TextStrokeTransparency=.12
  b:GetPropertyChangedSignal("Text"):Connect(function() txt.Text=b.Text end)
 end
 local function button(parent,name,t,maxSize,warm)
  local b=item(t,.5,.5,1,1,"ffffff",true)
  b.Name=name mount(b,parent,maxSize) style(b,warm)
  for _,o in b:GetDescendants() do
   if o:IsA("GuiObject") then o.ZIndex+=parent.ZIndex-1 end
  end
  b.ZIndex=parent.ZIndex
  return b
 end
 local profile=panel(lobby,"Driver",0,0,.22,.21)
 local avatar=frame(profile,.05,.16,.3,.68,"2a6fd0") round(avatar,.5)
 Instance.new("UIAspectRatioConstraint",avatar).AspectRatio=1
 local avatarEdge=Instance.new("UIStroke",avatar) avatarEdge.Color=hex("b1e9ff") avatarEdge.Thickness=2
 local portrait=Instance.new("ImageLabel",avatar) portrait.BackgroundTransparency=1 portrait.Size=U(1,1)
 portrait.ZIndex=avatar.ZIndex+1 round(portrait,.5)
 task.spawn(function()
  local ok,image=pcall(function()
   return game:GetService("Players"):GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
  end)
  if ok then portrait.Image=image end
 end)
 copy(profile,"DisplayName",p.DisplayName,.33,.2,.62,.34,28,nil,true)
 copy(profile,"Username","@"..p.Name,.33,.56,.62,.22,17,"a9d6ff",true)
 local garage=panel(lobby,"Garage",0,0,.22,.18)
 local paint=button(slot(garage,"PaintSlot",.055,.10,.89,.49),"Customize","CUSTOMIZE",26,true)
 local sample=frame(garage,.265,.721,.08,.16,Liveries.List[1].swatch)
 round(sample,.5)
 local note=copy(garage,"Finish","Classic",.38,.68,.5,.24,21,"d4f4ff",true)
 local Abilities=require(game.ReplicatedStorage:WaitForChild("Abilities"))
 -- A tile in the ability's colors with its 3D model inside.
 local function abilityTile(parent,name,x,y,w,h,class)
  local info=Abilities.Info[name]
  local tile=Instance.new(class or "Frame",parent) tile.Name=name tile.BorderSizePixel=0
  tile.AnchorPoint=Vector2.new(.5,.5) tile.Position=U(x+w/2,y+h/2) tile.Size=U(w,h)
  tile.ZIndex=parent.ZIndex+1 tile.BackgroundColor3=hex("ffffff") round(tile,.2)
  local edge=Instance.new("UIStroke",tile) edge.Color=hex(info.rim) edge.Thickness=2
  edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  gradient(tile,info.top,info.bottom)
  local _,turn=Abilities.icon(tile,name,tile.ZIndex+1)
  return tile,turn
 end
 local items=panel(lobby,"Items",0,0,.22,.4)
 copy(items,"Title","ITEMS",.06,.05,.5,.15,24,"ffda65",true)
 copy(items,"Hint","TAP FOR INFO",.5,.075,.44,.1,15,"a9d6ff").TextXAlignment=Enum.TextXAlignment.Right
 local itemButtons={}
 for i,name in Abilities.Order do
  local tile=abilityTile(items,name,.055+((i-1)%4)*.231,i<=4 and .245 or .61,.197,.315,"TextButton")
  tile.Text="" itemButtons[i]=tile
 end
 local mapCard=panel(lobby,"MapCard",0,0,.22,.4)
 local art=Instance.new("TextButton",mapCard) art.Name="Art" art.Text="" art.BorderSizePixel=0
 art.AnchorPoint=Vector2.new(.5,.5) art.Position=U(.5,.27) art.Size=U(.91,.45) art.BackgroundColor3=hex("ffffff") round(art,.1)
 art.ZIndex=2 art.ClipsDescendants=true
 local artEdge=Instance.new("UIStroke",art) artEdge.Color=hex("b1e9ff") artEdge.Thickness=2 artEdge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local artGradient=gradient(art,"38c6f0","2587cf",120)
 local artView=Instance.new("ViewportFrame",art) artView.BackgroundTransparency=1 artView.Size=U(1,1) artView.ZIndex=3
 artView.Ambient=Color3.fromRGB(220,224,240) artView.LightColor=Color3.fromRGB(255,248,232) artView.LightDirection=Vector3.new(-.6,-1,-.5)
 local artLens=Instance.new("Camera",artView) artLens.FieldOfView=30 artView.CurrentCamera=artLens
 local mapName=copy(mapCard,"MapName","",.055,.515,.89,.145,26,nil,true)
 local modeName=copy(mapCard,"ModeName","",.055,.65,.89,.095,17,"ffda65",true)
 local tag=button(slot(mapCard,"MapSlot",.045,.775,.91,.18),"Map","",20)
 local startSlot=slot(lobby,"StartSlot",0,0,.34,.12)
 local playSlot=slot(startSlot,"PlaySlot",0,0,1,1)
 mount(play,playSlot,56) play.Name="Play" play.Text="▶  PLAY" style(play,true)
 local footer=slot(lobby,"Footer",0,0,.34,.08)
 local modes=button(slot(footer,"ModeSlot",0,0,.27,1),"Modes","MODES",22)
 local tips=button(slot(footer,"TipsSlot",.3,0,.38,1),"HowToPlay","HOW TO PLAY",22)
 local help=button(slot(footer,"HelpSlot",.71,0,.29,1),"Controls","CONTROLS",22)

 local MapConfig=require(game.ReplicatedStorage:WaitForChild("MapConfig"))
 local arena=workspace:WaitForChild("FallArena")
 local curCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default
 local ART={FallArena={"38c6f0","2587cf"},VolcanoArena={"c93a18","241421"}}
 local MODES={"Free-for-all","Team Battle","Crown Chase","Combat Race"}
 local modeChoice=1
 local drawn
 local function syncTag()
  local locked=arena:GetAttribute("MapLocked")
  if locked then curCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or curCfg end
  play:SetAttribute("MapChoice",curCfg.id)
  play.Text=locked and "▶  JOIN MATCH" or "▶  PLAY"
  mapName.Text=curCfg.name
  modeName.Text=locked and "IN PROGRESS  •  "..(arena:GetAttribute("Mode") or "") or MODES[modeChoice]
  tag.Text=locked and "MATCH RUNNING" or "CHANGE"
  tag.Selectable=not locked art.Selectable=false
  if drawn==curCfg.id then return end
  drawn=curCfg.id
  local colors=ART[curCfg.id] or {"7be0ff","1956b8"}
  artGradient.Color=ColorSequence.new(hex(colors[1]),hex(colors[2]))
  local old=artView:FindFirstChildOfClass("Model") or artView:FindFirstChildOfClass("Folder")
  if old then old:Destroy() end
  local folder=game.ReplicatedStorage:FindFirstChild("MapThumbs")
  local thumb=folder and folder:FindFirstChild(curCfg.id)
  if thumb then thumb:Clone().Parent=artView end
 end
 arena:GetAttributeChangedSignal("MapId"):Connect(syncTag)
 arena:GetAttributeChangedSignal("MapLocked"):Connect(syncTag)
 arena:GetAttributeChangedSignal("Mode"):Connect(syncTag)
 syncTag()

 local zoomIn=0
 local input=game:GetService("UserInputService")
 local nav=game:GetService("GuiService")
 local active,closing,departing,prior=false,false,false,nil
 local veil=frame(lobby,0,0,1,1,"04142e") veil.ZIndex=5 veil.Visible=false veil.Active=true
 local modal=panel(lobby,"Guide",.5,.5,.58,.67,6)
 modal.AnchorPoint=Vector2.new(.5,.5) modal.Visible=false round(modal,.06)
 local scale=Instance.new("UIScale",modal)
 local title=copy(modal,"Title","",.075,.036,.85,.104,38,"ffdd65")
 local rows={}
 for i=1,4 do
  local row=frame(modal,.042,.175+(i-1)*.142,.916,.123,"082854")
  row.Name="Row"..i row.ZIndex=7 round(row,.21)
  local accent=frame(row,.016,.19,.009,.62,"4ad7ff")
  accent.ZIndex=8 round(accent,.5)
  local key=copy(row,"Key","",.055,.18,.314,.64,23,"96eaff",true)
  local value=copy(row,"Details","",.408,.18,.56,.64,21,"ffffff",true)
  value.Font=Enum.Font.GothamBold
  rows[i]={key,value,row}
 end
 local foot=copy(modal,"Hint","",.053,.744,.894,.068,19,"c9eaff")
 foot.Font=Enum.Font.GothamMedium
 local backSlot=slot(modal,"BackSlot",.334,.851,.332,.108) backSlot.ZIndex=8
 local back=button(backSlot,"Back","BACK",23) back.Visible=false
 -- Lobby pieces enter from the nearest screen edge, one after another.
 local homes,sliding={},{}
 local pieces={word1,word2,profile,mapCard,items,garage,startSlot,footer}
 local controls={play,paint,modes,tips,help,tag,art}
 for _,b in itemButtons do table.insert(controls,b) end
 local wave=0
 local present=false
 local function offscreen(o)
  local home=homes[o]
  if o==word1 or o==word2 then return home-U(0,.55) end
  if o==startSlot or o==footer then return home+U(0,.55) end
  return home+U(home.X.Scale<.5 and -.5 or .5,0)
 end
 local function slide(o,goal,seconds,style,direction)
  if sliding[o] then sliding[o]:Cancel() end
  sliding[o]=tween(o,seconds,{Position=goal},style,direction)
 end
 local function enterLobby()
  wave+=1 present=true
  local id=wave
  for _,b in controls do b.Visible=true end
  for i,o in pieces do
   if sliding[o] then sliding[o]:Cancel() end
   o.Position=offscreen(o) o.Visible=true
   task.delay((i-1)*.045,function()
    if wave~=id then return end
    local word=o==word1 or o==word2
    slide(o,homes[o],word and .5 or .55,word and Enum.EasingStyle.Back or Enum.EasingStyle.Exponential)
   end)
  end
 end
 local function leaveLobby()
  wave+=1 present=false
  local id=wave
  for _,b in controls do b.Visible=false end
  for _,o in pieces do slide(o,offscreen(o),.2,Enum.EasingStyle.Quad,Enum.EasingDirection.In) end
  task.delay(.21,function()
   if wave~=id then return end
   for _,o in pieces do o.Visible=false end
  end)
 end
 -- Showroom camera shots. TweenService moves the rig; render() adds orbit, breathing and parallax.
 local SHOTS={
  Intro={Distance=24,Height=10,Aim=1.5,Lens=40,Spin=.32},
  Home={Distance=14.5,Height=4.7,Aim=.95,Lens=35,Spin=.32},
  Garage={Distance=14,Height=3.4,Aim=1.1,Lens=36,Spin=.55},
  Maps={Distance=20,Height=9.5,Aim=1.5,Lens=36,Spin=.2},
  Guide={Distance=16,Height=6.4,Aim=1.5,Lens=34,Spin=.14},
  Launch={Distance=7.5,Height=2.2,Aim=1.6,Lens=46,Spin=1.4},
 }
 local rig={}
 for key,value in SHOTS.Intro do rig[key]=Instance.new("NumberValue") rig[key].Name=key rig[key].Value=value end
 local function shot(name,seconds)
  for key,value in SHOTS[name] do tween(rig[key],seconds or .8,{Value=value},Enum.EasingStyle.Quint) end
 end
 local mapOpen,garageOpen=false,false
 local modalRows={}
 for _,row in rows do table.insert(modalRows,{row[3],row[3].Position}) end
 local function raise(box,boxScale,dim,first)
  active=true prior=nav.SelectedObject
  Audio.play("Open")
  leaveLobby()
  veil.Visible=true veil.BackgroundTransparency=1
  tween(veil,.22,{BackgroundTransparency=dim})
  box.Visible=true boxScale.Scale=.8
  tween(boxScale,.32,{Scale=1},Enum.EasingStyle.Back)
  first.Visible=true
  if prior or input.GamepadEnabled then nav.SelectedObject=first end
 end
 local function lower(box,boxScale,first)
  closing=true
  Audio.play("Close")
  tween(veil,.17,{BackgroundTransparency=1})
  tween(boxScale,.17,{Scale=.8},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Once(function()
   box.Visible=false veil.Visible=false first.Visible=false
   active=false closing=false
   enterLobby() shot("Home")
   nav.SelectedObject=prior
  end)
 end
 local function dismiss()
  if not active or not modal.Visible or closing then return end
  lower(modal,scale,back)
 end
 bind(back,dismiss)
 local function open(heading,entries,hint)
  if active or departing then return end
  title.Text=heading foot.Text=hint
  for i,pair in entries do
   rows[i][1].Text=pair[1] rows[i][2].Text=pair[2]
  end
  raise(modal,scale,.24,back)
  shot("Guide")
  for i,entry in modalRows do
   entry[1].Position=entry[2]+U(.09,0)
   task.delay(.04+i*.04,function() tween(entry[1],.34,{Position=entry[2]},Enum.EasingStyle.Exponential) end)
  end
 end
 input.InputBegan:Connect(function(i)
  if active and not mapOpen and not garageOpen and (i.KeyCode==Enum.KeyCode.ButtonB or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.Escape) then dismiss() end
 end)
 bind(help,function()
  open("CONTROLS",{
   {"Drive","WASD or arrow keys"},
   {"Fire","Space or gamepad X"},
   {"Gamepad","Stick to steer, RT / LT to drive"},
   {"Change mode","M or gamepad Y"},
  },"On mobile, tap your item to fire.")
 end,false,.05)
 bind(modes,function()
  open("GAME MODES",{
   {"Free-for-all","Get the most knockouts."},
   {"Team Battle","Score knockouts for your team."},
   {"Crown Chase","Hold the crown the longest."},
   {"Combat Race","Race through gates in order."},
  },"Vote after each round. In solo practice, tap MODE.")
 end,false,.10)
 bind(tips,function()
  open("HOW TO PLAY",{
   {"01   Collect","Drive through a ? box."},
   {"02   Use an item","Tap the item or press Space."},
   {"03   Start a match","Two drivers start a round."},
   {"04   Join in","Enter a match at any time."},
  },"Hold a hard turn to drift, then straighten out for a turbo.")
 end,false,.15)
 -- Garage: the camera moves in on the kart and the paint bar rises from below.
 local viewHome={}
 local garageBar=panel(lobby,"GarageBar",0,0,.6,.2,4) garageBar.Visible=false
 copy(garageBar,"Title","CHOOSE YOUR PAINT",.05,.07,.9,.24,24,"ffda65")
 local paintButtons={}
 local function barSlot(name,x,w)
  local f=slot(garageBar,name,x,.4,w,.44) f.ZIndex=6
  return f
 end
 local done=button(barSlot("DoneSlot",.804,.166),"Done","DONE",22,true)
 done.Visible=false
 local function markPaint()
  for i,b in paintButtons do
   local color=hex(i==livery and "ffe135" or "b1e9ff")
   b:SetAttribute("Border",color) b.UIStroke.Color=color
  end
 end
 local function choosePaint(i)
  if not garageOpen or closing or i==livery then return end
  livery=i zoomIn=1
  note.Text=Liveries.List[i].name sample.BackgroundColor3=hex(Liveries.List[i].swatch)
  if clone then Liveries.apply(clone,i) end
  markPaint()
  game.ReplicatedStorage.KartInput:FireServer("Paint",i)
 end
 for i,scheme in Liveries.List do
  local b=button(barSlot("Paint"..i,.03+(i-1)*.193,.178),scheme.name,scheme.name,20)
  b.BtnText.Position=U(.30,.112) b.BtnText.Size=U(.64,.686)
  local dot=frame(b,.09,.27,.16,.38,scheme.swatch) dot.ZIndex=b.BtnText.ZIndex+1 round(dot,.5)
  Instance.new("UIAspectRatioConstraint",dot).AspectRatio=1
  local rim=Instance.new("UIStroke",dot) rim.Color=hex("ffffff") rim.Thickness=1.5
  b.Visible=false
  paintButtons[i]=b
  bind(b,function() choosePaint(i) end,false,nil,{sound="Select"})
 end
 local function frameKart(seconds)
  local goal=garageOpen and viewHome.garage or viewHome.lobby
  tween(view,seconds,goal,Enum.EasingStyle.Quint)
 end
 local function closeGarage()
  if not garageOpen or closing then return end
  closing=true garageOpen=false
  Audio.play("Close")
  shot("Home") frameKart(.6)
  tween(garageBar,.2,{Position=homes[garageBar]+U(0,.5)},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Once(function()
   garageBar.Visible=false done.Visible=false
   for _,b in paintButtons do b.Visible=false end
   active=false closing=false
   enterLobby() nav.SelectedObject=prior
  end)
 end
 bind(paint,function()
  if active or departing then return end
  active=true garageOpen=true prior=nav.SelectedObject
  Audio.play("Open")
  leaveLobby() shot("Garage") frameKart(.7) markPaint()
  garageBar.Position=homes[garageBar]+U(0,.5) garageBar.Visible=true done.Visible=true
  for _,b in paintButtons do b.Visible=true end
  tween(garageBar,.45,{Position=homes[garageBar]},Enum.EasingStyle.Back)
  if prior or input.GamepadEnabled then nav.SelectedObject=paintButtons[livery] end
 end)
 bind(done,closeGarage)
 input.InputBegan:Connect(function(i)
  if garageOpen and (i.KeyCode==Enum.KeyCode.ButtonB or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.Escape) then closeGarage() end
 end)
 local mapModal=panel(lobby,"MapSelectModal",.5,.5,.78,.80,10)
 mapModal.AnchorPoint=Vector2.new(.5,.5) mapModal.Visible=false round(mapModal,.045)
 local mmScale=Instance.new("UIScale",mapModal) mmScale.Scale=.9
 local closeSlot=slot(mapModal,"CloseSlot",.916,.024,.061,.076)
 closeSlot.ZIndex=16
 local closeX=button(closeSlot,"CloseMapSelect","X",24)

 -- Section header helper
 local function secTitle(parent,txt,x,y,w)
  local t=Instance.new("TextLabel",parent)
  Instance.new("UITextSizeConstraint",t).MaxTextSize=28
  t.BackgroundTransparency=1 t.Position=U(x,y) t.Size=U(w,.075) t.ZIndex=12
  t.Text=txt t.Font=Enum.Font.FredokaOne t.TextScaled=true t.TextColor3=hex("ffffff")
  t.TextStrokeColor3=hex("09326b") t.TextStrokeTransparency=.2
  return t
 end
 secTitle(mapModal,"Choose a Map",0,.03,1)

 -- Separate the map and mode groups.
 local divH=frame(mapModal,.025,.535,.95,.006,"8fd0ff") divH.ZIndex=11 divH.BackgroundTransparency=.45
 local divV=frame(mapModal,.495,.545,.004,.42,"8fd0ff") divV.ZIndex=11 divV.BackgroundTransparency=.45
 secTitle(mapModal,"Team Modes",.025,.555,.45)
 secTitle(mapModal,"Special Modes",.52,.555,.45)

 -- Card builder with themed art, NEW ribbon, player count pill & selected highlight
 local mapCards={}
 local thumbCams={}
 local themes={
  FallArena={a="2587cf",b="38c6f0",c="6ee8ff",cap="12",sub="Pool Float • 3 Layers",thumb="FallArena"},
  VolcanoArena={a="241421",b="5c1b29",c="c93a18",cap="12",sub="Caldera Peak • 3 Layers",thumb="VolcanoArena"},
 }
 local function buildCard(parent,x,y,w,h,titleText,subText,theme,capText,isNew,onClick)
  local card=Instance.new("TextButton",parent)
  card.Name=theme.thumb or titleText
  card.AnchorPoint=Vector2.new(.5,.5) card.Size=U(w,h) card.Position=U(x+w/2,y+h/2) card.ZIndex=12 card.Text="" card.AutoButtonColor=false
  card.BackgroundColor3=hex("ffffff") card.ClipsDescendants=true
  Instance.new("UICorner",card).CornerRadius=UDim.new(.10,0)
  local cs=Instance.new("UIStroke",card) cs.Color=hex("9ed9ff") cs.Thickness=2.5 cs.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  local cg=Instance.new("UIGradient",card) cg.Rotation=135
  cg.Color=ColorSequence.new({
   ColorSequenceKeypoint.new(0,hex(theme.a)),
   ColorSequenceKeypoint.new(.55,hex(theme.b)),
   ColorSequenceKeypoint.new(1,hex(theme.c)),
  })
  -- Live 3D miniature diorama ViewportFrame thumbnail
  local thumbsFolder=game.ReplicatedStorage:FindFirstChild("MapThumbs")
  local tpl=thumbsFolder and theme.thumb and thumbsFolder:FindFirstChild(theme.thumb)
  if tpl then
   local vp=Instance.new("ViewportFrame",card)
   vp.Name="Thumb3D" vp.BackgroundTransparency=1 vp.Size=UDim2.fromScale(1,1) vp.ZIndex=12
   vp.Ambient=Color3.fromRGB(220,224,240) vp.LightColor=Color3.fromRGB(255,248,232) vp.LightDirection=Vector3.new(-0.6,-1,-0.5)
   local mc=tpl:Clone() mc.Parent=vp
   local vc=Instance.new("Camera",vp) vc.FieldOfView=38 vp.CurrentCamera=vc
   vc.CFrame=CFrame.lookAt(Vector3.new(20,18,22),Vector3.new(0,1.2,0))
   card:SetAttribute("OrbitThumb",true)
   table.insert(thumbCams,{cam=vc,base=math.random()*6.28})
  end
  -- Bottom dark readability scrim
  local scrim=frame(card,0,0,1,1,"081834") round(scrim,.10) scrim.BackgroundTransparency=.08 scrim.ZIndex=12
  local scG=Instance.new("UIGradient",scrim) scG.Rotation=90
  scG.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.48,1),NumberSequenceKeypoint.new(.66,.1),NumberSequenceKeypoint.new(1,.1)})
  -- Title & subtitle
  local ttl=Instance.new("TextLabel",card) ttl.BackgroundTransparency=1 ttl.Position=U(.06,.60) ttl.Size=U(.88,.22) ttl.ZIndex=13
  Instance.new("UITextSizeConstraint",ttl).MaxTextSize=29
  ttl.Font=Enum.Font.FredokaOne ttl.TextScaled=true ttl.Text=titleText ttl.TextColor3=hex("ffffff")
  ttl.TextStrokeColor3=hex("06142c") ttl.TextStrokeTransparency=.2
  if subText~="" then copy(card,"Subtitle",subText,.05,.814,.90,.14,18,"ffe46b") end
  -- Keep all badges inside the art area.
  local cap=frame(card,.693,.065,.265,.158,"08234a") cap.ZIndex=13
  round(cap,.38)
  copy(cap,"Capacity","👥 "..capText,.06,.11,.88,.78,16)
  if isNew then
   local rib=frame(card,.045,.065,.218,.158,"de354c") rib.ZIndex=13
   round(rib,.38)
   copy(rib,"New","NEW",.08,.11,.84,.78,15)
  end
  card:SetAttribute("Border",cs.Color)
  bind(card,function() onClick(card) end,false,nil,{depth=false,sound=onClick~=fx.deny and "Select" or "Press"})
  return card,cs
 end

 local function refreshCardSelection()
  for id,info in pairs(mapCards) do
   local sel=(curCfg.id==id)
   local color=hex(sel and "ffe135" or "9ed9ff")
   info.card:SetAttribute("Border",color) info.stroke.Color=color
   info.stroke.Thickness=sel and 4.5 or 2.5
   info.badge.Visible=sel
  end
 end

 -- The chosen mode is sent when a driver starts a solo practice session.
 local modeCards={}
 local function refreshModes()
  play:SetAttribute("ModeChoice",modeChoice)
  syncTag()
  for i,entry in modeCards do
   local chosen=i==modeChoice
   local color=hex(chosen and "ffe135" or "9ed9ff")
   entry.card:SetAttribute("Border",color)
   entry.stroke.Color=color entry.stroke.Thickness=chosen and 4.5 or 2.5
   entry.badge.Visible=chosen
  end
 end
 local function pickMode(i)
  modeChoice=modeChoice==i and 1 or i
  refreshModes()
 end
 local function closeMapModal()
  if not mapOpen or closing then return end
  mapOpen=false
  lower(mapModal,mmScale,closeX)
 end
 local function openMapModal()
  if active or departing then return end
  if arena:GetAttribute("MapLocked") then fx.deny(tag) return end
  mapOpen=true
  refreshCardSelection() refreshModes()
  raise(mapModal,mmScale,.42,closeX)
  shot("Maps")
 end

 local function selectedBadge(card,x,w)
  local badge=frame(card,x,.065,w,.158,"ffe135") badge.ZIndex=14
  round(badge,.38)
  copy(badge,"Selection","SELECTED",.05,.11,.9,.78,15,"533008")
  badge.Visible=false
  return badge
 end
 -- Populate Top Row (Free For All) with all real playable maps from MapConfig.Maps!
 local nMaps=#MapConfig.Maps
 local padX=.03
 local gapX=.03
 local cardW=math.min(.42,(1-padX*2-gapX*(math.max(1,nMaps)-1))/math.max(1,nMaps))
 local totalW=nMaps*cardW+(nMaps-1)*gapX
 local startX=(1-totalW)*.5
 for i,mCfg in ipairs(MapConfig.Maps) do
  local th=themes[mCfg.id] or {a="3d9eff",b="1956b8",c="7be0ff",cap="12",sub="Arena"}
  local card,cs=buildCard(mapModal,startX+(i-1)*(cardW+gapX),.125,cardW,.37,mCfg.name,th.sub,th,th.cap,true,function()
   if not mapOpen or closing then return end
   curCfg=mCfg
   syncTag()
   refreshCardSelection()
   closeMapModal()
  end)
  mapCards[mCfg.id]={card=card,stroke=cs,badge=selectedBadge(card,.288,.38)}
 end

 local function modeCard(i,x,w,heading,sub,theme,isNew)
  local card,cs=buildCard(mapModal,x,.645,w,.30,heading,sub,theme,"12",isNew,function() pickMode(i) end)
  modeCards[i]={card=card,stroke=cs,badge=selectedBadge(card,.045,.56)}
 end
 modeCard(2,.035,.205,"Team Battle","Red vs Blue",{a="246ce0",b="123e94",c="4db2ff",thumb="TeamBattle"},true)
 modeCard(3,.26,.205,"Crown Chase","Hold the Crown",{a="6c3de0",b="3c1c8f",c="f5b82e",thumb="CrownChase"},false)
 modeCard(4,.525,.205,"Combat Race","Gates & Items",{a="19a88e",b="0f6b64",c="46e6b8",thumb="CombatRace"},true)
 buildCard(mapModal,.75,.645,.21,.30,"Coming Soon","More maps soon",{a="465269",b="273042",c="6c7a94",thumb="ComingSoon"},"12",false,fx.deny)
 refreshModes()

 bind(tag,openMapModal)
 bind(art,openMapModal,false,nil,{depth=false})
 -- Item gallery: what every pickup does, opened on the one that was tapped.
 local itemModal=panel(lobby,"ItemModal",.5,.5,.78,.8,10)
 itemModal.AnchorPoint=Vector2.new(.5,.5) itemModal.Visible=false round(itemModal,.045)
 local itemScale=Instance.new("UIScale",itemModal)
 copy(itemModal,"Title","ITEMS",.1,.03,.8,.085,34,"ffda65")
 local itemCloseSlot=slot(itemModal,"CloseSlot",.916,.024,.061,.076) itemCloseSlot.ZIndex=16
 local itemClose=button(itemCloseSlot,"CloseItems","X",24) itemClose.Visible=false
 local cells,itemOpen,focused={},false,nil
 for i,name in Abilities.Order do
  local cell=frame(itemModal,0,0,.2,.4,"0b2f66") cell.Name=name cell.ZIndex=11 round(cell,.09)
  local edge=Instance.new("UIStroke",cell) edge.Color=hex("3f7fce") edge.Thickness=2
  local tile,turn=abilityTile(cell,name,.06,.06,.88,.5)
  round(tile,.14)
  copy(cell,"Name",string.upper(name),.06,.58,.88,.14,24)
  local text=copy(cell,"Description",Abilities.Info[name].text,.06,.725,.88,.23,16,"c9e4ff")
  text.Font=Enum.Font.GothamMedium text.TextWrapped=true
  cells[i]={cell=cell,tile=tile,turn=turn,edge=edge,name=name}
 end
 local function openItems(i)
  if active or departing then return end
  itemOpen=true focused=i
  for k,c in cells do
   local chosen=k==i
   c.edge.Color=hex(chosen and "ffe135" or "3f7fce") c.edge.Thickness=chosen and 4 or 2
  end
  raise(itemModal,itemScale,.42,itemClose)
  shot("Guide")
 end
 local function closeItems()
  if not itemOpen or closing then return end
  itemOpen=false
  lower(itemModal,itemScale,itemClose)
 end
 bind(itemClose,closeItems)
 for i,b in itemButtons do bind(b,function() openItems(i) end,false,nil,{depth=false}) end
 input.InputBegan:Connect(function(i)
  if itemOpen and (i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.ButtonB) then closeItems() end
 end)
 bind(closeX,closeMapModal)
 input.InputBegan:Connect(function(i)
  if mapOpen and (i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.ButtonB) then
   closeMapModal()
  end
 end)
 -- Sizes are relative to the usable lobby, independent of gameplay HUD sizing.
 local function place(o,x,y,w,h)
  homes[o]=U(x,y) o.Size=U(w,h)
  if sliding[o] then sliding[o]:Cancel() sliding[o]=nil end
  if table.find(pieces,o) and not present then o.Position=offscreen(o)
  else o.Position=homes[o] end
 end
 local function frames(o,key,x,y,w,h)
  viewHome[key]={Position=U(x,y),Size=U(w,h)}
  if garageOpen==(key:sub(1,6)=="garage") then o.Position=U(x,y) o.Size=U(w,h) end
 end
 local function layout()
  local size=gui.AbsoluteSize
  local top=math.max(0,-gui.AbsolutePosition.Y)
  top=math.max(top,math.min(65,size.Y*.18))
  lobby.Position=UDim2.fromOffset(0,top)
  lobby.Size=UDim2.new(1,0,1,-top)
  local height=math.max(1,size.Y-top)
  local aspect=size.X/height
  local narrow=aspect<1.17
  local short=height<440
  veil.Position=UDim2.fromOffset(0,-top)
  veil.Size=UDim2.new(1,0,1,top)
  if narrow then
   place(profile,.04,.018,.445,.1)
   place(garage,.515,.018,.445,.1)
   place(word1,.5,.18,.47,.09)
   place(word2,.5,.253,.53,.1)
   frames(view,"lobby",.08,.305,.84,.27)
   frames(view,"garage",.02,.2,.96,.42)
   place(garageBar,.03,.72,.94,.15)
   place(startSlot,.115,.59,.77,.083)
   place(footer,.06,.695,.88,.055)
   place(mapCard,.04,.775,.445,.205)
   place(items,.515,.775,.445,.205)
  else
   local side=short and .244 or .211
   local right=1-side-.03
   place(profile,.03,.047,side,.17)
   place(items,.03,.262,side,.436)
   place(mapCard,right,.047,side,.42)
   place(garage,right,.512,side,.186)
   place(word1,.5,.075,.26,.125)
   place(word2,.5,.183,.32,.15)
   frames(view,"lobby",.27,.25,.46,.43)
   frames(view,"garage",.17,.05,.66,.66)
   place(garageBar,short and .12 or .19,.74,short and .76 or .62,.215)
   local w=short and .375 or .326
   place(startSlot,.5-w/2,.69,w,.122)
   place(footer,.5-w/2,.86,w,.086)
  end
  local mw=math.min(.93,math.max(short and .737 or .51,1.04/aspect),860/math.max(1,size.X))
  local mh=math.min(short and .94 or .78,610/height,mw*aspect*.92)
  place(modal,.5,.49,mw,mh)
  local aw=math.min(.936,math.max(short and .905 or .7,1.51/aspect),1220/math.max(1,size.X))
  place(mapModal,.5,.49,aw,math.min(.915,aw*aspect*.94,820/height))
  -- Two columns of item cards on tall screens, four across otherwise.
  place(itemModal,.5,.49,aw,narrow and .86 or math.min(.915,aw*aspect*.8,700/height))
  place(itemCloseSlot,narrow and .87 or short and .898 or .916,.02,narrow and .09 or short and .082 or .061,narrow and .055 or .085)
  local columns=narrow and 2 or 4
  local lines=8/columns
  for i,c in cells do
   local cw,ch=.95/columns,.85/lines
   place(c.cell,.025+((i-1)%columns)*cw+cw*.03,.13+math.floor((i-1)/columns)*ch,cw*.94,ch*.94)
  end
  if short and not narrow then
   place(closeSlot,.898,.015,.082,.087)
   place(startSlot,.305,.682,.39,.133)
   place(footer,.305,.86,.39,.10)
  else
   place(closeSlot,.916,.024,.061,.076)
  end
  local sized={play,paint,tag,help,modes,tips,back,closeX,done,itemClose,art}
  for _,b in itemButtons do table.insert(sized,b) end
  for _,b in paintButtons do table.insert(sized,b) end
  for _,b in sized do
   local min=b:FindFirstChildOfClass("UISizeConstraint")
   if min then min.MinSize=Vector2.zero end
   b.UIStroke.Thickness=short and 1.5 or 2.5
  end
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 layout()
 refresh()
 enterLobby() shot("Home",1.5)
 task.defer(layout) -- Play receives its input binding after the lobby is mounted.

 if input.GamepadEnabled and input:GetLastInputType()==Enum.UserInputType.Gamepad1 then nav.SelectedObject=play end
 local motes={}
 local pulse=0
 for i=1,19 do
  local dot=frame(sky,0,0,.003,.005,"cdf4ff") dot.Rotation=45 dot.BackgroundTransparency=.64
  motes[i]=dot
 end
 local driver,rest,extras
 local px,py=0,0
 local time,clock,orbit=0,0,.62
 local function render(dt)
  time+=dt clock-=dt
  if clock<=0 then clock=.18 refresh() end
  local mouse=input:GetMouseLocation()
  local rate=1-math.exp(-7*dt)
  local use=input.MouseEnabled and input:GetLastInputType()==Enum.UserInputType.MouseMovement
  px+=((use and math.clamp(mouse.X/cam.ViewportSize.X-.5,-.5,.5) or 0)-px)*rate
  py+=((use and math.clamp(mouse.Y/cam.ViewportSize.Y-.5,-.5,.5) or 0)-py)*rate
  orbit+=dt*rig.Spin.Value
  -- Breathing: slow, out-of-step drift keeps the shot alive without drawing attention.
  local breathe=nav.ReducedMotionEnabled and 0 or 1
  local a=orbit+px*.29+zoomIn*.5
  local fit=math.max(1,1.077/math.max(.45,view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)))
  local d=(rig.Distance.Value+.22*breathe*math.sin(time*.7))*fit
  lens.FieldOfView=rig.Lens.Value-zoomIn*4
  zoomIn*=math.exp(-3*dt)
  lens.CFrame=CFrame.lookAt(Vector3.new(math.sin(a)*d,rig.Height.Value+.16*breathe*math.sin(time*.95)+py*1.7,-math.cos(a)*d),Vector3.new(-px*.35,rig.Aim.Value,0))*CFrame.Angles(0,0,math.rad(.5)*breathe*math.sin(time*.55))
  local around=time*.3+.6
  artLens.CFrame=CFrame.lookAt(Vector3.new(math.sin(around)*30,17,math.cos(around)*30),Vector3.new(0,1.4,0))
  if itemOpen and focused then cells[focused].turn(time*1.6) end
  if mapOpen then
   for _,tc in ipairs(thumbCams) do
    local ang=tc.base+time*0.42
    tc.cam.CFrame=CFrame.lookAt(Vector3.new(math.sin(ang)*28,17.5,math.cos(ang)*28),Vector3.new(0,1.2,0))
   end
  end
  local playScale=play:FindFirstChild("Feedback")
  if playScale and play:GetAttribute("Resting") and not active and not departing and not nav.ReducedMotionEnabled then
   playScale.Scale=1+.014*(1-math.cos(pulse*3.2)) pulse+=dt
  else pulse=0 end
  for i,dot in motes do dot.Position=U((i*.618+time*.011)%1,(i*.397-time*(.014+i*.0006))%1) end
  if clone then
   local head=clone:FindFirstChild("Driver")
   if head and head~=driver then
    driver=head rest=head.CFrame extras={}
    for _,v in head:GetChildren() do if v:IsA("BasePart") then extras[v]=rest:ToObjectSpace(v.CFrame) end end
   end
   if head then
    head.CFrame=rest*CFrame.new(0,.047*math.sin(time*2.6),0)*CFrame.Angles(.03*math.sin(time*2),.18*math.sin(time*1.28)+px*.19,0)
    for v,offset in extras do v.CFrame=head.CFrame*offset end
   end
  end
 end
 local function close(callback)
  if active or departing then return end
  departing=true nav.SelectedObject=nil
  Audio.play("Start")
  leaveLobby() shot("Launch",.34)
  task.wait(.2)
  local wipe=Instance.new("ScreenGui",p.PlayerGui) wipe.ScreenInsets=Enum.ScreenInsets.None wipe.DisplayOrder=50
  local flash=frame(wipe,0,0,1,1,"77ceff") flash.BackgroundTransparency=1
  local fade=tween(flash,.11,{BackgroundTransparency=0})
  fade.Completed:Once(function()
   lobby.Visible=false bg:Destroy() view:Destroy()
   for _,value in rig do value:Destroy() end
   callback()
   tween(flash,.2,{BackgroundTransparency=1}).Completed:Once(function() wipe:Destroy() end)
  end)
 end
 return render,close
end