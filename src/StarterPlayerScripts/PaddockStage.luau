-- The 3D half of the main menu: a toy island in the sky with the player's kart, and a carousel of map islands.
-- Everything here is local to this client and is removed when the match starts.
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local Lighting=game:GetService("Lighting")
local rs=game.ReplicatedStorage
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local hex=Color3.fromHex
local HOME=V(0,2400,0)        -- far above every arena
local MAPS=HOME+V(0,70,420)   -- centre of the map carousel, behind the home camera
local RING=62                 -- carousel radius
-- Kept soft on purpose: brighter light bleaches pale karts, so they stop matching their Blender colours.
local LOOK={ClockTime=14.2,Brightness=1.25,Ambient="7A86A6",OutdoorAmbient="939EB8",AtmosphereDensity=.24,AtmosphereHaze=0,AtmosphereColor="BFE6FF",AtmosphereDecay="8FD0FF",CCSaturation=.14,CCContrast=.06,CCTint="FFFDF6"}

-- Critically damped spring: smooth starts and stops at any frame rate.
local function spring(value,speed)
 local self={value=value,goal=value,velocity=value*0,speed=speed}
 function self.step(dt)
  local w=self.speed
  local decay=math.exp(-w*dt)
  local offset=self.value-self.goal
  local push=(self.velocity+offset*w)*dt
  self.value=self.goal+(offset+push)*decay
  self.velocity=(self.velocity-push*w)*decay
  return self.value
 end
 return self
end

return function(player,cam)
 local Catalog=require(rs:WaitForChild("KartCatalog"))
 local Liveries=require(rs:WaitForChild("Liveries"))
 local applyLighting=require(rs:WaitForChild("MapLighting"))
 local rollWheels=require(script.Parent:WaitForChild("Wheels"))
 -- Only one menu scene may exist: a leftover one would show a second kart in the same spot.
 for _,old in workspace:GetChildren() do if old.Name=="MenuStage" then old:Destroy() end end
 local world=Instance.new("Folder") world.Name="MenuStage"
 local random=Random.new(7)
 local calm=GuiService.ReducedMotionEnabled
 local movers={} -- functions of (time, dt) for everything that idles

 local function part(parent,size,cf,color,shape,class)
  local o=Instance.new(class or "Part") o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false
  o.Material=Enum.Material.SmoothPlastic o.Size=size o.CFrame=cf o.Color=hex(color)
  if shape then o.Shape=shape end
  o.Parent=parent return o
 end
 local BALL,TUBE=Enum.PartType.Ball,Enum.PartType.Cylinder
 local UP=A(0,0,math.pi/2)
 local function disc(parent,radius,height,at,color) return part(parent,V(height,radius*2,radius*2),C(at)*UP,color,TUBE) end
 local function ball(parent,size,at,color) return part(parent,Vector3.one*size,C(at),color,BALL) end
 local function group(parent,name,at)
  local m=Instance.new("Model") m.Name=name m.WorldPivot=C(at) m.Parent=parent return m
 end
 -- A flat-topped island: bright rim, then rock that tapers to a point.
 local function island(parent,at,radius,top,rim,rock)
  disc(parent,radius,1.6,at-V(0,.8,0),top)
  disc(parent,radius+.7,1.5,at-V(0,2.1,0),rim)
  for i,step in {{.86,.17},{.62,.2},{.36,.22},{.15,.18}} do
   disc(parent,radius*step[1],radius*.3,at-V(0,2.6+radius*(.1+(i-1)*.2),0),i%2==1 and rock or "a86a3c")
  end
 end
 local function cloud(parent,at,size,drift)
  local m=group(parent,"Cloud",at)
  for _,b in {{0,0,0,9},{6,-.6,1,7},{-6.4,-.8,.4,6.6},{2.6,2.7,-.6,6.6},{-3,2,.6,6},{10.4,-1.6,0,4.4},{-10.6,-1.8,0,4.2}} do
   local puff=ball(m,b[4]*size,at+V(b[1],b[2],b[3])*size,"ffffff") puff.CastShadow=false
  end
  local phase=random:NextNumber(0,6)
  table.insert(movers,function(t) m:PivotTo(C(at+V(drift*math.sin(t*.06+phase),1.2*math.sin(t*.5+phase),0))) end)
 end
 ---------------------------------------------------------------- home: the lobby model made in Blender
 local SIZE=1.8 -- makes its turntable fit a full-size kart
 local FLOOR=.82*SIZE
 local home=rs:WaitForChild("LobbyModel"):Clone() home.Name="Home"
 do
  local pieces={}
  for _,o in home:GetDescendants() do if o:IsA("BasePart") then pieces[o.Name]=o end end
  -- The model's own origin is the middle of its turntable, and its front faces the camera once turned round.
  local ground=pieces.Grass_Ground_Base.Position
  home.WorldPivot=C(ground+V(0,.6,-10)) home:ScaleTo(SIZE) home:PivotTo(C(HOME)*A(0,math.pi,0)) home.Parent=world
  local function unit(prefix)
   local m=Instance.new("Model") m.Name=prefix
   for name,o in pieces do if name:sub(1,#prefix)==prefix then o.Parent=m end end
   local box=m:GetBoundingBox() m.WorldPivot=C(box.Position) m.Parent=home
   return m,C(box.Position)
  end
  for i,name in {"QBox_Left_","QBox_Right_"} do
   local glow=pieces[name.."ShadowGlow"] local m,at=unit(name) glow.Parent=home
   table.insert(movers,function(t) m:PivotTo(at*C(0,.5+.45*math.sin(t*2+i*2),0)*A(0,.35*math.sin(t*.9+i),0)) end)
  end
  for i,name in {"Balloon_Left","Balloon_Right"} do
   local m,at=unit(name)
   table.insert(movers,function(t) m:PivotTo(at*C(2.4*math.sin(t*.17+i),1.3*math.sin(t*.5+i*2),0)*A(0,t*.12,0)) end)
  end
  for i=1,4 do
   local m,at=unit("Cloud_"..i)
   for _,o in m:GetChildren() do o.CastShadow=false end
   table.insert(movers,function(t) m:PivotTo(at*C(3*math.sin(t*.09+i*1.7),.5*math.sin(t*.4+i),0)) end)
  end
  local isle,isleAt=unit("Island_")
  table.insert(movers,function(t) isle:PivotTo(isleAt*C(0,.9*math.sin(t*.5),0)) end)
  for i,name in {"Tree_Left_Hero","Tree_Left_Back","Tree_Right_Hero","Tree_Right_Autumn"} do
   local m=unit(name) local base=pieces[name.."_Trunk"] local at=C(base.Position-V(0,base.Size.Y/2,0)) m.WorldPivot=at
   table.insert(movers,function(t) m:PivotTo(at*A(.02*math.sin(t*1.3+i),0,.026*math.sin(t*1.7+i))) end)
  end
  local sun=unit("TT_Sunburst") sun.WorldPivot=C(HOME)
  table.insert(movers,function(t) sun:PivotTo(C(HOME)*A(0,t*.25,0)) end)
 end
 for _,q in {{-52,5,-106,1.5},{0,54,-165,2.6},{-120,30,-175,2.8},{135,45,-195,3},{-150,-30,-130,3.2},{150,-26,-120,3}} do
  cloud(world,HOME+V(q[1],q[2],q[3]),q[4],7)
 end

 ---------------------------------------------------------------- map carousel
 local minis=rs:WaitForChild("MapModels")
 local MapConfig=require(rs:WaitForChild("MapConfig"))
 local all=table.clone(MapConfig.Maps) for _,cfg in MapConfig.Tracks do table.insert(all,cfg) end -- arenas, then buggy tracks
 local total=#all
 local BASE={FallArena={"ffd9ec","ff7fb6"},VolcanoArena={"5b3550","8a3a3a"},SkyportHangar={"cfe3f7","6aa5e8"},CandyReef={"ffe9b0","35bccb"},CoconutCove={"ffe2a0","1bb9cc"},LostTempleRush={"8fce62","2f7f4a"}}
 local spots={}
 for i,cfg in all do
  local m=group(world,"Map_"..cfg.id,V())
  local colors=BASE[cfg.id] or {"8fe35f","5cbf3c"}
  island(m,V(0,-.4,0),25,colors[1],colors[2],"c98a55")
  local mini=minis:FindFirstChild(cfg.id)
  if mini then mini=mini:Clone() mini:PivotTo(C(0,mini:GetExtentsSize().Y*.02+.5,0)) mini.Parent=m end
  m.WorldPivot=C() spots[i]={model=m,lift=spring(0,7)}
 end
 for _,q in {{-90,-22,-60,3},{95,-30,-40,3.2},{0,38,-150,3.4},{-60,40,-130,2.4},{80,30,-120,2.6},{0,-60,30,3.6},{-130,0,-20,2.6},{140,8,-30,2.6}} do
  cloud(world,MAPS+V(q[1],q[2],q[3]),q[4],5)
 end
 local chosen,turn=1,spring(0,6.5)
 -- The carousel shows either the arenas or the buggy tracks, never both.
 local first,count=1,#MapConfig.Maps
 local function showKind(buggy)
  first=buggy and #MapConfig.Maps+1 or 1 count=buggy and #MapConfig.Tracks or #MapConfig.Maps
  for i,spot in spots do spot.model.Parent=i>=first and i<first+count and world or nil end
 end
 showKind(false)
 local spinning=0

 ---------------------------------------------------------------- kart
 local kart,kartId,livery
 local head,headRest,extras
 local hop,wobble,wobbleSpeed=0,0,0
 -- A drop is a list of arcs worked out in advance, each {start time, upward speed, length, landing speed}.
 local GRAVITY=70
 local arcs,age={},0
 local function bounce(height,speed)
  arcs={} age=0
  local at=0
  for _=1,6 do
   local hit=math.sqrt(speed*speed+2*GRAVITY*height)
   local length=(speed+hit)/GRAVITY
   table.insert(arcs,{at=at,height=height,speed=speed,length=length,hit=hit})
   at+=length height=0 speed=hit*.4
   if speed<1.2 then break end
  end
 end
 -- The first drop waits until the kart, its driver and a steady frame rate are all there.
 local waiting,waited,steady,loaded=true,0,0,false
 local heading=spring(math.rad(150),9)
 local launch
 local ran=0 -- studs driven so far in the launch run-up
 local puffs=Instance.new("Attachment",workspace.Terrain) puffs.WorldPosition=HOME+V(0,FLOOR+.3,0)
 local function emitter(name,texture,color,size,speed,life,gravity)
  local e=Instance.new("ParticleEmitter",puffs) e.Name=name e.Enabled=false e.Texture=texture
  e.Color=ColorSequence.new(hex(color)) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.5),NumberSequenceKeypoint.new(.25,size),NumberSequenceKeypoint.new(1,0)})
  e.Speed=NumberRange.new(speed*.5,speed) e.Lifetime=NumberRange.new(life*.6,life) e.SpreadAngle=Vector2.new(180,18)
  e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-120,120) e.Drag=3 e.Acceleration=V(0,gravity,0) e.LightInfluence=.4
  return e
 end
 local dust=emitter("Dust","rbxasset://textures/particles/smoke_main.dds","ffffff",3.4,22,.6,2)
 local stars=emitter("Stars","rbxasset://textures/particles/sparkles_main.dds","ffe14d",1.9,26,.8,-26) stars.SpreadAngle=Vector2.new(70,70) stars.LightEmission=.6
 local outline=Instance.new("Highlight",world) outline.FillTransparency=1 outline.OutlineColor=hex("1b1f4b") outline.OutlineTransparency=.1 outline.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop

 local function findDriver()
  local real=player:FindFirstChild("Kart_"..player.UserId)
  return real and real:FindFirstChild("Driver"),real
 end
 -- The driver's head arrives once the avatar has loaded, so this is retried until it is there.
 local function seat()
  local driver,real=findDriver()
  if not kart or head or not driver or not real.PrimaryPart then return end
  head=driver:Clone() headRest=C(kart:GetAttribute("Head")) extras={}
  for _,o in head:GetDescendants() do
   if o:IsA("JointInstance") then o:Destroy() elseif o:IsA("BasePart") then extras[o]=driver.CFrame:ToObjectSpace(o.CFrame) o.Anchored=true end
  end
  head.Anchored=true head.Parent=kart
 end
 local stage={}
 function stage.setKart(id,quiet)
  if id==kartId then return end
  if kart then kart:Destroy() dust:Emit(14) end -- the old kart goes in a puff before the new one drops
  kartId=id head=nil
  kart=Catalog.create(id) kart.Name="MenuKart"
  for _,o in kart:GetDescendants() do if o:IsA("BasePart") then o.Anchored=true end end
  if livery then Liveries.apply(kart,livery) end
  arcs={} hop=0 wobble=0 wobbleSpeed=0
  if not quiet and not calm then bounce(13,0) hop=13 end
  kart:PivotTo(C(HOME+V(0,60,0))) kart.Parent=world outline.Adornee=kart
  seat()
 end
 function stage.setLivery(i)
  livery=i Liveries.apply(kart,i)
  wobbleSpeed+=4 stars:Emit(22)
 end
 function stage.poke() if #arcs==0 and not launch then bounce(0,15) end end
 function stage.turnBy(angle) heading.goal+=angle end
 function stage.face(angle) heading.goal=math.rad(angle) end
 function stage.setMap(i,quiet)
  -- Always rotate the short way round.
  if (i>#MapConfig.Maps)~=(first>1) then
   showKind(i>#MapConfig.Maps)
   chosen=i turn.goal=-(i-first)*2*math.pi/count turn.value=turn.goal turn.velocity=0 return
  end
  local step=(i-chosen+count/2)%count-count/2
  turn.goal-=step*2*math.pi/count chosen=i
  if quiet then turn.value=turn.goal end
 end

 ---------------------------------------------------------------- camera
 local SHOTS={
  home={eye=HOME+V(0,8.2,26),aim=HOME+V(0,5.4,0),lens=42,tall=1.62},
  garage={eye=HOME+V(0,6.4,20.5),aim=HOME+V(0,1.7,0),lens=42,tall=1.5},
  maps={eye=MAPS+V(0,27,RING+62),aim=MAPS+V(0,-15,RING),lens=42,tall=1.5},
  panel={eye=HOME+V(13,21,32),aim=HOME+V(0,1,0),lens=40,tall=1.3},
 }
 local eye,aim,lens=spring(HOME+V(-26,40,78),2.6),spring(HOME+V(0,12,0),3.2),spring(58,3)
 local shot="home"
 function stage.shot(name,pace)
  shot=name
  eye.speed=pace or 4.2 aim.speed=(pace or 4.2)*1.15
 end
 -- Painted sky behind each scene: a cartoon gradient with no grey horizon, from every camera angle.
 for _,at in {HOME+V(0,0,-400),HOME+V(0,40,190)} do
  local wall=part(world,V(2048,2048,1),C(at)*A(0,math.pi,0),"ffffff") wall.Transparency=1 wall.CastShadow=false
  local face=Instance.new("SurfaceGui",wall) face.Face=Enum.NormalId.Front face.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
  face.CanvasSize=Vector2.new(256,256) face.LightInfluence=0 face.MaxDistance=0 face.ClipsDescendants=true
  local sky=Instance.new("Frame",face) sky.Size=UDim2.fromScale(1,1) sky.BorderSizePixel=0 sky.BackgroundColor3=Color3.new(1,1,1)
  local blend=Instance.new("UIGradient",sky) blend.Rotation=90
  blend.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex("1f86f2")),ColorSequenceKeypoint.new(.34,hex("3fa9fb")),ColorSequenceKeypoint.new(.5,hex("a6e3ff")),ColorSequenceKeypoint.new(.66,hex("62c4ff")),ColorSequenceKeypoint.new(1,hex("2f95ee"))})
 end
 local air=Lighting:FindFirstChildOfClass("Atmosphere")
 local airColor,airDecay,airHaze=air and air.Color,air and air.Decay,air and air.Haze
 local function light() task.defer(applyLighting,nil,{lighting=LOOK}) end
 local arena=workspace:WaitForChild("FallArena")
 local relight=arena:GetAttributeChangedSignal("MapId"):Connect(light)
 light()
 local depth=Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
 local depthOn=depth and depth.Enabled
 if depth then depth.Enabled=false end

 local time,poll,px,py=0,0,0,0
 function stage.step(dt,pointer)
  local rawDt=dt
  time+=dt dt=math.min(dt,.05)
  local idle=calm and 0 or time
  for _,move in movers do move(idle,dt) end
  poll-=dt if poll<=0 then poll=.25 seat() end

  -- Kart: fall, bounce, settle.
  if waiting then
   waited+=dt steady=rawDt<.028 and steady+1 or 0
   if loaded and head and waited>.6 and steady>=10 or waited>5 then waiting=false end
  elseif #arcs>0 then
   age+=dt
   while arcs[1] and age>=arcs[1].at+arcs[1].length do
    local hit=table.remove(arcs,1).hit
    wobbleSpeed+=hit*.13
    if hit>9 then
     dust:Emit(math.floor(hit*.8))
     if stage.onLand then stage.onLand(math.min(1,hit/40)) end
    end
   end
   local arc=arcs[1]
   local t=arc and age-arc.at or 0
   hop=arc and math.max(0,arc.height+arc.speed*t-GRAVITY*t*t/2) or 0
  end
  wobbleSpeed+=(-210*wobble-11*wobbleSpeed)*dt wobble+=wobbleSpeed*dt
  local yaw=heading.step(dt)+(calm and 0 or .13*math.sin(time*.55))
  local pose=C(HOME+V(0,FLOOR+.77+(waiting and not calm and 60 or hop),0))*A(0,yaw,0)*A(wobble*.11,0,wobble*.05)
  if launch then
   launch+=dt
   local run=launch<.22 and -4*launch or -0.88+95*(launch-.22)^2
   pose=C(HOME+V(0,FLOOR+.77,0))*A(0,yaw,0)*C(0,0,-run)*A(launch<.22 and -.06 or .1,0,0)
   dust:Emit(1)
   kart:PivotTo(pose) rollWheels(kart,run-ran) ran=run
  else kart:PivotTo(pose) end
  if head then
   head.CFrame=pose*headRest*C(0,calm and 0 or .06*math.sin(time*2.6)+wobble*.25,0)*A(.04*math.sin(idle*2),.22*math.sin(idle*1.28)+px*.3,.03*math.sin(idle*1.7))
   for o,offset in extras do o.CFrame=head.CFrame*offset end
  end

  -- Carousel
  local ring=turn.step(dt)
  if shot=="maps" then spinning+=dt end
  for i=first,first+count-1 do
   local spot=spots[i]
   local angle=ring+(i-first)*2*math.pi/count
   spot.lift.goal=i==chosen and 1 or 0
   local lift=spot.lift.step(dt)
   local bob=calm and 0 or 1.1*math.sin(time*1.1+i*1.7)
   spot.model:PivotTo(C(MAPS+V(math.sin(angle)*RING,bob+lift*3-6,math.cos(angle)*RING))*A(0,.55+(calm and 0 or spinning*.22)*(i==chosen and 1 or .6),0))
  end

  -- Camera: springs to the current shot, then a little pointer parallax and breathing.
  local goal=SHOTS[shot]
  local aspect=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
  local stretch=math.clamp(goal.tall/aspect,1,2.5)
  eye.goal=goal.aim+(goal.eye-goal.aim)*stretch aim.goal=goal.aim lens.goal=goal.lens
  local rate=1-math.exp(-6*dt)
  px+=(pointer.X-px)*rate py+=(pointer.Y-py)*rate
  local from,to=eye.step(dt),aim.step(dt)
  if launch then to=to:Lerp(pose.Position,math.min(1,launch*2)) end
  local sway=V(px*2.6+(calm and 0 or .35*math.sin(time*.43)),-py*1.5+(calm and 0 or .22*math.sin(time*.61)),0)
  cam.CFrame=CFrame.lookAt(from+sway,to) cam.Focus=C(to)
  cam.FieldOfView=lens.step(dt)
 end
function stage.launch(fromMaps)
  if fromMaps then
   -- Dive into the chosen map instead.
   SHOTS.maps.eye=SHOTS.maps.aim+(SHOTS.maps.eye-SHOTS.maps.aim)*.3 SHOTS.maps.lens=60 lens.speed=6
   stage.shot("maps",6) return
  end
  launch=0 lens.speed=6 SHOTS.home.lens=64 stage.shot("home",6)
  dust:Emit(40)
 end
 function stage.destroy()
  relight:Disconnect()
  world:Destroy() puffs:Destroy()
  if depth then depth.Enabled=depthOn end
  if air then air.Color=airColor air.Decay=airDecay air.Haze=airHaze end
  applyLighting(arena,MapConfig.ById[arena:GetAttribute("MapId") or ""] or MapConfig.Default)
 end
 world.Parent=workspace
 task.spawn(function()
  local content=game:GetService("ContentProvider")
  if kart then content:PreloadAsync({kart}) end
  loaded=true
  content:PreloadAsync(rs.KartModels:GetChildren())
 end)
 return stage
end
