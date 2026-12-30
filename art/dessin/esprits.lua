-- Créatures debout modelées en volumes : crapaud bandit, goule, jiangshi, mariée, soldat d'argile, yaksha, rois taureaux.
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local V=dofile(dir.."/volume.lua")(L)
local sin,cos,pi,max,min,abs,rad,floor=math.sin,math.cos,math.pi,math.max,math.min,math.abs,math.rad,math.floor
local T=2*pi; local cap,part,R,pas,repere,ik=V.cap,V.part,V.ramp,V.pas,V.repere,V.ik; local B={}
local NOIR=R"0e0c13 17141d 231f2a 332e3a 46404d 5d5663 787080"
local OS=R"3a2c2a 6a5646 a08a68 d2bd92 f1e4c4 fffbea"
local ROUGE=R"3a0c14 5c101e 8a1a28 b62c2e d84c3a f0805a"
local OR=R"5a2a10 8a5220 c07c2a e2a53a ffd76a fff3b0"
local FER=R"15141c 25242e 3a3944 565562 7b7a86 a6a6b0 d8dae0"
local ACIER=R"232c3e 3e4c64 62748e 90a4b8 c0d0da eef6fa"
local BOIS=R"2a120c 4a2014 703420 98502c c07840"
-- c : gabarit ; g : pose (arm = -1 armé … 1 frappé, op = gueule, cr = tassé, saut)
local function homme(f,p,g,c)
  local at=g.arm or 0; local fr=g.arm~=nil; local ln=at*(c.elan or 8); local vol=(g.saut or 0)+(c.flotte or 0)
  local bob=fr and 0 or (c.saut and 0 or abs(cos(p))*2-1); local cr=g.cr or 0
  local hx,hy=ln*.5,c.hy+bob+cr-vol; local sx,sy=c.sx+ln,c.sy+bob*.8+cr*1.6-vol
  local K={hx=hx,hy=hy,sx=sx,sy=sy,at=at,p=p,g=g,f=f,s=fr and 0 or sin(p),vol=vol,op=g.op or 0,fr=fr}
  V.begin(f)
  local function jambe(nm,ph,back) if not c.j then return end; local j=c.j; local fx,fy=pas(ph,c.pas or 9,c.leve or 5)
    if c.saut then fx,fy=0,0 end; if fr then fx,fy=(back and 7+at*4 or -6-abs(at)*2),0 end; fx=fx+(back and 5 or -3)+(j.x or 0); fy=fy-vol
    local X,Y=hx+(back and 5 or -3),hy; local mx,my=ik(X,Y,fx-1,fy-6,j.l[1],j.l[2],1); local ra=back and (j.loin or j.ramp) or j.ramp
    part{layer=nm,ramp=ra,seed=back and 3 or 4,tex=j.tex or "peau",poil=j.poil,k=3,grain=j.grain or .16,bias=back and -.12 or 0,col=j.col,s={cap(X,Y,j.r[1],mx,my,j.r[2]),cap(mx,my,j.r[2]*.95,fx-1,fy-5,j.r[3])}}
    if j.sus then j.sus(K,mx,my,fx,fy,back,nm) end
    local b=j.pied or {ramp=ra,r=3.4,l=7}; part{layer=nm,ramp=b.ramp,tex="peau",k=2,grain=.08,bias=back and -.1 or 0,s={cap(fx-2,fy-b.r-.4,b.r+.5,fx+b.l-1,fy-b.r*.8,b.r*.9)}}
    if j.griffes then for i=0,2 do part{layer=nm,ramp=OS,k=1,tex="peau",s={cap(fx+b.l-3+i*2.4,fy-2.4,1.6,fx+b.l+1+i*2.4,fy-.8,.5)}} end end end
  local function bras(nm,back) local b=c.b; local X,Y=sx+(back and (b.ec or 8) or -(b.ec or 8)),sy+(b.dy or 0); local tx,ty
    if c.mains then tx,ty=c.mains(K,back) else
      local q=back and -1 or 1; tx=X+(b.rx or 6)-K.s*7*q; ty=hy-(b.ry or 4)
      if fr and not (back and not b.deux) then local u=(at+1)/2; tx=X+(-16)*(1-u)+(b.port or 28)*u; ty=Y+(-26)*(1-u)+(b.bas or 14)*u-(sin(u*pi)*14) end end
    local mx,my=ik(X,Y,tx,ty,b.l[1],b.l[2],-1); local ra=back and (b.loin or b.ramp) or b.ramp
    part{layer=nm,ramp=ra,seed=back and 6 or 7,tex=b.tex or "peau",poil=b.poil,k=3.5,grain=b.grain or .16,bias=back and -.12 or 0,joint=(not back and b.soude) and {X,Y,b.r[1]+3} or nil,s={cap(X,Y,b.r[1],mx,my,b.r[2]),cap(mx,my,b.r[2]*1.02,tx,ty,b.r[3])}}
    K[back and "m2" or "m1"]={tx,ty,mx,my,X,Y}; if b.sus then b.sus(K,nm,back) end
    local m=b.main or {ramp=ra,r=3.6}; part{layer=nm,ramp=m.ramp,tex="peau",k=2,grain=.08,bias=back and -.1 or 0,s={cap(tx,ty,m.r,tx+2,ty+1,m.r*.9)}} 
    if b.griffes then local a=math.atan(ty-my,tx-mx); for i=-1,1 do local q=a+i*.38; part{layer=nm,ramp=OS,k=1,tex="peau",s={cap(tx+cos(q)*m.r,ty+sin(q)*m.r,1.7,tx+cos(q)*(m.r+b.griffes),ty+sin(q)*(m.r+b.griffes)+1,.5)}} end end end
  local function angle() if fr then return rad(-128+(at+1)*.5*(c.balaie or 150)) end; return rad(c.repos or -60)+K.s*.06 end
  K.angle=angle()
  if c.dos then c.dos(K,c) end
  bras("bras arrière",true); if c.arme2 then c.arme2(K,c) end; jambe("jambe arrière",p+pi,true); jambe("jambe avant",p,false)
  c.corps(K,c); c.tete(K,c)
  if c.arme and c.b then local b=c.b -- l'arme passe devant le corps, derrière la main
    local sv=#V.parts; bras("bras avant",false); local tmp={}; for i=sv+1,#V.parts do tmp[#tmp+1]=V.parts[i] end; for i=#V.parts,sv+1,-1 do V.parts[i]=nil end
    c.arme(K,c); for _,q in ipairs(tmp) do V.parts[#V.parts+1]=q end
  else bras("bras avant",false) end
  if c.devant then c.devant(K,c) end
  V.render(); c.traits(K,c)
end
------------------------------------------------------------------ crapaud bandit
local VERT=R"0f1710 1c2a18 2f4222 4a5f2e 6a803c 8fa352 b8c67a"
local VENTRE=R"4a4030 75684a a29568 c8bd8c e6deb4 f8f4d8"
local PAILLE=R"2c1a10 4e321a 7a5428 a87a3c d0a558 ecd08a"
B.crapaud={hy=-20,sx=3,sy=-36,elan=9,pas=9,leve=6,repos=-8,
 j={ramp=VERT,l={12,11},r={11,7,4.4},grain=.3,pied={ramp=VERT,r=3.4,l=12}},
 b={ramp=VERT,l={14,13},r={8,6,4.4},ec=11,dy=4,ry=2,rx=12,port=27,bas=16,grain=.3,main={ramp=VERT,r=4.4},soude=true},
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=VERT,tex="peau",seed=1,k=9,grain=.34,s={cap(hx-1,hy-3,20,sx,sy+2,18)},col=function(u,v,ny,l,x,y) if x>hx+1+(y-hy)*-.12 and y>sy+3 then return VENTRE,(floor((y+x*.1)/4)%3==0) and -.1 or .02 end end}
  part{layer="habits",ramp=PAILLE,seed=5,poil=8,meche=4,k=5,grain=.5,s={cap(sx-9,sy-6,11,sx-16,sy+12,9),cap(sx+2,sy-10,8,sx-9,sy-4,9)}}
  part{layer="habits",ramp=ROUGE,tex="tissu",k=2,grain=.2,s={cap(hx-18,hy-3,4,hx+2,hy+3,4.4),cap(hx+2,hy+3,4.4,hx+18,hy-3,3.6)}}
  part{layer="habits",ramp=ROUGE,tex="tissu",poil=3,k=2,grain=.2,s={cap(hx+7,hy+3,3.4,hx+9-K.s*2,hy+16,3)}} end,
 tete=function(K,c) local nx,ny=K.sx+6+K.at*4,K.sy-14; local C,Q,U=repere(nx,ny,rad(4)); K.Q=Q; local o=K.op
  part{layer="tête",ramp=VENTRE,tex="peau",k=4,grain=.1,bias=-.08,s={C(-8,9+o*2,7,14,10+o*4,6)}}
  part{layer="tête",ramp=VERT,tex="peau",seed=4,k=7,grain=.34,s={C(-9,0,12,8,0,11),C(8,2,9,17,4,6.4),C(-6,-9,6.4,-5,-9,6.4),C(9,-9,6.4,10,-9,6.4)}} 
  for i,v in ipairs{{-14,-5},{-1,-6},{-10,4},{3,-3},{-17,2}} do part{layer="tête",ramp=VERT,tex="peau",k=1,bias=.08,trait=false,s={C(v[1],v[2],2.2,v[1]+.3,v[2],2.2)}} end end,
 arme=function(K) local h=K.m1; local C,Q=repere(h[1],h[2],K.angle); K.A=Q
  part{layer="arme",ramp=BOIS,tex="tissu",k=1,s={C(-7,0,2.4,8,0,2.2)}}
 end,
 traits=function(K) local A=K.A; L.on("arme",K.f)
  L.fill("G",{A(9,-4),A(30,-6),A(35,-2),A(34,9),A(30,10),A(9,6)}); L.fill("H",{A(10,-3),A(30,-5),A(33,-2),A(30,1),A(10,0)},true); L.fill("D",{A(9,3),A(33,6),A(34,9),A(30,10),A(9,6)},true); L.pen("W",{A(9,6),A(30,9.4),A(34,8)},1,true); L.disc("k",A(28,-2)[1],A(28,-2)[2],3,true); L.outline(); L.pen("y",{A(8,-5),A(8,6)},3); L.outline()
  local Q,o=K.Q,K.op; L.on("tête",K.f)
  if o>.2 then L.fill("n",{Q(-10,6),Q(5,7),Q(21,6),Q(16,8+o*6),Q(-6,8+o*4)}); L.pen("p",{Q(0,9+o*3),Q(12,9+o*4)},3) end
  L.pen("k",{Q(-13,3),Q(-7,6.6),Q(6,7.4),Q(17,6.6),Q(23,3)},1)
  for _,x in ipairs{-5,10} do local q=Q(x,-9.4); L.disc("y",q[1],q[2],8); L.disc("9",q[1]+.4,q[2]-.4,6); L.disc("k",q[1]+1.4,q[2],4); L.pen("W",{Q(x+1,-11)},1); L.pen("k",x<0 and {Q(x-4,-14),Q(x+4,-11.4)} or {Q(x-4,-11.4),Q(x+4,-14)},2) end
  L.pen("k",{Q(19,1)},1); L.pen("k",{Q(15,.4)},1) end}
------------------------------------------------------------------ goule : maigre, longues griffes
local GRISE=R"14161a 262b2c 3f4a46 5f6e62 86957f aebaa0 d4dcc4"
B.goule={hy=-34,sx=12,sy=-56,elan=12,pas=11,leve=7,
 j={ramp=GRISE,l={17,16},r={7,4.4,2.8},grain=.24,griffes=true,pied={ramp=GRISE,r=3,l=8}},
 b={ramp=GRISE,l={20,21},r={6.4,4,2.8},ec=6,dy=4,ry=-8,rx=14,port=34,bas=16,griffes=9,grain=.24,main={ramp=GRISE,r=3.8},deux=true},
 corps=function(K) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=GRISE,tex="peau",k=8,grain=.2,s={cap(hx,hy-1,8,sx-3,sy+5,13),cap(sx-10,sy+2,9,sx+3,sy+3,10)},col=function(u,v,ny,l,x,y) local q=(y-sy-6)-(x-sx)*.35; if x>hx-1 and y>sy+4 and y<hy-5 and floor(q)%5==0 then return nil,-.24 end end}
  part{layer="corps",ramp=GRISE,tex="peau",k=1.5,bias=.05,s={cap(sx-13,sy-4,2.6,sx-13.4,sy-4,2.4),cap(sx-15,sy+2,2.6,sx-15,sy+2,2.4),cap(sx-15,sy+9,2.4,sx-15,sy+9,2.4)}}
  part{layer="habits",ramp=R"1c1014 301a1e 4c2a2a 6e4238 8e5e48 ac7e60",tex="tissu",poil=7,meche=6,k=3,grain=.3,s={cap(hx-8,hy-3,5,hx+8,hy-3,5),cap(hx-3,hy,8,hx-4-K.s*3,hy+14,8)}} end,
 tete=function(K) local nx,ny=K.sx+14+K.at*5,K.sy-9; local C,Q=repere(nx,ny,rad(14)-K.op*.2); K.Q=Q; local o=K.op; local jx=rad(o*30)
  part{layer="tête",ramp=NOIR,poil=10,meche=4,k=5,grain=.5,s={C(2,-8,8,-12,-4,9),C(-12,-4,9,-22,12+K.s*2,5),C(-8,2,7,-14,20,4)}}
  part{layer="tête",ramp=GRISE,tex="peau",k=2,bias=-.06,s={C(1,7,4.4,11*cos(jx),9+11*sin(jx),3)}}
  part{layer="tête",ramp=GRISE,tex="peau",k=4,grain=.14,s={C(0,-2,9.4,4,-2,8.4),C(6,2,6,10,4,4.4)}}
  part{layer="tête",ramp=GRISE,tex="peau",k=1,s={C(-6,0,3,-13,-6,.8)}}
  part{layer="tête",ramp=NOIR,poil=7,meche=4,k=3,grain=.5,s={C(3,-10,4.4,-9,-7,6)}} end,
 traits=function(K) local Q,o=K.Q,K.op; L.on("tête",K.f)
  L.fill("n",{Q(3,6),Q(14,5.4),Q(12,8+o*6),Q(4,8+o*3)}); for i=0,3 do L.pen("x",{Q(4+i*3,6),Q(4+i*3,7.4)},1) end; if o>.4 then for i=0,2 do L.pen("x",{Q(5+i*2.6,8+o*(2+i))},1) end end
  L.fill("k",{Q(3,-4),Q(10,-3),Q(10,1),Q(4,1)}); L.disc("9",Q(7,-1)[1],Q(7,-1)[2],2); L.pen("k",{Q(12,2)},1) end}
------------------------------------------------------------------ jiangshi : bonds raides, robe de mandarin
local SOIE=R"0e1022 181c38 263056 38487a 52689c 7a92bc"
local CHAIR=R"1c2a2c 34484a 587470 80a094 acc8b0 d6e8d0"
local function hanfu(K,ramp,w,len,tr) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy; local s=K.s
  part{layer="habits",ramp=ramp,tex="tissu",seed=3,k=6,grain=.3,s={cap(sx-3,sy+6,w,hx,hy,w*.84),cap(hx,hy,w*.84,hx-1-s*2-K.at*3,-K.vol,w*1.34),cap(sx-7,sy+3,w*.62,sx+6,sy+3,w*.6)},col=tr,coupe=function(x,y) return y<-K.vol-len+1.6*sin(x*.55)*.6 end} end
B.jiangshi={hy=-32,sx=2,sy=-60,elan=5,saut=true,
 j={ramp=NOIR,x=1,l={16,16},r={6,5.4,5},tex="tissu",pied={ramp=R"14121a 24212c 38343f 565060 8a8494 e0dcd8",r=3.8,l=9}},
 b={ramp=SOIE,tex="tissu",l={17,16},r={7,6.4,6.4},ec=6,dy=3,grain=.3,griffes=9,main={ramp=CHAIR,r=3.6}},
 mains=function(K,back) local u=max(0,K.at); return K.sx+30+u*8+(back and 3 or -2),K.sy+4+(back and -3 or 2)+(K.at<0 and -14 or 0)+u*3-K.g.saut*.15 end,
 dos=function(K) part{layer="dos",ramp=NOIR,poil=3,tex="ecaille",maille=4,k=2,grain=.4,s={cap(K.sx-9,K.sy-10,4,K.sx-15-K.g.saut*.3,K.sy+8,3.4),cap(K.sx-15-K.g.saut*.3,K.sy+8,3.4,K.sx-13-K.g.saut*.8,K.sy+27-K.g.saut*.5,2)}} end,
 corps=function(K) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy; hanfu(K,SOIE,12.5,9,function(u,v,ny,l,x,y) if y>-K.vol-15 and y<-K.vol-12 then return OR,0 end; if abs(x-hx-7)<1 and y>sy+4 then return nil,-.25 end end)
  part{layer="habits",ramp=OR,tex="peau",k=1,grain=.4,s={cap(sx+4,sy+17,7.4,sx+4.4,sy+17,7.4)},col=function(u,v,ny,l) if u*u+v*v<30 then return ROUGE,(floor(u)+floor(v))%3==0 and .25 or 0 end end}
  for i=0,4 do local a=i/4; part{layer="habits",ramp=BOIS,tex="peau",k=1,s={cap(sx-8+a*17,sy+2+sin(a*pi)*9,2.3,sx-8+a*17,sy+2.4+sin(a*pi)*9,2.3)}} end end,
 tete=function(K) local nx,ny=K.sx+4,K.sy-13; local C,Q=repere(nx,ny,K.at*.1); K.Q=Q
  part{layer="tête",ramp=CHAIR,tex="peau",k=4,grain=.14,s={C(0,-1,10,3,0,9),C(4,6,6,5,7,5.4)}}
  part{layer="tête",ramp=NOIR,tex="tissu",k=2,grain=.1,s={C(-13,-7.5,3.4,13,-7.5,3.2)}}
  part{layer="tête",ramp=NOIR,tex="tissu",k=4,grain=.2,s={C(-6,-11,7,6,-11,6.6),C(-1,-15,5,1,-15,5)},col=function(u,v,ny,l,x,y) if y<ny-13 then return ROUGE,.05 end end}
  part{layer="tête",ramp=OR,tex="peau",k=1,s={C(0,-21,2.6,0,-22.4,2)}} end,
 traits=function(K) local Q,o=K.Q,K.op; L.on("tête",K.f)
  for _,x in ipairs{-1,8} do L.fill("k",{Q(x-2,-3),Q(x+3,-3),Q(x+2,1),Q(x-1,1)}); L.pen("p",{Q(x+1,-1)},1) end
  L.pen("k",{Q(0,8),Q(9,8)},2+(o>.4 and 2 or 0)); L.pen("x",{Q(2,8),Q(2,11)},1); L.pen("x",{Q(7,8),Q(7,11)},1)
  local s=K.g.saut*.12; L.fill("A",{Q(1,-8),Q(7,-8),Q(7+s,7),Q(1+s,7)}); L.outline(); L.pen("p",{Q(3,-5),Q(5,-5)},1); L.pen("p",{Q(4,-5),Q(4,4)},1); L.pen("p",{Q(2,-1),Q(6,-1)},1); L.pen("p",{Q(2,3),Q(6,2)},1) end}
------------------------------------------------------------------ mariée fantôme
local NACRE=R"5a4a66 8a7894 b8a8b8 dccfd2 f4ece6 ffffff"
B.mariee={hy=-36,sx=2,sy=-60,elan=8,flotte=9,
 b={ramp=ROUGE,tex="tissu",l={16,15},r={5.4,6,6.6},ec=5,dy=4,grain=.34,griffes=7,main={ramp=NACRE,r=2.8},
  sus=function(K,nm,back) local h=back and K.m2 or K.m1; part{layer=nm,ramp=ROUGE,tex="tissu",seed=9,poil=5,meche=7,k=4,grain=.4,bias=back and -.1 or 0,s={cap(h[1]-2,h[2]+3,6.6,h[1]-9-K.s*3,h[2]+19,8),cap(h[3],h[4],6,h[1]-2,h[2]+2,6.4)}} end},
 mains=function(K,back) local u=max(0,K.at); return K.sx+(back and 22 or 15)+u*16,K.sy+(back and 6 or 13)-u*8+(K.at<0 and -16 or 0)+sin(K.p+(back and 1 or 0))*2 end,
 dos=function(K) local s=K.s; for i=0,2 do part{layer="dos",ramp=NOIR,seed=i,poil=9,meche=5,k=5,grain=.55,s={cap(K.sx-3,K.sy-14,9,K.sx-14-i*3-K.at*8,K.sy+4+i*5,7),cap(K.sx-14-i*3-K.at*8,K.sy+4+i*5,7,K.sx-22-i*5-s*4-K.at*12,K.sy+24+i*8,3)}} end end,
 corps=function(K) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy; local s=K.s; local by=-4-K.vol
  part{layer="habits",ramp=ROUGE,tex="tissu",seed=3,poil=10,meche=8,k=7,grain=.5,s={cap(sx-2,sy+5,9,hx,hy,8.4),cap(hx,hy,8.4,hx-6-s*4-K.at*7,by-4,14),cap(hx+2,hy+8,8,hx+7-s*2-K.at*3,by-6,9)},col=function(u,v,ny,l,x,y) local b=by-9+sin(x*.5+s)*1.6; if y>b and y<b+3 then return OR,0 end end}
  part{layer="habits",ramp=OR,tex="ecaille",maille=4,k=2,grain=.3,s={cap(sx-9,sy+18,4,sx+8,sy+18,4)}}; part{layer="habits",ramp=ROUGE,tex="tissu",k=2,poil=3,s={cap(sx+4,sy+20,3,sx+5-s*2,sy+41,3)}} end,
 tete=function(K) local nx,ny=K.sx+4+K.at*4,K.sy-13; local C,Q=repere(nx,ny,rad(6)+K.at*.1); K.Q=Q
  part{layer="tête",ramp=NACRE,tex="peau",k=4,grain=.08,s={C(2,-1,9.6,5,0,8.8),C(6,5,5.6,7,7,4.6)}}
  part{layer="tête",ramp=NOIR,poil=4,meche=4,k=4,grain=.5,s={C(-5,-9,6,6,-11,2.6),C(-8,0,5,-9,14,4)}}
  part{layer="tête",ramp=ROUGE,tex="tissu",poil=5,meche=6,k=4,grain=.4,s={C(-7,-10,6,-13,6,6),C(-13,6,6,-19-K.s*2,24,6)}}
  part{layer="tête",ramp=OR,tex="ecaille",maille=3,k=2,grain=.4,s={C(-8,-13,3.4,8,-13,3),C(0,-16,3,0,-19,1.6)}}; for i=0,3 do part{layer="tête",ramp=OR,tex="peau",k=1,s={C(-6+i*5,-15,1.8,-7+i*5.6,-20,.9)}} end end,
 traits=function(K) local Q,o=K.Q,K.op; L.on("tête",K.f)
  for _,x in ipairs{1,9} do L.pen("k",{Q(x-2,-1.6),Q(x+2,-1)},2); L.pen("p",{Q(x+.6,-1)},1); L.pen("p",{Q(x,1.4),Q(x-.4,6)},1) end
  if o>.4 then L.fill("n",{Q(3,5),Q(9,5),Q(8,10),Q(4,10)}); L.pen("W",{Q(4,5.4)},1); L.pen("W",{Q(8,5.4)},1) else L.pen("p",{Q(4,6.6),Q(7,6.6)},2) end; L.pen("p",{Q(5,-6)},2)
  for i=0,2 do L.pen("z",{Q(9,-11+i*2),Q(9.4,-10+i*2)},1) end end}
------------------------------------------------------------------ soldat d'argile
local ARG=R"1e1412 3a261e 5a3c2c 7e583e a57a56 c99f76 e8c8a0"
local PLAQ=R"1c1614 342824 50403a 6e5b50 8f7a6a b49f8a"
B.terracotta={hy=-36,sx=2,sy=-62,elan=10,pas=9,leve=5,repos=-50,balaie=140,
 j={ramp=ARG,l={16,15},r={7.4,6,4.6},tex="tissu",grain=.2,pied={ramp=PLAQ,r=3.6,l=9},sus=function(K,mx,my,fx,fy,back,nm) part{layer=nm,ramp=PLAQ,tex="lames",maille=4,k=2,grain=.3,bias=back and -.12 or 0,s={cap(mx+1,my+3,5,fx,fy-7,4.6)}} end},
 b={ramp=ARG,tex="tissu",l={16,15},r={7,6,4.4},ec=9,dy=4,ry=-2,rx=14,port=26,bas=12,grain=.2,main={ramp=ARG,r=4},
  sus=function(K,nm,back) local h=back and K.m2 or K.m1; part{layer=nm,ramp=PLAQ,tex="lames",maille=5,k=2,grain=.34,bias=back and -.12 or 0,s={cap(h[5],h[6]-1,8.6,h[5]+(h[3]-h[5])*.5,h[6]+(h[4]-h[6])*.5,7.6)}} end},
 corps=function(K) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=ARG,tex="tissu",k=5,grain=.34,s={cap(hx-1,hy-4,11,hx-2-K.s*2,hy+26,16)},coupe=function(x,y) return y<hy+19+sin(x*.6)*1.4 end}; for i=-1,1 do part{layer="corps",ramp=PLAQ,tex="lames",maille=5,k=3,grain=.34,s={cap(hx+i*9,hy+2,6.4,hx+i*10-1-K.s*2,hy+12,6.4)},coupe=function(x,y) return y<hy+14 end} end
  part{layer="corps",ramp=PLAQ,tex="lames",maille=6,seed=2,k=6,grain=.36,s={cap(sx-1,sy+6,14,hx,hy-2,12),cap(hx,hy-2,12,hx,hy+5,12)}}
  part{layer="corps",ramp=ROUGE,tex="tissu",k=2,s={cap(hx-12,hy-5,3,hx+12,hy-5,3)}}; part{layer="corps",ramp=OR,tex="peau",k=1,s={cap(hx+5,hy-5,4,hx+5.4,hy-5,4)}}
  part{layer="corps",ramp=ROUGE,tex="tissu",poil=3,k=3,grain=.3,s={cap(sx-9,sy-3,5,sx+8,sy-1,5.4),cap(sx-8,sy-3,5,sx-19-K.at*5,sy+11+K.s*3,3)}} end,
 tete=function(K) local nx,ny=K.sx+4,K.sy-14; local C,Q=repere(nx,ny,rad(2)+K.at*.08); K.Q=Q
  part{layer="tête",ramp=ARG,tex="peau",k=4,grain=.12,s={C(0,-1,10,4,0,9),C(5,6,6.6,6,8,5.4)}}
  part{layer="tête",ramp=PLAQ,poil=2,meche=4,k=3,grain=.4,s={C(-7,-6,6,5,-10,5),C(-9,0,5,-9,5,4)}}
  part{layer="tête",ramp=PLAQ,k=2,grain=.4,s={C(-4,-15,5.6,-3,-19,4)}}; part{layer="tête",ramp=ROUGE,tex="tissu",poil=3,k=1,s={C(-9,-14,2.6,2,-15,2.6),C(-9,-14,2.4,-18-K.at*3,-8+K.s*2,1.6)}} end,
 arme=function(K) local h=K.m1; local C,Q=repere(h[1],h[2],K.angle); K.A=Q
  part{layer="arme",ramp=BOIS,tex="tissu",k=1,s={C(-28,0,2,38,0,2)}}; part{layer="arme",ramp=ROUGE,poil=5,meche=3,k=2,grain=.4,s={C(33,1,3.4,27,6,3)}}
  part{layer="arme",ramp=R"16302c 285248 40786a 66a08c 9cccb0 daf0d8",tex="peau",k=2,grain=.1,s={C(38,0,3.6,56,0,1),C(40,0,3.4,42,16,3),C(42,16,3,37,24,1)}} end,
 traits=function(K) local Q,o=K.Q,K.op; L.on("tête",K.f)
  for _,x in ipairs{1,9} do L.pen("k",{Q(x-2,-2),Q(x+2,-1.6)},2); L.pen("8",{Q(x,-1)},1); L.pen("k",{Q(x-3,-5),Q(x+2,-4)},1) end
  L.pen("k",{Q(5,0),Q(6,3)},1); L.pen("[",{Q(1,6),Q(5,4.4),Q(10,6)},2); L.pen("k",{Q(4,8),Q(8,8)},1+(o>.4 and 2 or 0))
  L.pen("k",{Q(-4,-4),Q(-2,0),Q(-5,3),Q(-3,7)},1) end}
------------------------------------------------------------------ yaksha : démon à cornes, massue de fer
local INDIGO=R"120f24 211b42 352c66 4e438c 6f64ae 988fcc c8c2e6"
local BRAISE=R"200c0c 401410 6a2014 963418 c05420 e88638 ffc068"
local function colosse(o) local c={hy=-44,sx=4,sy=-76,elan=12,pas=11,leve=6,repos=-118,balaie=160}; for k,v in pairs(o) do c[k]=v end; return c end
B.yaksha=colosse{peau=INDIGO,
 j={ramp=INDIGO,l={19,18},r={11,8,5.4},grain=.2,griffes=true,pied={ramp=INDIGO,r=4.4,l=10}},
 b={ramp=INDIGO,l={20,19},r={11,8.6,6},ec=14,dy=4,ry=2,rx=9,port=32,bas=18,grain=.2,griffes=5,main={ramp=INDIGO,r=5.6},
  sus=function(K,nm,back) local h=back and K.m2 or K.m1; local ax,ay=h[3]+(h[1]-h[3])*.55,h[4]+(h[2]-h[4])*.55; part{layer=nm,ramp=OR,tex="ecaille",maille=3,k=2,grain=.3,bias=back and -.14 or 0,s={cap(ax,ay,7.6,ax+(h[1]-h[3])*.18,ay+(h[2]-h[4])*.18,7.2)}} end},
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy; local P=c.peau
  part{layer="corps",ramp=P,tex="peau",k=9,grain=.18,s={cap(hx,hy-2,13,sx-2,sy+10,17),cap(sx-13,sy+4,12,sx+11,sy+4,12)},col=function(u,v,ny,l,x,y) local mx=sx+5+(y-sy)*-.12; if y>sy+16 and y<hy-4 and x>hx-6 then if abs(x-mx)<.8 or floor(y-sy)%7==0 then return nil,-.16 end end end}
  part{layer="corps",ramp=P,tex="peau",k=4,grain=.14,bias=.05,trait=P[2],s={cap(sx+10,sy+9,8,sx+11,sy+10,7.4)}}; part{layer="corps",ramp=P,tex="peau",k=4,grain=.14,bias=.03,trait=P[2],s={cap(sx-4,sy+10,8,sx-3,sy+11,7.4)}}
  part{layer="habits",ramp=R"2c1a10 5a3818 8e5e24 bc8a3a e0b45c f6dc94",poil=6,meche=6,k=4,grain=.2,s={cap(hx-10,hy+1,9,hx+10,hy+1,9),cap(hx-4,hy+4,9,hx-6-K.s*2,hy+16,10)},col=function(u,v,ny,l,x,y) if (x*.8+y*.55+sin(y*.5)*1.6)%8<2.6 then return NOIR,0 end end}
  part{layer="habits",ramp=ROUGE,tex="tissu",k=2,grain=.3,s={cap(hx-14,hy-4,4,hx+14,hy-4,4),cap(hx+8,hy-3,3.6,hx+11-K.s*3,hy+18,3.2)}}; part{layer="habits",ramp=OR,tex="peau",k=1,s={cap(hx+4,hy-4,5.4,hx+4.4,hy-4,5.4)}}
  for i=0,5 do local a=i/5; part{layer="habits",ramp=OS,tex="peau",k=1,s={cap(sx-12+a*25,sy-1+sin(a*pi)*15,3.2,sx-12+a*25,sy-.6+sin(a*pi)*15,3.2)}} end end,
 tete=function(K,c) local nx,ny=K.sx+9+K.at*5,K.sy-13; local C,Q=repere(nx,ny,rad(8)-K.op*.14); K.Q=Q; local o=K.op; local P=c.peau; local jx=rad(o*24)
  part{layer="tête",ramp=c.crin or ROUGE,poil=11,meche=5,k=6,grain=.55,s={C(0,-9,10,-14,-4,11),C(-14,-4,11,-24,14+K.s*2,7),C(-10,4,8,-14,18,5)}}
  part{layer="tête",ramp=P,tex="peau",k=3,bias=-.06,s={C(1,8,6.4,11*cos(jx),10+11*sin(jx),5)}}
  part{layer="tête",ramp=P,tex="peau",k=4,grain=.14,s={C(0,-2,11,5,-2,10),C(7,3,7,12,4,5.4)}}
  part{layer="tête",ramp=P,tex="peau",k=1,s={C(-7,0,3.6,-16,-5,.9)}}
  for _,x in ipairs{8,-3} do part{layer="tête",ramp=OS,tex="ecaille",maille=3,k=2,grain=.2,s={C(x,-10,4,x+4,-19,3),C(x+4,-19,3,x+1,-28,.8)}} end
  part{layer="tête",ramp=c.crin or ROUGE,poil=4,meche=3,k=2,grain=.4,s={C(2,-5.6,2.6,13,-4,2)}} end,
 arme=function(K) local h=K.m1; local C,Q=repere(h[1],h[2],K.angle); part{layer="arme",ramp=BOIS,tex="ecaille",maille=3,k=1,s={C(-10,0,2.8,12,0,3)}}
  for i=0,3 do for _,s in ipairs{-1,1} do part{layer="arme",ramp=FER,tex="peau",k=1,bias=.1,s={C(18+i*8,s*(4+i*.7),2.2,20+i*8,s*(10+i*.9),.5)}} end end
  part{layer="arme",ramp=FER,tex="peau",k=3,grain=.14,s={C(13,0,4.6,44,0,7.6)}}; for i=0,3 do part{layer="arme",ramp=FER,tex="peau",k=1,bias=.14,s={C(18+i*8,0,2,18.4+i*8,0,1.8)}} end end,
 traits=function(K) local Q,o=K.Q,K.op; L.on("tête",K.f)
  L.fill("n",{Q(3,7),Q(17,6),Q(15,9+o*6),Q(4,10+o*3)}); L.pen("k",{Q(2,7),Q(9,7),Q(17,5.6)},1); for i=0,3 do L.pen("x",{Q(5+i*3,7.6),Q(5+i*3,8.6)},1) end; L.pen("W",{Q(5,11+o*3),Q(5,5)},2); L.pen("W",{Q(14,10+o*5),Q(14.6,4.4)},2)
  L.pen("k",{Q(3,-3),Q(8,-1.6)},3); L.pen("k",{Q(11,-2),Q(14,-2)},3); L.pen("9",{Q(5,-1.6),Q(7,-1)},1); L.pen("9",{Q(12,-1.2),Q(13,-1.2)},1); L.pen("k",{Q(13,2)},1) end}
------------------------------------------------------------------ rois taureaux : armure lamellaire, grande hache
local CUIR=R"1a0c0e 34151a 582325 803630 aa5440 cc7c58 e8aa80"
local HK={}
local function tete_taureau(K,c) local nx,ny=K.sx+15+K.at*8,K.sy-15; local C,Q,U=repere(nx,ny,rad(14)-K.op*.16); K.Q=Q; local P=c.peau
  part{layer="cornes",ramp=OS,tex="ecaille",maille=5,k=3,grain=.2,bias=-.1,s={C(10,-15,8,22,-27,7),C(22,-27,7,24,-46,4.6),C(24,-46,4.6,14,-60,1)}}
  part{layer="tête",ramp=c.crin,poil=14,meche=6,k=8,grain=.55,s={C(-4,-8,16,-20,2,16),C(-20,2,16,-28,24,9),C(-8,10,14,-6,30,8)}}
  part{layer="tête",ramp=P,poil=3,k=3,s={C(-10,-4,5,-26,-2,3)}}
  part{layer="tête",ramp=P,tex="peau",k=4,bias=-.08,s={C(6,13,8,24,18+K.op*7,7)}}
  part{layer="tête",ramp=P,seed=5,poil=3,k=9,grain=.26,s={C(0,-4,17,8,-3,15),C(12,3,12,28,9,9.6,{a=pi})},col=function(u,v,n,l,x,y) local a=U(x,y); if a>24 then return R"3a2426 6a4440 966858 bc8c74 dab096 f0d4bc",0 end end}
  part{layer="tête",ramp=c.crin,poil=9,meche=5,k=4,grain=.5,s={C(6,-17,7,-6,-15,9)}}
  part{layer="cornes",ramp=OS,tex="ecaille",maille=5,k=3,grain=.2,s={C(-6,-14,9,-24,-22,8),C(-24,-22,8,-36,-40,5.4),C(-36,-40,5.4,-31,-60,1)},col=function(u,v,n,l,x,y,q) if (q==HK[1] and u>9 and u<15) or (q==HK[2] and u>5 and u<10) then return OR,0 end end}; HK=V.parts[#V.parts].s
  part{layer="tête",ramp=c.crin,poil=9,meche=5,k=3,grain=.5,s={C(14,25+K.op*5,5,12+K.s*2,38+K.op*5,2)}} end
B.taureau={peau=CUIR,crin=R"0e0a10 1a1318 2a2026 3e3036 584448 786060",hy=-72,sx=6,sy=-118,elan=16,pas=15,leve=8,repos=-28,balaie=160,
 j={ramp=CUIR,l={30,30},r={17,13,8},poil=3,tex="poil",grain=.26,pied={ramp=NOIR,r=6,l=9},sus=function(K,mx,my,fx,fy,back,nm) part{layer=nm,ramp=FER,tex="lames",maille=6,k=3,grain=.34,bias=back and -.12 or 0,s={cap(mx+3,my-1,11,fx+1,fy-16,9.6)}}; part{layer=nm,ramp=OR,tex="peau",k=2,bias=back and -.12 or 0,s={cap(mx+5,my-3,6.4,mx+5.4,my-3,6.4)}} end},
 b={ramp=CUIR,poil=3,tex="poil",l={31,30},r={16,13,9},ec=24,dy=6,ry=14,rx=26,port=46,bas=30,grain=.26,main={ramp=CUIR,r=8.6},
  sus=function(K,nm,back) local h=back and K.m2 or K.m1; local d=back and -.12 or 0; part{layer=nm,ramp=FER,tex="lames",maille=5,k=3,grain=.34,bias=d,s={cap(h[3]+(h[1]-h[3])*.3,h[4]+(h[2]-h[4])*.3,12.6,h[3]+(h[1]-h[3])*.8,h[4]+(h[2]-h[4])*.8,10.4)}}
   part{layer=nm,ramp=FER,tex="lames",maille=8,k=5,grain=.3,bias=d,s={cap(h[5]-1,h[6]-5,19,h[5]-3,h[6]+6,17)}}; part{layer=nm,ramp=OR,tex="peau",k=2,bias=d,s={cap(h[5]-1,h[6]-1,7,h[5]-.6,h[6]-1,7)}}; for i=-1,1 do part{layer=nm,ramp=OS,tex="peau",k=1,bias=d,s={cap(h[5]+i*9,h[6]-20+abs(i)*4,4,h[5]+i*14,h[6]-33+abs(i)*6,.8)}} end end},
 dos=function(K) part{layer="dos",ramp=ROUGE,tex="tissu",poil=12,meche=12,k=8,grain=.5,s={cap(K.sx-14,K.sy,14,K.hx-20-K.s*4-K.at*10,K.hy+20,18),cap(K.hx-20-K.s*4-K.at*10,K.hy+20,18,K.hx-28-K.s*7-K.at*16,-16,17)}} end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=FER,tex="lames",maille=7,k=12,grain=.36,s={cap(hx,hy-4,22,sx-2,sy+16,28),cap(sx-18,sy+8,17,sx+16,sy+8,17)}}
  part{layer="corps",ramp=FER,tex="peau",k=5,grain=.1,bias=.02,s={cap(sx+13,sy+17,14,sx+12,sy+20,13)}}; part{layer="corps",ramp=OR,tex="peau",k=2,grain=.2,s={cap(sx+14,sy+18,9,sx+14.4,sy+18,9)}}
  part{layer="habits",ramp=FER,tex="lames",maille=6,poil=0,k=6,grain=.36,s={cap(hx-15,hy+4,12,hx-18-K.s*2,hy+26,13)}}; part{layer="habits",ramp=FER,tex="lames",maille=6,k=6,grain=.36,s={cap(hx+15,hy+4,12,hx+19-K.s*2,hy+24,12)}}
  part{layer="habits",ramp=ROUGE,tex="tissu",poil=6,meche=8,k=4,grain=.4,s={cap(hx+1,hy+4,10,hx+2-K.s*3,hy+36,11)},col=function(u,v,ny,l) if abs(abs(v)-7)<1.2 then return OR,0 end end}
  part{layer="habits",ramp=OR,tex="ecaille",maille=6,k=3,grain=.3,s={cap(hx-23,hy-6,6,hx+23,hy-6,6)}}; part{layer="habits",ramp=OR,tex="peau",k=2,grain=.2,s={cap(hx+3,hy-5,11,hx+3.4,hy-5,11)}} end,
 tete=tete_taureau,
 arme=function(K) local h=K.m1; local C,Q=repere(h[1],h[2],K.angle); part{layer="arme",ramp=BOIS,tex="ecaille",maille=5,k=1,grain=.3,s={C(-44,0,4,72,0,4)}}; part{layer="arme",ramp=OR,tex="peau",k=1,s={C(-46,0,6,-44,0,6)}}
  part{layer="arme",ramp=ACIER,tex="peau",k=8,grain=.08,s={C(48,10,9,70,10,9),C(46,22,9,76,22,10),C(44,30,6,82,28,5)},col=function(u,v,ny,l,x,y) local a,w; local dx,dy=x-h[1],y-h[2]; w=-sin(K.angle)*dx+cos(K.angle)*dy; if w>27 then return nil,.3 end; if w<13 then return FER,.05 end end}
  part{layer="arme",ramp=ACIER,tex="peau",k=3,s={C(52,-6,6,62,-20,1)}}; part{layer="arme",ramp=OR,tex="ecaille",maille=4,k=2,grain=.3,s={C(46,0,7,72,0,7)}}; part{layer="arme",ramp=ACIER,tex="peau",k=1,s={C(76,0,5,96,0,1)}}
  part{layer="arme",ramp=ROUGE,poil=9,meche=4,k=3,grain=.5,s={C(42,2,5,34,12+K.s*2,5)}} end,
 traits=function(K,c) local Q,o=K.Q,K.op; L.on("tête",K.f)
  L.fill("n",{Q(12,15),Q(36,15),Q(32,17+o*9),Q(12,18+o*5)}); L.pen("k",{Q(10,15),Q(24,16.6),Q(37,14)},2); for i=0,4 do L.pen("x",{Q(15+i*4,17),Q(15+i*4,18)},2) end; L.pen("W",{Q(33,17),Q(33,20)},2)
  L.disc("k",Q(35,7)[1],Q(35,7)[2],5); L.disc("k",Q(28,8)[1],Q(28,8)[2],3)
  L.pen("k",{Q(6,-7),Q(14,-3),Q(19,1)},5); L.pen("k",{Q(20,-4),Q(25,-1)},3); L.pen(c.oeil or "8",{Q(11,-1),Q(15,1)},3); L.pen("9",{Q(12,-1),Q(14,0)},1); L.pen(c.oeil or "8",{Q(23,-1)},2)
  for i=0,8 do local a=i*pi/8; L.pen(i<4 and "A" or "z",{Q(34+sin(a)*7,10+i*2)},3) end; L.outline() end}
local function var(b,t) local o={}; for k,v in pairs(B[b]) do o[k]=v end; for k,v in pairs(t) do o[k]=v end; return o end
local function reteint(c,ramp) c.peau=ramp; local j,b={}, {}; for k,v in pairs(c.j) do j[k]=v end; for k,v in pairs(c.b) do b[k]=v end; j.ramp=ramp; b.ramp=ramp; b.main={ramp=ramp,r=c.b.main.r}; j.pied={ramp=(c.j.pied.ramp==NOIR) and NOIR or ramp,r=c.j.pied.r,l=c.j.pied.l}; c.j=j; c.b=b; return c end
B.taureau_os=reteint(var("taureau",{crin=R"3a3f58 5c6480 8a94ae b8c2d4 dfe6ee ffffff",oeil="2"}),R"141828 262c44 3e4866 5e6a8a 8894b0 b6c0d2 e2e8f0")
B.yaksha_braise=reteint(var("yaksha",{crin=NOIR}),BRAISE)
------------------------------------------------------------------
local C={"dos","bras arrière","jambe arrière","jambe avant","corps","habits","cornes","tête","arme","bras avant"}
local S={crapaud={130,96,56,88},goule={136,100,58,92},jiangshi={120,118,48,106},mariee={124,118,56,106},terracotta={190,150,84,132},yaksha={180,150,84,136},yaksha_braise={180,150,84,136},taureau={330,250,150,230},taureau_os={330,250,150,230}}
local id=app.params.kind; local c=S[id]; L.new(c[1],c[2],c[3],c[4],13,C); local A={}
for i=0,7 do A[#A+1]={T*i/8,{saut=B[id].saut and max(0,sin(T*i/8))*13 or 0,cr=B[id].saut and max(0,-sin(T*i/8))*3 or 0}} end
for _,v in ipairs{{arm=-.5,cr=1,op=.2},{arm=-1,cr=2,op=.5},{arm=.35,cr=0,op=1},{arm=1,cr=3,op=1},{arm=.7,cr=2,op=.3}} do v.saut=0; A[#A+1]={0,v} end
local seul=tonumber(app.params.seul or 0)
for i,v in ipairs(A) do if seul==0 or i==seul or i==seul+8 or i==seul+10 then homme(i,v[1],v[2],B[id]) end end
L.tag("walk",1,8,95); L.tag("attack",9,13,90); L.save(app.params.out)
