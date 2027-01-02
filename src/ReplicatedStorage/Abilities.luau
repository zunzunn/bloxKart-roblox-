-- Every ability's name, description, colors and 3D model.
-- The same model is carried on the kart, fired into the arena, and drawn on the HUD card and lobby gallery.
-- Models face -Z, are built around a tiny "Root" part, and are cached after the first build.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local PI=math.pi
local Abilities={}
Abilities.Order={"Rocket","Homing","Cannon","Lob","Pulse","Mine","Shield","Nitro",
 "BurningRubber","FlowerPower","BallBlaster","JunkTrunk","TikiHex","DanceFever","OffTheRopes","RollerDerby","Ghost","CarrotCannon","Warp","MonsterHead","PumpkinPatch","BassDrop","Autopilot","LiftOff"}
-- view is the direction the icon camera looks from; margin above 1 leaves more room around the model.
Abilities.Info={
 Rocket={text="Flies straight and fast.",top="ffc53d",bottom="e0590a",rim="fff0b0",color="ffb04d",view=V(1,.55,-.75)},
 Homing={text="Curves towards the nearest rival.",top="35dccb",bottom="067a75",rim="b4fff5",color="4de6d8",view=V(1,.55,-.75)},
 Cannon={text="Heavy shot that knocks karts back.",top="ffcf5c",bottom="a85c0c",rim="fff0bd",color="ffd166",view=V(1,.5,-.9)},
 Lob={text="Arcs over walls with a wide blast.",top="84e65a",bottom="23792e",rim="d3ffc2",color="8bf06f",view=V(.9,.5,-1)},
 Pulse={text="The quickest shot in the arena.",top="a873ff",bottom="42209c",rim="e3d0ff",color="c79bff",view=V(.9,.45,-1),margin=1.1},
 Mine={text="Drop it behind you as a trap.",top="ff7350",bottom="a81a22",rim="ffc9b8",color="ff7a5c",view=V(.7,.75,-1)},
 Shield={text="Blocks every hit for 5 seconds.",top="5bb8ff",bottom="1550b5",rim="c4e6ff",color="76c8ff",view=V(.45,.2,-1),margin=1.3},
 Nitro={text="A long burst of top speed.",top="f06bd0",bottom="7d1b86",rim="ffd0f4",color="ff9be6",view=V(.55,.35,-1),margin=1.3},
 BurningRubber={name="Burning Rubber",text="Speed up and leave a burning trail.",top="ff8a3d",bottom="b0200e",rim="ffd0a0",color="ff8a4d",view=V(.55,.35,-1),margin=1.12},
 FlowerPower={name="Flower Power",text="Speed up and drop slowing flowers.",top="8fe36b",bottom="2b8a4a",rim="dcffc9",color="ff9ccf",view=V(.55,.35,-1),margin=1.12},
 BallBlaster={name="Ball Blaster",text="Bouncing balls that knock karts up.",top="5fe0ef",bottom="1684b0",rim="ccf9ff",color="7ee7ff",view=V(.55,.35,-1),margin=1.12},
 JunkTrunk={name="Junk in the Trunk",text="Drop three bombs that wreck or burn.",top="c9975c",bottom="6b3a1a",rim="ffe3b8",color="f0b06a",view=V(.55,.35,-1),margin=1.12},
 TikiHex={name="Tiki Hex",text="Floating tikis that block the view.",top="3fcf9a",bottom="0c5f55",rim="b9ffe0",color="5dff9b",view=V(.55,.35,-1),margin=1.12},
 DanceFever={name="Dance Fever",text="Disco lights make rivals swerve.",top="ff7ad0",bottom="6a2bc2",rim="ffd3f2",color="ff8fdc",view=V(.55,.35,-1),margin=1.12},
 OffTheRopes={name="Off the Ropes",text="Speed up and bump rivals sky high.",top="ffd34d",bottom="d0661a",rim="fff0b0",color="ffd34d",view=V(.55,.35,-1),margin=1.12},
 RollerDerby={name="Roller Derby",text="Speed up and wreck karts you ram.",top="52d9e8",bottom="3a3fc0",rim="c9f6ff",color="ff6fae",view=V(.55,.35,-1),margin=1.12},
 Ghost={name="Ghost",text="Pass through rivals and hazards.",top="8f9df5",bottom="333a8f",rim="dfe4ff",color="dfe8ff",view=V(.55,.35,-1),margin=1.12},
 CarrotCannon={name="Carrot Cannon",text="Rapid-fire exploding carrots.",top="9fe05a",bottom="2f7d3a",rim="e0ffc2",color="ff9a3d",view=V(.55,.35,-1),margin=1.12},
 Warp={name="Warp",text="Swap places with the kart ahead.",top="6f7bff",bottom="2a1a80",rim="cfd4ff",color="b48aff",view=V(.55,.35,-1),margin=1.12},
 MonsterHead={name="Monster Head",text="Mini monsters cling on and slow karts.",top="c6ef4f",bottom="4f8a1a",rim="f0ffc0",color="b07aff",view=V(.55,.35,-1),margin=1.12},
 PumpkinPatch={name="Pumpkin Patch",text="Some explode, some splat the screen.",top="a77bff",bottom="3d1d7a",rim="e0d0ff",color="ff9a3d",view=V(.55,.35,-1),margin=1.12},
 BassDrop={name="Bass Drop",text="A shockwave that bounces karts up.",top="ffb04d",bottom="d03a6a",rim="ffe0b8",color="5ad1ff",view=V(.55,.35,-1),margin=1.12},
 Autopilot={name="Autopilot",text="Steers you along the track at speed.",top="59c3ff",bottom="1d4fae",rim="c8ecff",color="5dffd0",view=V(.55,.35,-1),margin=1.12},
 LiftOff={name="Lift Off",text="Fly fast above traps and shots.",top="7f8cf0",bottom="2a2f7a",rim="d4daff",color="ffe14d",view=V(.55,.35,-1),margin=1.12},
}
local INK,STEEL,GOLD,WHITE="1b2140","8f9bb8","ffbf36","f7f9ff"

local function builder(model)
 local function part(name,class,shape,size,cf,color,material,shine)
  local o=Instance.new(class)
  if shape then o.Shape=shape end
  o.Name=name o.Size=size o.CFrame=cf o.Color=Color3.fromHex(color)
  o.Material=material or Enum.Material.SmoothPlastic o.Reflectance=shine or 0
  o.TopSurface=Enum.SurfaceType.Smooth o.BottomSurface=Enum.SurfaceType.Smooth
  o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
  o.Parent=model return o
 end
 local make={}
 function make.box(name,size,cf,color,material) return part(name,"Part",nil,size,cf,color,material) end
 function make.ball(name,d,pos,color,material,shine) return part(name,"Part",Enum.PartType.Ball,V(d,d,d),C(pos),color,material,shine) end
 -- Cylinder along the given axis of cf: its length runs down Z.
 function make.tube(name,length,d,cf,color,material,shine)
  return part(name,"Part",Enum.PartType.Cylinder,V(length,d,d),cf*A(0,PI/2,0),color,material,shine)
 end
 function make.egg(name,size,cf,color,material,shine)
  local o=part(name,"Part",nil,size,cf,color,material,shine)
  Instance.new("SpecialMesh",o).MeshType=Enum.MeshType.Sphere return o
 end
 function make.wedge(name,size,cf,color,material) return part(name,"WedgePart",nil,size,cf,color,material) end
 return make
end
local UP=A(PI/2,0,0) -- turns a tube upright
local NEON,METAL=Enum.Material.Neon,Enum.Material.Metal

local function missile(m,hull,nose,trim,fin)
 m.tube("Hull",2.7,1.5,C(0,0,.25),hull,nil,.04)
 m.egg("Tip",V(1.5,1.5,2.5),C(0,0,-1.1),nose,nil,.05)
 m.tube("Band",.28,1.62,C(0,0,-.95),trim)
 m.tube("Band",.28,1.62,C(0,0,1.2),trim)
 for i=0,3 do
  local turn=A(0,0,PI/4+i*PI/2)
  m.box("Fin",V(.2,1,1.15),turn*C(0,1.02,1.15)*A(-.42,0,0),fin)
 end
 m.tube("Nozzle",.5,1.15,C(0,0,1.8),INK,METAL)
 m.tube("Jet",.35,.85,C(0,0,2.1),"ff8a1f",NEON)
 m.egg("Flame",V(.6,.6,1.3),C(0,0,2.5),"fff2a8",NEON)
end
local build={}
function build.Rocket(m)
 missile(m,WHITE,"f0343f","f0343f","f0343f")
 m.tube("Window",.1,.72,C(.73,.1,-.1)*A(0,PI/2,0),GOLD)
 m.tube("Window",.14,.5,C(.74,.1,-.1)*A(0,PI/2,0),"2f9dff")
end
function build.Homing(m)
 missile(m,"12b5a8","123a4d",GOLD,WHITE)
 -- Glowing seeker eye and side boosters set it apart from the plain rocket.
 m.egg("Seeker",V(.85,.85,.7),C(0,0,-2.15),"8dff5a",NEON)
 for side=-1,1,2 do
  m.tube("Booster",1.5,.58,C(side*1.05,-.25,.35),WHITE)
  m.egg("BoosterTip",V(.58,.58,.9),C(side*1.05,-.25,-.4),"8dff5a")
  m.tube("BoosterJet",.2,.4,C(side*1.05,-.25,1.15),"ff8a1f",NEON)
 end
end
function build.Cannon(m)
 local aim=C(0,.45,0)*A(.26,0,0)
 m.tube("Barrel",2.9,1.45,aim*C(0,0,-.35),"3d4766",nil,.08)
 m.tube("Muzzle",.5,1.85,aim*C(0,0,-1.75),"56638a",nil,.08)
 m.tube("Bore",.06,1.25,aim*C(0,0,-2.01),"0b0e1d")
 m.ball("Breech",1.6,(aim*C(0,0,1.15)).Position,"3d4766",nil,.08)
 m.ball("Knob",.55,(aim*C(0,0,2.05)).Position,GOLD)
 m.tube("Ring",.24,1.62,aim*C(0,0,-.95),GOLD)
 m.tube("Ring",.24,1.62,aim*C(0,0,.65),GOLD)
 m.box("Carriage",V(1.5,.55,2.5),C(0,-.55,.45),"a4562a")
 for side=-1,1,2 do
  local axle=C(side*1,-.65,.2)*A(0,PI/2,0)
  m.tube("Wheel",.36,1.75,axle,"7a3b1b") m.tube("Rim",.4,1.25,axle,"c97a3d") m.tube("Hub",.48,.5,axle,GOLD)
 end
end
function build.CannonBall(m)
 m.ball("Core",2.5,Vector3.zero,"333c5c",nil,.1)
 m.tube("Ring",.3,2.6,C(),"5fdcff",NEON)
 m.ball("Shine",.7,V(.55,.75,-.6),"8c9ac4")
end
function build.Lob(m)
 m.ball("Core",2.7,V(0,-.25,0),"252c4a",nil,.08)
 m.tube("Ring",.3,2.78,C(0,-.25,0)*UP,"7bea4f",NEON)
 m.egg("Shine",V(.8,.55,.3),C(.5,.5,-.98)*A(.5,-.45,.3),"aab6dd")
 local cap=C(0,-.25,0)*A(-.3,0,-.4)
 m.tube("Cap",.5,1.05,cap*C(0,1.42,0)*UP,STEEL,nil,.1)
 m.tube("Fuse",.5,.24,cap*C(0,1.85,0)*UP,"c98b52")
 m.tube("Fuse",.55,.24,cap*C(.17,2.2,0)*A(0,0,-.7)*UP,"c98b52")
 m.ball("Spark",.62,(cap*C(.42,2.48,0)).Position,"ff8a1f",NEON)
 m.ball("SparkCore",.66*.6,(cap*C(.47,2.58,-.16)).Position,"fff2a8",NEON)
end
function build.Pulse(m)
 -- Tesla orb held between three prongs.
 m.tube("Base",.5,2.1,C(0,0,1.45),"33206e",nil,.06)
 m.tube("Collar",.3,1.55,C(0,0,1.05),GOLD)
 m.tube("Coil",.9,.8,C(0,0,.6),"33206e")
 for i=0,2 do m.tube("CoilRing",.12,1.12,C(0,0,.9-i*.27),"d07bff",NEON) end
 m.ball("Orb",1.55,V(0,0,-.75),"54f0ff",NEON)
 m.ball("OrbCore",.95,V(0,0,-1.1),WHITE,NEON)
 for i=0,2 do
  local turn=A(0,0,PI/2+i*PI*2/3)
  m.box("Prong",V(.34,.34,1.9),turn*C(0,1.08,.1)*A(.1,0,0),"6a45c9")
  m.box("Claw",V(.34,.34,1),turn*C(0,.96,-1.15)*A(-.5,0,0),"8f67ee")
  m.ball("ClawTip",.42,(turn*C(0,.7,-1.6)).Position,GOLD)
 end
end
function build.PulseBolt(m)
 m.egg("Aura",V(2,2,6.4),C(),"8b2bff",NEON).Transparency=.5
 m.egg("Bolt",V(1,1,5.2),C(0,0,-.3),"1fc8ff",NEON)
 m.egg("Tip",V(1.1,1.1,1.6),C(0,0,-2),WHITE,NEON)
end
function build.Mine(m)
 m.tube("Foot",.35,3.1,C(0,-.65,0)*UP,INK)
 m.egg("Armor",V(3,2,3),C(0,-.25,0),"4a5272",nil,.06)
 for i=0,11 do
  local turn=A(0,i*PI/6,0)
  m.box("Hazard",V(.82,.42,.3),turn*C(0,-.28,1.43),i%2==0 and "ffcc2e" or INK)
 end
 for i=0,5 do
  local turn=A(0,i*PI/3+PI/6,0)*A(-.42,0,0)
  m.tube("Spike",.8,.34,turn*C(0,0,1.55),STEEL,nil,.1) m.ball("SpikeTip",.5,(turn*C(0,0,2)).Position,"ff5a3c")
 end
 m.tube("Collar",.28,1.35,C(0,.72,0)*UP,GOLD)
 m.ball("Beacon",1.05,V(0,.98,0),"ff2f3f",NEON)
end
local function crest(m,name,w,top,point,z,depth,color,material)
 m.box(name,V(w,top,depth),C(0,top/2,z),color,material)
 -- Two mirrored wedges taper to the point at the bottom.
 m.wedge(name,V(depth,point,w/2),CFrame.fromMatrix(V(w/4,-point/2,z),-Vector3.zAxis,-Vector3.yAxis,-Vector3.xAxis),color,material)
 m.wedge(name,V(depth,point,w/2),CFrame.fromMatrix(V(-w/4,-point/2,z),Vector3.zAxis,-Vector3.yAxis,Vector3.xAxis),color,material)
end
function build.Shield(m)
 crest(m,"Rim",3.3,1.55,2.1,.1,.4,"e8eefc")
 crest(m,"Face",2.72,1.28,1.68,-.1,.44,"2487ff")
 crest(m,"Inset",1.95,.95,1.2,-.24,.34,"5fc3ff")
 for row=0,1 do for side=-1,1,2 do
  m.box("Emblem",V(.95,.3,.2),C(side*.3,.42-row*.55,-.44)*A(0,0,side*.72),row==0 and WHITE or GOLD)
 end end
 for side=-1,1,2 do m.ball("Rivet",.36,V(side*1.42,1.33,-.14),GOLD) end
end
function build.Nitro(m)
 for side=-1,1,2 do
  local x=side*.82
  m.tube("Bottle",2.1,1.42,C(x,-.35,0)*UP,"2385f5",nil,.08)
  m.egg("Shoulder",V(1.42,1.3,1.42),C(x,.7,0),"2385f5",nil,.08)
  m.egg("Base",V(1.42,.7,1.42),C(x,-1.4,0),"1459b8")
  m.tube("Label",.75,1.5,C(x,-.3,0)*UP,WHITE)
  m.box("Flash",V(.3,.62,.12),C(x+.1,-.3,-.74)*A(0,0,-.45),"ff6a1f")
  m.tube("Neck",.45,.5,C(x,1.45,0)*UP,STEEL,nil,.15)
  m.tube("Valve",.24,.85,C(x,1.72,0)*UP,"f0343f")
 end
 m.box("Strap",V(3.1,.26,1.62),C(0,.32,0),INK)
 m.box("Buckle",V(.5,.42,.2),C(0,.32,-.84),GOLD)
end

---------------------------------------------------------------- driver abilities
local function flame(m,at,size)
 m.egg("Fire",V(1.1,2.2,1.1)*size,at*C(0,size,0),"ff4a12",NEON)
 m.egg("FireMid",V(.85,1.6,.85)*size,at*C(0,size*.8,-.22*size),"ff9a1f",NEON)
 m.egg("FireCore",V(.5,1,.5)*size,at*C(0,size*.6,-.42*size),"fff2a8",NEON)
end
-- Petals around a centre, facing -Z.
local function bloom(m,at,size,petal,middle)
 for i=0,5 do m.egg("Petal",V(.95,1.5,.35)*size,at*A(0,0,i*PI/3)*C(0,.95*size,0)*A(-.25,0,0),petal) end
 m.egg("Middle",V(1.1,1.1,.6)*size,at*C(0,0,-.14*size),middle)
end
local function eyes(m,x,y,z,d,white,pupil)
 for side=-1,1,2 do
  m.ball("Eye",d,V(side*x,y,z),white) m.ball("Pupil",d*.55,V(side*x,y,z-d*.32),pupil)
 end
end
function build.BurningRubber(m)
 m.tube("Tire",1,2.5,C(0,-.5,0),"262a3d") m.tube("Rim",1.06,1.45,C(0,-.5,0),STEEL,nil,.1) m.tube("Hub",1.14,.6,C(0,-.5,0),"f0343f")
 for i=0,7 do m.box("Tread",V(.9,.3,1.04),C(0,-.5,0)*A(0,0,i*PI/4)*C(0,1.22,0),INK) end
 for i,s in {.8,1.05,.75} do flame(m,C((i-2)*.85,.45,.25),s) end
end
function build.Flames(m)
 for i,s in {.9,1.15,.8} do flame(m,C((i-2)*1.15,0,(i%2)*.5),s) end
 m.tube("Scorch",.06,3.6,C(0,.03,0)*UP,"5a2412")
end
function build.FlowerPower(m)
 m.tube("Stem",2.2,.28,C(0,-1.3,.2)*UP,"2f9a3f")
 for side=-1,1,2 do m.egg("Leaf",V(1.3,.55,.25),C(side*.65,-1.5,.15)*A(0,0,side*.6),"57c74f") end
 bloom(m,C(0,.55,0),1,"ff6fb5","ffd23c")
end
function build.Blossom(m)
 for i,c in {"ff6fb5","ffffff","ffb13d","b98aff"} do
  local a=i*PI/2
  bloom(m,C(math.cos(a)*1.25,.28,math.sin(a)*1.25)*A(PI/2,0,i),.62,c,i==3 and "fff6d6" or "ffd23c")
 end
end
function build.BeachBall(m)
 m.ball("Core",2.5,Vector3.zero,WHITE,nil,.04)
 for i,c in {"ff3d4f","ffcf33","2f9dff"} do
  m.egg("Stripe",V(.95,2.53,2.56),C()*A(0,(i-1)*PI/3,0),c)
 end
 for side=-1,1,2 do m.tube("Cap",.12,.7,C(0,side*1.23,0)*UP,WHITE) end
end
function build.BallBlaster(m)
 build.BeachBall(m)
 m.tube("Cradle",.6,2.3,C(0,-1.3,0)*UP,"1fb3c9") m.tube("CradleLip",.2,2.6,C(0,-1.02,0)*UP,"ffcf33")
end
function build.JunkBomb(m)
 m.ball("Core",2.3,Vector3.zero,"2b3152",nil,.08) m.tube("Band",.35,2.36,C()*UP,"ff3d2e")
 m.tube("Cap",.4,.8,C(0,1.2,0)*UP,STEEL,nil,.1) m.tube("Fuse",.6,.2,C(.08,1.6,0)*A(0,0,-.25)*UP,"c98b52") m.ball("Spark",.5,V(.18,1.95,0),"ffb52e",NEON)
end
function build.JunkTrunk(m)
 m.box("Crate",V(3.1,1.5,2),C(0,-.9,0),"a4562a")
 for y=0,1 do m.box("Plank",V(3.2,.28,2.1),C(0,-.4-y,0),"c97a3d") end
 for side=-1,1,2 do m.box("Corner",V(.35,1.6,2.2),C(side*1.45,-.9,0),GOLD) end
 m.box("Lid",V(3.1,.25,2),C(0,.55,1.35)*A(1.15,0,0),"c97a3d")
 for i,x in {-.85,.8} do
  m.ball("Bomb",1.4,V(x,.35,-.1),"2b3152",nil,.08) m.tube("Cap",.3,.55,C(x,1.05,-.1)*UP,STEEL) m.ball("Spark",.4,V(x,1.4,-.1),"ffb52e",NEON)
 end
end
function build.Tiki(m)
 m.egg("Glow",V(3,.5,3),C(0,-2.1,0),"5dff9b",NEON)
 m.box("Head",V(2.3,3.2,1.5),C(),"9a5527") m.box("Brow",V(2.6,.5,1.8),C(0,.75,0),"6e3917")
 m.box("Crown",V(2.5,.4,1.7),C(0,1.6,0),"ffb52e")
 for i=-2,2 do m.egg("Feather",V(.5,1.5,.35),C(i*.5,2.25-math.abs(i)*.16,0)*A(0,0,-i*.2),i%2==0 and "ff4f3d" or "35c46a") end
 for side=-1,1,2 do
  m.egg("Eye",V(.75,.5,.3),C(side*.58,.3,-.78),"5dff9b",NEON) m.box("Ear",V(.4,1,.7),C(side*1.3,0,.1),"6e3917")
 end
 m.box("Nose",V(.5,.9,.5),C(0,-.1,-.85),"c97a3d") m.box("Mouth",V(1.7,.75,.2),C(0,-.95,-.72),"2b1208")
 for i=-1,1 do m.box("Tooth",V(.35,.35,.16),C(i*.5,-.78,-.82),WHITE) end
end
function build.TikiHex(m) build.Tiki(m) end
function build.DanceFever(m)
 m.ball("Core",2.5,V(0,-.2,0),"9fb0d8",METAL,.25)
 local tones={"ff5fb0","7ee7ff","ffe14d","e9efff","b98aff"}
 for row=-2,2 do
  local lat=row*.5 local n=math.round(10*math.cos(lat))
  for i=1,n do
   m.box("Tile",V(.62,.52,.12),C(0,-.2,0)*A(0,i/n*2*PI+row*.3,0)*A(lat,0,0)*C(0,0,-1.24),tones[(i+row*2)%5+1])
  end
 end
 m.tube("Cap",.35,.8,C(0,1.15,0)*UP,GOLD) m.tube("Cord",.9,.16,C(0,1.7,0)*UP,STEEL)
end
function build.OffTheRopes(m)
 m.egg("Head",V(2.7,3.2,2.6),C(),"e8263c")
 m.egg("Blaze",V(.7,2.2,.5),C(0,.95,-.9)*A(.35,0,0),GOLD)
 for side=-1,1,2 do
  m.egg("EyeRim",V(1.15,.85,.45),C(side*.6,.3,-1.08)*A(0,-side*.35,side*.4),GOLD)
  m.egg("Eye",V(.72,.45,.4),C(side*.58,.3,-1.22)*A(0,-side*.35,side*.4),WHITE) m.ball("Pupil",.26,V(side*.5,.3,-1.42),INK)
  m.egg("Wing",V(.35,1.1,.9),C(side*1.3,.35,0),"2385f5")
 end
 m.egg("Lips",V(1.25,.7,.45),C(0,-.75,-1.08),WHITE) m.egg("Mouth",V(.9,.32,.4),C(0,-.75,-1.17),"5a1020")
end
function build.RollerDerby(m)
 m.box("Sole",V(1.3,.3,3.1),C(0,-.75,0),INK) m.box("Foot",V(1.25,.95,2.9),C(0,-.15,0),"ff4f9a") m.egg("Toe",V(1.3,1.1,1.5),C(0,-.15,-1.35),WHITE)
 m.box("Ankle",V(1.25,1.9,1.4),C(0,1.05,.75),"ff4f9a") m.box("Cuff",V(1.4,.35,1.55),C(0,1.95,.75),"ffe14d")
 for i=0,3 do m.box("Lace",V(.9,.14,.16),C(0,.42+i*.36,-.12+i*.03),WHITE) end
 for _,z in {-1,1} do for side=-1,1,2 do
  local axle=C(side*.6,-1.3,z)*A(0,PI/2,0)
  m.tube("Wheel",.45,.95,axle,"35d6e6") m.tube("Hub",.5,.4,axle,GOLD)
 end end
 m.ball("Stopper",.6,V(0,-1,-1.75),"ffe14d")
end
function build.Ghost(m)
 m.egg("Head",V(2.6,2.7,2.3),C(0,.55,0),"eaf4ff") m.tube("Body",1.6,2.5,C(0,-.3,0)*UP,"eaf4ff")
 for i=0,5 do local a=i*PI/3 m.ball("Hem",.95,V(math.cos(a)*.82,-1.15,math.sin(a)*.82),"d3e6ff") end
 for side=-1,1,2 do
  m.egg("Eye",V(.5,.8,.35),C(side*.5,.75,-1.05),INK) m.ball("Blush",.34,V(side*.85,.15,-.98),"ff9ccf")
  m.egg("Hand",V(.95,.6,.6),C(side*1.45,-.1,-.3)*A(0,0,side*.5),"eaf4ff")
 end
 m.egg("Mouth",V(.5,.55,.3),C(0,.05,-1.15),"4a5fb0")
end
function build.Carrot(m)
 for i,d in {1.35,1.2,1,.75,.45} do m.egg("Root"..i,V(d,d,1.25),C(0,0,.95-i*.62),i%2==0 and "ff9a3d" or "ff7d1a") end
 for i=-1,1 do m.egg("Leaf",V(.35,.35,1.5),C(i*.3,math.abs(i)*-.1+.15,1.35)*A(-.15,i*.35,0),"4fc24a") end
end
function build.CarrotCannon(m)
 for i,p in {V(-.75,-.5,.1),V(.75,-.5,.1),V(0,.65,-.15)} do
  for j,d in {1.25,1.1,.9,.6} do m.egg("Carrot"..i,V(d,d,1.35),C(p+V(0,0,.55-j*.68)),j%2==0 and "ff9a3d" or "ff7d1a") end
  for k=-1,1 do m.egg("Leaf",V(.3,.3,1.3),C(p+V(k*.25,.1,1.05))*A(-.2,k*.4,0),"4fc24a") end
 end
 m.box("Strap",V(2.7,.3,.5),C(0,-.05,.2),INK) m.box("Base",V(2.6,.4,1.7),C(0,-1.2,.1),"6a45c9")
end
function build.Warp(m)
 for i,c in {"5b2bd6","a04dff","4de6ff","eaffff"} do m.egg("Ring",V(3.3-i*.62,3.3-i*.62,.5),C(0,0,.3-i*.13),c,i>1 and NEON or nil) end
 for i=0,1 do
  local turn=A(0,0,i*PI)
  m.box("Arrow",V(1.5,.42,.35),turn*C(0,1.75,-.3),GOLD)
  m.box("ArrowHead",V(.85,.36,.35),turn*C(.72,1.98,-.3)*A(0,0,-.8),GOLD) m.box("ArrowHead",V(.85,.36,.35),turn*C(.72,1.52,-.3)*A(0,0,.8),GOLD)
 end
end
function build.MonsterHead(m)
 m.egg("Head",V(2.9,2.6,2.5),C(),"8a3ff0")
 for side=-1,1,2 do
  m.egg("Horn",V(.55,1.5,.55),C(side*.95,1.35,.1)*A(0,0,-side*.45),"ffe7b0") m.egg("Ear",V(.9,.5,.5),C(side*1.5,.2,.2),"6a28c9")
 end
 eyes(m,.55,.35,-.95,.85,"d8ff4d",INK)
 m.egg("Mouth",V(1.8,.9,.6),C(0,-.65,-.95),"2a0b4f")
 for i=-1,1 do m.egg("Fang",V(.3,.55,.3),C(i*.5,-.45,-1.25),WHITE) end
end
function build.MiniMonster(m)
 m.ball("Body",1.3,Vector3.zero,"8a3ff0") eyes(m,.26,.15,-.45,.45,"d8ff4d",INK)
 for side=-1,1,2 do m.egg("Horn",V(.25,.65,.25),C(side*.4,.65,0)*A(0,0,-side*.4),"ffe7b0") end
 m.egg("Mouth",V(.7,.3,.3),C(0,-.25,-.5),"2a0b4f")
end
local function pumpkin(m,skin,rib,face)
 for i=0,5 do local a=i*PI/3 m.egg("Rib",V(1.7,2.1,1.7),C(math.cos(a)*.5,0,math.sin(a)*.5),i%2==0 and skin or rib) end
 m.tube("Stem",.8,.4,C(0,1.2,0)*A(0,0,.2)*UP,"3f8f35") m.egg("Leaf",V(1,.2,.6),C(.5,1.05,0),"57c74f")
 for side=-1,1,2 do m.box("Eye",V(.48,.48,.3),C(side*.48,.3,-1.16)*A(0,0,PI/4),face,NEON) end
 m.box("Smile",V(1.2,.32,.3),C(0,-.42,-1.14),face,NEON) for side=-1,1,2 do m.box("Smile",V(.42,.28,.3),C(side*.66,-.24,-1.08)*A(0,0,side*.8),face,NEON) end
end
function build.Pumpkin(m) pumpkin(m,"ff8a1f","f06d0c","fff2a8") end
function build.SplatPumpkin(m) pumpkin(m,"9be04a","74bd2c","2b4a12") end
function build.PumpkinPatch(m) pumpkin(m,"ff8a1f","f06d0c","fff2a8") end
function build.BassDrop(m)
 m.box("Cabinet",V(2.6,3.6,1.7),C(),"2b2f55") m.box("Front",V(2.3,3.3,.2),C(0,0,-.82),"3f467a")
 m.tube("Ring",.2,2,C(0,-.55,-.92),"5ad1ff") m.tube("Cone",.24,1.65,C(0,-.55,-.96),INK) m.ball("Dome",.85,V(0,-.55,-.85),"5ad1ff")
 m.tube("Ring",.2,1.05,C(0,1.05,-.92),"ff5fb0") m.tube("Cone",.24,.8,C(0,1.05,-.96),INK) m.ball("Dome",.42,V(0,1.05,-.95),"ff5fb0")
 for side=-1,1,2 do for y=-1,1,2 do m.ball("Bolt",.25,V(side*1,y*1.5,-.9),GOLD) end end
end
function build.Autopilot(m)
 m.box("Head",V(2.7,2,1.9),C(),"dfe8ff") m.box("Screen",V(2.2,1.3,.2),C(0,0,-.92),"12315f")
 for side=-1,1,2 do
  m.ball("Eye",.5,V(side*.5,.12,-.98),"5dffd0",NEON) m.tube("Ear",.35,1,C(side*1.45,0,0)*A(0,PI/2,0),"2385f5")
 end
 m.box("Smile",V(.8,.16,.15),C(0,-.38,-1),"5dffd0",NEON)
 m.tube("Mast",.8,.18,C(0,1.35,0)*UP,STEEL) m.ball("Bulb",.5,V(0,1.85,0),"ff4f5e",NEON) m.box("Neck",V(1.3,.4,1.1),C(0,-1.15,0),STEEL)
end
function build.LiftOff(m)
 m.egg("Saucer",V(4,1.1,4),C(0,-.1,0),"c9d6f5",nil,.12) m.tube("Belt",.3,3.9,C(0,-.1,0)*UP,"2385f5")
 m.ball("Dome",1.9,V(0,.45,0),"7ee7ff",nil,.1) m.ball("Star",.5,V(0,1.5,0),GOLD)
 for i=0,7 do local a=i*PI/4 m.ball("Lamp",.36,V(math.cos(a)*1.85,-.1,math.sin(a)*1.85),i%2==0 and "ffe14d" or "ff5fb0",NEON) end
 m.tube("Jet",.45,1.3,C(0,-.75,0)*UP,INK) m.egg("Flame",V(1,1.3,1),C(0,-1.3,0),"ff9a1f",NEON) m.egg("FlameCore",V(.55,.9,.55),C(0,-1.25,0),"fff2a8",NEON)
end

local cache={}
-- Returns a fresh copy of a model, or nil for an unknown name.
function Abilities.create(name)
 if not build[name] then return nil end
 if not cache[name] then
  local model=Instance.new("Model") model.Name=name
  local m=builder(model)
  local root=m.box("Root",V(.1,.1,.1),C(),INK) root.Transparency=1
  build[name](m)
  model.PrimaryPart=root
  cache[name]=model
 end
 return cache[name]:Clone()
end
-- The model for a shot in flight. Cannon and Pulse fire something other than the weapon itself.
local SHOTS={Rocket="Rocket",Mine="Mine",Lob="Lob",Cannon="CannonBall",Pulse="PulseBolt"}
for _,name in {"Flames","Blossom","BeachBall","JunkBomb","Tiki","Carrot","MonsterHead","Pumpkin","SplatPumpkin"} do SHOTS[name]=name end
-- The name shown to players.
function Abilities.label(name) local info=Abilities.Info[name] return info and info.name or name end
function Abilities.createShot(shotName,guided)
 return Abilities.create(guided and "Homing" or SHOTS[shotName] or "")
end
-- Draws an ability in the given GuiObject. Returns the frame and turn(angle), which swivels the model.
function Abilities.icon(parent,name,zIndex)
 local frame=Instance.new("ViewportFrame") frame.Name="Icon" frame.BackgroundTransparency=1
 frame.Size=UDim2.fromScale(1,1) frame.ZIndex=zIndex or parent.ZIndex+1
 frame.Ambient=Color3.fromRGB(168,172,196) frame.LightColor=Color3.fromRGB(255,250,238)
 local view=Abilities.Info[name].view.Unit
 frame.LightDirection=-(view+V(.3,.9,.2))
 local model=Abilities.create(name) model.Parent=frame
 -- Viewports have no glow, so neon would only wash the color out.
 for _,part in model:GetChildren() do if part:IsA("BasePart") and part.Material==NEON then part.Material=Enum.Material.SmoothPlastic end end
 local camera=Instance.new("Camera",frame) camera.FieldOfView=20 frame.CurrentCamera=camera
 local box,size=model:GetBoundingBox()
 local distance=size.Magnitude*.5/math.sin(math.rad(10))*.86*(Abilities.Info[name].margin or 1)
 camera.CFrame=CFrame.lookAt(box.Position+view*distance,box.Position)
 frame.Parent=parent
 local middle=C(box.Position)
 return frame,function(angle) model:PivotTo(middle*A(0,angle,0)*middle:Inverse()) end
end
return Abilities
