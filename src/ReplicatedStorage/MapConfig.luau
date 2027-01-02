-- Fall Arena. Blender (X,Y,Z) maps to (X,Z,-Y) at 3.5 studs per unit.
-- All coordinates are in world space with base deck around Y = 70.0 (kart floorY = 70.76).
local V = Vector3.new

local function vent(x, z, hw, hh, baseY, topY, driveable)
	local b = baseY or 70.0
	local t = topY or (b + 6.0)
	return {x = x, z = z, hw = hw or 10, hh = hh or 10, baseY = b, topY = t, groundY = t + 0.76, driveable = driveable ~= false}
end

local function plat(x, z, hw, hh, topY, thickness)
	return {x = x, z = z, hw = hw, hh = hh, topY = topY, thickness = thickness or 4}
end

local function pit(x, z, hw, hh)
	return {x = x, z = z, hw = hw, hh = hh}
end

local function ramp(x, z, hx, hz, dirX, dirZ, maxH, baseY)
	return {x = x, z = z, hx = hx, hz = hz, dirX = dirX, dirZ = dirZ, maxH = maxH or 2.8, baseY = baseY or 70.0}
end


local arena = {
 id="FallArena",name="Fall Arena",tag="FALL ARENA",index=1,half=210,floorY=70.76,
 lighting={ClockTime=15,Brightness=2.2,Ambient="ADACCB",OutdoorAmbient="CDDAFF",AtmosphereDensity=.21,CCSaturation=.08,CCContrast=.04,CCTint="FFF9F4"},
 crownPos=V(0,100.4,-50.75),
 spawns={}, gates={}, drops={}, pads={}, movingBridges={}, pits={},hazardY=55,
 platforms={}, ramps={}, vents={},
}
local function at(x,z,h) return V(x*3.5,70+h*3.5,z*3.5) end
for _,p in {{-30,-51},{30,-51},{51,-30},{51,30},{30,51},{-30,51},{-51,30},{-51,-30}} do
 table.insert(arena.spawns,at(p[1],p[2],0)+V(0,.76,0))
end
for _,p in {{0,-55},{56,-56},{55,0},{56,56},{0,55},{-56,56},{-55,0},{-56,-56}} do
 table.insert(arena.gates,at(p[1],p[2],0)+V(0,1,0))
end
table.insert(arena.platforms,plat(0,-126,77,28,84.7,5.6)) -- Deck_L1_N
table.insert(arena.vents,vent(-52.5,-126,5.632,5.775,70,79.45)) -- Deck_L1_N_Pillar_-15
table.insert(arena.vents,vent(52.5,-126,5.632,5.775,70,79.45)) -- Deck_L1_N_Pillar_15
table.insert(arena.vents,vent(0,-152.775,73.5,1.911,84.665,88.585)) -- Deck_L1_N_BackRail
table.insert(arena.platforms,plat(0,126,77,28,84.7,5.6)) -- Deck_L1_S
table.insert(arena.vents,vent(-52.5,126,5.632,5.775,70,79.45)) -- Deck_L1_S_Pillar_-15
table.insert(arena.vents,vent(52.5,126,5.632,5.775,70,79.45)) -- Deck_L1_S_Pillar_15
table.insert(arena.vents,vent(0,152.775,73.5,1.911,84.665,88.585)) -- Deck_L1_S_BackRail
table.insert(arena.platforms,plat(126,0,28,77,84.7,5.6)) -- Deck_L1_E
table.insert(arena.vents,vent(126,52.5,5.632,5.775,70,79.45)) -- Deck_L1_E_Pillar_-15
table.insert(arena.vents,vent(126,-52.5,5.632,5.775,70,79.45)) -- Deck_L1_E_Pillar_15
table.insert(arena.vents,vent(152.775,0,1.911,73.5,84.665,88.585)) -- Deck_L1_E_BackRail
table.insert(arena.platforms,plat(-126,0,28,77,84.7,5.6)) -- Deck_L1_W
table.insert(arena.vents,vent(-126,52.5,5.632,5.775,70,79.45)) -- Deck_L1_W_Pillar_-15
table.insert(arena.vents,vent(-126,-52.5,5.632,5.775,70,79.45)) -- Deck_L1_W_Pillar_15
table.insert(arena.vents,vent(-152.775,0,1.911,73.5,84.665,88.585)) -- Deck_L1_W_BackRail
table.insert(arena.platforms,plat(0,-50.75,64.05,13.3,99.4,5.25)) -- SkyBridge_N
table.insert(arena.platforms,plat(0,50.75,64.05,13.3,99.4,5.25)) -- SkyBridge_S
table.insert(arena.vents,vent(-50.75,50.75,8.019,8.225,70,96.6)) -- SkyTower_-1_-1
table.insert(arena.vents,vent(-50.75,50.75,10.255,10.15,77.07,80.43)) -- SkyTower_Seam1_-1_-1
table.insert(arena.vents,vent(-50.75,50.75,10.255,10.15,87.22,90.58)) -- SkyTower_Seam2_-1_-1
table.insert(arena.vents,vent(-52.85,52.85,7.067,7.175,96.586,109.214)) -- SkyCorner_Dome_-1_-1
table.insert(arena.vents,vent(-50.75,-50.75,8.019,8.225,70,96.6)) -- SkyTower_-1_1
table.insert(arena.vents,vent(-50.75,-50.75,10.255,10.15,77.07,80.43)) -- SkyTower_Seam1_-1_1
table.insert(arena.vents,vent(-50.75,-50.75,10.255,10.15,87.22,90.58)) -- SkyTower_Seam2_-1_1
table.insert(arena.vents,vent(-52.85,-52.85,7.067,7.175,96.586,109.214)) -- SkyCorner_Dome_-1_1
table.insert(arena.vents,vent(50.75,50.75,8.019,8.225,70,96.6)) -- SkyTower_1_-1
table.insert(arena.vents,vent(50.75,50.75,10.255,10.15,77.07,80.43)) -- SkyTower_Seam1_1_-1
table.insert(arena.vents,vent(50.75,50.75,10.255,10.15,87.22,90.58)) -- SkyTower_Seam2_1_-1
table.insert(arena.vents,vent(52.85,52.85,7.067,7.175,96.586,109.214)) -- SkyCorner_Dome_1_-1
table.insert(arena.vents,vent(50.75,-50.75,8.019,8.225,70,96.6)) -- SkyTower_1_1
table.insert(arena.vents,vent(50.75,-50.75,10.255,10.15,77.07,80.43)) -- SkyTower_Seam1_1_1
table.insert(arena.vents,vent(50.75,-50.75,10.255,10.15,87.22,90.58)) -- SkyTower_Seam2_1_1
table.insert(arena.vents,vent(52.85,-52.85,7.067,7.175,96.586,109.214)) -- SkyCorner_Dome_1_1
table.insert(arena.platforms,plat(50.75,0,13.3,37.45,99.4,5.25)) -- SkyBridge_E
table.insert(arena.platforms,plat(-50.75,0,13.3,37.45,99.4,5.25)) -- SkyBridge_W
table.insert(arena.ramps,ramp(0,-80.85,14.35,17.85,0,1,14.7,84.7)) -- Ramp_L1L2_N
table.insert(arena.ramps,ramp(0,80.85,14.35,17.85,0,-1,14.7,84.7)) -- Ramp_L1L2_S
table.insert(arena.ramps,ramp(80.85,0,17.85,14.35,-1,0,14.7,84.7)) -- Ramp_L1L2_E
table.insert(arena.ramps,ramp(-80.85,0,17.85,14.35,1,0,14.7,84.7)) -- Ramp_L1L2_W
table.insert(arena.ramps,ramp(-95.8,-140,19.5,11.9,1,0,14.7,70)) -- Ramp_L0L1_N_-1
table.insert(arena.ramps,ramp(-95.8,140,19.5,11.9,1,0,14.7,70)) -- Ramp_L0L1_S_-1
table.insert(arena.ramps,ramp(140,95.8,11.9,19.5,0,-1,14.7,70)) -- Ramp_L0L1_E_-1
table.insert(arena.ramps,ramp(-140,95.8,11.9,19.5,0,-1,14.7,70)) -- Ramp_L0L1_W_-1
table.insert(arena.ramps,ramp(95.8,-140,19.5,11.9,-1,0,14.7,70)) -- Ramp_L0L1_N_1
table.insert(arena.ramps,ramp(95.8,140,19.5,11.9,-1,0,14.7,70)) -- Ramp_L0L1_S_1
table.insert(arena.ramps,ramp(140,-95.8,11.9,19.5,0,1,14.7,70)) -- Ramp_L0L1_E_1
table.insert(arena.ramps,ramp(-140,-95.8,11.9,19.5,0,1,14.7,70)) -- Ramp_L0L1_W_1
table.insert(arena.vents,vent(168,-77,12.621,12.621,64.015,91.385)) -- BumperDonut_0
table.insert(arena.vents,vent(85.75,-85.75,13.86,13.86,70,79.8)) -- CornerPillow_0
table.insert(arena.vents,vent(85.75,-85.75,4.616,4.616,69.685,80.115)) -- CornerPillow_0_Seam
table.insert(arena.vents,vent(-168,-77,12.621,12.621,64.015,91.385)) -- BumperDonut_1
table.insert(arena.vents,vent(-85.75,-85.75,13.86,13.86,70,79.8)) -- CornerPillow_1
table.insert(arena.vents,vent(-85.75,-85.75,4.616,4.616,69.685,80.115)) -- CornerPillow_1_Seam
table.insert(arena.vents,vent(-168,77,12.621,12.621,64.015,91.385)) -- BumperDonut_2
table.insert(arena.vents,vent(-85.75,85.75,13.86,13.86,70,79.8)) -- CornerPillow_2
table.insert(arena.vents,vent(-85.75,85.75,4.616,4.616,69.685,80.115)) -- CornerPillow_2_Seam
table.insert(arena.vents,vent(168,77,12.621,12.621,64.015,91.385)) -- BumperDonut_3
table.insert(arena.vents,vent(85.75,85.75,13.86,13.86,70,79.8)) -- CornerPillow_3
table.insert(arena.vents,vent(85.75,85.75,4.616,4.616,69.685,80.115)) -- CornerPillow_3_Seam
table.insert(arena.vents,vent(-49,-180.25,14,4.9,70,79.1)) -- OuterPillow_N_-1
table.insert(arena.vents,vent(-49,-180.25,0.963,5.215,69.685,79.415)) -- OuterPillow_N_-1_Seam
table.insert(arena.vents,vent(-49,180.25,14,4.9,70,79.1)) -- OuterPillow_S_-1
table.insert(arena.vents,vent(-49,180.25,0.963,5.215,69.685,79.415)) -- OuterPillow_S_-1_Seam
table.insert(arena.vents,vent(180.25,49,4.9,14,70,79.1)) -- OuterPillow_E_-1
table.insert(arena.vents,vent(180.25,49,5.215,0.963,69.685,79.415)) -- OuterPillow_E_-1_Seam
table.insert(arena.vents,vent(-180.25,49,4.9,14,70,79.1)) -- OuterPillow_W_-1
table.insert(arena.vents,vent(-180.25,49,5.215,0.963,69.685,79.415)) -- OuterPillow_W_-1_Seam
table.insert(arena.vents,vent(49,-180.25,14,4.9,70,79.1)) -- OuterPillow_N_1
table.insert(arena.vents,vent(49,-180.25,0.963,5.215,69.685,79.415)) -- OuterPillow_N_1_Seam
table.insert(arena.vents,vent(49,180.25,14,4.9,70,79.1)) -- OuterPillow_S_1
table.insert(arena.vents,vent(49,180.25,0.963,5.215,69.685,79.415)) -- OuterPillow_S_1_Seam
table.insert(arena.vents,vent(180.25,-49,4.9,14,70,79.1)) -- OuterPillow_E_1
table.insert(arena.vents,vent(180.25,-49,5.215,0.963,69.685,79.415)) -- OuterPillow_E_1_Seam
table.insert(arena.vents,vent(-180.25,-49,4.9,14,70,79.1)) -- OuterPillow_W_1
table.insert(arena.vents,vent(-180.25,-49,5.215,0.963,69.685,79.415)) -- OuterPillow_W_1_Seam
table.insert(arena.vents,vent(-45.5,-126,4.606,4.725,84.7,97.3)) -- L1_Pylon_N_-1_Body
table.insert(arena.vents,vent(-45.5,126,4.606,4.725,84.7,97.3)) -- L1_Pylon_S_-1_Body
table.insert(arena.vents,vent(126,45.5,4.606,4.725,84.7,97.3)) -- L1_Pylon_E_-1_Body
table.insert(arena.vents,vent(-126,45.5,4.606,4.725,84.7,97.3)) -- L1_Pylon_W_-1_Body
table.insert(arena.vents,vent(45.5,-126,4.606,4.725,84.7,97.3)) -- L1_Pylon_N_1_Body
table.insert(arena.vents,vent(45.5,126,4.606,4.725,84.7,97.3)) -- L1_Pylon_S_1_Body
table.insert(arena.vents,vent(126,-45.5,4.606,4.725,84.7,97.3)) -- L1_Pylon_E_1_Body
table.insert(arena.vents,vent(-126,-45.5,4.606,4.725,84.7,97.3)) -- L1_Pylon_W_1_Body
table.insert(arena.vents,vent(157.642,-157.64,4.947,5.075,70,94.5)) -- CornerArch_0_LegL
table.insert(arena.vents,vent(185.358,-185.36,4.947,5.075,70,94.5)) -- CornerArch_0_LegR
table.insert(arena.vents,vent(-185.358,-185.36,4.947,5.075,70,94.5)) -- CornerArch_1_LegL
table.insert(arena.vents,vent(-157.642,-157.64,4.947,5.075,70,94.5)) -- CornerArch_1_LegR
table.insert(arena.vents,vent(-185.358,185.36,4.947,5.075,70,94.5)) -- CornerArch_2_LegL
table.insert(arena.vents,vent(-157.642,157.64,4.947,5.075,70,94.5)) -- CornerArch_2_LegR
table.insert(arena.vents,vent(157.642,157.64,4.947,5.075,70,94.5)) -- CornerArch_3_LegL
table.insert(arena.vents,vent(185.358,185.36,4.947,5.075,70,94.5)) -- CornerArch_3_LegR
table.insert(arena.drops,V(185.5,73.19,-126)) -- Pickup_L0_0_Pad
table.insert(arena.drops,V(-185.5,73.19,-126)) -- Pickup_L0_1_Pad
table.insert(arena.drops,V(-185.5,73.19,126)) -- Pickup_L0_2_Pad
table.insert(arena.drops,V(185.5,73.19,126)) -- Pickup_L0_3_Pad
table.insert(arena.drops,V(0,87.89,-126)) -- Pickup_L1_0_Pad
table.insert(arena.drops,V(0,87.89,126)) -- Pickup_L1_1_Pad
table.insert(arena.drops,V(126,87.89,0)) -- Pickup_L1_2_Pad
table.insert(arena.drops,V(-126,87.89,0)) -- Pickup_L1_3_Pad
table.insert(arena.drops,V(31.5,102.59,-50.75)) -- Pickup_L2_0_Pad
table.insert(arena.drops,V(-31.5,102.59,-50.75)) -- Pickup_L2_1_Pad
table.insert(arena.drops,V(-31.5,102.59,50.75)) -- Pickup_L2_2_Pad
table.insert(arena.drops,V(31.5,102.59,50.75)) -- Pickup_L2_3_Pad
local volcano={
 id="VolcanoArena",name="Volcano Arena",tag="VOLCANO",index=2,half=210,floorY=70.76,hazardY=55,
 lighting={ClockTime=17,Brightness=2,Ambient="967887",OutdoorAmbient="C99E89",AtmosphereDensity=.21,CCSaturation=.03,CCContrast=.06,CCTint="FFE8D9"},
 spawns={},gates={},pads={},vents={},platforms={},ramps={},pits={},drops={},movingBridges={},crownPos=V(26,100.4,26)
}
for _,p in {{-46,-31},{46,31},{31,-46},{-31,46},{-31,-46},{31,46},{46,-31},{-46,31}} do
 table.insert(volcano.spawns,at(p[1],p[2],0)+V(0,.76,0))
end
for _,p in {{0,-52.5},{51,-51},{52.5,0},{51,51},{0,52.5},{-51,51},{-52.5,0},{-51,-51}} do
 table.insert(volcano.gates,at(p[1],p[2],0)+V(0,1,0))
end
-- Maps below were built from Blender files at world scale, so their points are plain studs.
-- spawns carry the heading the kart starts with. pads throw karts along dir at 60 studs per second.
local N,E,S,W=0,-math.pi/2,math.pi,math.pi/2
local function starts(map,list)
 for _,q in list do
  table.insert(map.spawns,V(q[1],q[2]+.76,q[3])) table.insert(map.headings,q[4])
 end
end
local function route(map,list) for _,q in list do table.insert(map.gates,V(q[1],71,q[2])) end end
local skyport={
 id="SkyportHangar",name="Skyport Hangar",tag="SKYPORT",index=3,half=232,floorY=70.76,hazardY=55,
 lighting={ClockTime=13.5,Brightness=2.4,Ambient="A9B4CC",OutdoorAmbient="D4E2FF",AtmosphereDensity=.2,CCSaturation=.14,CCContrast=.05,CCTint="FBFCFF"},
 spawns={},headings={},gates={},pads={{x=0,z=-14,hx=10,hz=6,up=59.5,dir=V(0,0,-1)}},
 vents={},platforms={},ramps={},pits={},drops={},movingBridges={},crownPos=V(0,86.7,-101.5),
}
starts(skyport,{{-80.5,70,94.5,N},{84,70,-73.5,S},{80.5,70,94.5,N},{-84,70,-73.5,S},{-127.75,85.7,91,N},{127.75,85.7,91,N},{-127.75,85.7,-101.5,E},{127.75,85.7,-101.5,W}})
route(skyport,{{0,-78},{78,-78},{84,0},{78,88},{0,96},{-78,88},{-84,0},{-78,-78}})
local reef={
 id="CandyReef",name="Candy Reef",tag="CANDY REEF",index=4,half=210,radius=159,floorY=70.76,hazardY=55,
 lighting={ClockTime=14,Brightness=2.3,Ambient="93B8D8",OutdoorAmbient="BDE6FF",AtmosphereDensity=.26,CCSaturation=.16,CCContrast=.04,CCTint="EEFBFF"},
 spawns={},headings={},gates={},pads={{x=0,z=60,hx=11,hz=8,up=54,dir=V(0,0,-1)}},
 vents={},platforms={},ramps={},pits={},drops={},movingBridges={},crownPos=V(0,91.2,0),
}
starts(reef,{{139.5,70,0,math.pi/2},{-139.5,70,0,-math.pi/2},{69.75,70,-120.8,math.pi-.52},{-69.75,70,120.8,-1.05},{-69.75,70,-120.8,math.pi+.52},{69.75,70,120.8,1.05}})
route(reef,{{0,-31},{108,-27},{108,0},{108,27},{0,31},{-108,27},{-108,0},{-108,-27}})
local maps={arena,volcano,skyport,reef}
-- Buggy Race tracks. Their road lives in Tracks; these entries only carry what every map needs.
local function buggy(index,id,name,tag,lighting)
 return {id=id,name=name,tag=tag,index=index,track=id,half=545,floorY=70.76,hazardY=40,lighting=lighting,
  spawns={},headings={},gates={},pads={},vents={},platforms={},ramps={},pits={},drops={},movingBridges={},crownPos=V(0,71,0)}
end
local tracks={
 buggy(1,"CoconutCove","Coconut Cove","COCONUT COVE",{ClockTime=13.2,Brightness=2.2,Ambient="93A9B8",OutdoorAmbient="BFD8E6",AtmosphereDensity=.18,CCSaturation=.14,CCContrast=.05,CCTint="FFFCF2"}),
 buggy(2,"LostTempleRush","Lost Temple Rush","LOST TEMPLE",{ClockTime=16.9,Brightness=2.1,Ambient="9A8C92",OutdoorAmbient="D2B49C",AtmosphereDensity=.2,CCSaturation=.1,CCContrast=.06,CCTint="FFEFD8"}),
}
local byId={} for _,map in maps do byId[map.id]=map end for _,map in tracks do byId[map.id]=map end
return {Maps=maps,Tracks=tracks,ById=byId,Default=arena}