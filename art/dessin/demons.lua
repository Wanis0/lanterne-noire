-- Humanoïdes voûtés : goule desséchée, yaksha à la masse.
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local M=L.lines; local pal=dofile(dir.."/pal.lua")
local sin,cos,pi,max,min,abs=math.sin,math.cos,math.pi,math.max,math.min,math.abs
local T=2*pi; local D={}
local GH=M[==[
....fgg.ggf
..fggggggggg
.ffggggggNNNO
ffgggNNNNOOOOO
fggNNNNOOOOOPPO
fgNNkkkNOkkkOPO
fgNkk93NOk93kPO
fgNNkkkNOkkkOPO
ffNNNNNOOONOPO
f.NNMNNNOkkOO
f..MNxkxkxkxkO
f...MkkkkkkkkO
....MNxkxkxkN
.....MMNNNNN
]==]
local function voute(f,p,arm,run,o)
  -- squelette commun : hanches, poitrine, tête en avant, bras longs
  local s,c=sin(p),cos(p); local y=-o.up; local ln=arm*5
  local hx,hy=-4+ln*.3,y-o.leg; local cx,cy=3+ln,hy-o.tr
  return s,c,y,ln,hx,hy,cx,cy
end
function D.goule(f,p,arm,up,run)
  local s,c,y,ln,hx,hy,cx,cy=voute(f,p,arm,run,{up=up,leg=14,tr=13})
  local function leg(n,cs,q,dx) L.on(n,f); local fx=hx+dx+q*11*run; local fy=y-1-max(0,-q)*7*run; L.limb(cs,{{hx+dx,hy},{hx+dx+3+q*6*run,hy+7},{fx,fy}},{7,6,5}); L.outline(); L.limb(cs,{{fx-1,fy},{fx+5,fy}},{4,3}); L.outline() end
  leg("jambe arrière","MMN",-s,-1); leg("jambe avant","MNO",s,3)
  L.on("bras arrière",f); local ax,ay=cx-13-s*4*run+ln*.4,cy+15-abs(s)*3*run; L.limb("MMN",{{cx-5,cy-2},{cx-14,cy+5},{ax,ay}},{6,4,4}); L.outline(); for g=-1,1 do L.pen("x",{{ax+g*2,ay+2},{ax+g*3,ay+5}},1) end; L.outline()
  L.on("torse",f); L.vol("MNO",{{cx-9,cy-5},{cx+3,cy-8},{cx+9,cy-3},{cx+8,cy+5},{hx+7,hy+1},{hx-4,hy+1},{cx-11,cy+4}},4,true)
  for i=0,3 do L.pen("M",{{cx-3,cy-3+i*3},{cx+2,cy-2+i*3},{cx+8-i,cy-4+i*3}},1,true) end; L.outline()
  L.on("pagne",f); L.vol("nop",{{hx-6,hy-3},{hx+8,hy-3},{hx+10+s,hy+5},{hx+5,hy+3},{hx+2+s,hy+9},{hx-2,hy+4},{hx-7+s*2,hy+8}},3); L.outline(); L.pen("d",{{hx-6,hy-3},{hx+8,hy-3}},3); L.pen("b",{{hx-3,hy-2},{hx-1,hy-3}},1,true); L.pen("b",{{hx+3,hy-2},{hx+5,hy-3}},1,true); L.outline()
  L.on("tête",f); local X,Y=L.rd(cx-1+ln*.4),L.rd(cy-19)
  for k,v in ipairs{{-9,17,0},{-13,12,1},{-10,5,0},{-6,-1,1},{0,-6,0},{6,-8,1},{12,-5,0}} do L.limb(v[3]==0 and "fgh" or "ggh",{{X+7,Y+6},{X+3+v[1]*.5,Y+3+v[2]*.4},{X+2+v[1]-run*2,Y+v[2]+s}},{11,9,2}) end; L.outline()
  L.map(X,Y,GH); L.outline()
  L.on("bras avant",f); local bx,by
  if arm<0 then bx,by=cx+21,cy-9+arm*7 elseif arm>0 then bx,by=cx+20*arm,cy+3 else bx,by=cx+15+s*4*run,cy+14-abs(s)*3*run end
  local ex,ey=(cx+4+bx)/2+4,(cy+by)/2+(arm<0 and 2 or 3); if arm<0 then ex,ey=cx+17,cy+2 end
  L.limb("MNO",{{cx+4,cy-1},{ex,ey},{bx,by}},{6,5,4}); L.outline()
  local vx=arm~=0 and 1 or .3; local vy=arm>0 and .2 or (arm<0 and -1 or 1)
  for g=-1,1 do L.pen("x",{{bx+vx*2+g*(1-vx)*2,by+vy*2+g*vx*2},{bx+vx*5+g*(1-vx)*3,by+vy*5+g*vx*3}},1) end; L.disc("O",bx,by,5); L.outline()
end
local YH=M[==[
....qq...qqq...q
..oqqqq.qqqqq.qqq.
.oopqqqqppqqqqqqqqq
.oppqqBBBppqBBBqqqq
nopqBBEEBBBBBEEBFqqq
nopBBkkkEEEEkkkEFFqq
nopBE99kkEEkk99EEFqq
noppB99WkEEk99WEEFqq
noppBEkkEBBEkkEEEFqq
nooppBEEBEEEBEEEFpqq
nooppBEEEEEEEEEEFpq
.noo?xkkkkkkkkkx?pq
.noo?xkxpppppxkx?q
..nooBkkxkkkxkkBqq
...noppBBBBBBBppq
....nooppqpqppqq
......nopqqpq
........opq
]==]
function D.yaksha(f,p,arm,up,run)
  local s,c,y,ln,hx,hy,cx,cy=voute(f,p,arm,run,{up=up,leg=15,tr=17}); hx=hx+2
  local function leg(n,cs,q,dx) L.on(n,f); local fx=hx+dx+q*9*run; local fy=y-2-max(0,-q)*6*run; L.limb(cs,{{hx+dx,hy},{hx+dx+3+q*5*run,hy+7},{fx,fy}},{11,9,8}); L.outline(); L.limb(cs,{{fx-2,fy+1},{fx+7,fy+1}},{5,5}); for g=0,1 do L.pen("?",{{fx+6+g*2,fy+2}},1) end; L.outline() end
  leg("jambe arrière","kBE",-s,-4); leg("jambe avant","BEF",s,5)
  -- masse cloutée
  L.on("arme",f); local a=math.rad(arm<0 and 80 or arm>0 and -14*arm or 62-s*4*run); local mx,my=cx+19+max(0,arm)*7+max(0,-arm)*7,cy+9-max(0,-arm)*15-max(0,arm)*4
  local function P(u,g) return {mx+cos(a)*u-sin(a)*g,my-sin(a)*u-cos(a)*g} end
  L.limb("abc",{P(-7,0),P(8,0)},{3,3}); L.outline(); L.limb("!@#",{P(9,0),P(17,0),P(28,0)},{5,8,10}); L.pen("$",{P(12,-2),P(27,-4)},1,true); L.outline()
  for _,u in ipairs{14,20,26} do for _,g in ipairs{-1,1} do L.pen("$",{P(u,g*(3+u*.08)),P(u,g*(5+u*.12))},1) end end; L.outline()
  L.on("bras arrière",f); L.limb("kBE",{{cx-11,cy-3},{cx-19,cy+7},{cx-15-s*3*run,cy+17}},{12,10,9}); L.outline(); L.pen("z",{{cx-19,cy+11},{cx-13,cy+13}},3); L.outline(); L.disc("B",cx-15-s*3*run,cy+19,8); L.outline()
  L.on("torse",f); L.vol("BEF",{{cx-15,cy-7},{cx-2,cy-12},{cx+12,cy-8},{cx+15,cy+2},{cx+9,cy+10},{hx+10,hy+1},{hx-9,hy+1},{cx-15,cy+6}},6,true)
  L.pen("B",{{cx-3,cy+3},{cx+4,cy+5},{cx+12,cy+2}},1,true); L.pen("B",{{cx+4,cy-4},{cx+4,cy+11}},1,true); L.pen("B",{{cx-1,cy+9},{cx+8,cy+9}},1,true); L.outline()
  L.on("pagne",f); L.vol("bcd",{{hx-11,hy-4},{hx+12,hy-4},{hx+13+s,hy+7},{hx+7,hy+5},{hx+3+s,hy+10},{hx-3,hy+6},{hx-9+s,hy+9},{hx-13+s,hy+5}},4); for i=0,3 do L.pen("k",{{hx-9+i*6,hy},{hx-7+i*6,hy+3}},1,true) end; L.outline(); L.pen("o",{{hx-10,hy-4},{hx+11,hy-4}},4); L.pen("q",{{hx+2,hy-5},{hx+11,hy-5}},1,true); L.disc("z",hx+3,hy-4,6); L.disc("k",hx+3,hy-4,2); L.outline()
  L.on("tête",f); local X,Y=L.rd(cx-6+ln*.3),L.rd(cy-27)
  for k,v in ipairs{{-15,21,"noo"},{-19,14,"nop"},{-18,5,"opq"},{-13,-3,"nop"},{-6,-8,"opq"}} do L.limb(v[3],{{X+8,Y+8},{X+6+v[1]*.55,Y+4+v[2]*.5},{X+6+v[1]-run+s,Y+v[2]}},{14,10,1}); L.outline() end
  L.limb("=>?",{{X+5,Y+3},{X+1,Y-5},{X+4,Y-13}},{5,4,1}); L.outline(); L.limb("=>?",{{X+14,Y+3},{X+19,Y-5},{X+16,Y-13}},{5,4,1}); L.outline(); L.map(X,Y,YH); L.outline()
  L.on("bras avant",f); L.limb("BEF",{{cx+9,cy-3},{(cx+9+mx)/2+4,(cy-3+my)/2+5},{mx,my}},{13,10,9}); L.outline()
  local wx,wy=mx-(mx-cx-9)*.25,my-(my-cy)*.25+1; L.pen("z",{{wx-1,wy-4},{wx-1,wy+4}},3); L.pen("A",{{wx,wy-4},{wx,wy-1}},1,true); L.outline(); L.vol("BEF",{{mx-4,my-4},{mx+3,my-5},{mx+5,my},{mx+3,my+4},{mx-4,my+4}},2,true); L.pen("B",{{mx+1,my-1},{mx+4,my-1}},1,true); L.outline()
end
local S={goule={92,76,40,68,{"jambe arrière","bras arrière","torse","jambe avant","pagne","tête","bras avant"},{M="4a3638",N="7f6758",O="b69b7c",P="e2cfa8",["9"]="7ff0e0",["3"]="e8fff8"}},
 yaksha={136,112,60,102,{"arme","bras arrière","jambe arrière","jambe avant","torse","pagne","tête","bras avant"},{B="35224c",E="5c3d7c",F="8f69b0"}}}
local id=app.params.kind; local c=S[id]; pal(L,c[6]); L.new(c[1],c[2],c[3],c[4],10,c[5])
local A={}; for i=0,5 do local q=T*i/6; A[#A+1]={q,0,abs(sin(q))*(id=="goule" and 8 or 5),1} end
for _,v in ipairs{{.6,-.6,0,.4},{.6,-1,1,.5},{.9,1,2,.8},{.8,.6,0,.7}} do A[#A+1]=v end
for i,v in ipairs(A) do D[id](i,table.unpack(v)) end
L.tag("walk",1,6,90); L.tag("attack",7,10,90); L.save(app.params.out)
