return function(p,arena,event)
 local service=game:GetService("SoundService")
 local bus=Instance.new("SoundGroup",service) bus.Name="KartMix"
 local eq=Instance.new("EqualizerSoundEffect",bus)
 eq.HighGain=0 eq.LowGain=0
 local dynamics=Instance.new("CompressorSoundEffect",bus)
 dynamics.Threshold=-8 dynamics.Ratio=3 dynamics.Attack=.008 dynamics.Release=.18 dynamics.GainMakeup=5
 local pools,loaded,previous={},{},{}
 local function add(key,id,gain)
  local pool=pools[key] or {} pools[key]=pool
  local s=Instance.new("Sound")
  s.Name=key..(#pool+1) s.SoundId=id:find(":") and id or "rbxassetid://"..id
  s.SoundGroup=bus s.Volume=gain s.Parent=bus
  table.insert(pool,{sound=s,gain=gain}) table.insert(loaded,s)
  return s
 end
 -- Per-clip levels compensate for differences in the source recordings.
 add("Rocket","96135146979061",0.516)
 add("Rocket","84020364203750",0.5640000000000001)
 add("Rocket","72810717949927",0.48)
 add("Homing","9126229255",0.28800000000000003)
 add("Homing","111254855668531",0.40800000000000003)
 add("Pulse","115842676995967",0.21599999999999997)
 add("Pulse","98057736053507",0.6960000000000001)
 add("Cannon","177172187",0.6000000000000001)
 add("Cannon","9119319842",1.044)
 add("Lob","114084372675009",0.492)
 add("Lob","136137302295080",0.252)
 add("Mine","135388655505998",0.744)
 add("Mine","73481731186697",0.708)
 add("Shield","138277374585498",0.324)
 add("Shield","135996502799215",0.276)
 add("Nitro","7993386297",0.756)
 add("Nitro","8388940512",0.72)
 add("Jump","6586979979",0.168)
 add("Jump","106984966606682",0.10799999999999998)
 add("Land","140520742498646",0.132)
 add("Land","138226184376147",0.132)
 add("Fall","119640843764660",0.20400000000000001)
 add("Slide","103723782639124",0.948)
 add("Slide","116688724116942",0.492)
 add("Blast","131585771931109",0.28800000000000003)
 add("Blast","91831872689971",0.168)
 add("Blast","101050781341924",0.28800000000000003)
 add("Pickup","rbxasset://sounds/electronicpingshort.wav",0.504)
 add("Score","rbxasset://sounds/button.wav",0.6000000000000001)
 add("Knockout","rbxasset://sounds/bass.wav",0.384)
 local motor=add("Engine","80317022777602",0) motor.Looped=true
 task.spawn(function() game.ContentProvider:PreloadAsync(loaded) end)
 local random=Random.new()
 local function choose(key)
  local pool=pools[key]
  if not pool then return end
  local options={}
  for _,v in pool do if v.sound.IsLoaded and v~=previous[key] then table.insert(options,v) end end
  local v=#options>0 and options[random:NextInteger(1,#options)] or previous[key]
  if v then previous[key]=v end
  return v
 end
 local function cue(key,level,rate)
  local v=choose(key) if not v then return end
  local s=v.sound
  if s.IsPlaying then s:Stop() end
  s.PlaybackSpeed=(rate or 1)*random:NextNumber(.968,1.032)
  s.Volume=v.gain*(level or 1) s.TimePosition=0 s:Play()
 end
 local lastBlast,lastLaunch,lastAir=0,0,0
 event.OnClientEvent:Connect(function(kind,value)
  if not p:GetAttribute("Playing") then return end
  local now=os.clock()
  if kind=="Launch" or kind=="Power" then
   lastLaunch=now cue(value)
  elseif kind=="Impact" or kind=="Shock" then
   local dist=(workspace.CurrentCamera.CFrame.Position-value).Magnitude
   if dist<105 and now-lastBlast>.2 then
    lastBlast=now
    cue("Blast",(1-dist/110)*(now-lastLaunch<.32 and .42 or 1),kind=="Shock" and .76 or .98)
   end
  elseif kind=="Flight" and now-lastAir>.12 then
   lastAir=now cue(value,1,value=="Jump" and 1.21 or value=="Fall" and .97 or .85)
  end
 end)
 local last,vel,weapon,ko,down=nil,0,nil,0,false
 local slide,slideGain=nil,0
 return function(m,dt)
  local pos=m and m:GetPivot().Position
  local dead=p:GetAttribute("Down")
  local speed=pos and last and math.min(78,(pos-last).Magnitude/math.max(dt,.001)) or 0
  last=pos vel+=(speed-vel)*(1-math.exp(-6*dt))
  local drifting=m and not dead and m:GetAttribute("Drift")==1 and m:GetAttribute("Grounded")~=false
  if pos and not dead then
   if motor.IsLoaded and not motor.IsPlaying then motor:Play() end
   motor.Volume=.16+.34*vel/78 motor.PlaybackSpeed=.70+vel*.013
  else motor:Stop() vel=0 end
  if drifting and not slide then
   slide=choose("Slide")
   if slide then
    local s=slide.sound s.Volume=0 s.Looped=true s.TimePosition=0 s:Play()
   end
  end
  if slide then
   slideGain+=((drifting and 1 or 0)-slideGain)*(1-math.exp(-16*dt))
   slide.sound.Volume=slide.gain*slideGain
   slide.sound.PlaybackSpeed=.85+vel*.005
   if not drifting and slideGain<.025 then slide.sound:Stop() slide=nil slideGain=0 end
  end
  local item=p:GetAttribute("Weapon") or ""
  if item~="" and weapon=="" and not down and pos then cue("Pickup",1,1.46) end
  local score=p:GetAttribute("KO") or 0
  if score>ko then cue("Score",1,1.25) end
  if dead and not down then cue("Knockout") end
  weapon=item ko=score down=dead
 end
end