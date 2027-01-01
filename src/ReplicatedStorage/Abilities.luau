-- Every ability's name, description, colors and 3D model.
-- The same model is carried on the kart, fired into the arena, and drawn on the HUD card and lobby gallery.
-- Models face -Z, are built around a tiny "Root" part, and are cached after the first build.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local PI=math.pi
local Abilities={}
Abilities.Order={"Rocket","Homing","Cannon","Lob","Pulse","Mine","Shield","Nitro"}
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
