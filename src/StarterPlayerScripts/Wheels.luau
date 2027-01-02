-- Rolls a kart's wheels by the distance it really travels.
-- Every part that turns (tyre, rim, hub, lugs) has two attributes in kart space:
-- Hub, the centre of its wheel, and WheelRadius. The kart's WheelParts attribute is how many there are.
local LIMIT=math.rad(15) -- most a wheel turns per frame: past half a tread block it would seem to spin backwards
local fitted=setmetatable({},{__mode="k"})

local function fit(kart)
 local set=fitted[kart]
 local total=kart:GetAttribute("WheelParts") or 0
 if set and #set==total then return set end
 -- Parts can arrive a little after the kart itself, so look again until they are all here.
 local root=kart.PrimaryPart
 set={}
 for _,part in kart:GetDescendants() do
  local hub=part:GetAttribute("Hub")
  local joint=part:FindFirstChild("KartJoint")
  if hub and (joint or part.Anchored) then
   local rest=joint and joint.C0 or root.CFrame:ToObjectSpace(part.CFrame)
   table.insert(set,{part=part,joint=joint,axle=CFrame.new(hub),rest=CFrame.new(hub):Inverse()*rest,radius=part:GetAttribute("WheelRadius"),angle=0})
  end
 end
 fitted[kart]=set
 return set
end

-- distance: studs travelled since the last call, negative when reversing.
return function(kart,distance)
 local root=kart.PrimaryPart
 if not root then return end
 local still=math.abs(distance)<.002
 for _,wheel in fit(kart) do
  if not still then wheel.angle=(wheel.angle-LIMIT*math.tanh(distance/wheel.radius/LIMIT))%(2*math.pi) end
  local offset=wheel.axle*CFrame.Angles(wheel.angle,0,0)*wheel.rest
  if not wheel.joint then wheel.part.CFrame=root.CFrame*offset
  elseif not still then wheel.joint.C0=offset end
 end
end
