-- Draws the driver abilities' running effects from each kart's "Effects" attribute: flames, petals, disco lights,
-- clinging monsters, ghost karts, and the tiki or pumpkin that covers your own screen.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local PI=math.pi
local hex=Color3.fromHex
local Abilities=require(game:GetService("ReplicatedStorage"):WaitForChild("Abilities"))
local GuiService=game:GetService("GuiService")
-- What the HUD calls each effect on your own kart. Earlier entries win.
local LABELS={
 {"Hex","HEXED!","0c5f55"},{"Splat","SPLATTED!","4f8a1a"},{"Dance","CAN'T STOP DANCING!","c02b9a"},{"Burn","BURNING!","d0341a"},
 {"Monsters","MONSTERS!","6a28c9"},{"Petals","FLOWERED!","d6408f"},
 {"Ghost","GHOST","4a55b8"},{"Hover","LIFT OFF","3a42a8"},{"Autopilot","AUTOPILOT","1d4fae"},{"Disco","DANCE FEVER","a02bc2"},
 {"Ropes","OFF THE ROPES","d0661a"},{"Derby","ROLLER DERBY","3a3fc0"},{"FireTrail","BURNING RUBBER","b0200e"},{"PetalTrail","FLOWER POWER","2b8a4a"},
}
local DISCO={hex("ff3da8"),hex("35d6ff"),hex("ffe14d"),hex("7dff6b"),hex("a86bff")}
return function(gui,p,arena)
 local clock=0
 local function part(parent,size,color,shape,material)
  local b=Instance.new("Part") b.Size=size b.Color=hex(color) b.Shape=shape or Enum.PartType.Block b.Material=material or Enum.Material.Neon
  b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false b.CastShadow=false b.Parent=parent return b
 end
 local function particles(root,colors,size,rate,speed,texture)
  local a=Instance.new("Attachment",root)
  local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/"..texture
  e.Color=ColorSequence.new(hex(colors[1]),hex(colors[2])) e.Rate=rate e.Lifetime=NumberRange.new(.35,.7)
  e.Size=NumberSequence.new(size,0) e.Transparency=NumberSequence.new(.1,1) e.Speed=NumberRange.new(speed*.5,speed)
  e.SpreadAngle=Vector2.new(50,50) e.Rotation=NumberRange.new(0,360) e.LightInfluence=0 e.LightEmission=.5 e.Parent=a
  return e
 end
 -- Every maker returns update(pose), called each frame while the effect runs. Parts go in folder, which is destroyed with it.
 local make={}
 local function aura(colors,size,rate,speed,texture)
  return function(folder)
   local root=part(folder,V(4,.2,6),"ffffff") root.Transparency=1
   particles(root,colors,size,rate,speed,texture)
   return function(pose) root.CFrame=pose*C(0,1,0) end
  end
 end
 make.Burn=aura({"ffd34d","ff3a0a"},2.3,46,11,"fire_main.dds")
 make.Petals=aura({"ff6fb5","ffe0f0"},1.1,30,8,"sparkles_main.dds")
 function make.Hover(folder)
  local flames={}
  for side=-1,1,2 do for z=-1,1,2 do
   local f=part(folder,V(1,2.4,1),"ff9a1f") Instance.new("SpecialMesh",f).MeshType=Enum.MeshType.Sphere
   table.insert(flames,{f,V(side*2.1,-1.5,z*1.9)})
  end end
  return function(pose)
   for i,f in flames do
    f[1].Size=V(1,2.4+.7*math.sin(clock*31+i*2),1) f[1].CFrame=pose*C(f[2])
   end
  end
 end
 function make.Monsters(folder)
  local pack={}
  for i,at in {V(-1.9,2.1,.6),V(1.9,2,-.5),V(0,3,2)} do
   local m=Abilities.create("MiniMonster") m.Parent=folder pack[i]={m,at}
  end
  return function(pose)
   for i,m in pack do
    m[1]:PivotTo(pose*C(m[2]+V(0,.35*math.abs(math.sin(clock*9+i)),0))*A(0,i*2+.5*math.sin(clock*6+i),.3*math.sin(clock*11+i)))
   end
  end
 end
 local function ring(folder,count,radius,build)
  local list={}
  for i=1,count do list[i]=build(i) end
  return function(pose,spin,height)
   for i,b in list do b.CFrame=pose*C(0,height,0)*A(0,spin+i/count*2*PI,0)*C(0,0,-radius) end
  end
 end
 function make.Derby(folder)
  local place=ring(folder,8,4.5,function(i) return part(folder,V(1.1,.8,1.1),i%2==0 and "ff4f9a" or "35d6e6",Enum.PartType.Wedge) end)
  return function(pose) place(pose,clock*7,1) end
 end
 function make.Ropes(folder)
  local rows={}
  for row=1,2 do rows[row]=ring(folder,12,4.3,function() return part(folder,V(2.3,.28,.28),row==1 and "ffffff" or "ff3d4f",nil,Enum.Material.SmoothPlastic) end) end
  return function(pose) for row,place in rows do place(pose,0,row*.95+.12*math.sin(clock*14+row)) end end
 end
 function make.Disco(folder)
  local ball=Abilities.create("DanceFever") ball:ScaleTo(.9) ball.Parent=folder
  local beams={}
  for i=1,6 do
   local b=part(folder,V(.5,.5,16),"ffffff") b.Transparency=.55 beams[i]=b
  end
  local glow=Instance.new("PointLight",beams[1]) glow.Range=30 glow.Brightness=3
  return function(pose)
   local top=C(pose.Position+V(0,7,0))
   ball:PivotTo(top*A(0,clock*3,0))
   for i,b in beams do
    b.Color=DISCO[(i+math.floor(clock*5))%5+1]
    b.CFrame=top*A(0,clock*1.7+i*PI/3,0)*A(-.5,0,0)*C(0,0,-9)
   end
   glow.Color=beams[1].Color
  end
 end
 function make.Dance(folder)
  local lamp=part(folder,V(.12,9,9),"ffffff",Enum.PartType.Cylinder) lamp.Transparency=.5
  local place=ring(folder,4,2.6,function() return part(folder,V(.7,.7,.7),"ffffff",Enum.PartType.Ball) end)
  return function(pose)
   lamp.CFrame=pose*C(0,-.55,0)*A(0,0,PI/2) lamp.Color=DISCO[math.floor(clock*6)%5+1]
   place(pose,clock*5,4.4)
  end
 end
 function make.Autopilot(folder)
  local bot=Abilities.create("Autopilot") bot:ScaleTo(.6) bot.Parent=folder
  return function(pose) bot:PivotTo(pose*C(0,6.4+.25*math.sin(clock*4),0)*A(0,PI+.4*math.sin(clock*2),0)) end
 end
 local function fadeKart(kart,amount)
  for _,o in kart:GetDescendants() do if o:IsA("BasePart") then o.LocalTransparencyModifier=amount end end
 end

 ---------------------------------------------------------------- covers on your own screen
 local cover=Instance.new("ScreenGui") cover.Name="PowerCover" cover.ResetOnSpawn=false cover.IgnoreGuiInset=true cover.DisplayOrder=-1 cover.Parent=p.PlayerGui
 local covers={}
 do
  local hexed=Instance.new("Frame",cover) hexed.Size=UDim2.fromScale(1,1) hexed.BackgroundColor3=hex("06382f") hexed.BackgroundTransparency=.45 hexed.Visible=false
  local masks={}
  for i,at in {{.27,.42,.62},{.52,.3,.5},{.74,.5,.66}} do
   local f=Instance.new("Frame",hexed) f.BackgroundTransparency=1 f.AnchorPoint=Vector2.new(.5,.5) f.Size=UDim2.fromScale(at[3],at[3]) f.SizeConstraint=Enum.SizeConstraint.RelativeYY
   local _,turn=Abilities.icon(f,"TikiHex",2) masks[i]={f,at,turn}
  end
  covers.Hex={hexed,function(calm)
   for i,m in masks do
    local t=calm and i or clock*1.5+i*2
    m[1].Position=UDim2.fromScale(m[2][1]+.05*math.sin(t),m[2][2]+.05*math.cos(t*1.3)) m[3](.5*math.sin(t))
   end
  end}
  local splat=Instance.new("Frame",cover) splat.Size=UDim2.fromScale(1,1) splat.BackgroundTransparency=1 splat.Visible=false
  local random=Random.new(4)
  local blobs={}
  for i=1,16 do
   local b=Instance.new("Frame",splat) b.AnchorPoint=Vector2.new(.5,.5) b.BorderSizePixel=0 b.SizeConstraint=Enum.SizeConstraint.RelativeYY
   local d=i<=6 and random:NextNumber(.3,.46) or random:NextNumber(.06,.17) b.Size=UDim2.fromScale(d,d*random:NextNumber(.85,1.15))
   b.BackgroundColor3=hex(i%3==0 and "b6ee5c" or i%3==1 and "84cc35" or "9be04a")
   Instance.new("UICorner",b).CornerRadius=UDim.new(1,0)
   blobs[i]={b,random:NextNumber(.14,.86),random:NextNumber(.14,.66),random:NextNumber(.01,.035)}
  end
  local began=0
  covers.Splat={splat,function()
   for _,b in blobs do b[1].Position=UDim2.fromScale(b[2],b[3]+b[4]*(clock-began)) end
  end,function() began=clock end}
 end

 ---------------------------------------------------------------- every frame
 local running=setmetatable({},{__mode="k"}) -- kart -> effect name -> {folder,update}
 local function stop(kart,name)
  local effect=running[kart][name]
  running[kart][name]=nil
  if effect.folder then effect.folder:Destroy() end
  if name=="Ghost" then fadeKart(kart,0) end
 end
 arena.ChildRemoved:Connect(function(kart)
  if not running[kart] then return end
  for name in table.clone(running[kart]) do stop(kart,name) end
  running[kart]=nil
 end)
 return function(dt,playing)
  clock+=dt
  local mine
  for _,kart in arena:GetChildren() do
   local text=kart:GetAttribute("Effects")
   if not text or not kart.PrimaryPart or (text=="" and not running[kart]) then continue end
   local wanted={}
   for name in text:gmatch("%a+") do wanted[name]=true end
   if kart.Name=="Kart_"..p.UserId then mine=wanted end
   local live=running[kart] or {} running[kart]=live
   for name in table.clone(live) do if not wanted[name] then stop(kart,name) end end
   for name in wanted do
    if not live[name] then
     local effect={} live[name]=effect
     if make[name] then
      effect.folder=Instance.new("Folder") effect.folder.Name="Power"..name
      effect.update=make[name](effect.folder) effect.folder.Parent=workspace
     end
    end
    if name=="Ghost" then fadeKart(kart,.62+.1*math.sin(clock*5)) end
    if live[name].update then live[name].update(kart.PrimaryPart.CFrame) end
   end
  end
  for name,c in covers do
   local on=playing and mine~=nil and mine[name]==true
   if on and not c[1].Visible and c[3] then c[3]() end
   c[1].Visible=on
   if on then c[2](GuiService.ReducedMotionEnabled) end
  end
  if mine then for _,entry in LABELS do if mine[entry[1]] then return entry[2],entry[3] end end end
  return nil
 end
end
