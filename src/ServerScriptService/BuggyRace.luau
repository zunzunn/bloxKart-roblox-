-- Buggy Race: three laps round a track with computer drivers in the empty places.
-- Grid -> countdown -> race -> results -> next track, for as long as somebody is playing.
local Tracks=require(game.ReplicatedStorage.Tracks)
local MapConfig=require(game.ReplicatedStorage.MapConfig)
local V=Vector3.new
local FIELD=8                   -- karts on the grid
local COUNTDOWN,RESULTS=5,12
local GRACE=30                  -- seconds the others get once the first person finishes
local WATCH=45                  -- longest the computer drivers race on while the people who finished watch
local PI=math.pi
local DRIVERS={{"Sandy","CrabBuggy"},{"Coco","SharkFinRacer"},{"Turbo Tim","HotRod"},{"Mango","RubberDuckie"},{"Zippy","RetroF1"},{"Pebbles","MonsterTrucklet"},{"Waffles","PizzaDelivery"},{"Comet","JetTurbine"},{"Biscuit","ShoppingCart"},{"Nori","MiniSubmarine"}}
local FORWARD={Rocket=true,Homing=true,Cannon=true,Lob=true,Pulse=true,CarrotCannon=true,MonsterHead=true,Warp=true}
local BACKWARD={Mine=true,JunkTrunk=true,PumpkinPatch=true,TikiHex=true,BallBlaster=true}
-- ctx: racers, arena, now(), cfg(), load(cfg), clear(), spawn(r), addBot(id,name,kart), remove(r), fire(r), live(on)
return function(ctx)
 local racers,arena=ctx.racers,ctx.arena
 local race={state=nil}
 local goAt,ends,publish,places=0,nil,0,0
 local watching=false -- every person has finished and only computer drivers are still racing
 local random=Random.new()
 local function track() return ctx.cfg().track and Tracks[ctx.cfg().track] end
 local function set(state) race.state=state arena:SetAttribute("Race",state or "") end
 local function field() local l={} for _,r in racers do if r.ready then table.insert(l,r) end end return l end
 local function humans() local n=0 for _,r in racers do if r.ready and not r.bot then n+=1 end end return n end
 function race.on() return track()~=nil end
 function race.frozen() return race.state=="Countdown" end

 -- Called by every respawn: the grid before the start, otherwise wherever the kart had got to.
 function race.place(r)
  local t=track()
  local side=0
  if race.state=="Countdown" or not r.dist then
   local i=r.grid or FIELD
   r.dist=-16*(1+math.floor((i-1)/2)) side=i%2==1 and 12 or -12
  end
  local s=r.dist%t.length
  if s>t.jump-4 and s<t.land+10 then s=t.land+10 end
  r.pos,r.yaw=Tracks.at(t,s,side)
  r.ts=s r.tp=r.pos r.lane=nil r.plan=nil r.slow=0 r.pad=nil
 end
 local function fill()
  local used,n={},#field()
  for _,r in racers do if r.bot then used[r.p.UserId]=true end end
  local pool={} for i in DRIVERS do if not used[-i] then table.insert(pool,i) end end
  random:Shuffle(pool)
  while n<FIELD and #pool>0 do
   local i=table.remove(pool)
   local r=ctx.addBot(-i,DRIVERS[i][1],DRIVERS[i][2])
   r.skill=random:NextNumber(.9,.99) r.line=random:NextNumber(0,20) n+=1
  end
 end
 function race.begin()
  ctx.clear() ctx.live(false)
  -- Make room for people first, then fill up with computer drivers.
  local extra=#field()-FIELD
  for _,r in field() do if extra>0 and r.bot then ctx.remove(r) extra-=1 end end
  fill()
  local list=field() random:Shuffle(list)
  places=0 ends=nil watching=false goAt=ctx.now()+COUNTDOWN
  set("Countdown") arena:SetAttribute("GoAt",workspace:GetServerTimeNow()+COUNTDOWN)
  for i,r in list do
   r.grid=i r.dist=nil r.finish=nil r.skip=nil r.place=nil r.pace=1 r.dead=nil
   r.p:SetAttribute("KO",0) r.p:SetAttribute("Lap",1) r.p:SetAttribute("Finish",0)
   ctx.spawn(r)
  end
  arena:SetAttribute("Mode","Buggy Race") arena:SetAttribute("Status","Buggy Race") arena:SetAttribute("Practice",false) arena:SetAttribute("Voting",false)
  publish=0
 end
 -- Somebody joined. A race already running hands them the last computer driver's place.
 function race.join(r)
  if not race.state or race.state=="Countdown" or humans()<=1 then race.begin() return end
  local last
  for _,o in racers do if o.bot and not o.finish and (not last or o.dist<last.dist) then last=o end end
  r.dist=last and last.dist or 0 r.pace=1 r.finish=nil r.skip=nil r.place=nil
  r.p:SetAttribute("Lap",math.max(1,math.floor(r.dist/track().length)+1)) r.p:SetAttribute("Finish",0)
  if last and #field()>FIELD then ctx.remove(last) end
  ctx.spawn(r)
 end
 function race.stop()
  set(nil) ctx.live(false) arena:SetAttribute("Order","")
  for _,r in table.clone(racers) do if r.bot then ctx.remove(r) end end
 end

 -- Throttle and steering for a computer driver, a finished kart or the Autopilot item.
 function race.steer(r)
  local t=track()
  if not r.ts then return 1,0 end
  local speed=r.velocity.Magnitude
  local side=r.bot and 30*math.sin(r.ts/170+(r.line or 0)) or 0
  if r.bot and not r.plan then
   for _,c in t.cuts do
    if r.ts>c.from-110 and r.ts<c.from-90 and r.asked~=c then r.asked=c if random:NextNumber()<.35 then r.plan=c end end
   end
  elseif r.plan and r.ts>r.plan.to then r.plan=nil end
  if r.asked and math.abs(r.ts-r.asked.from)>200 then r.asked=nil end
  local to=Tracks.aim(t,r,20+speed*.32,side,r.plan)-r.pos
  local off=(math.atan2(-to.X,-to.Z)-r.yaw+PI)%(2*PI)-PI
  return math.abs(off)>1.1 and .5 or 1,math.clamp(-off*2.6,-1,1)
 end
 local function gap(a,b) return b.dist-a.dist end
 local function useItem(r)
  local w=r.p:GetAttribute("Weapon")
  if w=="" or not w then r.useAt=nil return end
  if not r.useAt then r.useAt=ctx.now()+random:NextNumber(1.2,4) r.giveUp=r.useAt+6 return end
  if ctx.now()<r.useAt then return end
  local good=not FORWARD[w] and not BACKWARD[w]
  for _,o in racers do
   if o~=r and o.ready and not o.dead and o.dist then
    local d=gap(r,o)
    if FORWARD[w] and d>8 and d<90 or BACKWARD[w] and d<-6 and d>-70 then good=true end
   end
  end
  if good or ctx.now()>r.giveUp then r.useAt=nil ctx.fire(r) end
 end
 -- Before a kart moves.
 function race.drive(r)
  if race.frozen() then r.t,r.s=0,0 return end
  if not (r.bot or r.finish) then return end
  r.t,r.s=race.steer(r) r.last=ctx.now()
  if r.finish then r.pace=.75 return end
  local best
  for _,o in racers do if o.ready and not o.bot and o.dist and (not best or o.dist>best) then best=o.dist end end
  -- Gently keeps the pack together.
  r.pace=math.clamp(r.skill+((best or r.dist)-r.dist)/1100,.82,1.06)
  useItem(r)
  r.slow=r.velocity.Magnitude<6 and (r.slow or 0)+1/60 or 0
  if r.slow>3 then ctx.spawn(r) end
 end
 -- After a kart moves: laps, boost pads and the finish.
 function race.moved(r)
  local t=track()
  if not r.ts then return end
  local step=(r.ts-r.dist+t.length/2)%t.length-t.length/2
  if math.abs(step)<t.length*.2 then r.dist+=step end
  r.back=step<-.02 and (r.back or 0)+1 or step>.02 and 0 or r.back or 0
  if not r.bot then
   local wrong=r.back>45
   if r.p:GetAttribute("WrongWay")~=wrong then r.p:SetAttribute("WrongWay",wrong) end
  end
  for i,s in t.boosts do
   if math.abs(r.ts-s)<7 and not r.lane and not r.air and (Tracks.at(t,s)-r.pos).Magnitude<11 then
    if r.pad~=i then r.pad=i r.boost=math.max(r.boost,1.2) end
   elseif r.pad==i and math.abs(r.ts-s)>20 then r.pad=nil end
  end
  local lap=math.clamp(math.floor(r.dist/t.length)+1,1,Tracks.Laps)
  if r.p:GetAttribute("Lap")~=lap and lap>(r.p:GetAttribute("Lap") or 0) then r.p:SetAttribute("Lap",lap) end
  if race.state=="Racing" and not r.finish and r.dist>=Tracks.Laps*t.length then
   places+=1 r.place=places r.finish=ctx.now()-goAt
   r.p:SetAttribute("Finish",places)
   if not r.bot and not ends then ends=ctx.now()+GRACE end
  end
 end
 local function order()
  local list={} for _,r in racers do if r.ready and r.dist then table.insert(list,r) end end
  table.sort(list,function(a,b)
   if a.place or b.place then return (a.place or 99)<(b.place or 99) end
   if a.dist==b.dist then return a.p.UserId<b.p.UserId end
   return a.dist>b.dist
  end)
  return list
 end
 function race.update(dt)
  if humans()==0 then if race.state then race.stop() end return end
  local now=ctx.now()
  if race.state=="Countdown" and now>=goAt then set("Racing") ctx.live(true) end
  if race.state=="Racing" then
   local people,anyone,stay=false,false,false
   for _,r in racers do
    if r.ready then
     if not r.finish then anyone=true if not r.bot then people=true end end
     if not r.bot and not r.skip then stay=true end
    end
   end
   if people then watching=false
   elseif not watching then watching=true ends=now+WATCH end
   if not anyone then ends=math.min(ends,now+3) elseif not people and not stay then ends=now end
   if ends and now>=ends then ctx.live(false) ctx.clear() ends=now+RESULTS set("Results") arena:SetAttribute("NextAt",workspace:GetServerTimeNow()+RESULTS) end
  elseif race.state=="Results" and now>=ends then
   -- The next race is on the other track.
   local i=table.find(MapConfig.Tracks,ctx.cfg()) or 1
   ctx.load(MapConfig.Tracks[i%#MapConfig.Tracks+1]) race.begin() return
  end
  publish-=dt
  if publish<=0 then
   publish=.15
   local rows={}
   for i,r in order() do rows[i]={r.p.UserId,r.p.DisplayName,math.clamp(math.floor(r.dist/track().length)+1,1,Tracks.Laps),r.finish and math.floor(r.finish*100)/100 or 0} end
   local text=game:GetService("HttpService"):JSONEncode(rows)
   if text~=race.sent then race.sent=text arena:SetAttribute("Order",text) end
  end
 end
 return race
end
