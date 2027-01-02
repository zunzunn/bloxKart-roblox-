-- The driver abilities: speed trails, traps, volleys, auras and tricks. Everything here runs on the server.
-- A kart's running effects live in r.fx (name -> end time) and reach clients as its "Effects" attribute, e.g. "Burn,Ghost".
-- Things left in the arena are invisible parts; each client draws the matching model from Abilities.
local V,C=Vector3.new,CFrame.new
local FLAT=V(1,0,1)
local PI=math.pi
local SLOWING={Burn=true,Petals=true,Monsters=true}
local BOOSTS={BurningRubber=2.4,FlowerPower=2.4,OffTheRopes=4,RollerDerby=4}
local TRAIL_GAP=6
-- ctx: racers, arena, rules, params (raycast), now(), live(), cfg(), tell(player,...), all(...), knockOut(by,victim,weapon,at)
return function(ctx)
 local racers,arena,rules,params=ctx.racers,ctx.arena,ctx.rules,ctx.params
 local powers={}
 local things,jobs={},{}
 local function has(r,name) return (r.fx[name] or 0)>ctx.now() end
 local function give(r,name,seconds) r.fx[name]=math.max(r.fx[name] or 0,ctx.now()+seconds) end
 local function look(r) return CFrame.Angles(0,r.yaw,0).LookVector end
 local function later(r,delay,fn) table.insert(jobs,{r=r,at=ctx.now()+delay,fn=fn}) end
 -- Karts that have finished a race can no longer be hit either.
 function powers.ghost(r) return r.finish~=nil or has(r,"Ghost") end

 local function rival(by,r)
  return ctx.live() and r.ready and not r.dead and ctx.now()>=r.safe and rules:enemy(by,r) and not powers.ghost(r)
 end
 local function notify(by,kind,r)
  if (r.noted or 0)>ctx.now() then return end
  r.noted=ctx.now()+.4
  if racers[by.p]==by then ctx.tell(by.p,"Hit",kind,r.pos) end
 end
 -- True when the effect lands. A shield stops it and tells the attacker.
 local function lands(by,r)
  if not rival(by,r) then return false end
  if ctx.now()<r.shield then notify(by,"Shield",r) return false end
  return true
 end
 local function inflict(by,r,name,seconds)
  if not lands(by,r) then return end
  if not has(r,name) then notify(by,"Knock",r) end
  give(r,name,seconds)
 end
 local function toss(by,r,push,up)
  if (r.tossed or 0)>ctx.now() or not lands(by,r) then return end
  r.tossed=ctx.now()+.9
  r.velocity+=push r.air=true r.up=up
  notify(by,"Knock",r)
 end

 local function floorAt(pos)
  local hit=workspace:Raycast(pos+V(0,3,0),V(0,-30,0),params)
  return hit and hit.Normal.Y>.45 and hit.Position,hit and hit.Normal
 end
 local function put(r,kind,cf,thing)
  local b=Instance.new("Part") b.Name=kind b.Size=Vector3.one b.Transparency=1
  b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false
  b.CFrame=cf b:SetAttribute("Owner",r.p.UserId) b:SetAttribute("Quiet",true)
  thing.r=r thing.part=b thing.kind=kind thing.expires=ctx.now()+thing.life
  things[thing]=true b.Parent=arena
 end
 -- Rests on the floor at an offset from the kart. Skipped over a pit or behind a wall.
 local function trap(r,kind,offset,lift,thing)
  local from=r.pos+V(0,1.6,0)
  local at=from+CFrame.Angles(0,r.yaw,0):VectorToWorldSpace(offset)
  if (at-from).Magnitude>.1 and workspace:Raycast(from,at-from,params) then at=from end
  local floor,normal=floorAt(at)
  if not floor then return end
  local forward=look(r) forward=(forward-normal*forward:Dot(normal)).Unit
  put(r,kind,CFrame.lookAt(floor+normal*lift,floor+normal*lift+forward,normal),thing)
 end
 local function fire(r,kind,velocity,thing)
  thing.v=velocity
  local at=r.pos+V(0,1.64,0)
  put(r,kind,CFrame.lookAt(at,at+velocity),thing)
 end
 -- Wrecks the kart it touched and sets others close by on fire.
 local function explode(thing,at,victim,radius)
  ctx.all("Shock",at,radius)
  if victim and lands(thing.r,victim) then ctx.knockOut(thing.r,victim,thing.weapon,at) end
  for _,r in racers do
   if r~=victim and (r.pos-at).Magnitude<radius then inflict(thing.r,r,"Burn",1.8) end
  end
 end

 ------------------------------------------------------------------ one function per ability
 local use={}
 function use.BurningRubber(r) give(r,"FireTrail",2.4) end
 function use.FlowerPower(r) give(r,"PetalTrail",2.4) end
 function use.OffTheRopes(r) give(r,"Ropes",4) end
 function use.RollerDerby(r) give(r,"Derby",4) end
 function use.DanceFever(r) give(r,"Disco",4.5) end
 function use.Ghost(r) give(r,"Ghost",5) end
 function use.LiftOff(r) give(r,"Hover",4) end
 function use.Autopilot(r) give(r,"Autopilot",5.5) r.autoGate=nil end
 function use.BallBlaster(r)
  for i=0,4 do later(r,i*.14,function()
   local dir=CFrame.Angles(0,r.yaw+PI+(i%3-1)*.2,0).LookVector
   fire(r,"BeachBall",dir*62+V(0,20,0),{life=5,gravity=62,bounce=true,reach=4.9,touch=function(t,victim)
    toss(r,victim,t.v*FLAT*.35,42) return true
   end})
  end) end
 end
 function use.CarrotCannon(r)
  for i=0,5 do later(r,i*.1,function()
   local pose=r.model.PrimaryPart.CFrame
   local dir=(pose*CFrame.Angles(0,(i%3-1)*.05,0)).LookVector
   fire(r,"Carrot",dir*(112+math.max(0,r.velocity:Dot(dir))*.4),{life=1.7,reach=4.4,weapon="CarrotCannon",
    touch=function(t,victim,at) explode(t,at,victim,9) return true end,
    wall=function(t,at) explode(t,at,nil,9) end})
  end) end
 end
 function use.JunkTrunk(r)
  for i=0,2 do later(r,i*.28,function()
   trap(r,"JunkBomb",V((i-1)*2.6,0,6.2),1.15,{life=14,reach=4.6,weapon="JunkTrunk",
    touch=function(t,victim,at) explode(t,at,victim,15) return true end})
  end) end
 end
 function use.PumpkinPatch(r)
  for i=0,4 do
   local splat=i%2==1
   trap(r,splat and "SplatPumpkin" or "Pumpkin",V((i-2)*4.6,0,7+(i%2)*4.5),1.1,{life=14,reach=4.4,weapon="PumpkinPatch",
    touch=function(t,victim,at)
     if splat then inflict(r,victim,"Splat",3.5) ctx.all("Impact",at) else explode(t,at,victim,11) end
     return true
    end})
  end
 end
 function use.TikiHex(r)
  for i=-1,1 do
   trap(r,"Tiki",V(i*7,0,8),3,{life=12,reach=5,touch=function(_,victim) inflict(r,victim,"Hex",3.5) end})
  end
 end
 function use.MonsterHead(r)
  local function release(t,at)
   ctx.all("Impact",at)
   for _,o in racers do if (o.pos-at).Magnitude<34 then inflict(r,o,"Monsters",4) end end
  end
  fire(r,"MonsterHead",look(r)*82,{life=2.6,reach=6,homing=true,wall=release,ended=release,
   touch=function(t,_,at) release(t,at) return true end})
 end
 function use.BassDrop(r)
  ctx.all("Shock",r.pos,46,"5ad1ff")
  for _,o in racers do
   local away=(o.pos-r.pos)*FLAT
   if o~=r and away.Magnitude<46 and math.abs(o.pos.Y-r.pos.Y)<9 then
    toss(r,o,(away.Magnitude>.1 and away.Unit or Vector3.xAxis)*(34-away.Magnitude*.4),46-away.Magnitude*.25)
   end
  end
 end
 local function progress(r)
  if ctx.cfg().track then return r.dist or 0 end
  local gates=ctx.cfg().gates
  return r.gates*1000-(r.pos-gates[r.gates%8+1]).Magnitude
 end
 function use.Warp(r)
  local buggy=ctx.cfg().track~=nil
  local race=rules.mode==4 or buggy
  local best,target=math.huge,nil
  for _,o in racers do
   if rival(r,o) then
    local to=(o.pos-r.pos)*FLAT
    local score=race and progress(o)-progress(r) or to.Magnitude
    local ahead=race and score>0 or not race and to.Magnitude>.1 and look(r):Dot(to.Unit)>.35
    if ahead and score<best then best=score target=o end
   end
  end
  local from=r.pos
  if target then
   if not lands(r,target) then return end
   for _,key in {"pos","yaw","velocity","up","air","dist","ts","tp","lane","laneT"} do r[key],target[key]=target[key],r[key] end
   -- Race places swap too, otherwise the gates in between would be missed.
   if race and not buggy then
    r.gates,target.gates=target.gates,r.gates
    r.p:SetAttribute("Gates",r.gates) target.p:SetAttribute("Gates",target.gates)
   end
   r.aim=nil target.aim=nil r.autoGate=nil target.autoGate=nil
   notify(r,"Knock",target)
  else
   -- Nobody ahead: jump as far forward as there is clear floor.
   local dir=look(r)
   local hit=workspace:Spherecast(r.pos+V(0,3,0),2,dir*48,params)
   for distance=hit and math.max(0,hit.Distance-4) or 48,8,-4 do
    local floor=floorAt(r.pos+dir*distance)
    if floor and math.abs(floor.Y-r.pos.Y)<6 then r.pos=floor+V(0,.76,0) break end
   end
  end
  ctx.all("Warp",from,r.pos)
 end

 -- Starts an ability. Returns false when the name is not one of these.
 function powers.use(r,name)
  if not use[name] then return false end
  if BOOSTS[name] then r.boost=math.max(r.boost,BOOSTS[name]) end
  use[name](r)
  ctx.all("Cast",name,r.pos,r.p.UserId)
  return true
 end

 ------------------------------------------------------------------ autopilot
 local function open(r,yaw)
  local dir=CFrame.Angles(0,yaw,0).LookVector
  local hit=workspace:Spherecast(r.pos+V(0,2.6,0),1.6,dir*22,params)
  if hit and hit.Normal.Y<.5 then return false end
  return workspace:Raycast(r.pos+dir*13+V(0,6,0),V(0,-18,0),params)~=nil
 end
 local function autopilot(r)
  if ctx.cfg().track then r.boost=math.max(r.boost,.1) return ctx.steer(r) end
  local gates=ctx.cfg().gates
  if rules.mode==4 then r.autoGate=r.gates%8+1
  elseif not r.autoGate then
   local best=math.huge
   for i,g in gates do
    local to=(g-r.pos)*FLAT
    local cost=to.Magnitude*(1.6-look(r):Dot(to.Magnitude>.1 and to.Unit or look(r)))
    if to.Magnitude>20 and cost<best then best=cost r.autoGate=i end
   end
  elseif ((gates[r.autoGate]-r.pos)*FLAT).Magnitude<20 then r.autoGate=r.autoGate%8+1 end
  local to=gates[r.autoGate]-r.pos
  local wanted=math.atan2(-to.X,-to.Z)
  for _,turn in {0,.35,-.35,.7,-.7,1.1,-1.1,1.6,-1.6} do
   if open(r,wanted+turn) then wanted+=turn break end
  end
  local off=(wanted-r.yaw+PI)%(2*PI)-PI
  if math.abs(off)<.3 then r.boost=math.max(r.boost,.1) end
  return math.abs(off)>1 and .55 or 1,math.clamp(-off*2.4,-1,1)
 end

 ------------------------------------------------------------------ every frame
 -- Runs the drive step with the kart's effects applied, leaving the driver's own input untouched.
 function powers.drive(r,step)
  local t,s=r.t,r.s
  if has(r,"Autopilot") then r.t,r.s=autopilot(r) end
  if has(r,"Dance") then r.s=math.sin(ctx.now()*5.2+r.slot) end
  r.hover=has(r,"Hover")
  r.slowed=false
  for name in SLOWING do if has(r,name) then r.slowed=true end end
  local cf,fell=step()
  r.t,r.s=t,s
  local names={}
  for name,ends in r.fx do if ends>ctx.now() then table.insert(names,name) else r.fx[name]=nil end end
  table.sort(names)
  local list=table.concat(names,",")
  if list~=r.fxSent then r.fxSent=list r.model:SetAttribute("Effects",list) end
  if fell then return cf,fell end
  if has(r,"Disco") then
   for _,o in racers do
    if o~=r and (o.pos-r.pos).Magnitude<40 then inflict(r,o,"Dance",.6) end
   end
  end
  local fiery=has(r,"FireTrail")
  if (fiery or has(r,"PetalTrail")) and not r.air and (not r.trailAt or (r.pos-r.trailAt).Magnitude>TRAIL_GAP) then
   r.trailAt=r.pos
   trap(r,fiery and "Flames" or "Blossom",V(0,0,5),.1,{life=4.5,reach=4.2,touch=function(_,victim)
    inflict(r,victim,fiery and "Burn" or "Petals",1.4)
   end})
  end
  return cf,fell
 end
 -- Two karts bumping. Returns true when they should pass through each other.
 function powers.bump(a,b)
  if powers.ghost(a) or powers.ghost(b) then return true end
  for _,pair in {{a,b},{b,a}} do
   local by,r=pair[1],pair[2]
   if has(by,"Derby") and not by.dead and lands(by,r) then
    ctx.knockOut(by,r,"RollerDerby",r.pos)
   elseif has(by,"Ropes") then
    local away=(r.pos-by.pos)*FLAT
    toss(by,r,(away.Magnitude>.1 and away.Unit or look(by))*30,52)
   end
  end
  return a.dead~=nil or b.dead~=nil
 end
 local function remove(thing) things[thing]=nil thing.part:Destroy() end
 local function move(t,dt)
  if t.homing then
   local best,aim=100,nil
   for _,r in racers do
    local to=r.pos+V(0,1.6,0)-t.part.Position
    if rival(t.r,r) and to.Magnitude<best and to.Magnitude>.1 and t.v.Unit:Dot(to.Unit)>.3 then best=to.Magnitude aim=to.Unit end
   end
   if aim then t.v=t.v.Unit:Lerp(aim,math.min(1,dt*5)).Unit*82 end
  end
  t.v-=V(0,(t.gravity or 0)*dt,0)
  local from=t.part.Position
  local step=t.v*dt
  local radius=t.bounce and 1.3 or .6
  local hit=workspace:Spherecast(from,radius,step,params)
  local to=hit and from+step.Unit*hit.Distance or from+step
  if hit and t.bounce then
   t.v-=hit.Normal*t.v:Dot(hit.Normal)*1.82
   to+=hit.Normal*.05
  elseif hit then
   t.part.CFrame=C(to) return from,to,true
  end
  t.part.CFrame=CFrame.lookAt(to,to+t.v)
  return from,to,false
 end
 function powers.update(dt)
  local now=ctx.now()
  for i=#jobs,1,-1 do
   local job=jobs[i]
   if now>=job.at then
    table.remove(jobs,i)
    if racers[job.r.p]==job.r and not job.r.dead then job.fn() end
   end
  end
  for t in table.clone(things) do
   if not things[t] then continue end
   local from=t.part.Position
   local to,wall=from,false
   if t.v then from,to,wall=move(t,dt) end
   local done=false
   for _,r in racers do
    if rival(t.r,r) then
     local centre=r.pos+V(0,1.55,0)
     local path=to-from
     local near=from+path*math.clamp((centre-from):Dot(path)/math.max(.001,path:Dot(path)),0,1)
     local gap=centre-near
     -- Traps are judged along the floor, so a kart in the air clears them.
     local touching=t.v and gap.Magnitude<t.reach or not t.v and (gap*FLAT).Magnitude<t.reach and math.abs(gap.Y)<4
     if touching and t.touch(t,r,near) then done=true break end
    end
   end
   if not done and wall then done=true if t.wall then t.wall(t,to) end end
   if not done and now>=t.expires then done=true if t.ended then t.ended(t,to) end end
   if done or to.Y<(ctx.cfg().hazardY or 55) then remove(t) end
  end
 end
 function powers.clear()
  table.clear(jobs)
  for t in table.clone(things) do remove(t) end
 end
 return powers
end
