local Tween=game:GetService("TweenService")
local input=game:GetService("UserInputService")
local audio={}
for i,file in {"clickfast.wav","switch.wav","electronicpingshort.wav"} do
 local sound=Instance.new("Sound",game.SoundService)
 sound.Name="KartUI"..i sound.SoundId="rbxasset://sounds/"..file
 sound.Volume=({.55,.9,.4})[i] audio[i]=sound
end
task.spawn(function() game.ContentProvider:PreloadAsync(audio) end)
local function tone(i)
 local s=audio[i] s.PlaybackSpeed=({1.48,.86,1.7})[i]*(.95+math.random()*.1)
 s.TimePosition=0 s:Play()
end
local function tween(obj,seconds,props,style)
 local anim=Tween:Create(obj,TweenInfo.new(seconds,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 anim:Play() return anim
end
local function bind(b,callback,continuous,delay)
 b.AutoButtonColor=false
 local scale=Instance.new("UIScale",b) scale.Name="Feedback"
 local limit=Instance.new("UISizeConstraint",b) limit.MinSize=Vector2.new(47,47)
 local origin=b.Position
 local edge=b:FindFirstChildOfClass("UIStroke")
 local border=edge and edge.Color
 local hover,pressed=false,false
 local running={}
 local shadow
 if b.BackgroundTransparency<1 then
  shadow=Instance.new("Frame") shadow.Name="Depth" shadow.Size=b.Size shadow.AnchorPoint=b.AnchorPoint
  shadow.Position=origin+UDim2.fromOffset(0,5) shadow.BackgroundColor3=b.BackgroundColor3:Lerp(Color3.fromRGB(9,24,57),.52)
  shadow.BorderSizePixel=0 shadow.ZIndex=b.ZIndex-1 shadow.Visible=b.Visible
  limit:Clone().Parent=shadow
  local corner=b:FindFirstChildOfClass("UICorner") if corner then corner:Clone().Parent=shadow end
  shadow.Parent=b.Parent
 end
 local function pose(bounce)
  for _,a in running do a:Cancel() end table.clear(running)
  local t=pressed and .055 or bounce and .16 or .1
  local style=bounce and Enum.EasingStyle.Back or Enum.EasingStyle.Quad
  local size=pressed and .95 or hover and 1.06 or 1
  table.insert(running,tween(scale,t,{Scale=size},style))
  table.insert(running,tween(b,t,{Position=origin+UDim2.fromOffset(0,pressed and 4 or 0)},style))
  if edge then table.insert(running,tween(edge,.09,{Color=hover and Color3.new(1,1,1) or border})) end
 end
 if delay then
  scale.Scale=.78
  task.delay(delay,function() if not hover and not pressed then pose(true) end end)
 end
 local function enter()
  if hover or not b.Visible then return end
  hover=true if not pressed then tone(1) pose(false) end
 end
 local function leave() hover=false pressed=false pose(true) end
 local function down()
  if pressed then return end pressed=true tone(2) pose(false)
 end
 local function up()
  if pressed then pressed=false pose(true) end
 end
 b.MouseEnter:Connect(function() if input:GetLastInputType()~=Enum.UserInputType.Touch then enter() end end)
 b.SelectionGained:Connect(enter) b.SelectionLost:Connect(leave)
 b.MouseLeave:Connect(leave) b.MouseButton1Down:Connect(down) b.MouseButton1Up:Connect(up)
 local function valid(i) return i.UserInputType==Enum.UserInputType.Touch or i.KeyCode==Enum.KeyCode.ButtonA or i.KeyCode==Enum.KeyCode.Return end
 b.InputBegan:Connect(function(i) if valid(i) then down() end end)
 b.InputEnded:Connect(function(i) if valid(i) then up() end end)
 b:GetPropertyChangedSignal("Visible"):Connect(function()
  if shadow then shadow.Visible=b.Visible end
  if not b.Visible then leave() end
 end)
 local last=-1
 local function activate()
  if os.clock()-last<(b.Text=="CUSTOMIZE" and .35 or .22) or not b.Visible then return end
  last=os.clock() up()
  if not continuous then tone(3) end
  if callback then callback() end
 end
 b.Activated:Connect(activate)
 return activate
end
return {bind=bind,tween=tween}