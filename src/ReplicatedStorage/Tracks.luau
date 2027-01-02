-- The buggy tracks as maths instead of geometry: the same centre line, heights and shortcuts the Blender files were built from.
-- Karts drive on this exact surface, so there are no seams to catch on. Generated numbers: do not edit by hand.
-- Blender (x,y,z) is Roblox (-x, z+50, y). "s" is distance along the centre line from the start line.
local LIFT,RIDE=50,.76
local HALF=24.85      -- how far a kart's centre can go from the centre line
local LANE=9.5        -- the same inside a shortcut
local STEP=4
local Tracks={Laps=3}
local DATA={
 CoconutCove={length=3019.59018,climb={820,1240},jump=2260,land=2270,fall=85,boosts={185,706,1150,2205,2110,2775},
  segments={{0,-100,-310,1,0,0},{350,250,-200,0,-110,0.00909090909},{522.7876,360,-200,0,1,0},{920.7876,248,198,112,0,0.00892857143},{1096.7168,248,310,-1,0,0},{1178.7168,166,224,0,86,0.011627907},{1313.8053,80,224,0,-1,0},{1445.8053,8,92,72,0,-0.0138888889},{1558.9026,8,20,-1,0,0},{1574.9026,-8,92,0,-72,-0.0138888889},{1687.9999,-80,92,0,1,0},{1828.9999,-157,233,77,0,0.012987013},{1949.9513,-157,310,-1,0,0},{2063.9513,-271,221,0,89,0.0112359551},{2203.7521,-360,221,0,-1,0},{2323.0855,-295,101.6667,-65,0,0.0153846154},{2364.913,-347,62.6667,0.6,-0.8,0},{2467.2464,-340,-60,54.4,40.8,-0.0147058824},{2554.7625,-285.6,-100.8,-0.6,-0.8,0},{2660.4292,-305,-218.3333,-44,33,0.0181818182},{2695.8217,-360,-218.3333,0,-1,0},{2722.4884,-295,-245,-65,0,0.0153846154},{2824.5902,-295,-310,1,0,0}},
  cuts={{from=265,to=608,a={165,-286,20},b={336,-114.7876,20},hump=0},{from=1383,to=1751,a={56,154.8053,74},b={-56,155.0001,74},hump=0}}},
 LostTempleRush={length=3095.68254,climb={455,950},jump=1780,land=1790,fall=300,boosts={185,706,1150,1725,2110,2775},
  segments={{0,-100,-320,1,0,0},{340,240,-210,0,-110,0.00909090909},{512.7876,350,-210,0,1,0},{840.7876,238,118,112,0,0.00892857143},{1016.7168,238,230,-1,0,0},{1128.7168,126,144,0,86,0.011627907},{1263.8053,40,144,0,-1,0},{1405.8053,-32,2,72,0,-0.0138888889},{1518.9026,-32,-70,-1,0,0},{1524.9026,-38,2,0,-72,-0.0138888889},{1637.9999,-110,2,0,1,0},{1888.9999,-187,253,77,0,0.012987013},{2009.9513,-187,330,-1,0,0},{2103.9513,-281,241,0,89,0.0112359551},{2243.7521,-370,241,0,-1,0},{2372.6442,-305,112.1079,-65,0,0.0153846154},{2415.2644,-356.5206,72.4767,0.6097,-0.7926,0},{2508.4328,-353.6132,-42.8311,53.8984,41.4603,-0.0147058824},{2593.0043,-297.0338,-80.5507,-0.5547,-0.8321,0},{2707.8933,-315,-206.6527,-45.7628,30.5085,0.0181818182},{2740.2334,-370,-206.6527,0,-1,0},{2788.5808,-305,-255,-65,0,0.0153846154},{2890.6825,-305,-320,1,0,0}},
  cuts={{from=755,to=1376,a={326,32.2124,55.8308},b={64,31.8053,74},hump=0},{from=2041,to=2307,a={-218.0487,306,78},b={-346,177.7521,37.5676},hump=6}}},
}
local function smooth(u) return .5-.5*math.cos(math.pi*math.clamp(u,0,1)) end
local function height(t,s)
 local h=20+54*smooth((s-t.climb[1])/(t.climb[2]-t.climb[1]))
 if s>t.jump-66 and s<=t.jump then h+=6*((s-t.jump+66)/66)^2 end
 if s>=t.land then h+=4-58*smooth((s-t.land-t.fall)/345) end
 return h
end
-- Centre line at s: position and direction in the Blender plane.
local function line(t,s)
 s%=t.length
 local seg=t.segments[1]
 for _,q in t.segments do if s>=q[1] then seg=q else break end end
 local along,k=s-seg[1],seg[6]
 if k==0 then return seg[2]+along*seg[4],seg[3]+along*seg[5],seg[4],seg[5] end
 local c,n=math.cos(along*k),math.sin(along*k)
 local x,y=seg[4]*c-seg[5]*n,seg[5]*c+seg[4]*n
 local r=math.sqrt(x*x+y*y)*math.sign(k)
 return seg[2]+x,seg[3]+y,-y/r,x/r
end
for id,t in DATA do
 t.id=id t.points={}
 for i=0,math.floor(t.length/STEP) do local x,y=line(t,i*STEP) t.points[i+1]={x,y} end
 for _,c in t.cuts do
  local dx,dy=c.b[1]-c.a[1],c.b[2]-c.a[2]
  c.length=math.sqrt(dx*dx+dy*dy) c.dx=dx/c.length c.dy=dy/c.length
 end
 Tracks[id]=t
end
-- World position on the centre line, offset sideways (positive is to the right), and the heading there.
function Tracks.at(t,s,side)
 s%=t.length side=side or 0
 local x,y,dx,dy=line(t,s)
 return Vector3.new(-(x+dy*side),height(t,s)+LIFT+RIDE,y-dx*side),math.atan2(dx,-dy)
end
-- Nearest distance along the centre line. near limits the search to the road around that point.
local function locate(t,x,y,near)
 local n,best,index=#t.points,math.huge,1
 local first,last=1,n
 if near then first=math.floor(near/STEP)-15 last=first+32 end
 for i=first,last do
  local p=t.points[(i-1)%n+1]
  local d=(p[1]-x)^2+(p[2]-y)^2
  if d<best then best=d index=(i-1)%n+1 end
 end
 local s=(index-1)*STEP
 for _=1,2 do
  local px,py,dx,dy=line(t,s)
  s+=math.clamp((x-px)*dx+(y-py)*dy,-STEP,STEP)
 end
 return s%t.length
end
-- Keeps a kart between the walls and records where it is: r.ts (distance along the lap) and r.lane (shortcut it is in).
function Tracks.collide(t,r,contact)
 local x,y=-r.pos.X,r.pos.Z
 if r.tp and (r.tp-r.pos).Magnitude>30 then r.ts=nil r.lane=nil end
 local s=locate(t,x,y,r.ts)
 local px,py=line(t,s)
 local off=math.sqrt((x-px)^2+(y-py)^2)
 r.lane=nil
 if off>HALF then
  local depth,nx,ny=off-HALF,(px-x)/off,(py-y)/off
  for _,c in t.cuts do
   local ax,ay=x-c.a[1],y-c.a[2]
   local along=(ax*c.dx+ay*c.dy)/c.length
   if along>-.03 and along<1.03 then
    local side=ay*c.dx-ax*c.dy
    local over=math.abs(side)-LANE
    if over<depth and over<12 then
     r.lane=c r.laneT=math.clamp(along,0,1)
     s=c.from+(c.to-c.from)*r.laneT
     depth=math.max(0,over) nx=c.dy*math.sign(side) ny=-c.dx*math.sign(side)
    end
   end
  end
  if depth>0 then contact(r,Vector3.new(-nx,0,ny),depth) end
 end
 r.ts=s r.tp=r.pos
end
-- Kart height on the road, and the uphill direction scaled by steepness. Nothing over the jump gap.
function Tracks.ground(t,r)
 if not r.ts then return nil,nil,0 end
 local c=r.lane
 if c then
  local u=r.laneT
  local h=c.a[3]+(c.b[3]-c.a[3])*u+c.hump*math.sin(math.pi*u)^2
  local slope=(c.b[3]-c.a[3]+c.hump*math.pi*math.sin(2*math.pi*u))/c.length
  return h+LIFT+RIDE,Vector3.new(-c.dx,0,c.dy)*(slope/.22),0
 end
 if r.ts>t.jump and r.ts<t.land then return nil,nil,0 end
 local _,_,dx,dy=line(t,r.ts)
 local slope=height(t,r.ts)-height(t,r.ts-1)
 if r.ts-1<t.land and r.ts>=t.land then slope=0 end
 return height(t,r.ts)+LIFT+RIDE,Vector3.new(-dx,0,dy)*(slope/.22),3
end
function Tracks.fell(t,r) return r.ts~=nil and r.pos.Y<height(t,math.min(r.ts,t.jump))+LIFT-16 and r.pos.Y<height(t,r.ts)+LIFT-16 end
-- The point a computer driver should aim for. plan is the shortcut it wants to take.
function Tracks.aim(t,r,ahead,side,plan)
 local s=r.ts+ahead
 local c=r.lane or plan
 if c and (r.lane or s>c.from and r.ts<c.from+15) then
  local along=r.lane and r.laneT*c.length+ahead or s-c.from
  if along<=c.length then return Vector3.new(-(c.a[1]+c.dx*along),0,c.a[2]+c.dy*along) end
  s=c.to+along-c.length
 end
 return (Tracks.at(t,s,side))
end
return Tracks
