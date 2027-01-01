local Audio=require(script.Parent:WaitForChild("AudioManager"))
return function(arena,gui,fx)
 local enabled=true
 local muted=false
 local buttons={}
 local function option(t,offset,fn)
  local b=Instance.new("TextButton",gui) b.Name=t b.Text=t b.AnchorPoint=Vector2.new(1,0)
  b.Position=UDim2.new(1,-offset,0,2) b.Size=UDim2.fromOffset(47,47)
  b.BackgroundTransparency=1 b.Font=Enum.Font.FredokaOne b.TextSize=19 b.TextColor3=Color3.new(1,1,1)
  local face=Instance.new("Frame",b) face.Size=UDim2.fromOffset(36,36) face.Position=UDim2.fromOffset(5,6) face.BackgroundColor3=Color3.fromHex("1488eb")
  face.ZIndex=0 Instance.new("UICorner",face).CornerRadius=UDim.new(0,11)
  local line=Instance.new("UIStroke",face) line.Thickness=2 line.Color=Color3.fromHex("90d6ff")
  b.Visible=false table.insert(buttons,b)
  fx.bind(b,function() face.BackgroundColor3=Color3.fromHex(fn() and "1488eb" or "53657c") end)
 end
 option("♫",6,function()
  muted=not muted Audio.setMuted(muted)
  return not muted
 end)
 local active={}
 option("FX",54,function()
  enabled=not enabled
  for _,update in active do update() end
  return enabled
 end)
 local function emitter(parent,color,size,smoke)
  local e=Instance.new("ParticleEmitter")
  e.Name=smoke and "TireHaze" or "Spark"
  e.Texture=smoke and "rbxasset://textures/particles/smoke_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
  e.Enabled=false e.Rate=smoke and 11 or 20
  e.Lifetime=NumberRange.new(.16,smoke and .46 or .38)
  e.Color=ColorSequence.new(Color3.fromHex(color))
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.45),NumberSequenceKeypoint.new(.3,size),NumberSequenceKeypoint.new(1,smoke and size*1.45 or 0)})
  e.Transparency=NumberSequence.new(smoke and .69 or .06,1)
  e.Speed=NumberRange.new(3,8) e.SpreadAngle=Vector2.new(34,34)
  e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-80,80)
  e.LightEmission=smoke and .05 or .85 e.LightInfluence=0
  e.Parent=parent return e
 end
 local function burst(pos,color,count,speed)
  if not enabled or (workspace.CurrentCamera.CFrame.Position-pos).Magnitude>145 then return end
  local a=Instance.new("Attachment",workspace.Terrain) a.WorldPosition=pos
  local e=emitter(a,color,1.35,false) e.SpreadAngle=Vector2.new(150,150)
  e.Speed=NumberRange.new(speed*.45,speed) e.Acceleration=Vector3.new(0,-24,0)
  e:Emit(count) game.Debris:AddItem(a,.8)
 end
 local function fit(m)
  if not m.Name:match("^Kart_") then return end
  local root=m:WaitForChild("Chassis",4) if not root then return end
  -- Karts leave and re-enter the arena on every knockout: only fit each one once.
  if m:FindFirstChild("ParticlesFitted") then return end
  Instance.new("Folder",m).Name="ParticlesFitted"
  local wheels,jets,sparks={},{},{}
  for _,side in {-1,1} do
   local wheel=Instance.new("Attachment",root) wheel.Position=Vector3.new(side*2.25,-.49,1.34)
   local smoke=emitter(wheel,"d6dff5",1.32,true) smoke.Speed=NumberRange.new(1.5,3.5)
   table.insert(wheels,smoke)
   local spark=emitter(wheel,"05cee9",.8,false) spark.Rate=34 spark.Speed=NumberRange.new(7,14)
   spark.EmissionDirection=Enum.NormalId.Back spark.Acceleration=Vector3.new(0,-20,0)
   table.insert(sparks,spark)
   local pipe=Instance.new("Attachment",root) pipe.Position=Vector3.new(side*2.35,1.34,4.21)
   local jet=emitter(pipe,"44edff",1.05,false)
   jet.EmissionDirection=Enum.NormalId.Back jet.Speed=NumberRange.new(9,17) jet.SpreadAngle=Vector2.new(12,12)
   table.insert(jets,jet)
  end
  local function update()
   local stage=m:GetAttribute("Drift")
   for _,e in wheels do e.Enabled=enabled and stage~=nil and stage>=1 and stage<=3 end
   for _,e in sparks do
    e.Enabled=enabled and (stage==2 or stage==3)
    e.Color=ColorSequence.new(Color3.fromHex(stage==3 and "ff8d18" or "05cee9"))
   end
   for _,e in jets do
    e.Enabled=enabled and (stage==4 or stage==5)
    e.Color=ColorSequence.new(Color3.fromHex(stage==5 and "ffb02e" or "44edff"))
   end
  end
  active[m]=update update()
  m:GetAttributeChangedSignal("Drift"):Connect(update)
 end
 arena.ChildAdded:Connect(fit)
 arena.ChildRemoved:Connect(function(m)
  -- A knocked-out kart returns within a few seconds; one that stays away belongs to a player who left.
  if active[m] then task.delay(10,function() if not m.Parent then active[m]=nil end end) end
 end)
 for _,m in arena:GetChildren() do if m.Name:match("^Kart_") then task.spawn(fit,m) end end
 local function bindDrops(folder)
  local function bindBox(box)
   if not box:IsA("BasePart") then return end
   box:GetPropertyChangedSignal("Transparency"):Connect(function()
    burst(box.Position,box.Transparency==1 and "ffdf45" or "7fe9ff",box.Transparency==1 and 18 or 9,14)
   end)
  end
  for _,box in folder:GetChildren() do bindBox(box) end
  folder.ChildAdded:Connect(bindBox)
 end
 local existingDrops=arena:FindFirstChild("Drops")
 if existingDrops then bindDrops(existingDrops) end
 arena.ChildAdded:Connect(function(ch) if ch.Name=="Drops" then bindDrops(ch) end end)
 return burst,function() for _,b in buttons do b.Visible=true end end
end