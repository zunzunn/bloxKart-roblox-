-- Every kart a player can pick. Karts differ in looks only: they all drive the same.
-- To add one, put its model in ReplicatedStorage.KartModels (front towards -Z, "Chassis" as PrimaryPart,
-- Head / Jet / Rack attributes for the driver, exhaust and item positions) and list it here.
local Karts={
 {id="Classic",name="Blox Racer",blurb="The original!"},
 {id="MonsterTruck",name="Monster Truck",blurb="Big wheels, big grin"},
 {id="HotRod",name="Hot Rod",blurb="Loud, purple, proud"},
 {id="TankKart",name="Tank Kart",blurb="Small tank, tough look"},
 {id="Formula",name="Formula",blurb="Dressed for the podium"},
}
local models=game.ReplicatedStorage:WaitForChild("KartModels")
local byId={}
for _,kart in Karts do byId[kart.id]=kart end
return {
 List=Karts,ById=byId,Default="Classic",
 create=function(id) return models:WaitForChild(byId[id] and id or "Classic"):Clone() end,
}
