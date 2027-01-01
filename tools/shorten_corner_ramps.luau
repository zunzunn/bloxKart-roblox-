-- Studio command-bar script, run once in Edit mode (safe to run again: it skips ramps already done).
-- Pulls the foot of each ground-level corner ramp 10 studs back towards its deck so karts fit between them.
local TOP,OLD,NEW=76.3,49,39 -- distance of the ramp top from the arena centre, then ramp length in studs
local RISE=14.7
local k=NEW/OLD
local History=game:GetService("ChangeHistoryService")
local id=History:TryBeginRecording("Shorten corner ramps")
local done=0
for _,root in {workspace.FallArena,game.ServerStorage.Maps.FallArena} do
 if root:GetAttribute("CornerRampsShortened") then continue end
 for _,o in root:GetDescendants() do
  local side=o.Name:match("^Ramp_L0L1_([NSEW])_")
  if not side or not o:IsA("BasePart") then continue end
  local alongX=side=="N" or side=="S"
  local p=o.Position
  local along=alongX and p.X or p.Z
  local moved=math.sign(along)*(TOP+(math.abs(along)-TOP)*k)
  local position=alongX and Vector3.new(moved,p.Y,p.Z) or Vector3.new(p.X,p.Y,moved)
  local cap=o.Name:find("_Cap")~=nil
  local rotation=o.CFrame.Rotation
  if o:IsA("MeshPart") then
   if not cap then o.Size*=alongX and Vector3.new(k,1,1) or Vector3.new(1,1,k) end
  elseif o:IsA("WedgePart") then o.Size*=Vector3.new(1,1,k)
  elseif not cap then
   -- Flat legacy parts are tilted to the slope, so turn them to the new one.
   local axis=o.Name:find("Rail") and "RightVector" or "LookVector"
   local old=o.CFrame[axis]
   local flat=(old*Vector3.new(1,0,1)).Unit
   local new=(flat*NEW+Vector3.new(0,math.sign(old.Y)*RISE,0)).Unit
   rotation=CFrame.fromAxisAngle(old:Cross(new).Unit,math.acos(math.clamp(old:Dot(new),-1,1)))*rotation
   if axis=="RightVector" then o.Size=Vector3.new(math.sqrt(NEW^2+RISE^2),o.Size.Y,o.Size.Z) end
  end
  o.CFrame=CFrame.new(position)*rotation
  done+=1
 end
 root:SetAttribute("CornerRampsShortened",true)
end
if id then History:FinishRecording(id,Enum.FinishRecordingOperation.Commit) end
return done.." parts adjusted"
