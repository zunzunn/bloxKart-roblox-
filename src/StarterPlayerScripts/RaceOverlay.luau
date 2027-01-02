return function(gui,p,arena,fx,race)
 local StarterGui=game:GetService("StarterGui")
 local UserInputService=game:GetService("UserInputService")
 -- Disable Roblox's default dark Tab PlayerList so our custom blue card replaces it
 task.spawn(function()
  for _=1,12 do
   local ok=pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
   if ok then break end
   task.wait(0.25)
  end
 end)
 local hex=Color3.fromHex
 local px=UDim2.fromOffset
 local function frame(parent,x,y,w,h,c,r)
  local f=Instance.new("Frame") f.BackgroundColor3=hex(c) f.BorderSizePixel=0 f.Position=px(x,y) f.Size=px(w,h) f.Parent=parent
  if r then Instance.new("UICorner",f).CornerRadius=UDim.new(0,r) end
  return f
 end
 local function stroke(f,c,w)
  local s=Instance.new("UIStroke",f) s.Color=hex(c) s.Thickness=w s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 end
 local function text(parent,x,y,w,h,str,size)
  local t=Instance.new("TextLabel",parent) t.Position=px(x,y) t.Size=px(w,h) t.BackgroundTransparency=1
  t.TextColor3=hex("ffffff") t.Font=Enum.Font.FredokaOne t.TextSize=size t.Text=str t.TextTruncate=Enum.TextTruncate.AtEnd return t
 end
 local function pill(name,width)
  local f=frame(gui,0,0,width,34,"0970cb",16) f.Name=name f.Visible=false
  local surface=frame(f,1,1,width-2,28,"298fee",14)
  stroke(f,"8bceff",2)
  local icon=frame(f,-2,-3,38,38,"ffffff",19) stroke(icon,"208afa",3)
  return f,icon,text(surface,38,0,width-42,29,"",20)
 end
 local rank,medal,position=pill("Position",164)
 for i,h in {7,14,10} do frame(medal,6+(i-1)*9,29-h,8,h,"148aeb",2) end
 text(medal,8,-1,22,18,"★",15).TextColor3=hex("128bf1")
 local health,badge,status=pill("Condition",168)
 badge.BackgroundColor3=hex("1689ed")
 text(badge,-1,-3,40,42,"♥",32)
 local bar=frame(health,41,5,119,22,"ffffff",11)
 local timer,clock,seconds=pill("Clock",136)
 frame(clock,17,6,4,15,"1689ed",2) frame(clock,17,17,12,4,"1689ed",2)
 local board=frame(gui,0,0,222,38,"176bbd",11)
 board.Name="Standings" board.BackgroundTransparency=.37 board.Visible=false stroke(board,"88caff",2)
 local rows={}
 local MAX_ROWS=12
 for i=1,MAX_ROWS do
  local f=frame(board,3,3+(i-1)*29,216,28,"b6dcff",7)
  local diamond=frame(f,5,4,20,20,"318ffa",4) diamond.Rotation=45
  local circle=frame(f,4,3,22,22,"045bbc",11)
  local num=text(circle,0,0,22,22,"",14)
  local driver=text(f,34,0,141,28,"",17) driver.TextXAlignment=Enum.TextXAlignment.Left
  local score=text(f,175,0,34,28,"",18) score.TextXAlignment=Enum.TextXAlignment.Right
  f.Visible=false
  rows[i]={f,num,driver,score}
 end
 local watching=frame(gui,0,0,320,36,"0a64b7",16) watching.Visible=false watching.BackgroundTransparency=.16
 local notice=text(watching,8,0,304,36,"",18)
 local mouseUnlocked=false
 local ctrlHint=frame(gui,0,0,224,32,"0970cb",14)
 ctrlHint.Name="CtrlHint" ctrlHint.BackgroundTransparency=.18 ctrlHint.Visible=false
 stroke(ctrlHint,"8bceff",2)
 local ctrlBadge=frame(ctrlHint,5,5,50,22,"ffffff",8)
 local ctrlKey=text(ctrlBadge,0,0,50,22,"CTRL",13) ctrlKey.TextColor3=hex("0970cb")
 local ctrlLabel=text(ctrlHint,60,0,158,32,"Unlock Mouse",15)
 ctrlLabel.TextXAlignment=Enum.TextXAlignment.Left
 local scales={}
 local screenScale=1
 local function rest() return screenScale end
 for _,v in {rank,health,timer,board,watching,ctrlHint} do scales[v]=Instance.new("UIScale",v) end
 local opened=false
 local function layout()
  local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
  local s=math.clamp(math.min(w/1080,h/620),.90,1.45)
  if w<650 then s=math.max(.62,w/820) end
  screenScale=s
  for _,v in scales do v.Scale=s end
  local topY=14
  rank.Position=px(16,66)
  board.Position=px(16,66+48*s)
  local gap=20*s
  local pairW=168*s+gap+136*s
  local startX=w*.5-pairW*.5
  -- On narrow screens the centre pills would sit under the top-right buttons: drop them to the next row.
  if startX+pairW>w-185 then topY=66 startX=w-16-pairW end
  health.Position=px(startX,topY)
  timer.Position=px(startX+168*s+gap,topY)
  watching.Position=px(w*.5-160*s,h*.26)
  ctrlHint.Position=px(16,h-48*s)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout) layout()
 -- Hidden by default; toggle with Tab key or by clicking the rank pill
 local folded=true
 local entryCount=0
 local function toggleBoard()
  folded=not folded
  fx.present(board,(not folded) and entryCount>0,scales[board],rest)
 end
 local toggle=Instance.new("TextButton",rank) toggle.Size=UDim2.new(1,0,1,10) toggle.Position=px(0,-5) toggle.Text="" toggle.BackgroundTransparency=1
 fx.bind(toggle,toggleBoard)
 UserInputService.InputBegan:Connect(function(input,gpe)
  if gpe then return end
  if input.KeyCode==Enum.KeyCode.Tab then
   toggleBoard()
  elseif input.KeyCode==Enum.KeyCode.LeftControl or input.KeyCode==Enum.KeyCode.RightControl then
   mouseUnlocked=not mouseUnlocked
   UserInputService.MouseIconEnabled=mouseUnlocked
   ctrlLabel.Text=mouseUnlocked and "Lock Mouse" or "Unlock Mouse"
  end
 end)
 local elapsed=0
 local function update(m,dt)
  UserInputService.MouseIconEnabled=mouseUnlocked or race.watched()~=nil
  if not opened then
   opened=true board.Visible=false rank.Visible=true timer.Visible=true health.Visible=true ctrlHint.Visible=true
   for i,f in {rank,health,timer} do
    local s=scales[f] s.Scale=screenScale*.5
    task.delay(.06*(i-1),function() fx.tween(s,.32,{Scale=screenScale},Enum.EasingStyle.Back) end)
   end
  end
  local down=p:GetAttribute("Down")
  local shield=m and m:GetAttribute("Shield")
  bar.BackgroundColor3=hex(down and "1461a7" or shield and "76fff9" or "ffffff")
  badge.BackgroundColor3=hex(down and "e65160" or shield and "00aab8" or "1689ed")
  local state=arena:GetAttribute("Status") or ""
  seconds.Text=state:match("(%d+)s$") or "Practice"
  local racing=(arena:GetAttribute("Race") or "")~=""
  if racing then local t=race.time() seconds.Text=string.format("%d:%02d",math.floor(t/60),math.floor(t%60)) end
  seconds.TextSize=seconds.Text=="Practice" and 15 or 20
  local voting=arena:GetAttribute("Voting")
  -- While voting, sit just above the list of modes so the result stays readable.
  local h=gui.AbsoluteSize.Y
  watching.Position=px(gui.AbsoluteSize.X*.5-160*screenScale,voting and h*.2625-46*screenScale or h*.26)
  fx.present(watching,down and not racing or voting==true,scales[watching],rest)
  if down then
   local killer=game.Players:GetPlayerByUserId(p:GetAttribute("Killer") or 0)
   notice.Text="Watching "..(killer and killer.DisplayName or "arena").."   •   "..math.max(0,math.ceil((p:GetAttribute("RespawnAt") or 0)-workspace:GetServerTimeNow()))
  elseif voting then notice.Text=state end
  elapsed-=dt if elapsed>0 then return end elapsed=.18
  local mode=arena:GetAttribute("Mode")
  local stat=mode=="Combat Race" and "Gates" or mode=="Crown Chase" and "Held" or "KO"
  local entries={}
  for _,q in game.Players:GetPlayers() do
   if q:GetAttribute("Playing") then table.insert(entries,{q,q:GetAttribute(stat) or 0}) end
  end
  if racing then
   entries={}
   for i,row in race.order() do entries[i]={{UserId=row[1],DisplayName=row[2]},i,"Lap "..row[3]} end
  else table.sort(entries,function(a,b) if a[2]==b[2] then return a[1].UserId<b[1].UserId end return a[2]>b[2] end) end
  entryCount=#entries
  local my=1
  for i,row in entries do if row[1].UserId==p.UserId then my=i end end
  position.Text=my..(({"st","nd","rd"})[my] or "th").." / "..math.max(1,#entries)
  local showCount=math.min(#entries,MAX_ROWS)
  board.Size=px(222,6+29*showCount)
  fx.present(board,(not folded) and showCount>0,scales[board],rest)
  for i=1,MAX_ROWS do
   local row=rows[i]
   local entry=entries[i]
   row[1].Visible=entry~=nil
   if entry then
    row[1].Position=px(3,3+(i-1)*29)
    local own=entry[1].UserId==p.UserId
    row[1].BackgroundTransparency=own and .58 or .96
    row[2].Text=tostring(i) row[3].Text=entry[1].DisplayName row[4].Text=entry[3] and entry[3]:sub(5) or tostring(entry[2])
    row[3].TextColor3=hex(own and "ffed22" or "ffffff") row[4].TextColor3=row[3].TextColor3
   end
  end
 end
 return update
end