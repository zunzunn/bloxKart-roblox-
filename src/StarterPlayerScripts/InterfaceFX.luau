-- Shared UI motion and button feedback. Every interactive button goes through bind().
local Tween=game:GetService("TweenService")
local input=game:GetService("UserInputService")
local HOVER,PRESS=1.04,.94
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
local function tween(obj,seconds,props,style,direction)
 local anim=Tween:Create(obj,TweenInfo.new(seconds,style or Enum.EasingStyle.Quad,direction or Enum.EasingDirection.Out),props)
 anim:Play() return anim
end
-- options: depth=false skips the drop shadow, cooldown sets the repeat-click lockout.
-- While the button is at rest its "Resting" attribute is true, so idle motion can share the scale.
local function bind(b,callback,continuous,delay,options)
 options=options or {}
 b.AutoButtonColor=false
 local scale=Instance.new("UIScale",b) scale.Name="Feedback"
 local limit=Instance.new("UISizeConstraint",b) limit.MinSize=Vector2.new(47,47)
 local origin=b.Position
 local edge=b:FindFirstChildOfClass("UIStroke")
 local border=edge and edge.Color
 local hover,pressed=false,false
 local running={}
 local shadow
 if b.BackgroundTransparency<1 and options.depth~=false then
  shadow=Instance.new("Frame") shadow.Name="Depth" shadow.Size=b.Size shadow.AnchorPoint=b.AnchorPoint
  shadow.Position=origin+UDim2.fromOffset(0,5) shadow.BackgroundColor3=b.BackgroundColor3:Lerp(Color3.fromRGB(9,24,57),.52)
  shadow.BorderSizePixel=0 shadow.ZIndex=b.ZIndex-1 shadow.Visible=b.Visible
  limit:Clone().Parent=shadow
  local corner=b:FindFirstChildOfClass("UICorner") if corner then corner:Clone().Parent=shadow end
  shadow.Parent=b.Parent
 end
 local function pose(release)
  for _,a in running do a:Cancel() end table.clear(running)
  b:SetAttribute("Resting",false)
  local size=pressed and PRESS or hover and HOVER or 1
  local seconds=pressed and .06 or release and .42 or .14
  local style=release and not pressed and Enum.EasingStyle.Elastic or Enum.EasingStyle.Quad
  local motion=tween(scale,seconds,{Scale=size},style)
  table.insert(running,motion)
  table.insert(running,tween(b,pressed and .06 or .14,{Position=origin+UDim2.fromOffset(0,pressed and 3 or 0)}))
  if edge then table.insert(running,tween(edge,.1,{Color=hover and Color3.new(1,1,1) or b:GetAttribute("Border") or border})) end
  motion.Completed:Once(function(state)
   if state==Enum.PlaybackState.Completed and not hover and not pressed then b:SetAttribute("Resting",true) end
  end)
 end
 if delay then
  scale.Scale=.78
  task.delay(delay,function() if not hover and not pressed then pose(true) end end)
 else b:SetAttribute("Resting",true) end
 local function enter()
  if hover or not b.Visible then return end
  hover=true if not pressed then tone(1) pose(false) end
 end
 local function leave()
  if not hover and not pressed then return end
  local wasPressed=pressed
  hover=false pressed=false pose(wasPressed)
 end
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
  if os.clock()-last<(options.cooldown or .22) or not b.Visible then return end
  last=os.clock() up()
  if not continuous then tone(3) end
  if callback then callback() end
 end
 b.Activated:Connect(activate)
 return activate
end
-- Pops a HUD element in or out. Safe to call every frame: only a change of state animates.
-- rest() supplies the resting scale for elements whose UIScale also handles screen size.
local shown={}
local function present(obj,on,scale,rest)
 on=on and true or false
 local state=shown[obj]
 if not state then
  if not scale then scale=Instance.new("UIScale",obj) scale.Name="Present" end
  state={on=obj.Visible,scale=scale} shown[obj]=state
 end
 if state.on==on then return end
 state.on=on
 if state.anim then state.anim:Cancel() end
 local goal=rest and rest() or 1
 if on then
  obj.Visible=true state.scale.Scale=goal*.7
  state.anim=tween(state.scale,.24,{Scale=goal},Enum.EasingStyle.Back)
 else
  state.anim=tween(state.scale,.13,{Scale=goal*.7},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
  state.anim.Completed:Once(function() if not state.on then obj.Visible=false state.scale.Scale=goal end end)
 end
end
-- Short side-to-side shake for an action that is not available.
local denying={}
local function deny(obj)
 if denying[obj] then return end
 denying[obj]=true
 task.spawn(function()
  for _,angle in {3,-3,2,-1,0} do tween(obj,.05,{Rotation=angle}).Completed:Wait() end
  denying[obj]=nil
 end)
end
return {bind=bind,tween=tween,present=present,deny=deny}
