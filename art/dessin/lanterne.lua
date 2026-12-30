-- La Lanterne Noire : esprit guide. kind=lanterne (en jeu) ou lanterne_portrait (menus).
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local V=dofile(dir.."/volume.lua")(L)
local sin,pi=math.sin,math.pi; local cap,part,R=V.cap,V.part,V.ramp
local grand=app.params.kind=="lanterne_portrait"; local z=grand and 2.9 or 1
local N=R"0c0a10 18141e 2a2432 40384a 5e546a 8a8096"; local OR=R"5a2a10 8a5220 c07c2a e2a53a ffd76a fff3b0"; local BR=R"8a2408 d04a10 ff8a24 ffc648 fff0a0 ffffff"; local RG=R"3a0c14 641420 962028 c43a32 e4654a"
if grand then L.new(96,110,46,92,8,{"corps","traits"}) else L.new(40,52,20,44,8,{"corps","traits"}) end
for f=1,8 do local p=2*pi*(f-1)/8; local s=sin(p); local y=-17*z-s*1.6*z; local function C(a,b,r,c,d,q,o) return cap(a*z,y+b*z,r*z,c*z,y+d*z,q*z,o) end
  V.begin(f)
  part{layer="corps",ramp=RG,poil=3*z,meche=2+z,k=1,grain=.4,s={C(0,11,1.6,-1-s*.8,21,1.4)}}
  part{layer="corps",ramp=N,tex="lames",maille=3.4*z,k=5*z,grain=.34,s={C(0,-3,8.6,0,3,8.6)},col=function(u,v,ny,l,x,y0) local X,Y=x/z,(y0-y)/z; local q=((X-2)^2+(Y-0)^2)^.5; if q<4.6 then return BR,-.25+(4.6-q)*.12 end; if q<6.6 and l>.1 then return R"2a0e10 5a1c14 8e3414 c05818",.1 end end}
  for _,v in ipairs{{-10,5.4},{9.4,5}} do part{layer="corps",ramp=OR,tex="peau",k=1,s={C(-v[2]+1,v[1],1.7,v[2]-1,v[1],1.7)}} end
  part{layer="corps",ramp=OR,tex="peau",k=1,s={C(0,-13,1.5,0,-15,1)}}
  V.render(); L.on("traits",f); local function P(a,b) return {a*z,y+b*z} end
  -- œil unique, paupière lourde, sourire
  local r=math.max(4,math.floor(5*z)); local cl=f==7
  if cl then L.pen("k",{P(-1,0),P(5,0)},math.ceil(z)) else L.disc("W",P(2,0)[1],P(2,0)[2],r); L.disc("8",P(2.6,.2)[1],P(2.6,.2)[2],math.floor(r*.72)); L.disc("k",P(3,.3)[1],P(3,.3)[2],math.max(2,math.floor(r*.42))); L.pen("W",{P(3.6,-1)},grand and 3 or 1); L.pen("k",{P(-1.2,-2.4),P(5,-2)},math.ceil(z)) end
  L.pen("9",{P(-1,5.6),P(1.4,6.6),P(4.4,5.4)},grand and 2 or 1); if grand then L.pen("W",{P(3.2,5.6),P(3.2,7)},2) end end
L.tag("idle",1,8,140); L.save(app.params.out)
