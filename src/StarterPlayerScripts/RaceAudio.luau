-- Turns kart state and server events into sound. Playback lives in AudioManager.
local Audio=require(script.Parent:WaitForChild("AudioManager"))
local TOP_SPEED=84
return function(p,arena,event)
 local engine,slide=Audio.loop("Engine"),Audio.loop("Slide")
 local lastLaunch=0
 local function playing() return p:GetAttribute("Playing")==true end
 event.OnClientEvent:Connect(function(kind,value)
  if not playing() then return end
  if kind=="Launch" or kind=="Power" then
   lastLaunch=os.clock() Audio.play(value)
  elseif kind=="Impact" or kind=="Shock" then
   -- Duck a blast that lands right on top of our own launch.
   Audio.playAt("Blast",value,110,os.clock()-lastLaunch<.32 and .5 or 1,kind=="Shock" and .78 or 1)
  elseif kind=="Flight" then Audio.play(value)
  elseif kind=="Hit" then Audio.play(value=="Shield" and "ShieldBlock" or "HitMarker")
  elseif kind=="Elim" and value.killer==p.UserId and value.victim~=p.UserId then Audio.play("Elimination") end
 end)
 -- Other drivers' weapons, heard from where they fire.
 arena.ChildAdded:Connect(function(shot)
  local owner=shot:GetAttribute("Owner")
  if not playing() or not owner or owner==p.UserId then return end
  Audio.playAt(shot:GetAttribute("Guided") and "Homing" or shot.Name,shot.Position,120,.7)
 end)
 arena:GetAttributeChangedSignal("Voting"):Connect(function()
  if playing() and arena:GetAttribute("Voting") then Audio.play("Reward") end
 end)
 local last,speed,weapon,down,stage,serial=nil,0,nil,false,0,nil
 local slideGain,boostGain=0,0
 return function(m,dt)
  local pos=m and m:GetPivot().Position
  local dead=p:GetAttribute("Down")==true
  local spawned=m and m:GetAttribute("SpawnSerial")
  if serial and spawned and spawned~=serial then last=nil Audio.play("Respawn") end
  serial=spawned or serial
  local measured=pos and last and math.min(TOP_SPEED,(pos-last).Magnitude/math.max(dt,.001)) or 0
  last=pos speed+=(measured-speed)*(1-math.exp(-6*dt))
  local now=m and not dead and m:GetAttribute("Drift") or 0
  local boosting=now>=4
  boostGain+=((boosting and 1 or 0)-boostGain)*(1-math.exp(-9*dt))
  if pos and not dead then
   engine(.16+.34*speed/TOP_SPEED+.1*boostGain,.70+speed*.013+.28*boostGain)
  else speed=0 engine(0,1) end
  local drifting=now>=1 and now<=3 and m:GetAttribute("Grounded")~=false
  slideGain+=((drifting and 1 or 0)-slideGain)*(1-math.exp(-16*dt))
  slide(slideGain<.025 and 0 or slideGain,.85+speed*.005+(now==3 and .16 or now==2 and .08 or 0))
  if now~=stage then
   if now==2 then Audio.play("DriftCharge") elseif now==3 then Audio.play("DriftCharge",1.15,1.4)
   elseif now==5 then Audio.play("MiniTurbo") end
   stage=now
  end
  local item=p:GetAttribute("Weapon") or ""
  if item~="" and weapon=="" and not down and pos then Audio.play("Pickup") end
  if dead and not down then Audio.play("Knockout") end
  weapon=item down=dead
 end
end
