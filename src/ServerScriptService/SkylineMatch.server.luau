local Players = game.Players
local rs = game.ReplicatedStorage
local input = rs.KartInput
local MapConfig = require(rs.MapConfig)
local Liveries = require(rs.Liveries)
local Abilities = require(rs.Abilities)
local arena = workspace:WaitForChild("FallArena")

local currentCfg = MapConfig.Default
local applyLighting = require(rs.MapLighting)
local Catalog = require(rs.KartCatalog)
-- Keep world-space driving bounds and spawns aligned with the roof in Team Create.
if arena:FindFirstChild("Roof") then
	local shift = Vector3.new(0, 34, 0) - arena.Roof.Position
	if shift.Magnitude > .001 then arena:PivotTo(arena:GetPivot() + shift) end
end
arena:SetAttribute("MapId", currentCfg.id)
arena:SetAttribute("MapName", currentCfg.name)
arena:SetAttribute("MapIndex", currentCfg.index)
applyLighting(arena, currentCfg)
arena:SetAttribute("Ready", true)

local V, C = Vector3.new, CFrame.new
local drive = require(script.Parent.SkylinePhysics)
local racers, shots, drops = {}, {}, {}
local rules = require(script.Parent.RooftopRules)(arena, racers, currentCfg)
local otherItems = table.clone(Abilities.Order)
table.remove(otherItems, table.find(otherItems, "Shield"))
local function rollPickup()
	if math.random(100) <= 14 then return "Shield" end
	return otherItems[math.random(#otherItems)]
end
local MAX_RACERS = 12
local HIT_RADIUS = 5.1 -- forgiving: the kart body is roughly 2.5 wide by 4.4 long from its centre
local PICKUP_RADIUS = 6.5
local race -- Buggy Race, set up further down
local active = false
local now, finish, again = 0, 0, 0

local function count()
	local n = 0
	for _, r in racers do if r.ready and not r.bot then n += 1 end end
	return n
end

-- One anchored assembly. Only the chassis moves over the network.
local function attach(kart, part)
 local root = kart.PrimaryPart
 if not part:IsA("BasePart") or part == root or part:FindFirstChild("KartJoint") then return end
 local joint = Instance.new("Weld")
 joint.Name = "KartJoint"
 joint.C0 = root.CFrame:ToObjectSpace(part.CFrame)
 joint.Part0, joint.Part1 = root, part
 part.CanCollide, part.CanTouch, part.Massless = false, false, true
 part.Anchored = false
 joint.Parent = part
end

-- Computer drivers are plain tables, so there is nobody to send their events to.
local function tell(p, ...)
	if typeof(p) == "Instance" then input:FireClient(p, ...) end
end

local function equip(r, w)
	r.p:SetAttribute("Weapon", w)
	local kart = r.model
	local old = kart:FindFirstChild("Loadout")
	if old then old:Destroy() end
	if w == "" or not r.ready then return end
	local kit = Abilities.create(w)
	kit.Name = "Loadout"
	kit.PrimaryPart = kit.Root
	kit:ScaleTo(w == "Mine" and .79 or .68)
	local rackAt = kart:GetAttribute("Rack")
	local offset = C(rackAt)
	if w == "Shield" or w == "Nitro" then offset *= CFrame.Angles(0, math.pi, 0) end -- face the driver's camera
	if w == "Mine" then offset *= CFrame.Angles(math.rad(-30), 0, 0) end
	kit:PivotTo(kart:GetPivot() * offset)
	kit:SetAttribute("Item", w)
	local rack = Instance.new("Part")
	rack.Name = "Mount"
	rack.Anchored = true
	rack.CanCollide = false
	rack.CanQuery = false
	rack.CanTouch = false
	rack.Color = Color3.fromHex("263154")
	rack.Material = Enum.Material.Metal
	rack.Size = V(.64, .95, .7)
	rack.CFrame = kart:GetPivot() * C(rackAt - V(0, 1.07, 0))
	rack.Parent = kit
	for _, part in kit:GetDescendants() do attach(kart,part) end
	kit.Parent = kart
end

local function spawnKart(r)
	local a = (r.slot % 2 * math.pi + math.floor(r.slot / 2) * math.pi / 4)
	if currentCfg.spawns and #currentCfg.spawns > 0 then
		r.pos = currentCfg.spawns[(r.slot % #currentCfg.spawns) + 1]
		local heading = currentCfg.headings and currentCfg.headings[(r.slot % #currentCfg.spawns) + 1]
		r.yaw = heading or math.atan2(r.pos.X, r.pos.Z)
		-- Past one kart per marked spawn, start a second row further ahead.
		if r.slot >= #currentCfg.spawns then
			r.pos += heading and CFrame.Angles(0, heading, 0).LookVector * 12 or (r.pos * V(1, 0, 1)).Unit * -12
		end
	else
		local sr = currentCfg.spawnRadius or (currentCfg.half * 0.74)
		r.pos = V(math.sin(a) * sr, currentCfg.floorY, math.cos(a) * sr)
		r.yaw = a
	end
	rules:grid(r)
	if currentCfg.track and r.ready then race.place(r) end
	r.shield = 0
	r.fx = {}
	r.fxSent = ""
	r.trailAt = nil
	r.tossed = nil
	r.model:SetAttribute("Effects", "")
	r.model:SetAttribute("Shield", false)
	r.flight = nil
	r.model:SetAttribute("Grounded", true)
	r.onPad = false
	r.aim = nil
	r.tap = 0
	r.released = nil
	r.sliding = false
	r.boost = 0
	r.model:SetAttribute("Drift", 0)
	r.velocity = Vector3.zero
	r.air = false
	r.pitch = 0
	r.roll = 0
	r.speed = 0
	r.up = 0
	r.safe = now + 2
	r.dead = nil
	local startCF = C(r.pos) * CFrame.Angles(0, r.yaw, 0)
 if r.ready then
  for _,part in r.model:GetDescendants() do attach(r.model,part) end
  r.model.PrimaryPart.CFrame = startCF
  r.model:SetAttribute("DrivePose",startCF)
  r.model:SetAttribute("SpawnSerial",(r.model:GetAttribute("SpawnSerial") or 0)+1)
 else
  r.model:PivotTo(startCF)
 end
	r.model.Parent = r.ready and arena or not r.bot and r.p or nil
	r.model:SetAttribute("Entered", r.ready == true)
	equip(r, currentCfg.track and "" or "Rocket")
	r.p:SetAttribute("Killer", 0)
	r.p:SetAttribute("Down", false)
end

local function buildKart(p, id)
	local m = Catalog.create(id)
	m.Name = "Kart_" .. p.UserId
	m:SetAttribute("Kart", id)
	return m
end

-- Puts a big-headed copy of the player's avatar in the seat and hides the real character.
local function seatDriver(r, c)
	local head = c:WaitForChild("Head", 10)
	if not head or racers[r.p] ~= r then return end
	local root = c:WaitForChild("HumanoidRootPart", 10)
	if not root or racers[r.p] ~= r then return end
	root.Anchored = true
	root.CFrame = C(0, 45, 0)
	local m = r.model
	local face = head:Clone()
	for _, o in face:GetDescendants() do
		if o:IsA("JointInstance") or o:IsA("Constraint") or o:IsA("LuaSourceContainer") then o:Destroy() end
		if o:IsA("Decal") then o.Transparency = 0 end
	end
	if m:FindFirstChild("Driver") then m.Driver:Destroy() end
	face.Name = "Driver"
	face.Transparency = 0
	face.Anchored = true
	face.CanCollide = false
	face.Size *= 1.65
	face.CFrame = m:GetPivot() * C(m:GetAttribute("Head"))
	if r.ready then attach(m, face) end
	face.Parent = m
	local function hat(a)
		if not a:IsA("Accessory") or r.model ~= m then return end
		local h = a:FindFirstChild("Handle")
		local att = h and h:FindFirstChildOfClass("Attachment")
		local target = att and head:FindFirstChild(att.Name)
		if not target then return end
		local copy = h:Clone()
		for _, obj in copy:GetDescendants() do
			if obj:IsA("JointInstance") or obj:IsA("Constraint") or obj:IsA("LuaSourceContainer") then obj:Destroy() end
		end
		copy.Transparency = 0
		copy.Anchored = true
		copy.CanCollide = false
		copy.Name = "Hat"
		local mesh = copy:FindFirstChildOfClass("SpecialMesh")
		if mesh then mesh.Scale *= 1.65 else copy.Size *= 1.65 end
		local offset = target.CFrame * att.CFrame:Inverse()
		copy.CFrame = face.CFrame * C(offset.Position * 1.65) * offset.Rotation
		if r.ready then attach(m, copy) end
		copy.Parent = face
	end
	r.wearHat = hat
	for _, a in c:GetChildren() do hat(a) end
	if r.hidden == c then return end
	r.hidden = c
	local function hide(o)
		if o:IsA("BasePart") or o:IsA("Decal") then o.Transparency = 1 end
	end
	c.ChildAdded:Connect(function(a) if r.wearHat then r.wearHat(a) end end)
	for _, o in c:GetDescendants() do hide(o) end
	c.DescendantAdded:Connect(hide)
end

local function join(p)
	if racers[p] then return end
	local slot = 0
	local used = {}
	for _, r in racers do used[r.slot] = true end
	while used[slot] do slot += 1 end
	p:SetAttribute("Full", slot >= MAX_RACERS)
	if slot >= MAX_RACERS then return end
	local r = {model = buildKart(p, Catalog.Default), p = p, slot = slot, t = 0, s = 0, last = -1, fire = 0}
	racers[p] = r
	p:SetAttribute("KO", 0)
	spawnKart(r)
	local function driver(c) seatDriver(r, c) end
	p.CharacterAdded:Connect(driver)
	if p.Character then task.spawn(driver, p.Character) end
end

Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do task.spawn(join, p) end
Players.PlayerRemoving:Connect(function(p)
	local r = racers[p]
	if r then
		r.model:Destroy()
		racers[p] = nil
		-- Hand the free slot to anyone still waiting for one.
		for _, waiting in Players:GetPlayers() do
			if waiting ~= p and not racers[waiting] then join(waiting) end
		end
	end
end)

local trialStart
local reset
local powers

local function clear()
	for b in shots do b:Destroy() end
	table.clear(shots)
	powers.clear()
end

-- Use the arena's solid surfaces, including after a map swap. Karts and shots are noncollidable.
local shotParams = RaycastParams.new()
shotParams.FilterType = Enum.RaycastFilterType.Include
shotParams.FilterDescendantsInstances = {arena}
shotParams.RespectCanCollide = true
shotParams.IgnoreWater = true

-- Takes a kart out for three seconds and credits whoever did it.
local function knockOut(by, r, weapon, at)
	local p, owner = r.p, by.p
	p:SetAttribute("Killer", owner.UserId)
	local out = currentCfg.track and 1.8 or 3 -- a race gets you going again sooner
	p:SetAttribute("RespawnAt", workspace:GetServerTimeNow() + out)
	r.dead = now + out
	r.model.Parent = nil
	p:SetAttribute("Down", true)
	if racers[owner] then
		rules:score(by)
		owner:SetAttribute("KO", owner:GetAttribute("KO") + 1)
	end
	input:FireAllClients("Elim", {
		killer = owner.UserId, killerName = owner.DisplayName, killerSide = by.side,
		victim = p.UserId, victimName = p.DisplayName, victimSide = r.side,
		weapon = weapon, position = r.pos,
	})
	local fx = Instance.new("Explosion")
	fx.BlastPressure = 0
	fx.DestroyJointRadiusPercent = 0
	fx.Position = at
	fx.Parent = workspace
end

powers = require(script.Parent.Powers)({
	racers = racers, arena = arena, rules = rules, params = shotParams, knockOut = knockOut,
	now = function() return now end,
	live = function() return active end,
	cfg = function() return currentCfg end,
	tell = function(p, ...) if typeof(p) == "Instance" then input:FireClient(p, ...) end end,
	steer = function(r) return race.steer(r) end,
	all = function(...) input:FireAllClients(...) end,
})

local function sweepShot(start, delta, radius, launching)
	if delta.Magnitude < .0001 then return start, false end
	local hit = workspace:Spherecast(start, radius, delta, shotParams)
	-- A sphere already touching a surface at launch can miss it.
	if not hit then
		if not launching then return start + delta, false end
		hit = workspace:Raycast(start, delta, shotParams)
		if not hit then return start + delta, false end
		return start + delta.Unit * math.max(0, hit.Distance - radius), true
	end
	return start + delta.Unit * hit.Distance, true
end

local function clearPath(from, to)
	return not workspace:Raycast(from, to - from, shotParams)
end

local function blocked(v)
 for _,deck in currentCfg.platforms do
  if v.Y >= deck.topY-deck.thickness and v.Y<=deck.topY and math.abs(v.X-deck.x)<deck.hw and math.abs(v.Z-deck.z)<deck.hh then return true end
 end
	for _, vt in currentCfg.vents do
		if v.Y >= vt.baseY and v.Y < vt.topY and math.abs(v.X - vt.x) < vt.hw + 1.2 and math.abs(v.Z - vt.z) < vt.hh + 1.2 then
			return true
		end
	end
	return false
end

local function surfaceHeightAt(origin)
 if currentCfg.id~="FallArena" then
  local params=RaycastParams.new()
  params.FilterType=Enum.RaycastFilterType.Include
  params.FilterDescendantsInstances={arena}
  params.RespectCanCollide=true
  local hit=workspace:Raycast(origin+V(0,2,0),V(0,-45,0),params)
  if hit then return hit.Position.Y+.44,hit.Normal end
 end
	for _, vt in currentCfg.vents do
		if origin.Y >= vt.baseY and math.abs(origin.X - vt.x) < vt.hw and math.abs(origin.Z - vt.z) < vt.hh then
			return vt.topY + 0.25, Vector3.yAxis
		end
	end
	for _, rm in currentCfg.ramps do
		local dx, dz = origin.X - rm.x, origin.Z - rm.z
		if math.abs(dx) <= rm.hx and math.abs(dz) <= rm.hz then
			local progress = rm.dirX ~= 0 and ((dx * rm.dirX + rm.hx) / (rm.hx * 2)) or ((dz * rm.dirZ + rm.hz) / (rm.hz * 2))
			progress = math.clamp(progress, 0, 1)
			local slope = rm.maxH / (rm.dirX ~= 0 and rm.hx * 2 or rm.hz * 2)
			local up = (Vector3.yAxis - V(rm.dirX, 0, rm.dirZ) * slope).Unit
			local height=rm.baseY + progress * rm.maxH
			if origin.Y >= height - 2 then return height+.44, up end
		end
	end
	for _,deck in currentCfg.platforms do
  if origin.Y >= deck.topY-1 and math.abs(origin.X-deck.x)<=deck.hw and math.abs(origin.Z-deck.z)<=deck.hh then
   return deck.topY+.44,Vector3.yAxis
  end
 end
 return 70.44, Vector3.yAxis
end

reset = function(index)
	clear()
	trialStart = nil
	arena:SetAttribute("Trial", 0)
	rules:reset(index or rules.mode)
	arena:SetAttribute("Voting", false)
	for box in drops do
		if box.Parent then
			box.Transparency = 0
			for _, g in box:GetChildren() do
				if g:IsA("SurfaceGui") then g.Enabled = true end
			end
		end
	end
	table.clear(drops)
	for p, r in racers do
		p:SetAttribute("KO", 0)
		spawnKart(r)
	end
end

local function loadMap(chosen)
 local copy=game.ServerStorage.Maps[chosen.id]:Clone()
 arena:SetAttribute("Ready",false)
 clear()
 table.clear(drops)
 for _,child in arena:GetChildren() do
  if not child.Name:match("^Kart_") then child:Destroy() end
 end
 for _,child in copy:GetChildren() do child.Parent=arena end
 copy:Destroy()
 currentCfg=chosen
 rules:setMap(chosen)
 applyLighting(arena,chosen)
 arena:SetAttribute("MapName",chosen.name)
 arena:SetAttribute("MapIndex",chosen.index)
 arena:SetAttribute("MapId",chosen.id)
 arena:SetAttribute("Ready",true)
end

local function handle(p, t, s, fire)
	local r = racers[p]
	if not r then return end
	if t == "Kart" and not r.ready and typeof(s) == "string" and Catalog.ById[s] then
		if r.model:GetAttribute("Kart") == s then return end
		r.model:Destroy()
		r.model = buildKart(p, s)
		spawnKart(r)
		if p.Character then task.spawn(seatDriver, r, p.Character) end
		return
	end
	if t == "Paint" and not r.ready and typeof(s) == "number" then
		Liveries.apply(r.model, s)
		return
	end
	if t == "Play" and not r.ready then
  local chosen=typeof(s)=="string" and MapConfig.ById[s] or nil
  if count()==0 and chosen and chosen~=currentCfg then
   local raced=currentCfg.track
   loadMap(chosen)
   if raced and not chosen.track then reset(1) end
  end
  arena:SetAttribute("MapLocked",true)
		r.ready = true
		rules:assign(r)
		if currentCfg.track then race.join(r) else spawnKart(r) end
		r.model:SetAttribute("Entered", true)
		p:SetAttribute("Playing", true)
		return
	end
	if t == "Vote" and not currentCfg.track and r.ready and typeof(s) == "number" and (s == 1 or s == 2 or s == 3 or s == 4) then
		if again > now then
			rules:vote(p, s)
		elseif not active and count() == 1 and now >= (r.switch or 0) then
			r.switch = now + .35
			reset(s)
		end
		return
	end
	if t == "Skip" then if r.finish then r.skip = true end return end -- done watching the rest of a buggy race
	if again > now and not currentCfg.track then return end
	if r.finish or currentCfg.track and race.frozen() then r.last = now; return end
	if not r.ready or typeof(t) ~= "number" or typeof(s) ~= "number" or not (math.abs(t) <= 1 and math.abs(s) <= 1) then return end
	-- Packets can bunch up in one frame. Skip duplicates, but never one that carries a shot.
	if now - r.last < .015 and fire ~= true then return end
	if math.abs(r.t) > .5 and math.abs(t) < .1 then r.released = now end
	if math.abs(r.t) > .5 and math.abs(t) < .1 and r.released and now - r.released < .29 then
		r.tap = .17
		r.released = nil
	end
	r.last = now
	r.t = t
	r.s = s
	local w = p:GetAttribute("Weapon")
	if fire ~= true or r.dead or now < r.fire or w == "" then return end
	r.fire = now + .45
	equip(r, "")
	if w == "Shield" or w == "Nitro" then tell(p, "Power", w) end
	if w == "Shield" then r.shield = now + 5; r.model:SetAttribute("Shield", true); return end
	if w == "Nitro" then r.boost = 1.8; return end
	if powers.use(r, w) then tell(p, "Power", w); return end
	local mine = w == "Mine"
	local arc = w == "Lob" or w == "Cannon"
	-- Use the server chassis pose. Steering roll should not curve an arcing launch.
	local pose = r.model.PrimaryPart.CFrame
	local dir = pose.LookVector
	local launchUp = dir:Cross(Vector3.yAxis).Unit:Cross(dir)
	local lift = w == "Lob" and 39 or w == "Cannon" and 17 or 0
	local speed = mine and 0 or w == "Lob" and 54 or w == "Cannon" and 78 or w == "Pulse" and 155 or 105
	local velocity = dir * speed + launchUp * lift
	local b = Instance.new("Part")
	b.Name = mine and "Mine" or arc and w or w == "Pulse" and "Pulse" or "Rocket"
	b.Anchored = true
	b.CanCollide = false
	b.Shape = Enum.PartType.Ball
	b.Material = Enum.Material.Neon
	b.Color = mine and Color3.fromRGB(255, 30, 80) or Color3.fromRGB(255, 170, 20)
	b.Size = mine and V(3, 1, 3) or V(1.4, 1.4, 4)
	local origin = r.pos + dir * (mine and -4.7 or 4)
	if mine then
		local rearHit = workspace:Raycast(r.pos, origin - r.pos, shotParams)
		if rearHit and math.abs(rearHit.Normal.Y) < .6 then
			origin = r.pos - dir * math.max(0, rearHit.Distance - 1.5)
		end
		local my, up = surfaceHeightAt(origin)
		origin = V(origin.X, my, origin.Z)
		local tangent = (dir - up * dir:Dot(up)).Unit
		b.CFrame = CFrame.lookAt(origin, origin + tangent, up)
	else
		origin += launchUp * 1.64
	end
	if arc then
		b.Color = w == "Lob" and Color3.fromRGB(255, 86, 20) or Color3.fromRGB(65, 195, 255)
		b.Size = Vector3.one * 2.6
	elseif w == "Pulse" then
		b.Size = V(.8, .8, 3)
		b.Color = Color3.fromRGB(255, 238, 95)
	end
	-- Check the offset from the kart before exposing the shot to clients.
	local launchHit = false
	if not mine then
		local start = r.pos + launchUp * 1.64
		origin, launchHit = sweepShot(start, origin - start, b.Size.X * .5, true)
		b.CFrame = CFrame.lookAt(origin, origin + velocity)
	end
	b:SetAttribute("Guided", w == "Homing")
	b:SetAttribute("Owner", p.UserId)
	b.Parent = arena
	tell(p, "Launch", w)
	shots[b] = {
		r = r,
		guided = w == "Homing",
		weapon = w,
		launchHit = launchHit,
		gravity = arc and 94 or 0,
		v = velocity,
		expires = now + (mine and 18 or 2.6),
	}
end
input.OnServerEvent:Connect(handle)


local function tickKart(p, r, dt)
	if r.dead then
		if now >= r.dead then spawnKart(r) end
		return
	end
	if now >= r.shield and r.model:GetAttribute("Shield") then r.model:SetAttribute("Shield", false) end
	if now - r.last > .4 then r.t = 0; r.s = 0 end
	if currentCfg.track then race.drive(r) end
	local cf, fell = powers.drive(r, function() return drive(r, dt, currentCfg, now) end)
	if fell then
		spawnKart(r)
		return
	end
	r.model.PrimaryPart.CFrame = cf
 r.model:SetAttribute("DrivePose",cf)
	if currentCfg.track then race.moved(r) end
	local phase = r.hover and "Jump" or r.air and (r.up > 0 and "Jump" or "Fall") or nil
	if phase ~= r.flight then
		r.model:SetAttribute("Grounded", not r.air)
		tell(p, "Flight", phase or "Land")
		r.flight = phase
	end
	local stage = r.stage
	if r.model:GetAttribute("Drift") ~= stage then r.model:SetAttribute("Drift", stage) end
	local dropFolder = arena:FindFirstChild("Drops")
	if dropFolder and p:GetAttribute("Weapon") == "" then
		for _, box in dropFolder:GetChildren() do
			if not drops[box] and (box.Position - r.pos).Magnitude < PICKUP_RADIUS then
				drops[box] = now + 4
				box.Transparency = 1
				for _, g in box:GetChildren() do
					if g:IsA("SurfaceGui") then g.Enabled = false end
				end
				equip(r, rollPickup())
				break
			end
		end
	end
end

-- A computer driver: a table that answers to the same calls as a Player.
local function addBot(id, name, kart)
	local values = {}
	local p = {UserId = id, DisplayName = name}
	function p:SetAttribute(key, value) values[key] = value end
	function p:GetAttribute(key) return values[key] end
	local r = {bot = true, ready = true, p = p, slot = 100 - id, t = 0, s = 0, last = now, fire = 0, side = "Red", gates = 0, time = 0}
	r.model = buildKart(p, kart)
	local m = r.model
	local face = Instance.new("Part")
	face.Name = "Driver"
	face.Shape = Enum.PartType.Ball
	face.Size = Vector3.one * 2.1
	face.Color = Color3.fromHex(({"ffd9a8", "c98a5b", "8d5a3b", "f2b98a"})[-id % 4 + 1])
	face.Material = Enum.Material.SmoothPlastic
	face.Anchored = true
	face.CanCollide = false
	face.CFrame = m:GetPivot() * C(m:GetAttribute("Head"))
	local smile = Instance.new("Decal", face)
	smile.Texture = "rbxasset://textures/face.png"
	smile.Face = Enum.NormalId.Front
	local helmet = Instance.new("Part")
	helmet.Name = "Hat"
	helmet.Size = V(2.5, 1.9, 2.5)
	Instance.new("SpecialMesh", helmet).MeshType = Enum.MeshType.Sphere
	helmet.Color = Color3.fromHSV(-id * .137 % 1, .75, 1)
	helmet.Material = Enum.Material.SmoothPlastic
	helmet.Anchored = true
	helmet.CanCollide = false
	helmet.CFrame = face.CFrame * C(0, .55, .22)
	helmet.Parent = face
	face.Parent = m
	racers[p] = r
	p:SetAttribute("Weapon", "")
	return r
end

race = require(script.Parent.BuggyRace)({
	racers = racers, arena = arena,
	now = function() return now end,
	cfg = function() return currentCfg end,
	load = loadMap,
	clear = function() clear(); table.clear(drops); for _, box in arena.Drops:GetChildren() do box.Transparency = 0 end end,
	spawn = spawnKart,
	addBot = addBot,
	remove = function(r) racers[r.p] = nil; r.model:Destroy() end,
	fire = function(r) handle(r.p, r.t, r.s, true) end,
	live = function(on) active = on; rules.mode = 1; again = 0; finish = now + 1e6 end,
})

game:GetService("RunService").Heartbeat:Connect(function(dt)
	now += dt
	dt = math.min(dt, .05)
	local n = count()
 if n==0 and arena:GetAttribute("MapLocked") then arena:SetAttribute("MapLocked",false) end
	if currentCfg.track then
		race.update(dt)
	else
	if n < 2 and (active or again > 0) then active = false; again = 0; reset() end
	if n >= 2 and not active and now >= again then
		local mode = again > 0 and rules:choose() or rules.mode
		active = true
		again = 0
		finish = now + 180
		reset(mode)
	elseif active and (now >= finish or rules.finished) then
		active = false
		again = now + 15
		clear()
		arena:SetAttribute("Result", rules:result())
		arena:SetAttribute("Voting", true)
	end
	arena:SetAttribute("Practice", n < 2)
	local status = arena:GetAttribute("Mode")
	if active then status ..= "  •  " .. math.ceil(finish - now) .. "s"
	elseif n < 2 then status = "Practice  •  " .. status
	else status = arena:GetAttribute("Result") .. "  •  Vote  " .. math.ceil(again - now) .. "s" end
	arena:SetAttribute("Status", status)
	if again > now then return end
	end
	if n == 1 and rules.mode == 4 then
		for p, r in racers do
			if r.ready then
				if not trialStart and (r.t ~= 0 or r.speed ~= 0) then trialStart = now end
				if trialStart then
					local elapsed = math.floor((now - trialStart) * 10) / 10
					arena:SetAttribute("Trial", elapsed)
					if rules.finished then
						p:SetAttribute("Best", math.min(elapsed, p:GetAttribute("Best") or math.huge))
						p:SetAttribute("LastRun", elapsed)
						reset(4)
					end
				end
			end
		end
	end
	rules:update(dt)
	local mbFolder = arena:FindFirstChild("MovingBridges")
	if mbFolder and currentCfg.movingBridges then
		for _, br in currentCfg.movingBridges do
			local alpha = (math.sin(now * br.speed + br.phase) + 1) * 0.5
			local bx = br.x0 + (br.x1 - br.x0) * alpha
			local bz = br.z0 + (br.z1 - br.z0) * alpha
			local bp = mbFolder:FindFirstChild(br.name)
			if bp then bp.CFrame = C(bx, br.topY - 1.1, bz) end
			local bt = mbFolder:FindFirstChild(br.name .. "_Trim")
			if bt then bt.CFrame = C(bx, br.topY - 0.25, bz) end
		end
	end
	for box, t in drops do
		if now >= t then
			drops[box] = nil
			if box.Parent then
				box.Transparency = 0
				for _, g in box:GetChildren() do
					if g:IsA("SurfaceGui") then g.Enabled = true end
				end
			end
		end
	end
	for p, r in racers do if r.ready then tickKart(p, r, dt) end end
	-- Equal-mass, non-damaging kart contacts.
	for _, a in racers do
		if not a.ready or a.dead then continue end
		for _, b in racers do
			if a.dead or b.slot <= a.slot or not b.ready or b.dead or math.abs(a.pos.Y - b.pos.Y) > 3 then continue end
			local delta = (a.pos - b.pos) * V(1, 0, 1)
			local d = delta.Magnitude
			if d < 5.95 and not powers.bump(a, b) then
				local n = d > .001 and delta.Unit or Vector3.xAxis
				local impulse = math.min(0, (a.velocity - b.velocity):Dot(n)) * .75
				a.velocity -= n * impulse
				b.velocity += n * impulse
				local push = n * ((5.95 - d) * .5)
				a.pos += push
				b.pos -= push
			end
		end
	end
	powers.update(dt)
	for b, h in shots do
		if h.guided then
			local best, target = 110, nil
			for _, r in racers do
				local diff = r.pos + V(0, 1.7, 0) - b.Position
				if r.ready and not r.dead and rules:enemy(h.r, r) and diff.Magnitude < best and diff.Magnitude > 0 and h.v.Unit:Dot(diff.Unit) > .5 then
					best = diff.Magnitude
					target = diff.Unit
				end
			end
			if target then
				h.v = h.v.Unit:Lerp(target, math.min(1, dt * 5)).Unit * 96
				b.CFrame = CFrame.lookAt(b.Position, b.Position + h.v)
			end
		end
		local prev = b.Position
		h.v -= V(0, h.gravity * dt, 0)
		local v, wallHit = prev, h.launchHit
		if not wallHit and b.Name ~= "Mine" then
			v, wallHit = sweepShot(prev, h.v * dt, b.Size.X * .5)
			b.CFrame = CFrame.lookAt(v, v + h.v)
		end
		local function distance(r)
			local center = r.pos + V(0, b.Name == "Mine" and 0 or 1.55, 0)
			local segment = v - prev
			local t = math.clamp((center - prev):Dot(segment) / math.max(.001, segment:Dot(segment)), 0, 1)
			local nearest = prev + segment * t
			local d = (center - nearest).Magnitude
			if d < HIT_RADIUS and not clearPath(nearest, center) then return math.huge end
			return d
		end
		local gone = now >= h.expires or math.max(math.abs(v.X), math.abs(v.Z)) > currentCfg.half or wallHit or (b.Name == "Mine" and blocked(v)) or v.Y < 70.0
		if active and not gone then
			for p, r in racers do
				if r.ready and rules:enemy(h.r, r) and not r.dead and not powers.ghost(r) and now >= r.safe and distance(r) < HIT_RADIUS then
					if now < r.shield then
						gone = true
						if racers[h.r.p] then tell(h.r.p, "Hit", "Shield", r.pos) end
						break
					end
					knockOut(h.r, r, h.weapon, v)
					gone = true
					break
				end
			end
		end
		if gone then
			if h.gravity > 0 then
				local radius = b.Name == "Lob" and 22 or 16
				for _, r in racers do
					if r.ready and not r.dead and not powers.ghost(r) and now >= r.shield and (r == h.r or rules:enemy(h.r, r)) then
						local d = (r.pos - v) * V(1, 0, 1)
						if d.Magnitude < radius and clearPath(v, r.pos + V(0, 1.55, 0)) then
							local force = 1 - d.Magnitude / radius
							r.velocity += (d.Magnitude > .01 and d.Unit or Vector3.xAxis) * 66 * force
							r.air = true
							r.up = 23 * force
							if r ~= h.r and racers[h.r.p] then tell(h.r.p, "Hit", "Knock", r.pos) end
						end
					end
				end
				input:FireAllClients("Shock", v, radius)
			elseif b.Name ~= "Mine" then
				input:FireAllClients("Impact", v)
			end
			shots[b] = nil
			b:Destroy()
		end
	end
end)
