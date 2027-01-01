return function(p,gui,label,play,cam)
 local fx=require(script.Parent:WaitForChild("InterfaceFX"))
 local bind,tween=fx.bind,fx.tween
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
 local shadow=frame(lobby,.383,compact and .585 or .667,.234,.042,"142954")
 shadow.BackgroundTransparency=.47 Instance.new("UICorner",shadow).CornerRadius=UDim.new(1,0)
 local view=Instance.new("ViewportFrame",lobby)
 view.Name="Showroom" view.BackgroundTransparency=1 view.Size=U(.52,compact and .39 or .442) view.Position=U(.24,compact and .245 or .285)
 view.Ambient=hex("dadcf7") view.LightColor=hex("fff5eb") view.LightDirection=Vector3.new(-.5,-1,-.7)
 local lens=Instance.new("Camera",view) lens.FieldOfView=33 view.CurrentCamera=lens
 local source,clone,parts
 local function refresh()
  local kart=p:FindFirstChild("Kart_"..p.UserId)
  if not kart or not kart.PrimaryPart then return end
  local n=#kart:GetDescendants()
  if kart==source and n==parts then return end
  source=kart parts=n
  if clone then clone:Destroy() end
  clone=kart:Clone() clone:PivotTo(CFrame.identity) clone.Parent=view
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
 local nick=copy(profile,"DisplayName",p.DisplayName,.075,.08,.85,.32,30)
 local mapSlot=slot(profile,"MapSlot",.055,.485,.89,.416)
 local tag=button(mapSlot,"Map","",22)
 local garage=panel(lobby,"Garage",0,0,.22,.18)
 local paint=button(slot(garage,"PaintSlot",.055,.10,.89,.49),"Customize","CUSTOMIZE",26,true)
 local palette={"Classic","Lagoon","Sunset","Volt"}
 local swatches={"329aff","22edd0","ff684a","c3ff32"}
 local index=1
 local sample=frame(garage,.265,.721,.08,.16,swatches[1])
 round(sample,.5)
 local note=copy(garage,"Finish","Classic",.38,.68,.5,.24,21,"d4f4ff",true)
 local helpSlot=slot(lobby,"HelpSlot",0,0,.18,.08)
 local help=button(helpSlot,"Controls","CONTROLS",25)
 local news=panel(lobby,"News",0,0,.22,.27)
 copy(news,"Title","WHAT’S NEW",.08,.075,.84,.175,24,"ffda65",true)
 local divider=frame(news,.08,.302,.84,.009,"70bcff")
 divider.BackgroundTransparency=.35
 for i,t in {"Fall Arena","Volcano Arena","12 pickups"} do
  local y=.36+(i-1)*.195
  local pip=frame(news,.085,y+.042,.042,.06,({"4ce5ff","ff9561","ffdc60"})[i])
  round(pip,.5)
  copy(news,"Update"..i,t,.175,y,.76,.15,22,"f0f8ff",true)
 end
 local startSlot=slot(lobby,"StartSlot",0,0,.34,.12)
 local playSlot=slot(startSlot,"PlaySlot",0,0,.743,1)
 mount(play,playSlot,56) play.Name="Play" play.Text="▶  PLAY" style(play,true)
 local mapArrow=button(slot(startSlot,"ArrowSlot",.79,0,.21,1),"MapSelectArrow","▲",36,true)
 local footer=slot(lobby,"Footer",0,0,.34,.08)
 local modes=button(slot(footer,"ModeSlot",0,0,.41,1),"Modes","MODES",24)
 local tips=button(slot(footer,"TipsSlot",.46,0,.54,1),"HowToPlay","HOW TO PLAY",24)

 local MapConfig=require(game.ReplicatedStorage:WaitForChild("MapConfig"))
 local arena=workspace:WaitForChild("FallArena")
 local curCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default
 local function syncTag()
  local locked=arena:GetAttribute("MapLocked")
  if locked then curCfg=MapConfig.ById[arena:GetAttribute("MapId") or ""] or curCfg end
  play:SetAttribute("MapChoice",curCfg.id)
  tag.Text=(locked and "JOIN  " or "MAP  ")..curCfg.tag..(locked and "" or "  ›")
  tag.Selectable=not locked
 end
 bind(tag,function()
  if arena:GetAttribute("MapLocked") then return end
  curCfg=MapConfig.Maps[curCfg.index%#MapConfig.Maps+1]
  syncTag()
 end)
 arena:GetAttributeChangedSignal("MapId"):Connect(syncTag)
 arena:GetAttributeChangedSignal("MapLocked"):Connect(syncTag)
 syncTag()

 local zoomIn=0
 bind(paint,function()
  zoomIn=1
  index=index%#palette+1 note.Text=palette[index] sample.BackgroundColor3=hex(swatches[index]) parts=nil
  game.ReplicatedStorage.KartInput:FireServer("Paint",index)
 end,false,.05)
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
  rows[i]={key,value}
 end
 local foot=copy(modal,"Hint","",.053,.744,.894,.068,19,"c9eaff")
 foot.Font=Enum.Font.GothamMedium
 local backSlot=slot(modal,"BackSlot",.334,.851,.332,.108) backSlot.ZIndex=8
 local back=button(backSlot,"Back","BACK",23) back.Visible=false
 local group={play,mapArrow,paint,modes,tips,help,profile,garage,news}
 local opening
 local mapOpen=false
 local function dismiss()
  if not active or mapOpen or closing then return end
  closing=true
  if opening then opening:Cancel() end
  tween(veil,.15,{BackgroundTransparency=1})
  local exit=tween(scale,.15,{Scale=.9})
  exit.Completed:Once(function()
   modal.Visible=false veil.Visible=false back.Visible=false
   for _,b in group do b.Visible=true end
   active=false closing=false
   nav.SelectedObject=prior
  end)
 end
 bind(back,dismiss)
 local function open(heading,entries,hint)
  if active or departing then return end
  active=true prior=nav.SelectedObject
  for _,b in group do b.Visible=false end
  veil.Visible=true veil.BackgroundTransparency=1
  tween(veil,.18,{BackgroundTransparency=.24})
  title.Text=heading foot.Text=hint
  for i,pair in entries do
   rows[i][1].Text=pair[1] rows[i][2].Text=pair[2]
  end
  modal.Visible=true scale.Scale=.9
  opening=tween(scale,.19,{Scale=1},Enum.EasingStyle.Quad)
  back.Visible=true
  if prior or input.GamepadEnabled then nav.SelectedObject=back end
 end
 input.InputBegan:Connect(function(i)
  if active and not mapOpen and (i.KeyCode==Enum.KeyCode.ButtonB or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.Escape) then dismiss() end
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
  },"Use solo practice to learn the arena.")
 end,false,.15)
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
 secTitle(mapModal,"Free For All",0,.03,1)

 -- Separate the map and mode groups.
 local divH=frame(mapModal,.025,.535,.95,.006,"8fd0ff") divH.ZIndex=11 divH.BackgroundTransparency=.45
 local divV=frame(mapModal,.495,.545,.004,.42,"8fd0ff") divV.ZIndex=11 divV.BackgroundTransparency=.45
 secTitle(mapModal,"Teams",.025,.555,.45)
 secTitle(mapModal,"Specials",.52,.555,.45)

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
  -- Hover pop animation
  local cScale=Instance.new("UIScale",card)
  card.MouseEnter:Connect(function() tween(cScale,.12,{Scale=1.023},Enum.EasingStyle.Back) end)
  card.MouseLeave:Connect(function() tween(cScale,.12,{Scale=1.0},Enum.EasingStyle.Quad) end)
  card.Activated:Connect(function()
   tween(cScale,.07,{Scale=.95}).Completed:Once(function() tween(cScale,.12,{Scale=1.0},Enum.EasingStyle.Back) end)
   if onClick then onClick() end
  end)
  return card,cs
 end

 local function refreshCardSelection()
  for id,info in pairs(mapCards) do
   local sel=(curCfg.id==id)
   info.stroke.Color=hex(sel and "ffe135" or "9ed9ff")
   info.stroke.Thickness=sel and 4.5 or 2.5
   info.badge.Visible=sel
  end
 end

 local function closeMapModal()
  if not mapOpen then return end
  mapOpen=false closing=true
  tween(veil,.14,{BackgroundTransparency=1})
  local ex=tween(mmScale,.14,{Scale=.68})
  ex.Completed:Once(function()
   mapModal.Visible=false veil.Visible=false
   for _,b in group do b.Visible=true end
   active=false closing=false nav.SelectedObject=prior
  end)
 end
 local function openMapModal()
  if active or departing or arena:GetAttribute("MapLocked") then return end
  active=true mapOpen=true prior=nav.SelectedObject
  for _,b in group do b.Visible=false end
  refreshCardSelection()
  veil.Visible=true veil.BackgroundTransparency=1
  tween(veil,.18,{BackgroundTransparency=.42})
  mapModal.Visible=true mmScale.Scale=.90
  if prior or input.GamepadEnabled then nav.SelectedObject=closeX end
  tween(mmScale,.22,{Scale=1},Enum.EasingStyle.Back)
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
   curCfg=mCfg
   syncTag()
   refreshCardSelection()
   closeMapModal()
  end)
  local selBadge=frame(card,.288,.065,.38,.158,"ffe135") selBadge.ZIndex=14
  round(selBadge,.38)
  copy(selBadge,"Selection","SELECTED",.05,.11,.9,.78,15,"533008")
  mapCards[mCfg.id]={stroke=cs,badge=selBadge}
 end

 -- Bottom Left: Teams Mode cards
 buildCard(mapModal,.035,.645,.205,.30,"Team Battle","4v4 • Teams",{a="246ce0",b="123e94",c="4db2ff",thumb="TeamBattle"},"8",true,function()
  closeMapModal()
 end)
 buildCard(mapModal,.26,.645,.205,.30,"Crown Chase","Hold the Crown",{a="6c3de0",b="3c1c8f",c="f5b82e",thumb="CrownChase"},"8",false,function()
  closeMapModal()
 end)
 -- Bottom Right: Specials Mode cards
 buildCard(mapModal,.525,.645,.205,.30,"Combat Race","Gates & Items",{a="19a88e",b="0f6b64",c="46e6b8",thumb="CombatRace"},"8",true,function()
  closeMapModal()
 end)
 buildCard(mapModal,.75,.645,.21,.30,"Coming Soon","More maps soon",{a="465269",b="273042",c="6c7a94",thumb="ComingSoon"},"12",false,function()
  closeMapModal()
 end)

 bind(mapArrow,openMapModal)
 bind(closeX,closeMapModal)
 input.InputBegan:Connect(function(i)
  if mapOpen and (i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.Backspace or i.KeyCode==Enum.KeyCode.ButtonB) then
   closeMapModal()
  end
 end)
 -- Sizes are relative to the usable lobby, independent of gameplay HUD sizing.
 local function place(o,x,y,w,h)
  o.Position=U(x,y) o.Size=U(w,h)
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
   place(profile,.04,.018,.425,.137)
   place(helpSlot,.54,.05,.415,.075)
   place(word1,.5,.223,.47,.096)
   place(word2,.5,.301,.53,.107)
   place(view,.08,.345,.84,.267)
   place(shadow,.285,.574,.43,.024)
   place(startSlot,.115,.618,.77,.087)
   place(footer,.115,.735,.77,.061)
   place(garage,.04,.835,.425,.14)
   place(news,.535,.835,.425,.14)
  else
   local side=short and .244 or .211
   place(profile,.03,.047,side,.195)
   place(garage,.03,.36,side,.186)
   place(news,.03,.656,side,.288)
   place(helpSlot,1-side-.03,.047,side,.087)
   place(word1,.5,.075,.26,.125)
   place(word2,.5,.183,.32,.15)
   place(view,.27,.255,.46,.425)
   place(shadow,.397,.635,.206,.038)
   local w=short and .375 or .326
   place(startSlot,.5-w/2,.69,w,.122)
   place(footer,.5-w/2,.86,w,.086)
  end
  local mw=math.min(.93,math.max(short and .737 or .51,1.04/aspect),860/math.max(1,size.X))
  local mh=math.min(short and .94 or .78,610/height,mw*aspect*.92)
  place(modal,.5,.49,mw,mh)
  local aw=math.min(.936,math.max(short and .905 or .7,1.51/aspect),1220/math.max(1,size.X))
  place(mapModal,.5,.49,aw,math.min(.915,aw*aspect*.94,820/height))
  if short and not narrow then
   place(closeSlot,.898,.015,.082,.087)
   place(startSlot,.305,.682,.39,.133)
   place(footer,.305,.86,.39,.10)
  else
   place(closeSlot,.916,.024,.061,.076)
  end
  for _,b in {play,mapArrow,paint,tag,help,modes,tips,back,closeX} do
   local min=b:FindFirstChildOfClass("UISizeConstraint")
   if min then min.MinSize=Vector2.zero end
   b.UIStroke.Thickness=short and 1.5 or 2.5
  end
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 layout()
 task.defer(layout) -- Play receives its input binding after the lobby is mounted.

 if input.GamepadEnabled and input:GetLastInputType()==Enum.UserInputType.Gamepad1 then nav.SelectedObject=play end
 local motes={}
 for i=1,19 do
  local dot=frame(sky,0,0,.003,.005,"cdf4ff") dot.Rotation=45 dot.BackgroundTransparency=.64
  motes[i]=dot
 end
 local driver,rest,extras
 local px,py=0,0
 local time,clock=0,0
 local function render(dt)
  time+=dt clock-=dt
  if clock<=0 then clock=.18 refresh() end
  local mouse=input:GetMouseLocation()
  local rate=1-math.exp(-7*dt)
  local use=input.MouseEnabled and input:GetLastInputType()==Enum.UserInputType.MouseMovement
  px+=((use and math.clamp(mouse.X/cam.ViewportSize.X-.5,-.5,.5) or 0)-px)*rate
  py+=((use and math.clamp(mouse.Y/cam.ViewportSize.Y-.5,-.5,.5) or 0)-py)*rate
  local a=.62+time*.32+px*.29
  local d=math.max(13,14/math.max(.45,view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)))
  lens.FieldOfView=33-zoomIn*3
  zoomIn*=math.exp(-3*dt)
  lens.CFrame=CFrame.lookAt(Vector3.new(math.sin(a)*d,4.7+py*1.7,-math.cos(a)*d),Vector3.new(0,1.5,0))
  if mapOpen then
   for _,tc in ipairs(thumbCams) do
    local ang=tc.base+time*0.42
    tc.cam.CFrame=CFrame.lookAt(Vector3.new(math.sin(ang)*28,17.5,math.cos(ang)*28),Vector3.new(0,1.2,0))
   end
  end
  local playScale=play:FindFirstChild("Feedback")
  if playScale and play.Visible and not active then
   if playScale.Scale>=.97 and playScale.Scale<=1.06 then playScale.Scale=1+.028*math.sin(time*3.2) end
  end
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
  local wipe=Instance.new("ScreenGui",p.PlayerGui) wipe.ScreenInsets=Enum.ScreenInsets.None wipe.DisplayOrder=50
  local flash=frame(wipe,0,0,1,1,"77ceff") flash.BackgroundTransparency=1
  local fade=tween(flash,.11,{BackgroundTransparency=0})
  fade.Completed:Once(function()
   lobby.Visible=false bg:Destroy() view:Destroy()
   callback()
   tween(flash,.2,{BackgroundTransparency=1}).Completed:Once(function() wipe:Destroy() end)
  end)
 end
 return render,close
end