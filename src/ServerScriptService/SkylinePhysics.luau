-- Real-geometry raycast chassis: collides ONLY where actual solid map parts exist!
-- Drive freely under ramps, arches, and bridges; drive smoothly up/down every ramp and layer.
local MapConfig = require(game.ReplicatedStorage.MapConfig)
local Tracks = require(game.ReplicatedStorage.Tracks)
local V, abs, clamp = Vector3.new, math.abs, math.clamp
local radius = 3.15
local X, Z = Vector3.xAxis, Vector3.zAxis
local KART_H = 0.76 -- floor surface Y -> kart center Y offset

local cachedArena = nil
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.RespectCanCollide = true
rayParams.IgnoreWater = true

-- Handling. Speeds are studs per second.
local TOP_SPEED, REVERSE_SPEED, NITRO_SPEED = 60, 30, 84
local LAUNCH_ACCEL, CRUISE_ACCEL = 72, 32 -- strong off the line, easing towards top speed

local HOVER_HEIGHT, SLOWED = 6.5, .5 -- Lift Off's flying height; top speed left when burned, flowered or covered in monsters

local function getParams()
	local arena = workspace:FindFirstChild("FallArena")
	if arena and arena ~= cachedArena then
		cachedArena = arena
		rayParams.FilterDescendantsInstances = { arena }
	end
	return rayParams
end

local function contact(r, n, depth)
	r.pos += n * depth
	local impact = math.min(0, r.velocity:Dot(n))
	r.velocity -= n * impact * (impact < -12 and 1.29 or 1)
end

-- 8 radial horizontal rays at kart body height so open air underneath ramps/arches NEVER blocks!
local DIRS = {
	Vector3.new( 1, 0,  0),
	Vector3.new(-1, 0,  0),
	Vector3.new( 0, 0,  1),
	Vector3.new( 0, 0, -1),
	Vector3.new( 0.7071, 0,  0.7071),
	Vector3.new(-0.7071, 0,  0.7071),
	Vector3.new( 0.7071, 0, -0.7071),
	Vector3.new(-0.7071, 0, -0.7071),
}

local RAIL_PROBES = {
	V(-2.45, 0, -4.35), V(0, 0, -4.35), V(2.45, 0, -4.35),
	V(-2.65, 0, 4.3), V(0, 0, 4.3), V(2.65, 0, 4.3),
}

local function collide(r, cfg)
	if cfg.track then return Tracks.collide(Tracks[cfg.track], r, contact) end
	-- Outer stadium boundary safety clamp
	local limit = (cfg.half or 210) - radius
	if abs(r.pos.X) > limit then contact(r, -math.sign(r.pos.X) * X, abs(r.pos.X) - limit) end
	if abs(r.pos.Z) > limit then contact(r, -math.sign(r.pos.Z) * Z, abs(r.pos.Z) - limit) end

	if cfg.radius then
		local flat = V(r.pos.X, 0, r.pos.Z)
		if flat.Magnitude > cfg.radius then contact(r, -flat.Unit, flat.Magnitude - cfg.radius) end
	end

	local params = getParams()
	local origin = V(r.pos.X, r.pos.Y + 1.65, r.pos.Z)
	for _, dir in ipairs(DIRS) do
		local hit = workspace:Raycast(origin, dir * radius, params)
		if hit then
			-- Ignore gentle drivable ramp slopes (only collide with steep walls / pillars / sides!)
			if hit.Normal.Y < 0.52 then
				local hn = V(hit.Normal.X, 0, hit.Normal.Z)
				if hn.Magnitude > 0.05 then
					hn = hn.Unit
					local depth = radius - hit.Distance
					if depth > 0 then
						contact(r, hn, depth)
						origin = V(r.pos.X, r.pos.Y + 1.65, r.pos.Z)
					end
				end
			end
		end
	end
	-- The bumper corners extend beyond the circular chassis, especially at rail junctions.
	if cfg.id == "FallArena" then
		local facing = CFrame.Angles(0, r.yaw, 0)
		for _, offset in ipairs(RAIL_PROBES) do
			local delta = facing:VectorToWorldSpace(offset)
			local hit = workspace:Raycast(r.pos + V(0, .65, 0), delta, params)
			if hit and hit.Instance.Name:match("^Ramp_L0L1_") and
				(hit.Instance.Name:find("_Rail_") or hit.Instance.Name:find("_Cap")) then
				local normal = V(hit.Normal.X, 0, hit.Normal.Z)
				if normal.Magnitude > .1 then
					local n = normal.Unit
					local depth = (hit.Position - r.pos - delta):Dot(n)
					if depth > 0 then contact(r, n, depth) end
				end
			end
		end
	end
end

local function groundAt(pos, cfg, _t)
	local params = getParams()
	-- Cast from slightly above kart center down to find the exact physical surface underneath
	-- The tiny offset keeps the ray off mesh seams, which run exactly down the middle of some ramps.
	local origin = V(pos.X + .013, pos.Y + 3.4, pos.Z + .017)
	local hit = workspace:Raycast(origin, V(0, -11.5, 0), params)
	if hit and hit.Normal.Y >= 0.45 then
		local surfY = hit.Position.Y + KART_H
		-- Return exact slope normal horizontal direction for smooth ramp pitching
		local slopeDir = nil
		local slopeH = 0
		if hit.Normal.Y < 0.98 then
			slopeDir = V(-hit.Normal.X, 0, -hit.Normal.Z)
			if slopeDir.Magnitude > 0.01 then
				slopeDir = slopeDir.Unit
				slopeH = 3.0
			else
				slopeDir = nil
			end
		end
		return surfY, slopeDir, slopeH
	end
	return nil, nil, 0
end

local function floorUnder(r, cfg, t)
	if cfg.track then return Tracks.ground(Tracks[cfg.track], r) end
	return groundAt(r.pos, cfg, t)
end

local function onPad(pos, cfg)
	for _, pd in cfg.pads or {} do
		local baseY = pd.baseY or 70.0
		if abs(pos.X - pd.x) < pd.hx and abs(pos.Z - pd.z) < pd.hz and abs(pos.Y - (baseY + KART_H)) < 2.2 then
			return pd
		end
	end
	return nil
end

local function step(r, dt, cfg, t)
	local grip = r.air and not r.hover and 0 or 1
	local gripScale = cfg.gripScale or 1.0
	local speed = r.velocity.Magnitude
	r.boost = math.max(0, (r.boost or 0) - dt)
	r.tap = math.max(0, (r.tap or 0) - dt)
	r.sliding = not r.air and abs(r.speed) > (gripScale < 0.8 and 18 or 28) and abs(r.s) > .48
	local turbo = r.boost > 0
	local fraction = clamp((speed - 1) / 54, 0, 1)
	local rate = 3.05 * fraction * (1.65 - .65 * fraction)
	local reverse = r.velocity:Dot(CFrame.Angles(0, r.yaw, 0).LookVector) < 0
	local throttle = clamp(abs(r.t), 0, 1)
	local targetSteer = .48 + .52 * throttle
	local current = r.coastSteer or targetSteer
	r.coastSteer = speed <= 1 and targetSteer or current + (targetSteer - current) * (1 - math.exp(-10 * dt))
	local turn = r.s * (reverse and -1 or 1) * rate * r.coastSteer * (r.tap > 0 and throttle > .5 and 1.34 or 1) * (r.air and not r.hover and .28 or 1)
	r.yaw -= turn * dt

	local forward = CFrame.Angles(0, r.yaw, 0).LookVector
	local along = r.velocity:Dot(forward)
	local slip = r.velocity - forward * along
	local braking = along * r.t < 0
	local target = r.t * (r.t < 0 and REVERSE_SPEED or (turbo or r.hover) and NITRO_SPEED or TOP_SPEED) * (r.slowed and SLOWED or 1) * (cfg.track and r.pace or 1)
	local cruise = LAUNCH_ACCEL + (CRUISE_ACCEL - LAUNCH_ACCEL) * clamp(abs(along) / TOP_SPEED, 0, 1)
	local accel = braking and 125 or r.t == 0 and 40 or turbo and 155 or cruise
	local drive = clamp((target - along) * 3.6, -accel, accel)
	local latGrip = (r.sliding and 6.45 or 10.5) * gripScale * grip
	r.velocity += forward * drive * grip * dt - slip * (1 - math.exp(-latGrip * dt))
	if r.velocity.Magnitude > NITRO_SPEED then r.velocity = r.velocity.Unit * NITRO_SPEED end

	local oldGround, oldDir, oldH = floorUnder(r, cfg, t)
	r.pos += r.velocity * dt
	collide(r, cfg)
	r.speed = r.velocity:Dot(forward)

	local ground, dir = floorUnder(r, cfg, t)
	local pad = onPad(r.pos, cfg)
	if not r.air and pad and not r.onPad and speed > 10 then
		r.air = true
		r.up = pad.up
		if pad.dir then
			-- Directional pads throw the kart at their target whichever way it drove on.
			r.velocity = pad.dir * 60
			r.aim = math.atan2(-pad.dir.X, -pad.dir.Z)
		end
	end
	r.onPad = pad ~= nil

	-- Drop naturally into air when driving off a platform ledge or launching off a ramp crest
	if not r.air and oldGround and (not ground or ground < oldGround - 1.8) then
		r.air = true
		r.up = (oldDir and oldH > 1.8) and math.max(0, r.velocity:Dot(oldDir) * .56) or 0
	end

	if not r.air then r.aim = nil end
	if r.aim then
		r.yaw += ((r.aim - r.yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-6 * dt))
	end

	if r.hover then
		-- Float over whatever is below, staying under any deck above.
		local height = ground and ground + HOVER_HEIGHT or r.pos.Y
		local roof = workspace:Raycast(r.pos + V(0, 1, 0), V(0, 11, 0), getParams())
		if roof then height = math.max(ground or r.pos.Y, math.min(height, roof.Position.Y - 4.2)) end
		r.air = true
		r.up = clamp((height - r.pos.Y) * 6, -24, 30)
		r.pos += V(0, r.up * dt, 0)
	elseif r.air then
		r.up -= 67 * dt
		local y = r.pos.Y + r.up * dt
		if ground and y <= ground then
			r.up = 0
			r.air = false
			y = ground
		end
		r.pos = V(r.pos.X, y, r.pos.Z)
	elseif ground then
		r.pos = V(r.pos.X, ground, r.pos.Z)
	else
		r.air = true
		r.up = 0
	end

	local pitch = r.air and clamp(r.up * .009, -.22, .24) or dir and forward:Dot(dir) * .22 or 0
	r.pitch += (pitch - r.pitch) * (1 - math.exp(-15 * dt))
	r.roll += (-turn * r.speed * .00072 - r.roll) * (1 - math.exp(-10 * dt))
end

return function(r, dt, cfg, t)
	cfg = cfg or MapConfig.Default
	t = t or 0
	local steps = math.max(1, math.ceil(dt * 120))
	for i = 1, steps do step(r, dt / steps, cfg, t) end
	-- 0 none, 1 drifting, 4 nitro
	r.stage = r.boost > 0 and 4 or r.sliding and 1 or 0
	local fell = r.pos.Y < (cfg.hazardY or 55) or cfg.track ~= nil and Tracks.fell(Tracks[cfg.track], r)
	return CFrame.new(r.pos) * CFrame.Angles(0, r.yaw, 0) * CFrame.Angles(r.pitch, 0, r.roll), fell
end
