-- A 3D arrow in the HUD that turns to face the current objective (next gate, crown or leader).
local GuiService=game:GetService("GuiService")
local hex=Color3.fromHex
local PITCH=math.rad(54) -- how steeply the icon camera looks down on the arrow
local function arrowModel(parent)
 local model=Instance.new("Model") model.Name="Arrow"
 local flat=CFrame.Angles(math.pi/2,0,0) -- drawn tip-down in XY, then laid flat with the tip towards -Z
 local faces={}
 local function add(class,size,cf,color,face)
  local o=Instance.new(class) o.Anchored=true o.Size=size o.CFrame=flat*cf o.Color=hex(color)
  o.Material=Enum.Material.SmoothPlastic o.Parent=model
  if face then table.insert(faces,{o,face}) end
 end
 local function layer(grow,thickness,z,color,face)
  local width,point=3.4+grow*2.5,2+grow*1.5
  add("Part",Vector3.new(1.35+grow*2,2+grow,thickness),CFrame.new(0,1+grow*.5,z),color,face)
  add("WedgePart",Vector3.new(thickness,point,width/2),CFrame.fromMatrix(Vector3.new(width/4,.3+grow*.4-point/2,z),-Vector3.zAxis,-Vector3.yAxis,-Vector3.xAxis),color,face)
  add("WedgePart",Vector3.new(thickness,point,width/2),CFrame.fromMatrix(Vector3.new(-width/4,.3+grow*.4-point/2,z),Vector3.zAxis,-Vector3.yAxis,Vector3.xAxis),color,face)
 end
 -- Dark rim, shaded sides, then a bright raised top. Negative z is up once the arrow is laid flat.
 layer(.3,.55,.2,"14214a")
 layer(0,1,0,"ffb21b",.3)
 layer(-.13,.2,-.5,"ffb21b",0)
 model.WorldPivot=CFrame.new(0,0,0) model.Parent=parent
 return model,faces
end
return function(gui,fx)
 local holder=Instance.new("Frame",gui) holder.Name="ObjectiveArrow" holder.BackgroundTransparency=1 holder.Visible=false
 holder.AnchorPoint=Vector2.new(.5,0) holder.Position=UDim2.fromScale(.5,.14) holder.Size=UDim2.fromScale(.3,.235)
 Instance.new("UIAspectRatioConstraint",holder).AspectRatio=1.1
 local view=Instance.new("ViewportFrame",holder) view.BackgroundTransparency=1 view.Size=UDim2.fromScale(1,.82)
 view.Ambient=Color3.fromRGB(150,150,170) view.LightColor=Color3.fromRGB(255,250,235)
 local lens=Instance.new("Camera",view) lens.FieldOfView=24 view.CurrentCamera=lens
 lens.CFrame=CFrame.Angles(-PITCH,0,0)*CFrame.new(0,0,13.2)
 view.LightDirection=Vector3.new(-.45,-1,-.35)
 local model,faces=arrowModel(view)
 local range=Instance.new("TextLabel",holder) range.BackgroundTransparency=1 range.AnchorPoint=Vector2.new(.5,1)
 range.Position=UDim2.fromScale(.5,1) range.Size=UDim2.fromScale(1,.24) range.Font=Enum.Font.FredokaOne
 range.TextScaled=true range.TextColor3=Color3.new(1,1,1)
 Instance.new("UITextSizeConstraint",range).MaxTextSize=20
 local edge=Instance.new("UIStroke",range) edge.Color=hex("14214a") edge.Thickness=2
 local yaw,tilt,clock,tint=0,0,0,nil
 -- from and target are world positions; a nil target hides the arrow.
 return function(dt,camera,from,target,color)
  fx.present(holder,target~=nil)
  if not target then return end
  if color~=tint then tint=color for _,face in faces do face[1].Color=hex(color):Lerp(Color3.new(.35,.05,0),face[2]) end end
  local line=target-from
  local look=camera.CFrame.LookVector
  local flat=Vector3.new(line.X,0,line.Z)
  -- Angle to the target relative to where the camera faces, seen from above.
  local goal=math.atan2(-line.X,-line.Z)-math.atan2(-look.X,-look.Z)
  local ease=1-math.exp(-12*dt)
  yaw+=((goal-yaw+math.pi)%(2*math.pi)-math.pi)*ease
  tilt+=(math.clamp(math.atan2(line.Y,math.max(8,flat.Magnitude)),-.5,.5)-tilt)*ease
  clock+=dt
  local nudge=GuiService.ReducedMotionEnabled and 0 or .22*math.sin(clock*5)
  model:PivotTo(CFrame.Angles(0,yaw,0)*CFrame.Angles(tilt,0,0)*CFrame.new(0,0,-nudge))
  range.Text=math.floor(line.Magnitude/3.5+.5).." m"
 end
end
