-- Camera shake, hit markers, screen flashes and the kill feed.
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local hex=Color3.fromHex
local FEED_ROWS,FEED_LIFE=5,5
local Abilities=require(game:GetService("ReplicatedStorage"):WaitForChild("Abilities"))
return function(gui,p,arena,fx)
 local cam=workspace.CurrentCamera
 local layer=Instance.new("ScreenGui") layer.Name="ImpactFX" layer.ResetOnSpawn=false layer.IgnoreGuiInset=true
 layer.DisplayOrder=5 layer.Parent=p.PlayerGui
 local flash=Instance.new("Frame",layer) flash.Name="Flash" flash.BorderSizePixel=0
 flash.Size=UDim2.fromScale(1,1) flash.BackgroundTransparency=1

 -- A damped spring pushes the camera away from the blast, then settles.
 local offset,velocity=Vector3.zero,Vector3.zero
 local trauma,clock,punch=0,0,0
 local function shake(position,power)
  if GuiService.ReducedMotionEnabled then power*=.15 end
  local away=cam.CFrame.Position-position
  local direction=away.Magnitude>.1 and cam.CFrame:VectorToObjectSpace(away.Unit) or Vector3.yAxis
  velocity+=direction*power*26
  trauma=math.min(1,trauma+power*.55)
 end
 local function blast(position,strength)
  local distance=(cam.CFrame.Position-position).Magnitude
  if distance<95 then shake(position,(1-distance/95)*strength) end
 end
 local flashing
 local function flashScreen(color,transparency,seconds)
  if flashing then flashing:Cancel() end
  flash.BackgroundColor3=hex(color) flash.BackgroundTransparency=transparency
  flashing=fx.tween(flash,seconds,{BackgroundTransparency=1})
 end

 local function marker(position,big)
  local at=UDim2.fromScale(.5,.45)
  if position then
   local point,visible=cam:WorldToViewportPoint(position)
   if visible then at=UDim2.fromOffset(point.X,point.Y) end
  end
  local root=Instance.new("Frame",layer) root.Name="HitMarker" root.BackgroundTransparency=1
  root.AnchorPoint=Vector2.new(.5,.5) root.Position=at root.Size=UDim2.fromOffset(64,64)
  local scale=Instance.new("UIScale",root) scale.Scale=big and 1.9 or 1.4
  for i=0,3 do
   local angle=math.rad(45+i*90)
   local bar=Instance.new("Frame",root) bar.BorderSizePixel=0 bar.AnchorPoint=Vector2.new(.5,.5)
   bar.Size=UDim2.fromOffset(20,5) bar.Rotation=45+i*90
   bar.Position=UDim2.new(.5,math.cos(angle)*21,.5,math.sin(angle)*21)
   bar.BackgroundColor3=hex(big and "ff4d4d" or "ffffff")
   Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
   local edge=Instance.new("UIStroke",bar) edge.Color=hex("101c40") edge.Thickness=1.5
   task.delay(.16,function()
    fx.tween(bar,.18,{BackgroundTransparency=1}) fx.tween(edge,.18,{Transparency=1})
   end)
  end
  fx.tween(scale,.14,{Scale=1},Enum.EasingStyle.Back)
  task.delay(.4,function() root:Destroy() end)
 end

 local function escape(text)
  return (text:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub('"',"&quot;"):gsub("'","&apos;"))
 end
 local banner=Instance.new("TextLabel",layer) banner.Name="KnockoutBanner" banner.BackgroundTransparency=1
 banner.AnchorPoint=Vector2.new(.5,.5) banner.Position=UDim2.fromScale(.5,.42) banner.Size=UDim2.fromScale(.6,.07)
 banner.Font=Enum.Font.FredokaOne banner.TextScaled=true banner.RichText=true banner.Visible=false
 banner.TextColor3=Color3.new(1,1,1)
 Instance.new("UITextSizeConstraint",banner).MaxTextSize=34
 local bannerEdge=Instance.new("UIStroke",banner) bannerEdge.Color=hex("101c40") bannerEdge.Thickness=3
 local bannerCount=0
 local function announce(text)
  bannerCount+=1
  local id=bannerCount
  banner.Text=text fx.present(banner,true)
  task.delay(1.5,function() if bannerCount==id then fx.present(banner,false) end end)
 end

 local feed=Instance.new("Frame",layer) feed.Name="KillFeed" feed.BackgroundTransparency=1
 feed.AnchorPoint=Vector2.new(1,0) feed.Size=UDim2.fromOffset(320,170)
 local function placeFeed()
  feed.Position=UDim2.new(1,-12,0,layer.AbsoluteSize.X<650 and 112 or 62)
 end
 layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeFeed) placeFeed()
 local rows={}
 local function stack()
  for i,row in rows do fx.tween(row,.2,{Position=UDim2.new(1,0,0,(i-1)*31)},Enum.EasingStyle.Exponential) end
 end
 local function retire(row)
  local i=table.find(rows,row)
  if not i then return end
  table.remove(rows,i) stack()
  fx.tween(row,.18,{Position=UDim2.new(2,0,0,row.Position.Y.Offset)},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Once(function() row:Destroy() end)
 end
 local function nameColor(id,side)
  if id==p.UserId then return "ffe135" end
  if arena:GetAttribute("Mode")=="Team Battle" then return side=="Red" and "ff8088" or "86ccff" end
  return "ffffff"
 end
 local function post(data)
  local mine=data.killer==p.UserId or data.victim==p.UserId
  local row=Instance.new("TextLabel",feed) row.Name="Entry" row.AnchorPoint=Vector2.new(1,0)
  row.AutomaticSize=Enum.AutomaticSize.X row.Size=UDim2.fromOffset(0,27)
  row.Position=UDim2.new(2,0,0,#rows*31)
  row.BackgroundColor3=hex(mine and "0b56ad" or "0b2f63") row.BackgroundTransparency=.18 row.BorderSizePixel=0
  row.Font=Enum.Font.FredokaOne row.TextSize=16 row.RichText=true
  row.TextColor3=Color3.new(1,1,1)
  row.Text=string.format('<font color="#%s">%s</font>  <font color="#%s">%s</font>  <font color="#%s">%s</font>',
   nameColor(data.killer,data.killerSide),escape(data.killerName),
   Abilities.Info[data.weapon] and Abilities.Info[data.weapon].color or "ffffff",string.upper(Abilities.label(data.weapon)),
   nameColor(data.victim,data.victimSide),escape(data.victimName))
  Instance.new("UICorner",row).CornerRadius=UDim.new(0,9)
  local inset=Instance.new("UIPadding",row) inset.PaddingLeft=UDim.new(0,11) inset.PaddingRight=UDim.new(0,11)
  if mine then
   local edge=Instance.new("UIStroke",row) edge.Color=hex("ffe135") edge.Thickness=1.5
   edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  end
  table.insert(rows,row) stack()
  if #rows>FEED_ROWS then retire(rows[1]) end
  task.delay(FEED_LIFE,function() retire(row) end)
 end

 local api={shake=shake,blast=blast,flash=flashScreen}
 function api.hit(kind,position)
  marker(position,false) punch=math.max(punch,.5)
  if kind=="Shield" then announce('<font color="#76fff9">BLOCKED</font>') end
 end
 function api.eliminated(data)
  post(data)
  if data.victim==p.UserId then
   shake(data.position,1.1) flashScreen("ff3b3b",.45,.5)
  elseif data.killer==p.UserId then
   marker(data.position,true) punch=1 flashScreen("ffffff",.72,.22)
   announce('KNOCKED OUT <font color="#ffe135">'..escape(data.victimName)..'</font>')
  end
 end
 function api.respawned()
  flashScreen("ffffff",.25,.4) punch=-1.6
 end
 -- Advances the effects. Returns the camera offset and a field-of-view change (negative punches in).
 function api.step(dt)
  clock+=dt
  dt=math.min(dt,1/30)
  velocity+=(-offset*420-velocity*26)*dt
  offset+=velocity*dt
  trauma=math.max(0,trauma-dt*2.4)
  punch*=math.exp(-11*dt)
  local sway=trauma*trauma
  return CFrame.new(offset)*CFrame.Angles(
   math.rad(1.6)*sway*math.noise(clock*22,0),
   math.rad(1.6)*sway*math.noise(clock*22,10),
   math.rad(2.6)*sway*math.noise(clock*22,20)),-7*punch
 end
 return api
end
