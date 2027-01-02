-- The main menu: cartoon interface over the 3D island built by PaddockStage.
-- Returns {step(dt), close(callback), canStart(), choice, onStart}. The caller sets onStart to begin a match.
--
-- Every block of interface is a group with a fixed design size, one scale and one resting place.
-- layout() picks the scale and the resting places; show() slides the groups of a screen in and the others out.
return function(p,gui,cam)
 local fx=require(script.Parent:WaitForChild("InterfaceFX"))
 local Audio=require(script.Parent:WaitForChild("AudioManager"))
 local stage=require(script.Parent:WaitForChild("PaddockStage"))(p,cam)
 local rs=game.ReplicatedStorage
 local Abilities=require(rs:WaitForChild("Abilities"))
 local Catalog=require(rs:WaitForChild("KartCatalog"))
 local Liveries=require(rs:WaitForChild("Liveries"))
 local MapConfig=require(rs:WaitForChild("MapConfig"))
 local input=game:GetService("UserInputService")
 local nav=game:GetService("GuiService")
 local arena=workspace:WaitForChild("FallArena")
 local bind,tween=fx.bind,fx.tween
 local hex,U,PX=Color3.fromHex,UDim2.fromScale,UDim2.fromOffset
 local Style,Dir=Enum.EasingStyle,Enum.EasingDirection
 local INK,CREAM="1b1f4b","fff6e0"
 local THEME={
  sun={"ffe14d","ff9a1f","c65a08"},blue={"62ccff","2385f5","1452b4"},pink={"ff8fc4","f5408f","b01f63"},
  green={"a5ec5a","39b54a","1f7d35"},purple={"bb96ff","7b4ff0","4c2cab"},white={"ffffff","dbe8ff","93a9d6"},red={"ff8b82","f0353f","a81a2c"},
 }
 local choice={kind="arena",map=MapConfig.Default.id,mode=1,kart=Catalog.Default,paint=1}
 local lobby={choice=choice}

 local root=Instance.new("Frame",gui) root.Name="Paddock" root.Size=U(1,1) root.BackgroundTransparency=1

 ---------------------------------------------------------------- building blocks
 local strokes={} -- text outlines, resized with the screen
 local function frame(parent,x,y,w,h,color,radius)
  local f=Instance.new("Frame",parent) f.BorderSizePixel=0 f.Position=PX(x,y) f.Size=PX(w,h)
  if color then f.BackgroundColor3=hex(color) else f.BackgroundTransparency=1 end
  if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
  return f
 end
 local function fade(f,a,b,angle)
  f.BackgroundColor3=Color3.new(1,1,1)
  local g=f:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",f)
  g.Color=ColorSequence.new(hex(a),hex(b)) g.Rotation=angle or 90 return g
 end
 local function text(parent,str,x,y,w,h,size,color,outline)
  local t=Instance.new("TextLabel",parent) t.BackgroundTransparency=1 t.Position=PX(x,y) t.Size=PX(w,h)
  t.Font=Enum.Font.FredokaOne t.Text=str t.TextSize=size t.TextColor3=hex(color or "ffffff") t.TextScaled=true
  Instance.new("UITextSizeConstraint",t).MaxTextSize=size
  if outline then
   local s=Instance.new("UIStroke",t) s.Color=hex(INK) s.LineJoinMode=Enum.LineJoinMode.Round
   strokes[s]=outline
  end
  return t
 end
 local function raise(object,by) for _,o in object:GetDescendants() do if o:IsA("GuiObject") then o.ZIndex+=by end end end
 -- Ink outline, darker lip underneath, bright face with a gloss. Returns the face.
 local function slab(parent,w,h,colors,radius)
  local ink=frame(parent,0,0,w,h,INK,radius) ink.Name="Ink" ink.ZIndex=parent.ZIndex
  local lip=frame(ink,5,5,w-10,h-10,colors[3],radius-4) lip.ZIndex=ink.ZIndex
  local face=frame(lip,0,0,w-10,h-18,"ffffff",radius-4) face.Name="Face" face.ZIndex=ink.ZIndex fade(face,colors[1],colors[2])
  local gloss=frame(face,9,5,w-28,math.max(6,(h-18)*.26),"ffffff",radius) gloss.BackgroundTransparency=.62 gloss.ZIndex=ink.ZIndex
  return face,lip,ink
 end
 local function button(parent,name,str,x,y,w,h,theme,size,action,options)
  local slot=frame(parent,x,y,w,h) slot.Name=name.."Slot"
  local b=Instance.new("TextButton",slot) b.Name=name b.Text="" b.BackgroundTransparency=1
  b.AnchorPoint=Vector2.new(.5,.5) b.Position=U(.5,.5) b.Size=U(1,1)
  local face,lip=slab(b,w,h,THEME[theme],math.min(24,h*.34))
  local t
  if str then t=text(b,str,14,7,w-28,h-22,size,nil,3.2) t.Name="Caption" t.ZIndex=b.ZIndex+1 end
  local fire=bind(b,action,false,nil,options)
  return {slot=slot,button=b,face=face,lip=lip,caption=t,fire=fire,theme=function(key)
   local c=THEME[key] fade(face,c[1],c[2]) lip.BackgroundColor3=hex(c[3])
  end}
 end
 local function panel(parent,w,h)
  local ink=frame(parent,0,0,w,h,INK,34) ink.Name="Panel"
  local paper=frame(ink,6,6,w-12,h-12,CREAM,29) paper.Name="Paper" fade(paper,"fffdf4","ffeecb")
  return paper,ink
 end

 local groups={}
 -- side: where the group hides when its screen is closed.
 local function group(name,w,h,side)
  local f=frame(root,0,0,w,h) f.Name=name f.Visible=false
  local s=Instance.new("UIScale",f) s.Name="Fit"
  local g={frame=f,scale=s,w=w,h=h,side=side,home=UDim2.new(),on=false,name=name}
  table.insert(groups,g) return g
 end

 ---------------------------------------------------------------- home
 local logo=group("Logo",400,176,"left")
 local letters={}
 for row,word in {"BLOX","KART"} do
  for i=1,4 do
   local t=text(logo.frame,word:sub(i,i),(i-1)*84+(row-1)*34,(row-1)*72,104,108,112,"ffffff",8)
   t.Name=word..i t.Rotation=({-7,4,-3,6})[(i+row)%4+1] t.ZIndex=row+1
   local g=Instance.new("UIGradient",t) g.Rotation=90
   g.Color=row==1 and ColorSequence.new(hex("ffffff"),hex("5fd0ff")) or ColorSequence.new(hex("fff07a"),hex("ff7a1f"))
   table.insert(letters,{label=t,home=t.Position,tilt=t.Rotation,pop=0})
  end
 end

 local chip=group("Driver",290,78,"right")
 do
  local face=slab(chip.frame,290,78,THEME.purple,30)
  local ring=frame(chip.frame,10,7,58,58,INK,29) local shot=Instance.new("ImageLabel",ring)
  shot.Size=UDim2.new(1,-8,1,-8) shot.Position=PX(4,4) shot.BackgroundColor3=hex("ffe9a8") Instance.new("UICorner",shot).CornerRadius=UDim.new(1,0)
  text(chip.frame,p.DisplayName,80,9,194,34,26,nil,2.6).TextXAlignment=Enum.TextXAlignment.Left
  local user=text(chip.frame,"@"..p.Name,80,41,194,20,17,"efe6ff") user.TextXAlignment=Enum.TextXAlignment.Left
  task.spawn(function()
   local ok,image=pcall(function() return game:GetService("Players"):GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
   if ok then shot.Image=image end
  end)
 end

 local show,screen,departing
 local menu=group("Menu",204,258,"left")
 local function kartIcon(parent,id,x,y,w,h)
  local v=Instance.new("ViewportFrame",parent) v.BackgroundTransparency=1 v.Position=PX(x,y) v.Size=PX(w,h)
  v.Ambient=Color3.fromRGB(178,182,205) v.LightColor=Color3.fromRGB(255,250,238) v.LightDirection=Vector3.new(-.5,-1,-.7)
  local m=Catalog.create(id) m:PivotTo(CFrame.new()) m.Parent=v
  for _,o in m:GetDescendants() do if o:IsA("BasePart") and o.Material==Enum.Material.Neon then o.Material=Enum.Material.SmoothPlastic end end
  local lens=Instance.new("Camera",v) lens.FieldOfView=24 v.CurrentCamera=lens
  lens.CFrame=CFrame.lookAt(Vector3.new(-12,8.6,-16.5),Vector3.new(0,1.15,0))
  return v
 end
 local menuButtons={}
 for i,entry in {{"Garage","GARAGE","pink"},{"Items","ITEMS","green"},{"Help","HELP","blue"}} do
  local key=entry[1]:lower()
  local b=button(menu.frame,entry[1],entry[2],0,(i-1)*88,204,80,entry[3],30,function() show(key) end)
  b.caption.Position=PX(84,7) b.caption.Size=PX(108,58) b.caption.TextXAlignment=Enum.TextXAlignment.Left
  local badge=frame(b.button,8,6,72,62) badge.Name="Badge" badge.ZIndex=b.button.ZIndex+2
  if key=="items" then Abilities.icon(badge,"Rocket",badge.ZIndex)
  elseif key=="help" then text(badge,"?",0,0,72,62,58,"ffe14d",4).ZIndex=badge.ZIndex
  else kartIcon(badge,"HotRod",-8,-6,88,74).ZIndex=badge.ZIndex end
  menuButtons[i]=b
 end

 local start=group("Start",340,354,"right")
 local chooseKind
 local buggy=button(start.frame,"Buggy",nil,0,0,340,106,"pink",24,function() chooseKind("buggy") show("maps") end)
 local buggyTitle=text(buggy.button,"BUGGY RACE",18,9,252,46,40,"ffe14d",4) buggyTitle.TextXAlignment=Enum.TextXAlignment.Left
 local buggyNote=text(buggy.button,"",18,58,250,26,20,"ffffff",2.4) buggyNote.TextXAlignment=Enum.TextXAlignment.Left
 local buggyGo=text(buggy.button,"›",278,4,46,76,66,"ffffff",3.5)
 for _,t in {buggyTitle,buggyNote,buggyGo} do t.ZIndex=buggy.button.ZIndex+1 end
 local ticket=button(start.frame,"Ticket",nil,0,112,340,112,"blue",24,function() chooseKind("arena") show("maps") end)
 local ticketTag=text(ticket.button,"MAP",18,9,200,21,18,"ffffff",2) ticketTag.TextXAlignment=Enum.TextXAlignment.Left
 local ticketName=text(ticket.button,"",18,27,250,38,32,nil,3) ticketName.TextXAlignment=Enum.TextXAlignment.Left
 local ticketMode=text(ticket.button,"",18,65,250,24,20,"fff3a0",2) ticketMode.TextXAlignment=Enum.TextXAlignment.Left
 local ticketGo=text(ticket.button,"›",278,6,46,78,66,"ffffff",3.5)
 for _,t in {ticketTag,ticketName,ticketMode,ticketGo} do t.ZIndex=ticket.button.ZIndex+1 end
 local function begin() if lobby.onStart and not departing then lobby.onStart() end end
 local play=button(start.frame,"Play","PLAY!",0,234,340,120,"sun",64,begin)

 local plate=group("Kart",430,76,"down")
 local kartName
 local kartIndex=1
 local pickKart
 do
  local _,_,ink=slab(plate.frame,290,72,THEME.white,30) ink.Position=PX(70,2)
  kartName=text(plate.frame,"",92,10,246,46,30,INK) kartName.Name="KartName" kartName.ZIndex=3
  button(plate.frame,"Previous","‹",0,0,76,76,"sun",54,function() pickKart(kartIndex-1) end,{sound="Select"})
  button(plate.frame,"Next","›",354,0,76,76,"sun",54,function() pickKart(kartIndex+1) end,{sound="Select"})
 end

 ---------------------------------------------------------------- shared: back button and screen titles
 local back=group("Back",148,70,"left")
 button(back.frame,"BackButton","‹ BACK",0,0,148,70,"red",28,function() show("home") end,{sound="Close"})
 local heading=group("Heading",460,96,"up")
 local headingTitle=text(heading.frame,"",0,0,460,60,54,"ffe14d",5)
 local headingNote=text(heading.frame,"",0,60,460,30,24,"ffffff",3)

 ---------------------------------------------------------------- garage
 local tray=group("Garage",840,232,"down")
 local cards={}
 for i,entry in Catalog.List do
  local b=button(tray.frame,"Kart_"..entry.id,nil,0,0,156,132,"white",18,function() pickKart(i) end,{sound="Select"})
  b.id=entry.id -- its picture is made the first time its page is shown
  local t=text(b.button,entry.name,10,94,136,23,19,INK) t.ZIndex=b.button.ZIndex+2
  cards[i]=b
 end
 local perPage=5
 local function turnPage(step)
  local pages=math.ceil(#cards/perPage)
  pickKart(((math.ceil(kartIndex/perPage)-1+step)%pages)*perPage+1)
 end
 local pageBack=button(tray.frame,"PageBack","‹",0,0,76,96,"blue",58,function() turnPage(-1) end,{sound="Open",cooldown=.12})
 local pageNext=button(tray.frame,"PageNext","›",0,0,76,96,"blue",58,function() turnPage(1) end,{sound="Open",cooldown=.12})
 local pageNote=text(tray.frame,"",0,0,120,26,22,"ffffff",3) pageNote.Name="Page"
 local shownPage
 local function showPage()
  local page=math.ceil(kartIndex/perPage)
  pageNote.Text=page.." / "..math.ceil(#cards/perPage)
  for i,c in cards do
   local on=math.ceil(i/perPage)==page
   if on and not c.icon then c.icon=kartIcon(c.button,c.id,10,2,136,96) c.icon.ZIndex=c.button.ZIndex+1 end
   if on and page~=shownPage then
    local home=c.home or c.slot.Position
    c.slot.Position=home+PX(0,26) tween(c.slot,.35,{Position=home},Style.Back)
   end
   c.slot.Visible=on
  end
  shownPage=page
 end
 local paints=frame(tray.frame,0,0,#Liveries.List*72+18,82) paints.Name="Paints"
 slab(paints,#Liveries.List*72+18,82,THEME.purple,30)
 local swatches={}
 local function pickPaint(i,quiet)
  choice.paint=i stage.setLivery(i)
  for k,s in swatches do tween(s.ring,.25,{Size=k==i and PX(64,64) or PX(50,50)},Style.Back) s.ring.BackgroundColor3=hex(k==i and "ffffff" or INK) end
  if not quiet and screen=="garage" then headingNote.Text="Paint: "..Liveries.List[i].name end
 end
 for i,scheme in Liveries.List do
  local slot=frame(paints,13+(i-1)*72,5,64,64)
  local b=Instance.new("TextButton",slot) b.Name="Paint"..i b.Text="" b.BackgroundTransparency=1 b.Size=U(1,1) b.AnchorPoint=Vector2.new(.5,.5) b.Position=U(.5,.5)
  local ring=frame(b,0,0,50,50,INK,32) ring.AnchorPoint=Vector2.new(.5,.5) ring.Position=U(.5,.5) ring.ZIndex=3
  local dot=frame(ring,0,0,0,0,scheme.swatch,32) dot.AnchorPoint=Vector2.new(.5,.5) dot.Position=U(.5,.5) dot.Size=UDim2.new(1,-12,1,-12) dot.ZIndex=4
  if scheme.body then local g=fade(dot,scheme.body,scheme.accent,45) g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex(scheme.body)),ColorSequenceKeypoint.new(.5,hex(scheme.body)),ColorSequenceKeypoint.new(.52,hex(scheme.accent)),ColorSequenceKeypoint.new(1,hex(scheme.accent))})
  else fade(dot,"ffffff","c9d6f0") local t=text(dot,"★",0,0,0,0,26,"ffb21b") t.Size=U(1,1) t.ZIndex=5 end
  swatches[i]={ring=ring}
  bind(b,function() pickPaint(i) end,false,nil,{sound="Select"})
 end
 function pickKart(i,quiet)
  i=(i-1)%#Catalog.List+1
  local entry=Catalog.List[i]
  kartIndex=i choice.kart=entry.id
  stage.setKart(entry.id,quiet)
  kartName.Text=entry.name
  for k,card in cards do card.theme(k==i and "sun" or "white") end
  showPage()
  if screen=="garage" then headingNote.Text=entry.blurb end
 end

 ---------------------------------------------------------------- maps and modes
 local MODES={{"Free-for-all","Most knockouts wins"},{"Team Battle","Red against Blue"},{"Crown Chase","Hold the crown longest"},{"Combat Race","Three laps with items"}}
 local BLURB={FallArena="Bouncy castle, three floors",VolcanoArena="Hot rocks and high bridges",SkyportHangar="Jump pad up to the walkway",CandyReef="Sunken ship and candy coral",CoconutCove="Beach, waterfall cave and a broken bridge",LostTempleRush="Jungle ruins, temple hall and a lava jump"}
 local mapCard=group("MapInfo",640,250,"down")
 local mapName=text(mapCard.frame,"",0,0,640,54,50,"ffffff",5)
 local mapNote=text(mapCard.frame,"",0,54,640,26,23,"fff3a0",3)
 local modeRow=frame(mapCard.frame,0,90,640,62) modeRow.Name="Modes"
 local modeButtons={}
 local mapIndex=1
 local remembered={arena=1,buggy=1}
 local function list() return choice.kind=="buggy" and MapConfig.Tracks or MapConfig.Maps end
 local function sync()
  local locked=arena:GetAttribute("MapLocked")==true
  if locked then choice.map=arena:GetAttribute("MapId") or choice.map end
  local cfg=MapConfig.ById[choice.map] or MapConfig.Default
  if locked then choice.kind=cfg.track and "buggy" or "arena" end
  local racing=choice.kind=="buggy"
  -- The card you picked last is bright and is what PLAY starts; the other one is dimmed.
  buggy.theme(racing and "pink" or "purple") ticket.theme(racing and "purple" or "blue")
  buggyNote.Text=racing and (locked and "RACE RUNNING" or cfg.name) or "3 laps, 8 racers"
  local field=racing and MapConfig.Maps[remembered.arena] or cfg
  ticketTag.Text=locked and not racing and "MATCH RUNNING" or "MAP"
  ticketName.Text=field.name
  ticketMode.Text=locked and not racing and (arena:GetAttribute("Mode") or "") or MODES[choice.mode][1]
  ticketGo.Visible=not locked buggyGo.Visible=not locked
  play.caption.Text=locked and "JOIN!" or racing and "RACE!" or "PLAY!"
  mapName.Text=cfg.name mapNote.Text=BLURB[cfg.id] or ""
  for i,b in modeButtons do b.theme(i==choice.mode and "sun" or "purple") end
 end
 local function pickMap(i,quiet)
  mapIndex=(i-1)%#list()+1 remembered[choice.kind]=mapIndex
  choice.map=list()[mapIndex].id
  stage.setMap(choice.kind=="buggy" and #MapConfig.Maps+mapIndex or mapIndex,quiet) sync()
  if not quiet then
   local s=mapName:FindFirstChild("Pop") or Instance.new("UIScale",mapName) s.Name="Pop" s.Scale=.7
   tween(s,.45,{Scale=1},Style.Back)
  end
 end
 function chooseKind(kind)
  if arena:GetAttribute("MapLocked") then return end
  choice.kind=kind pickMap(remembered[kind],true)
  modeRow.Visible=kind~="buggy"
  if kind=="buggy" then headingNote.Text="3 laps, 8 racers, all items" end
 end
 for i,mode in MODES do
  modeButtons[i]=button(modeRow,"Mode"..i,mode[1],0,0,152,62,"purple",21,function() choice.mode=i sync() mapNote.Text=mode[2] end,{sound="Select"})
 end
 local go=button(mapCard.frame,"Go","LET'S GO!",180,162,280,88,"sun",42,begin)
 local left,right=group("MapLeft",96,110,"left"),group("MapRight",96,110,"right")
 button(left.frame,"PreviousMap","‹",0,0,96,110,"blue",76,function() pickMap(mapIndex-1) end,{sound="Open",cooldown=.12})
 button(right.frame,"NextMap","›",0,0,96,110,"blue",76,function() pickMap(mapIndex+1) end,{sound="Open",cooldown=.12})

 ---------------------------------------------------------------- items
 local itemPanel=group("ItemPanel",1010,478,"down")
 local itemPaper,itemInk=panel(itemPanel.frame,1010,478)
 local cells,spinning={},nil
 local itemPage,itemPages,itemsPer=1,1,8
 for i,name in Abilities.Order do
  local info=Abilities.Info[name]
  local slot=frame(itemPaper,0,0,234,214) slot.Name=name.."Slot"
  local b=Instance.new("TextButton",slot) b.Name=name b.Text="" b.BackgroundTransparency=1 b.AnchorPoint=Vector2.new(.5,.5) b.Position=U(.5,.5) b.Size=U(1,1)
  local ink=frame(b,0,0,234,214,INK,26) local tile=frame(ink,5,5,224,204,"ffffff",22) fade(tile,info.top,info.bottom)
  local glow=frame(tile,0,0,126,126,"ffffff",63) glow.AnchorPoint=Vector2.new(.5,.5) glow.Position=PX(112,66) glow.BackgroundTransparency=.78
  local art=frame(tile,47,2,130,126) art.ZIndex=3 local _,turn=Abilities.icon(art,name,3)
  text(tile,Abilities.label(name):upper(),10,124,204,32,28,nil,3).ZIndex=4
  local note=text(tile,info.text,12,157,200,40,17,"ffffff") note.TextWrapped=true note.ZIndex=4
  local cell={slot=slot,turn=turn,spin=0} cells[i]=cell
  bind(b,function() cell.spin=1 end,false,nil,{sound="Select"})
  cell.pop=Instance.new("UIScale",slot)
 end
 local function showItems(step)
  itemPage=(itemPage-1+step)%itemPages+1
  for i,c in cells do
   local on=math.ceil(i/itemsPer)==itemPage
   if on and not c.slot.Visible then c.spin=1 end
   c.slot.Visible=on
  end
  if screen=="items" then headingNote.Text="Page "..itemPage.." of "..itemPages end
 end
 local itemsBack=button(itemPanel.frame,"ItemsBack","‹",0,0,76,92,"blue",60,function() showItems(-1) end,{sound="Open",cooldown=.12})
 local itemsNext=button(itemPanel.frame,"ItemsNext","›",0,0,76,92,"blue",60,function() showItems(1) end,{sound="Open",cooldown=.12})

 ---------------------------------------------------------------- help
 local helpPanel=group("HelpPanel",1010,478,"down")
 local helpPaper=panel(helpPanel.frame,1010,478)
 local helpRows={}
 local touch=input.TouchEnabled and not input.KeyboardEnabled
 for i,entry in {
  {"DRIVE",touch and "Use the on-screen arrows" or "WASD or arrow keys. Gamepad: stick and RT","blue"},
  {"FIRE",touch and "Tap your item card" or "Space. Gamepad: X","red"},
  {"BOXES","Drive through a ? box to get an item","sun"},
  {"ROUNDS","Two drivers start a 3 minute round, then everyone votes","green"},
  {"BATTLES","Free-for-all or Red against Blue. Most knockouts wins","purple"},
  {"CROWN CHASE","Hold the crown the longest","purple"},
  {"BUGGY RACE","Three laps against 7 rivals. First over the line wins","pink"},
 } do
  local row=frame(helpPaper,0,0,472,94,INK,24) row.Name="Row"..i
  local inner=frame(row,4,4,464,86,"ffffff",21)
  local colors=THEME[entry[3]] local tag=frame(inner,8,10,172,66,"ffffff",18) fade(tag,colors[1],colors[2])
  text(tag,entry[1],8,8,156,50,23,nil,2.6)
  local t=text(inner,entry[2],192,8,260,70,20,INK) t.TextWrapped=true t.TextXAlignment=Enum.TextXAlignment.Left
  helpRows[i]={row=row,pop=Instance.new("UIScale",row)}
 end

 ---------------------------------------------------------------- screens
 local SCREENS={
  home={groups={logo,chip,menu,start,plate},shot="home",focus=play.button},
  garage={groups={back,heading,tray},shot="garage",title="GARAGE",focus=cards[1].button},
  maps={groups={back,heading,left,right,mapCard},shot="maps",title="PICK A MAP",focus=go.button},
  items={groups={back,heading,itemPanel},shot="panel",title="ITEMS",focus=back.frame:FindFirstChild("BackButton",true)},
  help={groups={back,heading,helpPanel},shot="panel",title="HOW TO PLAY",focus=back.frame:FindFirstChild("BackButton",true)},
 }
 local function away(g)
  local d=({left=U(-.6,0),right=U(.6,0),up=U(0,-.5),down=U(0,.8)})[g.side]
  return g.home+d
 end
 local function slide(g,on,delay)
  g.on=on g.turn=(g.turn or 0)+1
  local id=g.turn
  if g.motion then g.motion:Cancel() g.motion=nil end
  if on then
   if not g.frame.Visible then g.frame.Position=away(g) g.frame.Visible=true end
   task.delay(delay,function()
    if g.turn==id then g.motion=tween(g.frame,.55,{Position=g.home},Style.Back) end
   end)
  elseif g.frame.Visible then
   g.motion=tween(g.frame,.24,{Position=away(g)},Style.Back,Dir.In)
   g.motion.Completed:Once(function(state) if state==Enum.PlaybackState.Completed and g.turn==id then g.frame.Visible=false end end)
  end
 end
 local function popIn(list)
  for i,c in list do
   c.pop.Scale=.01
   task.delay(.16+i*.035,function() tween(c.pop,.42,{Scale=1},Style.Back) end)
  end
 end
 function show(name)
  if departing or screen==name then return end
  if name=="maps" and arena:GetAttribute("MapLocked") then fx.deny((choice.kind=="buggy" and buggy or ticket).button) return end
  local first=screen==nil
  screen=name
  local view=SCREENS[name]
  headingTitle.Text=view.title or "" headingNote.Text=""
  if name=="garage" then headingNote.Text=Catalog.List[kartIndex].blurb end
  if name=="items" then showItems(1-itemPage) end
  if name=="maps" and choice.kind=="buggy" then headingTitle.Text="BUGGY RACE" headingNote.Text="3 laps, 8 racers, all items" end
  local staying={}
  for _,g in view.groups do staying[g]=true end
  for _,g in groups do if not staying[g] then slide(g,false) end end
  local n=0
  for _,g in view.groups do if not g.on then slide(g,true,(first and .5 or .1)+n*.06) n+=1 end end
  stage.shot(view.shot,first and 2.2 or 4.6)
  stage.face(name=="garage" and 138 or 150)
  if name=="items" then popIn(cells) elseif name=="help" then popIn(helpRows) end
  if name=="home" then for i,l in letters do l.pop=-.35-i*.07 end end
  if nav.SelectedObject or input:GetLastInputType()==Enum.UserInputType.Gamepad1 then nav.SelectedObject=view.focus end
 end

 ---------------------------------------------------------------- layout
 local function layout()
  local size=gui.AbsoluteSize
  local w,h=math.max(1,size.X),math.max(1,size.Y)
  local top=math.max(36,math.min(58,h*.15)) -- Roblox's own buttons sit in the top corners
  local tall=w<h*1.05
  local u=tall and math.min(w/540,h/960) or math.min(w/1180,h/652)
  u=math.clamp(u,.4,1.9)
  for s,thickness in strokes do s.Thickness=math.max(1,thickness*u) end
  local function rest(g,ax,ay,x,y,dx,dy,scale)
   g.frame.AnchorPoint=Vector2.new(ax,ay) g.scale.Scale=u*(scale or 1)
   g.home=UDim2.new(x,dx,y,dy)
   if g.motion then g.motion:Cancel() g.motion=nil end
   g.frame.Position=g.on and g.home or away(g)
  end
  for i,b in menuButtons do
   b.slot.Position=tall and PX((i-1)*178,0) or PX(0,(i-1)*88)
   b.slot.Size=PX(tall and 168 or 204,80)
   b.button.Ink.Size=PX(tall and 168 or 204,80)
   b.lip.Size=PX(tall and 158 or 194,70) b.face.Size=PX(tall and 158 or 194,62)
   b.button.Badge.Size=PX(tall and 52 or 72,62) b.button.Badge.Position=PX(8,6)
   b.caption.Position=PX(tall and 62 or 84,7) b.caption.Size=PX(tall and 98 or 108,58)
  end
  menu.frame.Size=tall and PX(524,80) or PX(204,256)
  -- Garage: pages of five in one row, or of six in two rows on a tall screen.
  perPage=tall and 6 or 5
  local per=tall and 3 or 5
  local trayW,cardTop=tall and 510 or 1010,tall and 104 or 30
  local trayH=cardTop+(tall and 280 or 140)+84
  tray.frame.Size=PX(trayW,trayH)
  for i,c in cards do
   local page=math.floor((i-1)/perPage) local spot=i-1-page*perPage
   local row=math.floor(spot/per)
   local inRow=math.min(per,math.min(perPage,#cards-page*perPage)-row*per)
   c.home=PX(trayW/2-(inRow*166-10)/2+(spot%per)*166,cardTop+row*140) c.slot.Position=c.home
  end
  pageBack.slot.Position=tall and PX(100,0) or PX(0,cardTop+18)
  pageNext.slot.Position=tall and PX(trayW-176,0) or PX(trayW-76,cardTop+18)
  pageNote.Position=PX(trayW/2-60,tall and 34 or 0)
  shownPage=nil showPage()
  paints.Position=PX(trayW/2-paints.Size.X.Offset/2,trayH-82)
  -- Map card
  local mw=tall and 520 or 640
  mapCard.frame.Size=PX(mw,tall and 322 or 250)
  mapName.Size=PX(mw,54) mapNote.Size=PX(mw,26) modeRow.Size=PX(mw,tall and 132 or 62)
  for i,b in modeButtons do b.slot.Position=tall and PX(mw/2-157+((i-1)%2)*162,math.floor((i-1)/2)*70) or PX((i-1)*162.5,0) end
  go.slot.Position=PX(mw/2-140,tall and 234 or 162)
  -- Panels
  local pw,ph=tall and 518 or 1010,tall and 832 or 478
  for _,g in {itemPanel,helpPanel} do
   g.frame.Size=PX(pw,ph) local ink=g.frame.Panel ink.Size=PX(pw,ph) ink.Paper.Size=PX(pw-12,ph-12)
  end
  itemsPer=tall and 6 or 8 itemPages=math.ceil(#cells/itemsPer) itemPage=math.min(itemPage,itemPages)
  itemsBack.slot.Position=tall and PX(150,706) or PX(-82,193)
  itemsNext.slot.Position=tall and PX(292,706) or PX(1016,193)
  showItems(0)
  for index,c in cells do local per2=tall and 2 or 4 local i=(index-1)%itemsPer+1
   c.slot.Position=PX((tall and 10 or 11)+((i-1)%per2)*(tall and 250 or 246),(tall and 8 or 13)+math.floor((i-1)/per2)*226)
   c.slot.Size=PX(234,214) c.fit=tall and .93 or 1
  end
  for i,c in helpRows do c.row.Position=tall and PX(17,10+(i-1)*101) or PX(18+math.floor((i-1)/4)*490,22+((i-1)%4)*108) end

  if tall then
   rest(logo,.5,0,.5,0,0,top+4)
   rest(chip,1,0,1,0,-10,8,.72)
   rest(menu,.5,1,.5,1,0,-14)
   rest(start,.5,1,.5,1,0,-14-94*u)
   rest(plate,.5,1,.5,1,0,-14-462*u)
   rest(back,0,0,0,0,10,top+2,.8)
   rest(heading,.5,0,.5,0,56*u,top+2,.72)
   rest(tray,.5,1,.5,1,0,-18)
   rest(mapCard,.5,1,.5,1,0,-18)
   rest(left,0,.5,0,.42,8,0,.8) rest(right,1,.5,1,.42,-8,0,.8)
   rest(itemPanel,.5,0,.5,0,0,top+88*u) rest(helpPanel,.5,0,.5,0,0,top+88*u)
  else
   rest(logo,0,0,0,0,22*u,top+2)
   rest(chip,1,0,1,0,-20*u,12*u+4)
   rest(menu,0,1,0,1,24*u,-22*u)
   rest(start,1,1,1,1,-24*u,-22*u)
   rest(plate,.5,1,.5,1,-50*u,-24*u)
   rest(back,0,0,0,0,24*u,top,.85)
   rest(heading,.5,0,.5,0,0,14*u)
   rest(tray,.5,1,.5,1,0,-20*u)
   rest(mapCard,.5,1,.5,1,0,-20*u)
   rest(left,0,.5,.08,.46,0,0) rest(right,1,.5,.92,.46,0,0)
   rest(itemPanel,.5,1,.5,1,0,-18*u) rest(helpPanel,.5,1,.5,1,0,-18*u)
  end
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 layout()

 ---------------------------------------------------------------- keyboard, gamepad, drag to turn
 local dragging
 local connections={}
 local K=Enum.KeyCode
 table.insert(connections,input.InputBegan:Connect(function(i,used)
  if departing then return end
  local key=i.KeyCode
  if screen~="home" and (key==K.Backspace or key==K.ButtonB) then Audio.play("Close") show("home") return end
  if used then return end
  local step=(key==K.Right or key==K.D or key==K.ButtonR1) and 1 or (key==K.Left or key==K.A or key==K.ButtonL1) and -1
  if step then
   if screen=="maps" then Audio.play("Open") pickMap(mapIndex+step)
   elseif screen=="home" or screen=="garage" then Audio.play("Select") pickKart(kartIndex+step) end
  end
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   dragging={x=i.Position.X,moved=0}
  end
 end))
 table.insert(connections,input.InputChanged:Connect(function(i)
  if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
   local dx=i.Position.X-dragging.x dragging.x=i.Position.X dragging.moved+=math.abs(dx)
   if screen~="maps" then stage.turnBy(dx*.011) end
  end
 end))
 table.insert(connections,input.InputEnded:Connect(function(i)
  if dragging and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
   -- A tap on the kart makes it hop.
   if dragging.moved<8 and (screen=="home" or screen=="garage") then stage.poke() end
   dragging=nil
  end
 end))

 stage.onLand=function(force) Audio.play("Land",1.6*force) end
 pickKart(1) pickPaint(1,true) pickMap(1,true)
 for _,name in {"MapId","MapLocked","Mode"} do table.insert(connections,arena:GetAttributeChangedSignal(name):Connect(function()
  sync()
  if screen=="maps" and arena:GetAttribute("MapLocked") then show("home") end
 end)) end
 show("home")

 ---------------------------------------------------------------- every frame
 local time,pulse=0,0
 function lobby.step(dt)
  time+=dt
  local calm=nav.ReducedMotionEnabled
  local pointer=Vector2.zero
  if input.MouseEnabled and input:GetLastInputType()~=Enum.UserInputType.Touch then
   local m=input:GetMouseLocation()
   pointer=Vector2.new(math.clamp(m.X/cam.ViewportSize.X-.5,-.5,.5),math.clamp(m.Y/cam.ViewportSize.Y-.5,-.5,.5))
  end
  stage.step(dt,pointer)
  if screen=="home" then
   for i,l in letters do
    l.pop=math.min(1,l.pop+dt*1.9)
    local t=math.clamp(l.pop,0,1)
    local drop=(1-game.TweenService:GetValue(t,Style.Bounce,Dir.Out))*-210
    l.label.Position=l.home+PX(0,drop+(calm and 0 or 4*math.sin(time*2.4-i*.55)))
    l.label.Rotation=l.tilt+(calm and 0 or 2*math.sin(time*1.7+i))
   end
  end
  for _,b in {play,go} do
   local s=b.button:FindFirstChild("Feedback")
   if s and b.button:GetAttribute("Resting") and not calm and not departing then s.Scale=1+.022*(1-math.cos(time*3.4)) end
  end
  if screen=="items" then
   for i,c in cells do
    c.spin*=math.exp(-3.2*dt)
    c.turn(c.spin*math.pi*2+(calm and 0 or .3*math.sin(time*1.5+i)))
    local s=c.fit if c.pop.Scale>=.999 or c.settled then c.settled=true c.pop.Scale=s end
   end
  end
 end
 lobby.show=show
 function lobby.canStart() return not departing and (screen=="home" or screen=="maps") end
 function lobby.deny() fx.deny((screen=="maps" and go or play).button) end
 -- Zoom away, cover the screen with sliding colour bars, swap to the match behind them, then reveal it.
 function lobby.close(callback)
  if departing then return end
  departing=true nav.SelectedObject=nil dragging=nil
  Audio.play("Start")
  for _,c in connections do c:Disconnect() end
  for _,g in groups do slide(g,false) end
  stage.launch(screen=="maps")
  local wipe=Instance.new("ScreenGui",p.PlayerGui) wipe.Name="MenuWipe" wipe.ScreenInsets=Enum.ScreenInsets.None wipe.DisplayOrder=50
  local bars={}
  for i,color in {"ffcf3f","ff5f9e","3da9ff"} do
   local b=Instance.new("Frame",wipe) b.BorderSizePixel=0 b.BackgroundColor3=hex(color) b.AnchorPoint=Vector2.new(.5,.5)
   b.Size=U(1.7,2.6) b.Rotation=14 b.Position=U(-1.1,.5) b.ZIndex=i bars[i]=b
  end
  task.wait(.42)
  local last
  for i,b in bars do last=tween(b,.34,{Position=U(.5,.5)},Style.Quad,Dir.InOut) if i<3 then task.wait(.07) end end
  last.Completed:Wait()
  callback()
  stage.destroy() root.Visible=false
  -- Hold the cover until the match has put the kart on the track.
  local limit=os.clock()+4
  repeat task.wait() until os.clock()>limit or arena:GetAttribute("Ready") and arena:FindFirstChild("Kart_"..p.UserId)
  task.wait(.12)
  for i=3,1,-1 do last=tween(bars[i],.4,{Position=U(2.1,.5)},Style.Quad,Dir.InOut) if i>1 then task.wait(.07) end end
  last.Completed:Wait()
  wipe:Destroy() root:Destroy()
 end
 return lobby
end
