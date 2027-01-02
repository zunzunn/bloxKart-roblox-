-- Everything on screen that only Buggy Race needs: place, lap, track map, countdown, wrong-way warning and results.
local Http=game:GetService("HttpService")
local hex=Color3.fromHex
local PX,U=UDim2.fromOffset,UDim2.fromScale
local Tracks=require(game.ReplicatedStorage:WaitForChild("Tracks"))
local Audio=require(script.Parent:WaitForChild("AudioManager"))
local INK="1b1f4b"
local MAP=150
local SUFFIX={"st","nd","rd"}
local function nth(n) return SUFFIX[n] or "th" end
local function clockText(t) return string.format("%d:%05.2f",math.floor(t/60),t%60) end
return function(gui,p,arena,fx)
 local root=Instance.new("Frame",gui) root.Name="RaceHUD" root.BackgroundTransparency=1 root.Size=U(1,1) root.Visible=false
 local function text(parent,name,str,size,color,edge)
  local t=Instance.new("TextLabel",parent) t.Name=name t.BackgroundTransparency=1 t.Font=Enum.Font.FredokaOne t.Text=str t.TextSize=size
  t.TextColor3=hex(color or "ffffff")
  local s=Instance.new("UIStroke",t) s.Color=hex(INK) s.Thickness=edge or 3 s.LineJoinMode=Enum.LineJoinMode.Round return t
 end
 local function corner(o,r) Instance.new("UICorner",o).CornerRadius=UDim.new(0,r) end
 local function holder(name,w,h,ax,ay,x,y)
  local f=Instance.new("Frame",root) f.Name=name f.BackgroundTransparency=1 f.Size=PX(w,h) f.AnchorPoint=Vector2.new(ax,ay) f.Position=UDim2.new(ax,x,ay,y)
  return f,Instance.new("UIScale",f)
 end
 -- Place and lap, bottom left.
 local corner1,scale1=holder("Place",230,140,0,1,18,-58)
 local big=text(corner1,"Number","1",104,"ffe14d",6) big.Size=PX(90,104) big.TextXAlignment=Enum.TextXAlignment.Right
 local small=text(corner1,"Suffix","st",44,"ffe14d",4) small.Position=PX(98,14) small.Size=PX(70,44) small.TextXAlignment=Enum.TextXAlignment.Left
 local lap=text(corner1,"Lap","LAP 1/3",30,"ffffff",3.5) lap.Position=PX(14,104) lap.Size=PX(200,32) lap.TextXAlignment=Enum.TextXAlignment.Left
 -- Track map, left side.
 local mapFrame,scale2=holder("TrackMap",MAP,MAP,0,.5,20,-20)
 local road=Instance.new("Folder",mapFrame) road.Name="Road"
 local dots,drawn={},nil
 local function spot(x,z) return U(.5+x/860,.5+z/860) end
 local function draw(t)
  if drawn==t then return end
  drawn=t road:ClearAllChildren()
  local function stroke(a,b,width,color,z)
   local d=b-a
   local f=Instance.new("Frame",road) f.BorderSizePixel=0 f.BackgroundColor3=hex(color) f.ZIndex=z f.AnchorPoint=Vector2.new(.5,.5)
   f.Position=spot((a.X+b.X)/2,(a.Z+b.Z)/2) f.Size=PX(d.Magnitude/860*MAP+width*.8,width) f.Rotation=math.deg(math.atan2(d.Z,d.X)) corner(f,width)
  end
  local flat=Vector3.new(1,0,1)
  for _,c in t.cuts do stroke(Vector3.new(-c.a[1],0,c.a[2]),Vector3.new(-c.b[1],0,c.b[2]),4,"ffcf3f",2) end
  local n=90
  for i=1,n do
   local a,b=Tracks.at(t,(i-1)/n*t.length)*flat,Tracks.at(t,i/n*t.length)*flat
   stroke(a,b,13,INK,1) stroke(a,b,9,"ffffff",3)
  end
  local a=Tracks.at(t,0)*flat stroke(a-Vector3.new(0,0,30),a+Vector3.new(0,0,30),4,"ff4d5e",4)
 end
 -- Middle of the screen.
 local call=text(root,"Call","",130,"ffe14d",8) call.AnchorPoint=Vector2.new(.5,.5) call.Position=U(.5,.34) call.Size=U(.9,.25) call.Visible=false
 local callScale=Instance.new("UIScale",call)
 local function shout(str,color,size)
  call.Text=str call.TextColor3=hex(color) call.Visible=true call.TextTransparency=0 call.UIStroke.Transparency=0
  callScale.Scale=(size or 1)*1.7 fx.tween(callScale,.3,{Scale=size or 1},Enum.EasingStyle.Back)
  local id=(call:GetAttribute("Id") or 0)+1 call:SetAttribute("Id",id)
  task.delay(.95,function() if call:GetAttribute("Id")==id then fx.tween(call,.25,{TextTransparency=1}) fx.tween(call.UIStroke,.25,{Transparency=1}) end end)
 end
 local wrong=text(root,"WrongWay","WRONG WAY!",54,"ff5a4d",5) wrong.AnchorPoint=Vector2.new(.5,.5) wrong.Position=U(.5,.27) wrong.Size=PX(500,60) wrong.Visible=false
 -- Results
 local sheet,scale3=holder("Results",560,478,.5,.5,0,6) sheet.Visible=false
 sheet.BackgroundTransparency=0 sheet.BackgroundColor3=hex(INK) corner(sheet,34)
 local paper=Instance.new("Frame",sheet) paper.Position=PX(6,6) paper.Size=UDim2.new(1,-12,1,-12) paper.BackgroundColor3=hex("fff6e0") paper.BorderSizePixel=0 corner(paper,29)
 local title=text(sheet,"Title","",50,"ffe14d",5) title.Position=PX(0,14) title.Size=PX(560,56)
 local nextUp=text(sheet,"Next","",21,"ffffff",3) nextUp.Position=PX(0,442) nextUp.Size=PX(560,26)
 local rows={}
 for i=1,8 do
  local f=Instance.new("Frame",sheet) f.Position=PX(20,76+(i-1)*45) f.Size=PX(520,40) f.BorderSizePixel=0 corner(f,14)
  local function cell(name,x,w,align) local t=text(f,name,"",24,"ffffff",2.5) t.Position=PX(x,0) t.Size=PX(w,40) t.TextXAlignment=align return t end
  rows[i]={f,cell("Place",14,60,Enum.TextXAlignment.Left),cell("Driver",80,280,Enum.TextXAlignment.Left),cell("Time",360,146,Enum.TextXAlignment.Right)}
 end
 -- Watching the others after you finish, bottom middle.
 local bar,scale4=holder("Watch",440,124,.5,1,0,-16) bar.Visible=false
 local plate=Instance.new("Frame",bar) plate.Name="Plate" plate.Position=PX(70,0) plate.Size=PX(300,66) plate.BackgroundColor3=hex("2385f5") plate.BorderSizePixel=0 corner(plate,20)
 local plateEdge=Instance.new("UIStroke",plate) plateEdge.Color=hex(INK) plateEdge.Thickness=4
 local who=text(plate,"Driver","",29,"ffffff",3) who.Position=PX(8,5) who.Size=PX(284,32) who.TextTruncate=Enum.TextTruncate.AtEnd
 local where=text(plate,"Where","",19,"ffe14d",2.5) where.Position=PX(8,37) where.Size=PX(284,22)
 local function button(name,str,x,y,w,h,color,size)
  local b=Instance.new("TextButton",bar) b.Name=name b.AnchorPoint=Vector2.new(.5,.5) b.Position=PX(x,y) b.Size=PX(w,h)
  b.BackgroundColor3=hex(color) b.BorderSizePixel=0 b.Font=Enum.Font.FredokaOne b.Text=str b.TextSize=size b.TextColor3=hex("ffffff") corner(b,16)
  local s=Instance.new("UIStroke",b) s.Color=hex(INK) s.Thickness=4 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  return b
 end
 local before=button("Previous","<",32,33,58,58,"ff9a1f",34)
 local after=button("Next",">",408,33,58,58,"ff9a1f",34)
 local skip=button("Skip","SEE RESULTS",220,99,190,48,"35b44a",22)
 local function layout()
  local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
  local s=math.clamp(math.min(w/1080,h/620),.55,1.45)
  scale1.Scale=s scale2.Scale=s*(w<650 and .8 or 1) scale3.Scale=math.min(s*1.05,(w-16)/560,(h-16)/478)
  call.TextSize=math.clamp(130*s,60,170) wrong.TextSize=54*s
  -- Touch steering sits in the bottom left corner, so the place moves above it.
  local touch=game:GetService("UserInputService").TouchEnabled
  scale4.Scale=math.min(s,(w-16)/440) bar.Position=UDim2.new(.5,0,1,w<650 and -210*s or -16)
  corner1.Position=UDim2.new(0,18,1,touch and -h*.32 or -58*s)
  mapFrame.AnchorPoint=Vector2.new(touch and 1 or 0,touch and 0 or .5)
  mapFrame.Position=touch and UDim2.new(1,-16,0,64) or UDim2.new(0,20,.5,-20*s)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout) layout()
 local order,mine={},1
 local shownPlace,shownLap,counted,wasState
 local hud={}
 -- Rows of {UserId, name, lap, finish time}, best first.
 function hud.order() return order end
 local function read()
  local ok,list=pcall(Http.JSONDecode,Http,arena:GetAttribute("Order") or "")
  order=ok and type(list)=="table" and list or {}
  for i,row in order do if row[1]==p.UserId then mine=i end end
  for i,r in rows do
   local row=order[i] r[1].Visible=row~=nil
   if row then
    local me=row[1]==p.UserId
    r[1].BackgroundColor3=hex(me and "ff9a1f" or i%2==0 and "3da9ff" or "2385f5")
    r[2].Text=i..nth(i) r[3].Text=row[2] r[4].Text=row[4]>0 and clockText(row[4]) or "Lap "..row[3]
   end
  end
 end
 arena:GetAttributeChangedSignal("Order"):Connect(read) read()
 -- Spectating: starts shortly after you finish and lasts until the results. Follows whoever is still racing.
 local target,moveOn,finishedAt,skipped
 local function rowOf(id) for i,row in order do if row[1]==id then return row,i end end end
 local function leader() for _,row in order do if row[4]==0 and row[1]~=p.UserId then return row[1] end end end
 function hud.watched() return target end
 local function cycle(by)
  if not target or #order<2 then return end
  local _,i=rowOf(target) i=i or 1
  repeat i=(i-1+by)%#order+1 until order[i][1]~=p.UserId
  target=order[i][1] moveOn=nil
 end
 local function leave()
  if not target or skipped then return end
  skipped=true game.ReplicatedStorage.KartInput:FireServer("Skip")
 end
 fx.bind(before,function() cycle(-1) end) fx.bind(after,function() cycle(1) end) fx.bind(skip,leave)
 game:GetService("UserInputService").InputBegan:Connect(function(i,g)
  if g or not target then return end
  local k=i.KeyCode
  if k==Enum.KeyCode.Left or k==Enum.KeyCode.A or k==Enum.KeyCode.ButtonL1 then cycle(-1)
  elseif k==Enum.KeyCode.Right or k==Enum.KeyCode.D or k==Enum.KeyCode.ButtonR1 then cycle(1)
  elseif k==Enum.KeyCode.Return or k==Enum.KeyCode.ButtonB then leave() end
 end)
 local function spectate(on)
  if not on then target=nil finishedAt=nil skipped=nil moveOn=nil
  else
   finishedAt=finishedAt or os.clock()
   if os.clock()-finishedAt>2 then
    local row=target and rowOf(target)
    if not row then target=leader() moveOn=nil
    elseif row[4]>0 and leader() then
     -- This one is home: enjoy it for a moment, then follow the next kart still racing.
     moveOn=moveOn or os.clock()+2
     if os.clock()>moveOn then target=leader() moveOn=nil end
    else moveOn=nil end
   end
  end
  fx.present(bar,target~=nil,scale4,function() return math.min(math.clamp(math.min(gui.AbsoluteSize.X/1080,gui.AbsoluteSize.Y/620),.55,1.45),(gui.AbsoluteSize.X-16)/440) end)
  if not target then return end
  local row,i=rowOf(target)
  if row then who.Text=row[2] where.Text=i..nth(i).."  •  "..(row[4]>0 and "Finished "..clockText(row[4]) or "Lap "..row[3].."/"..Tracks.Laps) end
  skip.Text=skipped and "WAITING..." or "SEE RESULTS"
 end
 function hud.time()
  local state=arena:GetAttribute("Race")
  if state=="Countdown" then return 0 end
  for _,row in order do if row[1]==p.UserId and row[4]>0 then return row[4] end end
  return math.max(0,workspace:GetServerTimeNow()-(arena:GetAttribute("GoAt") or 0))
 end
 function hud.step(dt,playing)
  local state=arena:GetAttribute("Race") or ""
  local on=playing and state~=""
  root.Visible=on
  if not on then wasState=state spectate(false) return false end
  local t=Tracks[arena:GetAttribute("MapId") or ""]
  if t then draw(t) end
  local now=workspace:GetServerTimeNow()
  if state=="Countdown" then
   local left=math.ceil((arena:GetAttribute("GoAt") or 0)-now)
   if left~=counted then
    counted=left
    if left>=1 and left<=3 then shout(tostring(left),({"ff5a4d","ffb52e","ffe14d"})[left]) Audio.play("Select",1,.8) end
   end
   shownLap=1
  elseif wasState=="Countdown" and state=="Racing" then shout("GO!","7dff5b") Audio.play("Start") Audio.play("Reward",.6) end
  wasState=state
  local done=(p:GetAttribute("Finish") or 0)
  if mine~=shownPlace then
   shownPlace=mine big.Text=tostring(mine) small.Text=nth(mine)
   local c=hex(({"ffe14d","dfe8ff","ffa45c"})[mine] or "ffffff") big.TextColor3=c small.TextColor3=c
  end
  local n=p:GetAttribute("Lap") or 1
  lap.Text=done>0 and "FINISHED" or "LAP "..n.."/"..Tracks.Laps
  spectate(done>0 and state=="Racing")
  if n~=shownLap and state=="Racing" and done==0 then
   if n>(shownLap or 1) then shout(n==Tracks.Laps and "FINAL LAP!" or "LAP "..n,n==Tracks.Laps and "ff9a3d" or "ffffff",.62) Audio.play("Reward",.7) end
   shownLap=n
  end
  if done>0 and hud.cheered~=arena:GetAttribute("GoAt") then
   hud.cheered=arena:GetAttribute("GoAt") shout(done..nth(done).."!",done==1 and "ffe14d" or "ffffff") Audio.play("Reward")
  end
  wrong.Visible=p:GetAttribute("WrongWay")==true and done==0 and state=="Racing" and now%.7<.5
  corner1.Visible=state~="Results" mapFrame.Visible=state~="Results"
  -- Dots on the map, yours on top.
  local seen={}
  for _,kart in arena:GetChildren() do
   local id=kart.Name:match("^Kart_(%-?%d+)$")
   if id and kart:GetAttribute("DrivePose") then
    local d=dots[id]
    if not d then
     d=Instance.new("Frame",mapFrame) d.AnchorPoint=Vector2.new(.5,.5) d.BorderSizePixel=0 corner(d,20)
     local me=tonumber(id)==p.UserId d.Size=me and PX(17,17) or PX(11,11) d.ZIndex=me and 8 or 6
     d.BackgroundColor3=me and hex("ffb21b") or Color3.fromHSV(tonumber(id)*.137%1,.75,1)
     local s=Instance.new("UIStroke",d) s.Color=hex(INK) s.Thickness=2 dots[id]=d
    end
    local at=kart:GetAttribute("DrivePose").Position d.Size=tonumber(id)==p.UserId and PX(17,17) or tonumber(id)==target and PX(19,19) or PX(11,11) d.Position=spot(at.X,at.Z) seen[id]=true
   end
  end
  for id,d in dots do if not seen[id] then d:Destroy() dots[id]=nil end end
  local results=state=="Results"
  if results then
   title.Text=mine==1 and "YOU WIN!" or "YOU CAME "..mine..nth(mine):upper()
   nextUp.Text="Next track in "..math.max(0,math.ceil((arena:GetAttribute("NextAt") or 0)-now))
  end
  fx.present(sheet,results)
  return true
 end
 return hud
end
