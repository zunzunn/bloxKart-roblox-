-- Round objectives and votes. Race gates follow the outside lane clockwise per MapConfig.
local MapConfig = require(game.ReplicatedStorage.MapConfig)
local V = Vector3.new
local modes = {"Free-for-all", "Team Battle", "Crown Chase", "Combat Race"}

local function create(arena, racers, initialCfg)
	local cfg = initialCfg or MapConfig.Default
	local gates = cfg.gates
	local crownPos = cfg.crownPos or V(0, 71, 0)
	local gameState = {mode = 1, red = 0, blue = 0}
	local g = gameState
	local votes = {}

	function g:setMap(newCfg)
		cfg = newCfg or MapConfig.Default
		gates = cfg.gates
		crownPos = cfg.crownPos or V(0, 71, 0)
	end

	function g:assign(r)
		local balance = 0
		for _, v in racers do
			if v ~= r and v.ready then balance += v.side == "Red" and 1 or -1 end
		end
		r.side = balance <= 0 and "Red" or "Blue"
		r.model:SetAttribute("Side", self.mode == 2 and r.side or "")
		r.p:SetAttribute("Side", r.side)
		r.gates = 0
		r.time = 0
		r.p:SetAttribute("Gates", 0)
		r.p:SetAttribute("Held", 0)
	end

	function g:reset(index)
		self.mode = index
		self.king = nil
		self.red = 0
		self.blue = 0
		self.finished = nil
		arena:SetAttribute("Mode", modes[index])
		arena:SetAttribute("Crown", 0)
		arena:SetAttribute("Red", 0)
		arena:SetAttribute("Blue", 0)
		local n = 0
		for _, r in racers do
			if r.ready then
				self:assign(r)
				r.side = n % 2 == 0 and "Red" or "Blue"
				n += 1
				r.model:SetAttribute("Side", index == 2 and r.side or "")
				r.p:SetAttribute("Side", r.side)
			end
		end
		table.clear(votes)
		for i = 1, 4 do arena:SetAttribute("Votes" .. i, 0) end
	end

	function g:vote(p, i)
		if typeof(i) ~= "number" or not modes[i] then return end
		votes[p] = i
		for k = 1, 4 do
			local n = 0
			for who, choice in votes do if racers[who] and choice == k then n += 1 end end
			arena:SetAttribute("Votes" .. k, n)
		end
	end

	function g:choose()
		local best, score = self.mode % 4 + 1, 0
		for i = 1, 4 do
			local n = 0
			for p, v in votes do if racers[p] and v == i then n += 1 end end
			if n > score then score = n; best = i end
		end
		return best
	end

	function g:grid(r)
		if self.mode ~= 4 or not r.ready then return end
		local a = gates[(r.gates + 7) % 8 + 1]
		local b = gates[r.gates % 8 + 1]
		local dir = (b - a).Unit
		r.pos = a + V(0, -.24, 0) + V(-dir.Z, 0, dir.X) * ((r.slot % 4 - 1.5) * 7) - dir * (math.floor(r.slot / 4) * 8)
		r.yaw = math.atan2(-dir.X, -dir.Z)
	end

	function g:enemy(a, b)
		return a ~= b and (self.mode ~= 2 or a.side ~= b.side)
	end

	function g:score(owner)
		if self.mode == 2 then
			if owner.side == "Red" then self.red += 1 else self.blue += 1 end
			arena:SetAttribute(owner.side, owner.side == "Red" and self.red or self.blue)
		end
	end

	function g:update(dt)
		if self.mode == 3 then
			if self.king and (self.king.dead or not racers[self.king.p]) then self.king = nil end
			if not self.king then
				for _, r in racers do
					if r.ready and not r.dead and (r.pos - crownPos).Magnitude < 9 then
						self.king = r
						break
					end
				end
			end
			local k = self.king
			arena:SetAttribute("Crown", k and k.p.UserId or 0)
			if k then
				k.time += dt
				k.p:SetAttribute("Held", math.floor(k.time))
			end
		elseif self.mode == 4 then
			for p, r in racers do
				if r.ready and not r.dead and not self.finished and (r.pos - gates[r.gates % 8 + 1]).Magnitude < 16 then
					r.gates += 1
					p:SetAttribute("Gates", r.gates)
					if r.gates >= 24 then self.finished = r end
				end
			end
		end
	end

	function g:result()
		if self.mode == 2 then
			return self.red == self.blue and "Draw!" or (self.red > self.blue and "Red wins!" or "Blue wins!")
		end
		local best, winner = -1, "Draw!"
		for p, r in racers do
			if r.ready then
				local score = self.mode == 4 and r.gates or self.mode == 3 and r.time or p:GetAttribute("KO")
				if score > best then
					best = score
					winner = p.DisplayName .. " wins!"
				elseif score == best then
					winner = "Draw!"
				end
			end
		end
		return winner
	end

	g:reset(1)
	return g
end

return create
