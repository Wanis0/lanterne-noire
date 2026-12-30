-- Bêtes modelées en volumes : loup, singe des monts, buffle, léopard, renarde.
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local V=dofile(dir.."/volume.lua")(L); local M=L.lines
local sin,cos,pi,max,min,abs,rad=math.sin,math.cos,math.pi,math.max,math.min,math.abs,math.rad
local T=2*pi; local D={}; local cap,part,R=V.cap,V.part,V.ramp
local pas,tetier=V.pas,V.repere
-- quadrupède : c décrit la bête, g la pose (arm = élan, cr = tassé, op = gueule, ta = tête, up = patte levée)
local function bete(f,p,g,c)
  local at=g.arm or 0; local bob=sin(2*p)*(c.bob or 1.2); local ln=at*(c.elan or 13); local cr=(g.cr or 0)
  local hx,hy=c.hx+ln*.5,c.hy+bob+cr*.6; local sx,sy=c.sx+ln,c.sy-bob*.6+cr*.9
  local K={hx=hx,hy=hy,sx=sx,sy=sy,at=at,p=p,g=g,f=f,bob=bob}
  V.begin(f)
  local amp=c.pas or 11
  local function patte(nm,ph,back,av) local fx,fy=pas(ph,amp,c.leve or 6); local q=av and c.av or c.ar
    if g.arm then if av then fx=back and 6+at*6 or at*12; fy=(g.up and not back) and -g.up or 0 else fx=(back and 3 or -6)-(at>0 and 3*at or 0); fy=0 end end
    local bx,by=av and sx or hx,av and sy or hy; fx=fx+(av and c.sx or c.hx)+q.fx
    local kx,ky=fx+q.k[1],fy+q.k[2]; local X,Y=bx+q.o[1]+(back and 5 or 0),by+q.o[2]; local mx,my=V.ik(X,Y,kx,ky,q.l[1],q.l[2],av and -1 or 1)
    local r=q.r; local ra=back and c.loin or (q.ramp or c.ramp); local jn=(not back) and {X,Y-2,r[1]+2} or nil
    part{layer=nm,ramp=ra,seed=back and 3 or 4,poil=c.poilp or 3,k=4,joint=jn,bias=back and -.04 or 0,col=(not back) and (q.col or c.motif) or nil,grain=c.grain,
      s={cap(X,Y,r[1],mx,my,r[2]),cap(mx,my,r[2]*.92,kx,ky,r[3]),cap(kx,ky,r[3],fx,fy-4,r[4])}}
    if c.sabot then part{layer=nm,ramp=c.sabot,k=1.5,grain=.05,tex="peau",s={cap(fx-1,fy-4,r[4]*.8,fx+1.8,fy-2.6,r[4]*.86)},joint={fx-1,fy-8,4}}
    elseif c.main and av then part{layer=nm,ramp=back and c.loin or c.main,k=2,grain=.1,tex="peau",s={cap(fx-1,fy-4,r[4]+.6,fx+4,fy-3,r[4]),cap(fx+3,fy-3,2.6,fx+8,fy-1.6,1.8)}}
    else part{layer=nm,ramp=back and c.loin or (c.bout or ra),seed=8,k=2,grain=.1,s={cap(fx-1,fy-3,r[4]+.8,fx+5+(c.pied or 0),fy-2.4,r[4]+.4)},joint={fx-1,fy-6,5}} end
    if not back then K[av and "pa" or "pp"]={fx,fy} end end
  c.queue(K,c)
  patte("patte arrière 2",p+pi*.5,true,false); patte("patte avant 2",p+pi,true,true)
  c.corps(K,c); if c.selle then c.selle(K,c) end
  patte("patte arrière",p,false,false); patte("patte avant",p+pi*1.5,false,true)
  c.tete(K,c); V.render(); c.traits(K,c)
end
local NOIR=R"0e0c13 17141d 231f2a 332e3a 46404d 5d5663 787080"
local CLAIR=R"3a3138 5c5054 85776f ada08d cfc4aa e8e0c8 f7f2e2"
local OS=R"3a2c2a 6a5646 a08a68 d2bd92 f1e4c4 fffbea"
local B={}
------------------------------------------------------------------ loup
B.loup={ramp=R"15121b 25212c 393440 514b58 6d6672 8e8690 b3aaae d4ccc8",loin=NOIR,hx=-26,hy=-40,sx=17,sy=-41,
 ar={fx=-3,k={-7,-15},o={0,4},l={17,16},r={11,6,2.7,2.3}},av={fx=-1,k={-1.5,-11},o={0,7},l={14,13},r={9.5,4.8,2.7,2.4}},
 queue=function(K,c) local s=sin(K.p+.6)*3; local hx,hy,at=K.hx,K.hy,K.at
  part{layer="queue",ramp=c.ramp,seed=2,poil=6,k=6,s={cap(hx-7,hy-3,5,hx-20,hy+3+s*.4-at*5,8),cap(hx-20,hy+3+s*.4-at*5,8,hx-34,hy+13+s-at*13,3)},col=function(u,v,ny,l,x,y) if ny>.35 then return CLAIR,-.12 end; if x<hx-29 then return NOIR,.1 end end} end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=c.ramp,seed=1,poil=4.5,k=9,grain=.3,s={cap(hx+16,hy+1,10,hx,hy,12),cap(sx-2,sy+4,14,hx+14,hy+1,10),cap(sx+4,sy-4,12,sx-10,sy-5,10)},
    col=function(u,v,ny,l,x,y) if ny>.62+(V.noise(x/3,y/9,3)-.5)*.5 then return CLAIR,-.16 end; local dos=y-(hy+(sy-hy)*(x-hx)/(sx-hx)); if dos<-8+V.noise(x/2.2,y/5,2)*7 then return NOIR,.12 end end} end,
 tete=function(K,c) local g,sx,sy,at=K.g,K.sx,K.sy,K.at; local nx,ny=sx+18+at*9,sy-15-K.bob+(g.cr or 0)*.6-(g.lev or 0); local C,Q,U=tetier(nx,ny,rad(8)+(g.ta or 0)); K.Q=Q; local GR=c.ramp
  part{layer="cou",ramp=GR,seed=9,poil=7,k=8,grain=.34,joint={sx-8,sy+2,14},s={cap(nx-3,ny+2,10,sx+2,sy+2,14.5),cap(nx-2,ny+8,7,sx+9,sy+10,8.5)},
    col=function(u,v,n,l,x,y) if y>ny+8+V.noise(x/2.5,y/6,4)*6 and x>sx-3+V.noise(x/6,y/2.5,6)*12 then return CLAIR,-.1 end; if v>8 or y<ny+(x-nx)*-.4-4 then return NOIR,.1 end end}
  local o=(g.op or 0); local jx=rad(o*30); K.o,K.jx=o,jx
  part{layer="tête",ramp=NOIR,k=1.5,grain=.1,s={C(1,-8,3.4,-2,-19,.6)}}
  part{layer="tête",ramp=CLAIR,k=2.5,grain=.12,seed=2,bias=-.12,s={C(3,6,4.4,20*cos(jx),6+20*sin(jx),2)}}
  part{layer="tête",ramp=GR,seed=12,poil=3.5,k=5,grain=.24,joint={nx-6,ny+4,11},s={C(0,0,9.5,6,-1,8,{a=pi}),C(8,0,6.2,22,1.6,3.3,{a=pi}),C(-1,6,6.5,-4,9,4)},
    col=function(u,v,n,l,x,y) local u2,w=U(x,y); if w>1.6+(u2<4 and 2 or 0) and u2>-6 then return CLAIR,-.06 end; if w<-5 and u2<8 then return NOIR,.14 end; if u2>7 and w<-1.5 then return NOIR,.2 end end}
  part{layer="tête",ramp=GR,k=1.5,grain=.12,s={C(-4,-7,4,-9,-19,.7)},joint={nx-3,ny-7,4}} end,
 traits=function(K,c) local Q,o,jx=K.Q,K.o,K.jx; L.on("traits",K.f)
  L.disc("k",Q(25,-1)[1],Q(25,-1)[2],3); L.pen("^",{Q(25,-2)},1,true)
  L.fill("n",{Q(9,5),Q(24,4.6),Q(22,6+o*6),Q(10,7+o*3)}); if o>.4 then L.pen("p",{Q(12,7+o*3),Q(19,6+o*7)},2) end
  L.pen("k",{Q(8,5.4),Q(16,5.8),Q(24,4.4)},1)
  for _,u in ipairs{12,16,22} do L.pen("x",{Q(u,5.6),Q(u,7+(u==22 and 1.2 or .2))},1) end; if o>.4 then for _,u in ipairs{13,19} do local w=6+u*math.tan(jx)*.95; L.pen("x",{Q(u,w-2.2),Q(u,w-.6)},1) end end
  L.pen("k",{Q(5,-3.6),Q(8,-2.6),Q(11,-1.4)},2); L.pen(c.oeil or "9",{Q(7,-1.6),Q(8,-1.4)},1); L.pen(c.oeil2 or "8",{Q(9,-1)},1)
  L.pen("n",{Q(-5,-9),Q(-8,-16)},1) end}
------------------------------------------------------------------ buffle noir, corde rouge et anneau d'or
local BUF=R"100c12 1c161b 2b2227 3e3234 564643 705c54 8d786b"
local HB={}
B.buffle={ramp=BUF,loin=R"0c0a0f 141015 1e181d 2b2327 3a3033 4b4041",hx=-28,hy=-42,sx=18,sy=-46,pas=8,leve=5,bob=1,elan=15,poilp=3.5,sabot=R"0c0a10 1a161d 302a33 4c4550 6d6570",
 ar={fx=0,k={-4,-13},o={0,6},l={16,16},r={14,8,4.4,4}},av={fx=0,k={0,-11},o={0,12},l={14,13},r={12,7,4.6,4.2}},
 queue=function(K,c) local s=sin(K.p)*5; local hx,hy,at=K.hx,K.hy,K.at; part{layer="queue",ramp=c.ramp,k=2,s={cap(hx-12,hy-7,3,hx-19-at*6,hy+6,2),cap(hx-19-at*6,hy+6,2,hx-20+s*.5-at*12,hy+17,1.6)}}
  part{layer="queue",ramp=NOIR,poil=5,k=2,s={cap(hx-20+s*.5-at*12,hy+17,3,hx-21+s-at*16,hy+26,2)}} end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=c.ramp,seed=1,poil=3,k=11,grain=.24,s={cap(hx+16,hy+4,16,hx,hy,16),cap(sx-4,sy+6,20,hx+14,hy+5,17),cap(sx+6,sy-10,16,sx-10,sy-8,14)}}
  part{layer="corps",ramp=c.ramp,seed=5,poil=7,k=8,grain=.4,bias=-.05,joint={sx-6,sy+4,24},s={cap(sx+12,sy-16,12,sx-8,sy-16,10),cap(sx+6,sy-6,14,sx+2,sy+14,10,{a=0})}} end,
 selle=function(K) local sx,sy=K.sx,K.sy; part{layer="corde",ramp=R"3a0c14 641420 962028 c43a32 e4654a",tex="ecaille",maille=3,k=1,grain=.3,s={cap(sx+9,sy-29,2.4,sx+3,sy-4,2.4),cap(sx+3,sy-4,2.4,sx+8,sy+17,2.4)}}
  for i=0,1 do local s=sin(K.p+i)*2; part{layer="corde",ramp=R"3a0c14 641420 962028 c43a32 e4654a",poil=2,k=1,s={cap(sx+4+i*4,sy+10+i*4,2.6,sx+2+i*4+s,sy+21+i*4,1.6)}} end end,
 tete=function(K,c) local g,sx,sy,at=K.g,K.sx,K.sy,K.at; local nx,ny=sx+27+at*7,sy-4-K.bob+(g.cr or 0)*.9-(g.lev or 0); local C,Q,U=tetier(nx,ny,rad(34)+(g.ta or 0)); K.Q=Q
  part{layer="cornes",ramp=OS,k=2,grain=.12,tex="ecaille",maille=4,s={C(3,-9,5,-7,-23,4),C(-7,-23,4,-4,-34,2.6),C(-4,-34,2.6,5,-40,.8)},bias=-.16}
  part{layer="tête",ramp=NOIR,poil=3,k=2,s={C(-2,6,4,-13,12,2)}}
  part{layer="tête",ramp=c.ramp,seed=12,poil=3,k=6,grain=.26,joint={nx-10,ny-2,13},s={C(6,0,10.5,-2,-1,12),C(10,0,9,23,2,6.5,{a=pi}),C(4,8,7,16,8,4.5,{a=pi})},
    col=function(u,v,n,l,x,y) local u2,w=U(x,y); if u2>17 then return R"241a1e 3e2e30 5c4644 7d625a a08577",0 end end}
  part{layer="tête",ramp=c.ramp,seed=15,poil=5,k=3,grain=.4,bias=.04,joint={nx-2,ny-3,8},s={C(3,-9,5,-4,-5,6)}}
  part{layer="cornes 2",ramp=OS,k=2,grain=.12,tex="ecaille",maille=4,s={C(-3,-6,5.6,-15,-17,4.6),C(-15,-17,4.6,-15,-31,3),C(-15,-31,3,-7,-40,.9)},col=function(u,v,n,l,x,y,q) if q==HB[1] and u>8 and u<12.5 then return R"6a3410 a8641c dd9a2e ffd76a fff3b0",0 end end}; HB=V.parts[#V.parts].s
   end,
 traits=function(K,c) local Q=K.Q; L.on("traits",K.f)
  L.pen("k",{Q(6,-4),Q(10,-3),Q(13,-1)},2); L.pen(c.oeil or "q",{Q(9,-1.4),Q(10,-1)},1); L.pen(c.oeil2 or "9",{Q(11,-.6)},1)
  L.disc("k",Q(26,-1)[1],Q(26,-1)[2],3); L.pen("k",{Q(20,8),Q(28,6)},1)
  for i=0,6 do local a=i*pi/6; L.pen(i<3 and "A" or "z",{Q(26+sin(a)*4,2+i*1.2)},2) end; L.outline() end}
------------------------------------------------------------------ léopard des neiges
local LEO=R"231c24 40353c 63545a 877672 a99889 c8b9a2 e2d6bd"
local TACHE=R"100d14 1a151d 28212a 3b323a 50454b 675a5d"
local function rosettes(sz,sd) return function(u,v,ny,l,x,y) local a,b=math.floor(u/sz),math.floor(v/sz); local bd=99; local hh=0
  for i=-1,1 do for j=-1,1 do local cx=(a+i+.2+.6*V.hash(a+i,b+j,sd))*sz; local cy=(b+j+.2+.6*V.hash(a+i,b+j,sd+3))*sz; local d=((u-cx)^2+((v-cy)*1.15)^2)^.5; if d<bd then bd=d; hh=V.hash(a+i,b+j,sd+9) end end end
  local r=sz*(.24+.12*hh); if ny>.55 then return nil,.04 end; if bd<r+1.1 and bd>r-1.0 then return TACHE,.04 end; if bd<=r-1.0 then return nil,-.13 end end end
B.leopard={ramp=LEO,loin=R"1a161e 2c2530 443a44 5f535b 7c6f72 978a88",hx=-31,hy=-36,sx=20,sy=-35,pas=12,leve=6,elan=15,poilp=1.5,grain=.12,motif=rosettes(7,2),
 ar={fx=-1,k={-7,-13},o={0,4},l={16,16},r={12,6.6,3.6,3.2}},av={fx=1,k={-1,-9},o={0,6},l={12,12},r={10,6,4,3.6}},pied=1,
 queue=function(K,c) local s=sin(K.p+.6)*4; local hx,hy,at=K.hx,K.hy,K.at; part{layer="queue",ramp=c.ramp,seed=2,poil=2.5,k=4,grain=.14,s={cap(hx-8,hy-3,5,hx-22,hy+8,5.4),cap(hx-22,hy+8,5.4,hx-37,hy+8+s*.5,6),cap(hx-37,hy+8+s*.5,6,hx-46+at*3,hy-6+s-at*7,5)},col=function(u,v,ny,l,x,y,q) if (u+q.fx*2)%7<2.4 or x<hx-46 then return TACHE,.05 end end} end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=c.ramp,seed=1,poil=2,k=9,grain=.13,s={cap(sx+2,sy+1,14,hx,hy,12.5),cap(sx-4,sy+5,12,hx+14,hy+3,10),cap(sx+4,sy-6,10,sx-8,sy-5,9)},col=function(u,v,ny,l,x,y) return rosettes(8,5)(x-(hx+sx)/2,y-(hy+sy)/2,ny,l) end} end,
 tete=function(K,c) local g,sx,sy,at=K.g,K.sx,K.sy,K.at; local nx,ny=sx+21+at*8,sy-9-K.bob+(g.cr or 0)*.6-(g.lev or 0); local C,Q,U=tetier(nx,ny,rad(6)+(g.ta or 0)); K.Q=Q; local o=g.op or 0; local jx=rad(o*32); K.o,K.jx=o,jx
  part{layer="cou",ramp=c.ramp,seed=9,poil=3,k=7,grain=.16,joint={sx-4,sy+1,14},s={cap(nx-3,ny+2,9.5,sx+3,sy+2,13)},col=rosettes(7,8)}
  part{layer="tête",ramp=c.loin,k=1.5,grain=.1,s={C(4,-9,3.8,3,-12,2.6)}}
  part{layer="tête",ramp=CLAIR,k=2.5,grain=.1,seed=2,bias=-.1,s={C(3,6,5,15*cos(jx),6.5+15*sin(jx),3)}}
  part{layer="tête",ramp=c.ramp,seed=12,poil=2,k=5,grain=.12,joint={nx-6,ny+4,10},s={C(0,-1,10.5,5,-1,8.5,{a=pi}),C(8,1,6.4,15,2,4.8,{a=pi}),C(-2,6,6.5,-5,8,4)},
    col=function(u,v,n,l,x,y) local u2,w=U(x,y); if u2>8 and w>1 then return CLAIR,0 end; if u2<6 then local h=V.hash(math.floor(u2/3.4),math.floor(w/3.4),4); local a,b=(u2/3.4)%1-.5,(w/3.4)%1-.5; if h>.45 and a*a+b*b<.13 then return TACHE,.05 end end end}
  part{layer="tête",ramp=c.ramp,k=1.5,grain=.1,s={C(-3,-8.5,4.4,-4,-12,3)},joint={nx-2,ny-7,3}} end,
 traits=function(K,c) local Q,o,jx=K.Q,K.o,K.jx; L.on("traits",K.f)
  L.fill("n",{Q(9,6.6),Q(18,6),Q(16,8+o*6),Q(9,8+o*3)}); if o>.4 then L.pen("p",{Q(10,8.5+o*2.5),Q(14,8+o*5.5)},2) end
  L.pen("k",{Q(8,7),Q(13,7.2),Q(18,5)},1); L.pen("p",{Q(18,-1),Q(19,0)},2); L.pen("n",{Q(19,1)},1)
  L.pen("W",{Q(16,6.4),Q(16,9.4)},1); L.pen("W",{Q(12,7.4),Q(12,8.6)},1); if o>.4 then L.pen("W",{Q(13,5+13*math.tan(jx)),Q(13,3+13*math.tan(jx))},1) end
  L.pen("k",{Q(5,-4),Q(9,-2.6)},2); L.pen("k",{Q(11,-1),Q(12,3)},1); L.pen("2",{Q(7,-2),Q(8,-1.7)},1); L.pen("3",{Q(9,-1.4)},1)
  for i=0,2 do L.pen("k",{Q(11+i,3.5+i%2)},1) end; L.pen("n",{Q(-3,-10),Q(-4,-12)},2) end}
------------------------------------------------------------------ renarde à trois queues, feux bleus
local ROUX=R"2a0f12 4c1a18 7a2c1c aa4620 d2682a ee9242 fcbc70"
local CREME=R"4a3238 7a5a58 ad8c7c d8bfa2 f2e2c6 fffaea"
local FEU=R"1a3aa8 2360dc 3a92f8 7cccff d4f6ff ffffff"
B.renarde={ramp=ROUX,loin=R"1c0c10 341416 541e18 78301c 9c4822 bb6430",hx=-20,hy=-34,sx=14,sy=-34,pas=11,leve=7,elan=15,poilp=1.5,bout=R"100d14 1a151d 28212a 3b323a 50454b",
 ar={fx=-2,k={-6,-13},o={0,3},l={14,14},r={9,4.8,2.2,1.9}},av={fx=0,k={-1,-10},o={0,6},l={11.5,11.5},r={7.5,3.8,2.2,1.9},col=function(u,v,ny,l,x,y) if y>-14 then return NOIR,.1 end end},
 queue=function(K,c) local hx,hy,at=K.hx,K.hy,K.at
  for i=1,3 do local a=rad(({150,122,96})[i])+sin(K.p+i*1.3)*.10-at*.25; local x,y=hx-6,hy-4; local n=({40,45,42})[i]; local mx,my=x+cos(a+.35)*n*.5,y-sin(a+.35)*n*.5; local ex,ey=x+cos(a)*n,y-sin(a)*n
   part{layer="queues",ramp=i==2 and c.ramp or R"200c10 3e1616 641f18 90391d b85426 d9783a",seed=i,poil=6,k=6,grain=.34,s={cap(x,y,4,mx,my,8.5),cap(mx,my,8.5,ex,ey,5.5)},col=function(u,v,ny,l,X,Y) if (X-ex)^2+(Y-ey)^2<(11+V.noise(X/2,Y/2,i)*7)^2 then return CREME,.02 end end}
   local s=sin(K.p*2+i*2); part{layer="feux",ramp=FEU,k=3,poil=4,meche=3,grain=.2,bias=.12,trait="1a3aa8",s={cap(ex+cos(a)*3,ey-sin(a)*5,4.6,ex+cos(a)*2+s*2,ey-sin(a)*5-10-s,.8)}} end end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=c.ramp,seed=1,poil=2.5,k=8,grain=.24,s={cap(hx+12,hy+1,8,hx,hy,9.5),cap(sx,sy+2,11,hx+10,hy+1,8.4)},col=function(u,v,ny,l) if ny>.6 then return CREME,-.1 end end} end,
 tete=function(K,c) local g,sx,sy,at=K.g,K.sx,K.sy,K.at; local nx,ny=sx+15+at*8,sy-16-K.bob+(g.cr or 0)*.6-(g.lev or 0); local C,Q,U=tetier(nx,ny,rad(12)+(g.ta or 0)); K.Q=Q; local o=g.op or 0; local jx=rad(o*28); K.o,K.jx=o,jx
  part{layer="cou",ramp=c.ramp,seed=9,poil=6,k=7,grain=.34,joint={sx-5,sy+1,11},s={cap(nx-3,ny+3,7.5,sx+3,sy+2,10.5),cap(nx-1,ny+8,6,sx+7,sy+9,6.5)},col=function(u,v,n,l,x,y) if x>sx+1+V.noise(x/5,y/2.4,6)*8 and y>ny+6 then return CREME,-.02 end end}
  part{layer="tête",ramp=c.loin,k=1.5,grain=.1,s={C(2,-7,3.4,2,-20,.6)}}
  part{layer="tête",ramp=CREME,k=2,grain=.1,seed=2,bias=-.12,s={C(3,5,3.6,17*cos(jx),4.6+17*sin(jx),1.4)}}
  part{layer="tête",ramp=c.ramp,seed=12,poil=3,k=5,grain=.2,joint={nx-5,ny+4,9},s={C(0,0,8.4,5,-.6,6.4,{a=pi}),C(6,0,5,20,1.6,1.9,{a=pi}),C(-1,5,6,-4,8,3.4)},col=function(u,v,n,l,x,y) local u2,w=U(x,y); if w>1.4-(u2>8 and .6 or 0)+(u2<2 and 2 or 0) then return CREME,.02 end end}
  part{layer="tête",ramp=c.ramp,k=1.5,grain=.12,s={C(-3.5,-6,4.4,-6,-20,.7)},joint={nx-3,ny-6,4},col=function(u,v) if u>10 then return NOIR,.12 end end} end,
 traits=function(K,c) local Q,o,jx=K.Q,K.o,K.jx; L.on("traits",K.f); L.disc("k",Q(21.6,.6)[1],Q(21.6,.6)[2],2)
  if o>.3 then L.fill("n",{Q(8,4),Q(19,3.4),Q(17,4+o*5),Q(9,5+o*2)}); for _,u in ipairs{12,17} do L.pen("W",{Q(u,4.4),Q(u,5.8)},1) end end; L.pen("k",{Q(7,4.4),Q(13,4.4),Q(20,3)},1)
  L.pen("k",{Q(4,-3),Q(7,-2),Q(10,0)},2); L.pen("2",{Q(6,-1.2),Q(7,-.9)},1); L.pen("3",{Q(8,-.4)},1); L.pen("p",{Q(3,-7),Q(5,-5.4)},1,true); L.pen("p",{Q(4,-7.4)},1,true); L.pen("n",{Q(-4,-9),Q(-5.4,-15)},1) end}
------------------------------------------------------------------ singe des monts : colosse voûté, masque peint
local SIN=R"100d10 1d1a18 2e2a23 434034 5c5946 7a765c 9c9676"
local PEAU=R"1c1218 33222a 4e363c 6c4e4e 8e6c64 b08e80"
B.singe={ramp=SIN,loin=R"0c0a0d 151312 201d19 2e2b24 3e3b30 504d3e",hx=-22,hy=-36,sx=12,sy=-60,pas=11,leve=7,bob=1.8,elan=14,poilp=6,main=PEAU,bout=PEAU,pied=3,
 ar={fx=2,k={-3,-8},o={0,2},l={15,15},r={13,8,4.6,4}},av={fx=8,k={-1,-9},o={2,6},l={25,25},r={13,9,7,5}},
 queue=function(K,c) end,
 corps=function(K,c) local hx,hy,sx,sy=K.hx,K.hy,K.sx,K.sy
  part{layer="corps",ramp=c.ramp,seed=1,poil=7,k=12,grain=.38,s={cap(sx-6,sy+12,20,hx+2,hy-2,15),cap(sx+4,sy+2,17,sx-12,sy+4,16,{a=.5}),cap(sx-14,sy+4,14,hx,hy-8,13,{a=.2})},col=function(u,v,ny,l,x,y) if y<sy+2 and x<sx-4 then return nil,-.05 end end}
  part{layer="corps",ramp=PEAU,seed=3,k=6,tex="peau",grain=.1,trait=false,s={cap(sx+10,sy+16,10,sx+3,sy+26,9)},bias=-.14} end,
 selle=function(K) local sx,sy,hx,hy=K.sx,K.sy,K.hx,K.hy; local RG=R"3a0c14 641420 962028 c43a32 e4654a"; part{layer="corde",ramp=RG,k=2,tex="tissu",poil=3,s={cap(hx+16,hy+2,4,hx-2,hy+13,4),cap(hx+10,hy+8,4,hx+9+sin(K.p)*3,hy+25,2.4)}} 
  for i=0,4 do local u=i/4; local x,y=sx+17-u*20,sy+12+sin(u*pi)*14; part{layer="corde",ramp=OS,k=1,tex="peau",grain=.05,s={cap(x,y,3,x,y+.6,3)}} end end,
 tete=function(K,c) local g,sx,sy,at=K.g,K.sx,K.sy,K.at; local nx,ny=sx+20+at*7,sy-4-K.bob+(g.cr or 0)*.8-(g.lev or 0); local C,Q,U=tetier(nx,ny,rad(20)+(g.ta or 0)); K.Q=Q; local o=g.op or 0; local jx=rad(o*26); K.o,K.jx=o,jx
  part{layer="cou",ramp=c.ramp,seed=9,poil=9,k=6,grain=.45,joint={sx-2,sy+4,16},s={cap(nx,ny-2,12,nx-12,ny-1,11),cap(nx-2,ny+4,11,nx-9,ny+13,8)},col=function(u,v,n,l) return R"1b1410 33271a 544026 7c6038 a6844e cba970",-.08 end}
  part{layer="tête",ramp=PEAU,k=3,tex="peau",grain=.1,bias=-.05,s={C(2,8,5.5,15*cos(jx),9+15*sin(jx),4)}}
  part{layer="tête",ramp=PEAU,k=4,tex="peau",grain=.12,joint={nx-6,ny,9},s={C(0,-2,8.5,5,-3,7),C(6,2,6.4,17,5,5)},
   col=function(u,v,n,l,x,y) local u2,w=U(x,y); if u2>6 and w<3.2 and w>-3 then return R"3a0c14 7a1620 b8242a e2453a ff8064",.04 end; if u2>4 and w>=3.2 then return (math.floor(u2*.9+w*.3)%3==0) and R"16305c 1f4c88 2f72b4 5ea4d8" or R"2a5c94 3f86c0 74b6e0 b8e2f4",0 end end}
  part{layer="tête",ramp=c.ramp,seed=13,poil=5,k=2,grain=.4,joint={nx-6,ny-6,7},s={C(7,-8.5,3.6,-6,-10,6)}}
  part{layer="tête",ramp=PEAU,k=1,tex="peau",s={C(-6,1,3.6,-7,2,3)}} end,
 traits=function(K,c) local Q,o,jx=K.Q,K.o,K.jx; L.on("traits",K.f)
  L.fill("n",{Q(8,9),Q(20,8.4),Q(18,10+o*7),Q(7,10+o*3)}); L.pen("k",{Q(7,9),Q(14,9.4),Q(21,8)},1); L.pen("W",{Q(18,9),Q(18,13)},2); L.pen("w",{Q(18,13)},1); for _,u in ipairs{10,13} do L.pen("x",{Q(u,9.6),Q(u,10.6)},1) end
  if o>.4 then L.pen("x",{Q(15,8+15*math.tan(jx)),Q(15,4+15*math.tan(jx))},2) end
  L.pen("k",{Q(3,-5),Q(10,-2.6)},3); L.pen("9",{Q(6,-2.4),Q(7,-2.2)},1); L.pen("8",{Q(8,-1.8)},1); L.pen("k",{Q(20,3)},2) end}
------------------------------------------------------------------ variantes de couleur
local function variante(b,t) local o={}; for k,v in pairs(B[b]) do o[k]=v end; for k,v in pairs(t) do o[k]=v end; return o end
B.loup_spectre=variante("loup",{ramp=R"0c1c26 12303c 1c4a56 2f6a72 519092 82b8b0 b8dccc e6f6e6",oeil="W",oeil2="2"})
B.buffle_braise=variante("buffle",{ramp=R"14080a 260d0e 421612 662216 8e341a b85222 e07c34",oeil="W",oeil2="9"})
------------------------------------------------------------------
local Q4={"queue","queues","feux","patte arrière 2","patte avant 2","corps","corde","patte arrière","patte avant","cou","cornes","tête","cornes 2","traits"}
local S={loup={156,100,74,90},loup_spectre={156,100,74,90},buffle={172,124,78,112},buffle_braise={172,124,78,112},leopard={170,88,88,78},renarde={150,112,78,102},singe={150,118,70,108}}
local id=app.params.kind; local c=S[id]; L.new(c[1],c[2],c[3],c[4],13,Q4)
local A={}; for i=0,7 do A[#A+1]={T*i/8,{}} end
for _,v in ipairs{{arm=-.4,cr=5,op=.2,ta=.05},{arm=-.55,cr=7,op=.5,ta=.1},{arm=.7,up=10,op=1,ta=-.25,lev=4},{arm=1,up=4,op=.7,ta=.05,lev=1},{arm=.3,op=.1}} do if id:sub(1,6)=="buffle" then v.up=nil; v.ta=(v.arm<0 and .25 or (v.arm>.6 and -.35 or 0)); v.lev=v.arm<0 and -3 or (v.lev or 0) end; A[#A+1]={0,v} end
local seul=tonumber(app.params.seul or 0)
for i,v in ipairs(A) do if seul==0 or i==seul or i==seul+10 then bete(i,v[1],v[2],B[id]) end end
L.tag("walk",1,8,85); L.tag("attack",9,13,85); L.save(app.params.out)
