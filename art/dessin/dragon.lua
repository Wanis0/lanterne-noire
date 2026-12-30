-- Dragons : corps en ruban d'écailles, crinière, ventre annelé.
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local V=dofile(dir.."/volume.lua")(L)
local sin,cos,pi,max,min,abs,rad,floor=math.sin,math.cos,math.pi,math.max,math.min,math.abs,math.rad,math.floor
local T=2*pi; local cap,part,R=V.cap,V.part,V.ramp
local OS=R"3a2c2a 6a5646 a08a68 d2bd92 f1e4c4 fffbea"
local J={dragon_jade={R"0a1a1c 0f2c2c 18463f 256454 398a6a 62b384 a4dca4",R"3a1c10 6a3614 a0581c d4862c f4b850 ffe89a",R"3e3a2a 6e6444 a0925e cfc080 ece0a8 fbf6d8","2"},
 dragon={R"1c0a0e 380f14 5e161a 8a2320 b43a28 d8633a f2a060",R"2a0a10 5a1018 961c20 d03c24 f27a30 ffc860",R"3a2620 6c4a34 a0744c d0a468 ecd094 fbf0cc","9"}}
local EC,CR,VE,OE=table.unpack(J[app.params.kind])
local function trace(f,p,g)
  local at=g.arm or 0; local s,c=sin(p),cos(p); local o=g.op or .15; local cr=g.cr or 0
  local ln=at*20
  local pts={{-96+s*3,-34+c*2,3},{-104+c*3,-20,6},{-92+s*2,-10,10},{-66,-12+c,14},{-40+s,-26,18},{-18+c*2,-46+s,21},{8+s,-54,23},{34+c*2,-44+s,24},{46+s*2,-24,24},{26,-14,23},{4+c,-22,22},{-2+ln*.3,-50+cr*.3,21},{4+ln*.6,-82+c*2+cr*.7,19},{20+ln,-108+c*2+cr,17}}
  local q={}; for i=1,#pts-1 do local a,b,d,e=pts[max(1,i-1)],pts[i],pts[i+1],pts[min(#pts,i+2)]
    for k=0,3 do local u=k/4; local r={}; for j=1,3 do r[j]=.5*(2*b[j]+(d[j]-a[j])*u+(2*a[j]-5*b[j]+4*d[j]-e[j])*u*u+(3*b[j]-a[j]-3*d[j]+e[j])*u*u*u) end; q[#q+1]=r end end; q[#q+1]=pts[#pts]
  local len={0}; for i=2,#q do len[i]=len[i-1]+((q[i][1]-q[i-1][1])^2+(q[i][2]-q[i-1][2])^2)^.5 end
  V.begin(f)
  local function ruban(nm,i0,i1,sombre) local cs={}; for i=i0,i1-1 do local a,b=q[i],q[i+1]; local t=cap(a[1],a[2],a[3]*.62,b[1],b[2],b[3]*.62); t.l0=len[i]; cs[#cs+1]=t end
    -- crête de flammes sur le dos
    for i=i0,i1-1,2 do local a,b=q[i],q[i+1]; local dx,dy=b[1]-a[1],b[2]-a[2]; local n=(dx*dx+dy*dy)^.5; dx,dy=dx/n,dy/n; local h=a[3]*.62; local x,y=a[1]+dy*h*.8,a[2]-dx*h*.8; local g2=7+h*.62+(i%4)*1.4
      part{layer=nm,ramp=CR,seed=i,poil=4,meche=3,k=2,grain=.4,bias=sombre and -.12 or 0,s={cap(x,y,h*.36+1.6,x+dy*g2-dx*g2*.7+s*1.4,y-dx*g2-dy*g2*.7,1)}} end
    part{layer=nm,ramp=EC,tex="ecaille",maille=7,k=5,grain=.46,seed=1,ombre=5,bias=sombre and -.13 or 0,trait="0a0c10",s=cs,
      col=function(u,v,ny,l,x,y,w) local r=w[3]; if v>r*.30 then local z=u%6; return VE,(z<1.3 and -.3 or 0)+.06 end end} 
    for _,t in ipairs(cs) do t.dec=true end end
  -- le grain des écailles suit la longueur du corps
  ruban("queue",1,25,true); 
  local function patte(nm,x,y,tx,ty,b) part{layer=nm,ramp=EC,tex="ecaille",maille=5,k=5,grain=.4,bias=b,s={cap(x,y,11,(x+tx)/2-6,(y+ty)/2+6,8),cap((x+tx)/2-6,(y+ty)/2+6,8,tx,ty,5.4)}}; part{layer=nm,ramp=CR,poil=7,meche=4,k=2,grain=.4,bias=b,s={cap((x+tx)/2-9,(y+ty)/2+6,4,(x+tx)/2-20,(y+ty)/2-2,1)}}
    for i=-1,2 do local a=rad(20+i*26)+at*.3; part{layer=nm,ramp=EC,tex="peau",k=1,bias=b,s={cap(tx,ty,4,tx+cos(a)*9,ty+sin(a)*9,2.6)}}; part{layer=nm,ramp=OS,tex="peau",k=1,bias=b,s={cap(tx+cos(a)*9,ty+sin(a)*9,2.4,tx+cos(a+.4)*17,ty+sin(a+.4)*17,.6)}} end end
  patte("patte 2",40,-40,66+at*10+s*2,-22-max(0,at)*10,-.14)
  ruban("corps",25,41,false)
  patte("patte",8+ln*.2,-44,36+ln*1.3+(at<0 and -14 or 0),-38+(at<0 and -26 or max(0,at)*16)+c*2,0)
  ruban("cou",41,#q,false)
  local nx,ny=q[#q][1]+4,q[#q][2]-8; local a=rad(10)+(g.ta or 0)+s*.03; local C,Q,U=V.repere(nx,ny,a); local jx=rad(o*32)
  -- crinière
  for i=0,8 do local b=rad(104+i*21); local r=36+(i%2)*10; local x,y=cos(b),-sin(b); part{layer="crinière",ramp=CR,seed=i,poil=8,meche=5,k=6,grain=.55,bias=i%2==0 and -.08 or .02,s={C(x*8,y*8,10,x*r*.6-6,y*r*.56,8),C(x*r*.6-6,y*r*.56,8,x*r-14-at*5+s*2,y*r*.86+6,1.4)}} end
  -- bois de cerf
  local function corne(nm,x,y,b) part{layer=nm,ramp=OS,tex="ecaille",maille=5,k=3,grain=.2,bias=b,s={C(x,y,5.4,x-14,y-18,4.4),C(x-14,y-18,4.4,x-32,y-30,3),C(x-32,y-30,3,x-46,y-30,.9),C(x-15,y-19,3.4,x-13,y-36,.9),C(x-29,y-28,2.6,x-32,y-43,.8)}} end
  corne("cornes",12,-12,-.12)
  part{layer="tête",ramp=EC,tex="peau",k=5,bias=-.1,s={C(4,10,8,38*cos(jx),12+38*sin(jx),5.4)}}
  part{layer="tête",ramp=CR,poil=7,meche=4,k=4,grain=.5,s={C(6,16,6,30*cos(jx),20+30*sin(jx),4)}}
  K_jx=jx
  part{layer="tête",ramp=EC,tex="ecaille",maille=5,k=8,grain=.26,s={C(-2,-2,16,10,-4,14,{a=pi}),C(14,-1,11,34,2,8,{a=pi}),C(38,-1,8.4,44,0,7.4,{a=pi})},col=function(u,v,n,l,x,y) local a1,b1=U(x,y); if b1>4.6 and a1>2 then return VE,-.06 end end}
  part{layer="tête",ramp=EC,tex="peau",k=2,bias=.1,s={C(44,-6,4.6,46,-6,4.4)}}
  part{layer="tête",ramp=CR,poil=6,meche=4,k=4,grain=.5,s={C(18,-13,4.4,2,-17,6),C(2,-17,6,-14,-22,3)}}
  part{layer="tête",ramp=EC,tex="peau",k=2,s={C(-9,2,5,-25,-4,1)}}
  corne("cornes 2",2,-13,0)
  V.render(); L.on("traits",f); local mt=math.tan(jx)
  L.fill("n",{Q(8,8),Q(47,6),Q(40,8+38*mt),Q(12,10+12*mt)}); if o>.4 then L.pen("o",{Q(16,10+13*mt),Q(28,9+26*mt),Q(38,7+34*mt)},4); L.pen("p",{Q(17,9+13*mt),Q(28,8+26*mt),Q(37,6+34*mt)},2) end
  L.pen("k",{Q(6,8),Q(26,8.6),Q(48,5.4)},2); for i=0,6 do local u=14+i*5; L.fill("x",{Q(u-1.6,8),Q(u+1.6,8),Q(u,12+(i>4 and 4 or 0))}) end; for i=0,4 do local u=16+i*5; L.fill("x",{Q(u-1.4,10+u*mt),Q(u+1.4,10+u*mt),Q(u,6+u*mt)}) end
  L.disc("k",Q(47,-5)[1],Q(47,-5)[2],4); L.pen("k",{Q(12,-7),Q(20,-4),Q(26,-1)},5); L.pen(OE,{Q(16,-3.4),Q(21,-1.4)},4); L.pen("W",{Q(17,-3.6),Q(19,-2.8)},2); L.pen("k",{Q(20,-2)},2)
  -- moustaches
  for _,k in ipairs{0,1} do local b=k*7; local w={Q(46-b,3),Q(60-b,12+s*4),Q(56-b,28+c*4),Q(68-b,40+s*6),Q(62-b,54+c*6)}; L.pen("k",w,4); L.pen("z",w,2); L.pen("A",{w[1],w[2]},1) end
end
local id=app.params.kind; L.new(260,226,124,196,13,{"queue","patte 2","corps","patte","cou","crinière","cornes","tête","cornes 2","traits"}); local A={}
for i=0,7 do A[#A+1]={T*i/8,{}} end
for _,v in ipairs{{arm=-.5,cr=6,op=.3,ta=-.1},{arm=-1,cr=10,op=.6,ta=-.25},{arm=.6,op=1,ta=.05},{arm=1,cr=8,op=1,ta=.2},{arm=.4,cr=3,op=.4,ta=.1}} do A[#A+1]={0,v} end
local seul=tonumber(app.params.seul or 0); for i,v in ipairs(A) do if seul==0 or i==seul or i==seul+10 then trace(i,v[1],v[2]) end end
L.tag("walk",1,8,110); L.tag("attack",9,13,100); L.save(app.params.out)
