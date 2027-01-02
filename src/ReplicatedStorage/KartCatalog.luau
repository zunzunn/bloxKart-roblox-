-- Every kart a player can pick. Karts differ in looks only: they all drive the same.
-- To add one, put its model in ReplicatedStorage.KartModels (front towards -Z, "Chassis" as PrimaryPart,
-- Head / Jet / Rack attributes for the driver, exhaust and item positions) and list it here.
-- Its wheels only roll if their parts have the attributes described in Wheels.
local Karts={
 {id="Classic",name="Blox Racer",blurb="The original!"},
 {id="MonsterTruck",name="Monster Truck",blurb="Big wheels, big grin"},
 {id="HotRod",name="Hot Rod",blurb="Loud, purple, proud"},
 {id="TankKart",name="Tank Kart",blurb="Small tank, tough look"},
 {id="Formula",name="Formula",blurb="Dressed for the podium"},
 {id="RubberDuckie",name="Rubber Duckie",blurb="Quack quack, coming through"},
 {id="SharkFinRacer",name="Shark Fin",blurb="All teeth, no brakes"},
 {id="CrabBuggy",name="Crab Buggy",blurb="Drives forwards, honest"},
 {id="CandyRocket",name="Candy Rocket",blurb="Sugar powered"},
 {id="JetTurbine",name="Jet Turbine",blurb="Cleared for take-off"},
 {id="MiniSubmarine",name="Mini Submarine",blurb="Better on dry land"},
 {id="PropPlane",name="Prop Plane",blurb="Wings for show"},
 {id="PizzaDelivery",name="Pizza Delivery",blurb="Hot in thirty minutes"},
 {id="ShoppingCart",name="Shopping Cart",blurb="It does not pull to the left"},
 {id="BumperCar",name="Bumper Car",blurb="Built to be bumped"},
 {id="SeashellRoadster",name="Seashell Roadster",blurb="Straight from the beach"},
 {id="RetroF1",name="Retro F1",blurb="Old school speed"},
 {id="StreetRod",name="Street Rod",blurb="Orange, with a big blower"},
 {id="MonsterTrucklet",name="Monster Trucklet",blurb="Small truck, tall tires"},
 {id="PushbackTug",name="Pushback Tug",blurb="Borrowed from the Hangar"},
 {id="BaggageHauler",name="Baggage Hauler",blurb="Please collect your bags"},
}
local models=game.ReplicatedStorage:WaitForChild("KartModels")
local byId={}
for _,kart in Karts do byId[kart.id]=kart end
return {
 List=Karts,ById=byId,Default="Classic",
 create=function(id) return models:WaitForChild(byId[id] and id or "Classic"):Clone() end,
}
