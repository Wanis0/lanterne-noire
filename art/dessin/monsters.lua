local dir=app.params.dir; package.path=dir.."/?.lua;"..package.path
local L=dofile(dir.."/lib.lua"); local M=L.lines
local sin,cos,pi,max,min,abs=math.sin,math.cos,math.pi,math.max,math.min,math.abs
local T=2*pi; local D={}

------------------------------------------------------------------ jiangshi
local JH=M[==[
..NNNOOOOOOOOOP...
.NNNOOOOOOOOOOOP..
.NNkkkkOOOOOkkkkP.
NNNOkkkOOOOOkkkOP.
NMNkp9kOOOOOkp9kPP
NMNNkkkMOOOMkkkOPP
.NNNNMMOOOOOMMOOPP
.NNNMNOOOMMOOONMP.
..NNNkkkkkkkkkkOP.
..NNNk?k??k??k?kP.
...NNNkkkkkkkkkO..
....NNNOOOOOOOO...
]==]
local JC=M[==[
.........zAz
.........yzz
.......ooppppp
.....nooopppppqq
....nnooppppppppqq
...nnnoopppppppppqq
...nnnoopppppppppqq
.ffggggggggggggggghh
fffggggggggggggggggghh
.fffffggggggggggggghh
]==]
local TAL=M[==[
eeeee
epppe
eepee
epppe
eepee
eppee
epepe
deped
ddddd
]==]
local BADGE=M[==[
yyyyyyyyyy
yzzzzzzzzA
yzppzzppzA
yzpzppzpzA
yzzppppzzA
yzpzppzpzA
yzppzzppzA
yzzzzzzzzA
yzzzzzzzzA
]==]
function D.jiangshi(f,sq,up,arm,sway)
  local y=-up; local h=1-sq; local s=sway*.7
  L.on("pieds",f)
  for _,v in ipairs{{-5,"fg"},{4,"gh"}} do L.vol(v[2],{{v[1]-3,y-7},{v[1]+3,y-7},{v[1]+3,y-3},{v[1]+7,y-2},{v[1]+7,y},{v[1]-3,y}},1); L.pen("w",{{v[1]-3,y},{v[1]+7,y}},1,true); L.outline() end
  L.on("natte",f)
  L.limb("fgh",{{-6,y-40*h},{-12+s,y-28},{-12+s*2,y-14}},{5,5,3}); for k=0,4 do L.pen("f",{{-13+s*k/3,y-32+k*4},{-10+s*k/3,y-31+k*4}},1,true) end
  L.pen("p",{{-12+s*2,y-12},{-12+s*2,y-8}},3); L.outline()
  L.on("robe",f)
  L.vol("QRS",{{-5,y-35*h},{7,y-35*h},{9,y-27*h},{-8,y-27*h}},2); L.pen("z",{{-5,y-32*h},{1,y-31*h},{8,y-32*h}},1,true); L.outline()
  local hip=y-5; local t={{-6,y-29*h},{7,y-29*h},{10,y-17*h},{12+s,hip},{9+s,hip+2},{6+s,hip-1},{2+s,hip+2},{-2+s,hip-1},{-6+s,hip+2},{-11+s,hip-1},{-10,y-17*h}}
  L.vol("QRS",t,5); L.pen("Q",{{4,y-14*h},{6+s,hip}},1,true); L.pen("S",{{8,y-14*h},{9+s,hip-5}},1,true); L.pen("Q",{{-3,y-10*h},{-5+s,hip}},1,true)
  L.pen("z",{{-12+s,hip-4},{13+s,hip-4}},1,true); L.pen("y",{{-12+s,hip-3},{13+s,hip-3}},1,true); L.outline()
  L.map(-3,y-22*h,BADGE)
  local function bras(name,dy,cs,sk,cuff)
    L.on(name,f); local sy=y-25*h+dy; local ex,ey=20+arm*6-(dy<0 and 2 or 0),sy+arm*5
    for _,g in ipairs{-2,0,3} do L.pen("=",{{ex+6,ey+g},{ex+10,ey+g},{ex+14+arm*2,ey+g+2}},1); L.pen("?",{{ex+9,ey+g},{ex+12,ey+g+1}},1) end
    L.outline(); L.limb(sk,{{ex+1,ey},{ex+7,ey}},{5,6}); L.pen("M",{{ex+6,ey-1},{ex+9,ey-1}},1,true); L.pen("M",{{ex+6,ey+1},{ex+9,ey+1}},1,true); L.outline()
    L.vol(cs,{{-2,sy-3},{7,sy-4},{ex,ey-4},{ex+1,ey+4},{ex-1,ey+7},{ex-4,ey+5},{8,sy+5},{-1,sy+4}},3)
    L.pen(cuff,{{ex-1,ey-4},{ex,ey+5}},2,true); L.pen(cs:sub(1,1),{{9,sy+1},{14,sy+2+arm*2}},1,true); L.outline()
  end
  bras("bras arrière",-2.4,"QR","NOP","n")
  bras("bras avant",1.4,"RST","NOP","p")
  L.on("tête",f)
  local H=L.rd(y-41*h); L.map(-7,H-4,JH); L.outline()
  L.on("coiffe",f); L.map(-9,H-14,JC); L.outline()
  L.on("talisman",f); L.map(0+(arm>1 and 1 or 0),H-5,TAL,-(s*.6+arm*1.5)); L.outline()
end
------------------------------------------------------------------ renarde
local FH=M[==[
...X......X
..UXX....VXX
..UVXX...VXXX
..UgVXX..VgVXX
..UggVXXXVggVXX
..UVgVXXXXVgVXXY
..UVVXXXXXXXXXXYY
.UVVXXXXXXXXXXXXYY
.UVXXXppXXXXXXppXXY
UVVXXkkkkXXXXkkkXXXY
UVXXXk23kkXXXk3kXXXXYY
wwVXXXkkkXXXXXkkXXXXXYkk
.xxwVXXXXXXXXXXXXXXXYkkk
.wxxxwVXXXxxxxxxxxxxxxk
..wxxxxxxxxxxkkkkkkkkx
...wwxxxxxxxxxxxxxxw
.....wwwwwwwwww
]==]
local FO=M[==[
...wxxxxxxxxkkkkkkkkkk
...wxxxxxxxknW.nW.nWk
....wwxxxxxknooooook
....wwxxxxxknopppqok
.....wwxxxxxkW.W.Wk
......wwwxxxxxxxxx
........wwwwwwww
]==]
function D.renarde(f,p,bite,pre)
  local g=sin(p); local y=-17-max(0,g)*5+pre*3; local st=cos(p)*9; local bx=bite*8-pre*4
  for k,v in ipairs{{64,27,"UVX"},{38,30,"VXY"},{12,27,"VXY"}} do L.on("queue "..k,f)
    local w=sin(p+(k-1)*1.1)*8; local P={}
    for i=0,5 do local t=i/5; local q=math.rad(180-v[1]-w*t+20*sin(t*3.1)); P[#P+1]={bx-12+cos(q)*v[2]*t,y-3-sin(q)*v[2]*t} end
    L.limb(v[3],P,{3,6,9,11,8,3}); 
    L.limb("wx",{{(P[4][1]+P[5][1])/2,(P[4][2]+P[5][2])/2},P[5],P[6]},{8,8,3}); L.outline()
    L.pen("Z",{P[6],{P[6][1]-1,P[6][2]-5}},5); L.pen("1",{P[6],{P[6][1]-1,P[6][2]-4}},3); L.pen("3",{P[6],{P[6][1]-1,P[6][2]-2}},1)
  end
  for _,v in ipairs{{"pattes arrière",{{9,-st},{-10,st}},"Ufg","UV"},{"pattes avant",{{11,st},{-8,-st}},"fgh","VX"}} do L.on(v[1],f)
    for _,u in ipairs(v[2]) do local x,q=u[1],u[2]; local li=max(0,q*.4); local bk=x<0; local kx,ky=bx+x+q*.5+(bk and -3 or 1.5),y+9-li
      L.limb("fgh",{{kx,ky},{bx+x+q,-3-li},{bx+x+q+3,-2-li}},{4,3,4}); L.outline()
      L.limb(v[4],{{bx+x,y+3},{kx,ky}},{bk and 9 or 7,5}); L.outline() end end
  L.on("corps",f)
  L.vol("UVX",{{bx-15,y-3},{bx-7,y-7},{bx+3,y-6},{bx+11,y-9},{bx+15,y-3},{bx+12,y+6},{bx+3,y+3},{bx-5,y+3},{bx-13,y+6}},3,true)
  L.pen("X",{{bx-9,y-4},{bx-2,y-3},{bx+6,y-5}},3,true); L.pen("Y",{{bx-8,y-6},{bx+4,y-6}},1,true); L.pen("U",{{bx-8,y+3},{bx-10,y-1}},1,true); L.outline()
  L.on("poitrail",f)
  L.vol("wx",{{bx+8,y-6},{bx+17,y-5},{bx+18,y},{bx+16,y+3},{bx+16,y+6},{bx+13,y+6},{bx+12,y+10},{bx+9,y+6},{bx+7,y+5},{bx+8,y+1}},2); L.pen("w",{{bx+12,y},{bx+11,y+5}},1,true); L.outline()
  L.on("tête",f); local x0,H=L.rd(bx+16+bite*3),L.rd(y-11+pre*3+bite*3)
  if bite>.4 then L.map(x0-10,H+2,FO); L.outline() end
  L.map(x0-10,H-11-(bite>.4 and 2 or 0),FH); L.outline()
end
------------------------------------------------------------------ terre cuite
local CH=M[==[
.......4556
......455566
......455567
......nppppq
....oonoppppq
...4455555566
..445555555666
.44555555556667
.45566666666677
.4566k66666k677
.4556kkk6kkk677
.4555k9k66k9k677
.4556kkk666kk677
..4556666566677
..455kkkkkkkkk7
..45k66kkkk66k7
...5566666666677
....5566kk6667
.....556kk667
........k
]==]
function D.terracotta(f,p,arm,lean)
  local b=abs(sin(p))*1.8; local y=-18-b; local l=sin(p)*7; lean=lean+2.5; local s=sin(p+.6)
  L.on("cape",f); L.vol("no",{{lean-7,y-16},{lean+1,y-16},{-5+s,y+6},{-8+s,y+11},{-11+s,y+6},{-15+s*2,y+10},{-16,y-4}},4); L.pen("n",{{lean-6,y-8},{-10+s,y+6}},1,true); L.outline()
  local a=math.rad(72-arm*104); local hx,hy=13+lean+arm*6,y-6+arm*2; local function P(u,g) return {hx+cos(a)*u-sin(a)*g,hy-sin(a)*u-cos(a)*g} end
  L.on("sabre",f); local all={P(4,-2),P(15,-3),P(27,-2.4),P(34,4),P(27,5),P(24,3),P(20,4.4),P(12,3),P(4,2)}
  L.fill("G",all); L.fill("D",{P(4,1),P(16,1),P(27,2),P(34,4),P(27,5),P(24,3),P(20,4.4),P(12,3),P(4,2)},true); L.pen("H",{P(5,-2),P(15,-3),P(27,-2.4),P(33,3)},1,true); L.pen("W",{P(14,-3),P(22,-2.6)},1,true); L.outline()
  L.pen("I",{P(-6,0),P(3,0)},3); L.pen("z",{P(3,-4),P(3,4)},2); L.pen("z",{P(-7,0)},3); L.outline()
  for _,v in ipairs{{"jambe arrière",-5,-l,"45","fgh"},{"jambe avant",5,l,"456","BEF"}} do L.on(v[1],f); local x,q=v[2],v[3]
    local li=max(0,q)*.45; local kx,ky=x+q*.6+2,(y-5)/2-li
    L.limb(v[4]=="45" and "445" or "456",{{kx,ky+1},{x+q,-5-li}},{7,6}); L.pen("4",{{x+q-4,-7-li},{x+q+4,-7-li}},1,true); L.outline()
    L.limb(v[4]=="45" and "445" or "456",{{x+lean*.3,y},{kx,ky}},{9,9}); L.pen("4",{{kx-5,ky-1},{kx+5,ky-1}},1,true); L.outline()
    L.vol(v[5],{{x+q-3,-5-li},{x+q+3,-5-li},{x+q+4,-3-li},{x+q+8,-2-li},{x+q+8,-li},{x+q-4,-li}},1); L.outline() end
  L.on("bras arrière",f); L.limb("456",{{-13+lean*.5,y-6},{-11-l*.3,y+1}},{7,6}); L.disc("6",-10.6-l*.32,y+3,6); L.pen("4",{{-11-l*.32,y+4},{-9-l*.32,y+5}},1,true); L.outline(); L.limb("445",{{-8+lean,y-13},{-13+lean*.5,y-6}},{8,7}); L.outline()
  L.on("jupe",f); L.vol("456",{{-9,y-2},{9,y-2},{12,y+6},{8,y+8},{4,y+6},{0,y+9},{-4,y+6},{-8,y+8},{-12,y+5}},4); for _,u in ipairs{-6,-1,4,9} do L.pen("4",{{u*.8,y},{u,y+8}},1,true) end
  L.pen("y",{{-11,y+4},{-8,y+6},{-4,y+4},{0,y+7},{4,y+4},{8,y+6},{12,y+4}},1,true); L.outline()
  L.on("torse",f); L.vol("567",{{-9+lean,y-16},{9+lean,y-17},{11+lean*.7,y-8},{9,y},{-9,y},{-10+lean*.7,y-8}},4)
  for _,v in ipairs{-12,-8,-4} do L.pen("4",{{-11+lean*.6,y+v},{lean*.6,y+v+1},{12+lean*.6,y+v}},1,true) end
  for _,u in ipairs{-5,1,7} do for _,v in ipairs{-10,-6} do L.pen("p",{{u+lean*.7,y+v},{u+lean*.7,y+v+1}},1,true) end end
  local cr={{-7,-14},{-4,-11},{-6,-8},{-3,-5}}; local c1,c2={}, {}; for i,q in ipairs(cr) do c1[i]={lean*.8+q[1],y+q[2]}; c2[i]={lean*.8+q[1]-1,y+q[2]} end; L.pen("k",c2,1,true); L.pen("8",c1,1,true); L.outline()
  L.pen("o",{{-9,y-1},{9,y-1}},3); L.pen("q",{{0,y-2},{9,y-2}},1,true); L.outline(); L.disc("z",2,y-1,5); L.disc("A",3,y-2,2); L.disc("y",1,y+1,1)
  L.pen("k",{{-1,y-2},{-1,y+1}},1)
  L.on("foulard",f); L.vol("op",{{-7+lean,y-18},{8+lean,y-18},{6+lean,y-13},{1+lean,y-12},{-5+lean,y-14}},2); L.outline()
  L.on("tête",f); local H=L.rd(y-24); local x0=L.rd(lean*1.15+1)
  L.limb("nop",{{x0-5,H-10},{x0-10,H-9},{x0-14+s,H-5}},{4,3,1}); L.outline(); L.map(x0-8,H-13,CH); L.outline()
  L.on("bras avant",f); L.limb("567",{{13+lean,y-9},{hx-.6,hy}},{7,6}); L.pen("4",{{(13+lean+hx)/2-3,(y-9+hy)/2-3},{(13+lean+hx)/2+3,(y-9+hy)/2+3}},1,true); L.outline(); L.disc("6",hx,hy,6); L.pen("7",{{hx,hy-2},{hx+2,hy-1}},1,true); L.pen("4",{{hx,hy+1},{hx+2,hy+1}},1,true); L.outline()
  for _,v in ipairs{{-9,"456"},{9,"567"}} do local x=v[1]+lean
    L.vol(v[2],{{x-6,y-12},{x-4,y-18},{x+4,y-18.6},{x+6,y-12.6},{x,y-9}},3,true); L.pen("4",{{x-7,y-14},{x,y-12},{x+7,y-14}},1,true); L.pen("z",{{x-6,y-12},{x,y-10},{x+6,y-12}},1,true); L.outline() end
end
------------------------------------------------------------------ Roi-Démon Taureau
local BH=M[==[
........[[[]][]]]
......&&[]]][]^]]
....%&&&&[]]^[]^]
...%&&***&[]][]][
..%&&*****&[]*[]*
..%&********[**[*
%%%kkkk*********&
.%%&kkkkkk*****&&
..%&&kkkkkkk**&&*
..%&&k899kkkk*&**
..%&&&k89Wkkk&***
..%&&&&kkkkk&&***
...%&&&&&kk&&****
...%%&&*&&&&*****
....%&&***&|}}}}}
....%&&**||}}}}}}
.....%&*|}}}}}}}}
.....%&||}~~}}}}}
.....%||}kkk~}}}}
.....{|}kkkkk}}}}
.....{||kkkk}}y}}
.....{|||}}}}}y}}
....?{{||||}}|y||
....?{{kkkkkk|zyk
....?>{{{||kkkkzz
....=?>{{{||||kkk
......{{{{|||||||
........{{{{{{{{{
]==]
local MASK=M[==[
....yyyyyyyyy
..yyzzzzzzzzAA
.yzzzzzzzzzzzAA
.ykkkzzzzzkkkzA
yzzkkkzzzkkkzzAA
yzzk8kzzzk8kzzzA
yzzzzzzkzzzzzzzA
yyzzzzkkkzzzzzzA
yykkkkkkkkkkkkzA
.yk?k?k?k?k?kzz
.yykkkkkkkkkkzz
..yyyyyzzzzzzz
....yyyyyyyy
]==]
local CROWN=M[==[
...........A
..........zAz
..........zAz
.........yzAAz
.........yzpAz
........yzooqAz
yz......yznopAz......zA
yzzyyy.yyzznpAzz.zzzzAA
.yyzzzzzzzyzAzzzzzzzAA
...yyyyyzzzyzzzAAAA
]==]
local LIT={["%"]="&",["&"]="*",["*"]="*",["{"]="|",["|"]="}",["}"]="~",["="]=">",[">"]="?"}
local function mirror(rows)
  local o={}; for i,r in ipairs(rows) do local a=r; for j=#r-1,1,-1 do local c=r:sub(j,j); a=a..(LIT[c] or c) end; o[i]=a end; return o
end
local BHM=mirror(BH)
function D.taureau(f,p,arm,roar,crouch)
  local b=abs(sin(p))*3; local y=-42-b+crouch; local l=sin(p)*9; local cx=arm*6+3; local w=sin(p+.8)*3
  L.on("cape",f)
  L.vol("no",{{cx-24,y-42},{cx+20,y-42},{29+w,y-4},{33+w*1.4,-12},{25+w,-17},{21+w,-7},{14+w,-14},{6+w,-6},{-2+w,-13},{-11+w,-4},{-19+w,-12},{-28+w*1.4,-5},{-30+w,-16},{-37+w*1.4,-12},{-35,y-8}},5)
  for _,u in ipairs{-26,-18,16,26} do L.pen("n",{{cx+u*.8,y-20},{u*1.2+w,-10}},2,true); L.pen("p",{{cx+u*.8+3,y-16},{u*1.2+w+3,-16}},1,true) end; L.outline()
  local a=math.rad(74-arm*100); local hx,hy=cx+38+arm*12,y-17+arm*6-max(0,-arm)*21
  local function P(u,g) return {hx+cos(a)*u-sin(a)*g,hy-sin(a)*u-cos(a)*g} end
  L.on("arme",f)
  L.pen("J",{P(-48,0),P(31,0)},5); L.pen("L",{P(-47,-1.4),P(30,-1.4)},1,true); L.pen("I",{P(-47,1.6),P(30,1.6)},2,true)
  for u=-40,24,8 do L.pen("I",{P(u,-3),P(u+3,3)},1,true) end; L.outline()
  L.limb("yzA",{P(-53,0),P(-45,0)},{4,7}); L.outline()
  for _,k in ipairs{-4,0,4} do local t=P(27,0); L.limb("nop",{t,{t[1]+k*.8,t[2]+8},{t[1]+k+w*.4,t[2]+16}},{5,5,2}) end; L.outline()
  local top={P(31,-4),P(40,-9),P(52,-8.6),P(65,-2),P(74,8),P(79,17)}
  local all={}; for _,q in ipairs(top) do all[#all+1]=q end
  for _,q in ipairs{{70,13},{65,17},{60,11},{55,18},{49,10},{44,16},{40,8},{31,4.4}} do all[#all+1]=P(q[1],q[2]) end
  L.fill("D",all); local lit={}; for _,q in ipairs(top) do lit[#lit+1]=q end; for _,q in ipairs{{70,9},{60,2},{50,-1},{40,-2},{31,0}} do lit[#lit+1]=P(q[1],q[2]) end
  L.fill("G",lit,true); L.pen("H",top,3,true); L.pen("W",{P(42,-9),P(52,-8.6),P(60,-5)},1,true)
  L.pen("J",{P(37,2),P(48,4),P(56,7),P(66,11)},3,true); L.pen("8",{P(37,2),P(48,4),P(56,7),P(66,11)},1,true); L.pen("q",{P(48,4),P(50,10)},1,true); L.pen("q",{P(56,7),P(56,12)},1,true); L.outline()
  local c=P(31,0); L.vol("yzA",L.box(c[1],c[2],5.4,5.4),3); L.disc("o",c[1],c[2],4); L.disc("8",c[1],c[2],2); L.outline()
  for _,v in ipairs{{"jambe arrière",-13,-l,"fBE","!@#","yy","[]^"},{"jambe avant",13,l,"BEF","@#$","zA","]^="}} do L.on(v[1],f); local x,q=v[2],v[3]
    local li=max(0,q)*.6; local X=x+q
    L.limb(v[4],{{x*.8,y},{x+q*.5+2,y/2-li}},{21,20}); L.pen(v[4]:sub(1,1),{{x+q*.3+4,y+8},{x+q*.5+6,y/2-li+6}},2,true); L.pen(v[4]:sub(1,1),{{x+q*.3-3,y+10},{x+q*.5-2,y/2-li+7}},2,true); L.outline()
    L.vol(v[5],{{X-8,-24-li},{X,-28-li},{X+8,-24-li},{X+9,-7-li},{X-9,-7-li}},4,false,2); local g=v[6]
    L.pen(g:sub(1,1),{{X-8,-22-li},{X,-25-li},{X+8,-22-li}},2,true); L.pen(g:sub(2,2),{{X,-26-li},{X+7,-23-li}},1,true); L.pen(g:sub(1,1),{{X-9,-9-li},{X+9,-9-li}},2,true); L.pen("!",{{X,-22-li},{X,-10-li}},1,true)
    L.fill("y",{{X,-21-li},{X+4,-16-li},{X,-11-li},{X-4,-16-li}},true); L.fill("z",{{X+1,-20-li},{X+4,-16-li},{X+1,-13-li}},true); L.outline()
    L.vol(v[7],{{X-9,-8-li},{X+8,-8-li},{X+13,-3-li},{X+12,-li},{X-9,-li}},2); L.pen("k",{{X+5,-li},{X+3,-5-li}},1,true); L.outline() end
  local function pec(x0,y0,ex,ey,fx,fy,cs,ir,name)
    L.on(name,f); L.limb(cs,{{ex,ey},{fx,fy}},{16,14}); L.outline(); L.limb(cs,{{x0,y0},{ex,ey}},{20,18}); L.pen(cs:sub(3,3),{{(x0+ex)/2+3,(y0+ey)/2-5},{(x0+ex)/2+5,(y0+ey)/2+2}},2,true); L.pen("k",{{ex-6,ey+2},{ex,ey+4},{ex+5,ey+1}},1,true); L.outline()
    local gx,gy=ex*.4+fx*.6,ey*.4+fy*.6; L.limb(ir,{{gx,gy},{fx,fy-1}},{17,16}); L.outline()
  end
  local fx,fy=cx-40-arm*5,y-7-arm*8-roar*13; local ex,ey=cx-38,y-22-roar*4
  pec(cx-25,y-35,ex,ey,fx,fy,"%&*","!@#","bras gauche")
  L.pen("y",{{fx-8,fy},{fx+8,fy}},2); L.outline(); L.vol("%&*",{{fx-7,fy+2},{fx+6,fy+1},{fx+8,fy+7},{fx+4,fy+12},{fx-4,fy+12},{fx-8,fy+7}},3,true); for _,k in ipairs{-3,0,3} do L.pen("k",{{fx+k,fy+8},{fx+k,fy+12}},1,true) end; L.outline()
  L.on("torse",f)
  L.vol("%&*",{{cx-27,y-42},{cx+25,y-42},{cx+27,y-24},{18,y},{-18,y},{cx-28,y-24}},5,true)
  for _,sx in ipairs{-1,1} do L.vol("%&*",{{cx+sx*2,y-38},{cx+sx*17,y-40},{cx+sx*22,y-32},{cx+sx*14,y-25},{cx+sx*2,y-26}},4,true,2) end
  L.pen("+",{{cx+8,y-36},{cx+17,y-36}},2,true); L.pen("k",{{cx,y-38},{cx,y-24}},1,true); L.outline()
  L.on("cuirasse",f)
  L.vol("!@#",{{cx-23,y-23},{cx-9,y-21},{cx,y-17},{cx+9,y-21},{cx+22,y-23},{20,y+3},{-20,y+3}},6)
  for r=0,4 do local v=-17+r*4.5; for u=-22,22,6 do local x=cx*(1-r*.12)+u+(r%2)*3; L.pen("k",{{x-3,y+v},{x-1,y+v+2},{x+1,y+v+2},{x+3,y+v}},1,true); L.pen(u>2 and "$" or "#",{{x,y+v+1}},1,true) end end
  L.pen("z",{{cx-23,y-23},{cx-9,y-21},{cx,y-17},{cx+9,y-21},{cx+22,y-23}},2,true); L.pen("A",{{cx+3,y-19},{cx+9,y-21},{cx+22,y-23}},1,true); L.outline()
  local mx,my=L.rd(cx*.7)-7,L.rd(y-17)
  L.on("tassettes",f)
  for _,x in ipairs{-14,14} do local d=l*.2+w*.3; L.vol(x<0 and "!@#" or "@#$",{{x-9,y+1},{x+9,y+1},{x+10+d,y+17},{x+d,y+20},{x-10+d,y+17}},4,false,1)
    for _,v in ipairs{7,12} do L.pen("k",{{x-10+d*.5,y+v},{x+d*.5,y+v+2},{x+10+d*.5,y+v}},1,true) end; L.pen(x<0 and "y" or "z",{{x-10+d,y+16},{x+d,y+19},{x+10+d,y+16}},2,true); L.outline() end
  L.vol("nop",{{-5.4,y+1},{6.4,y+1},{8+w*.5,y+20},{4+w*.6,y+26},{1+w*.6,y+22},{-3+w*.6,y+27},{-7+w*.5,y+19}},4); L.pen("n",{{1,y+6},{1+w*.5,y+20}},1,true); L.pen("z",{{-7+w*.4,y+16},{8+w*.4,y+16}},1,true); L.outline()
  L.on("ceinture",f); L.pen("z",{{-20,y+1},{0,y+3},{20,y+1}},6); L.pen("y",{{-20,y+3},{0,y+5},{20,y+3}},2,true); L.pen("A",{{2,y+1},{20,y-1}},1,true); for u=-19,20,5 do L.pen("y",{{u-1,y+5},{u+2,y-1}},1,true) end; L.outline(); L.map(mx,my,MASK); L.outline()
  local H=L.rd(y-50-roar*2); local h0=L.rd(cx+4+arm*3)
  L.on("crinière",f)
  for k=0,8 do local t=pi*(1.22-k/8*1.44); local r=27+(k%2)*5+sin(w+k)
    L.limb("[]^",{{h0+cos(t)*7,H+3-sin(t)*7},{h0+cos(t+.1)*r*.62,H+4-sin(t+.1)*r*.55},{h0+cos(t)*r,H+7-sin(t)*r*.75}},{13,11,2}) ; L.outline() end
  local function epaule(name,sx,cs,hs,g)
    L.on(name,f); local X=cx+sx*31
    for _,k in ipairs{-1,0,1} do L.limb(hs,{{X+k*7,y-41},{X+k*8+sx*2,y-48},{X+k*9+sx*6,y-56+abs(k)*4}},{7,5,1}) end; L.outline()
    L.vol(cs,{{X-14,y-32},{X-11,y-42},{X,y-46},{X+11,y-42},{X+14,y-32},{X+8,y-27},{X-8,y-27}},5,true,2)
    for _,v in ipairs{-38,-33} do L.pen("k",{{X-15,y+v},{X,y+v+4},{X+15,y+v}},1,true); L.pen(cs:sub(3,3),{{X+1,y+v+5},{X+13,y+v+2}},1,true) end
    L.pen(g:sub(1,1),{{X-14,y-30},{X,y-26},{X+14,y-30}},2,true); L.pen(g:sub(2,2),{{X+2,y-27},{X+13,y-30}},1,true)
    for _,u in ipairs{-9,9} do L.disc(g:sub(1,1),X+u,y-36,2,true) end; L.outline()
    L.vol(g,{{X,y-45},{X+4,y-39},{X,y-33},{X-4,y-39}},2); L.disc("o",X,y-39,3); L.disc("9",X,y-39,1); L.outline()
  end
  epaule("épaule gauche",-1,"!@#","<=>","yz")
  L.on("cornes",f)
  for _,v in ipairs{{-1,"<=>","%&*"},{1,"=>?","&*+"}} do local sx=v[1]
    local hp={{h0+sx*10,H-9},{h0+sx*23,H-12},{h0+sx*33,H-21},{h0+sx*34,H-32},{h0+sx*29,H-44}}
    L.limb(v[2],hp,{12,11,8,5,1}); for i,q in ipairs{{26,-13,2,5},{31,-18,4,3},{34,-25,4,0}} do L.pen(v[2]:sub(1,1),{{h0+sx*(q[1]-q[3]),H+q[2]-q[4]},{h0+sx*(q[1]+q[3]),H+q[2]+q[4]}},1,true) end
    for _,q in ipairs{15,20} do L.pen(sx<0 and "y" or "z",{{h0+sx*q,H-17},{h0+sx*q,H-5}},2,true) end; L.outline()
    L.vol(v[3],{{h0+sx*11,H-4},{h0+sx*22,H-6},{h0+sx*26,H-2},{h0+sx*19,H+3},{h0+sx*11,H+3}},2); L.pen("%",{{h0+sx*14,H},{h0+sx*22,H-3}},1,true); L.outline() end
  L.on("tête",f)
  if roar>.5 then local r=roar*7
    L.vol("%&*",{{h0-9,H+8},{h0+9,H+8},{h0+9,H+20+r},{h0+5,H+25+r},{h0-5,H+25+r},{h0-9,H+20+r}},3); L.fill("n",{{h0-6,H+8},{h0+6,H+8},{h0+6,H+18+r},{h0-6,H+18+r}},true); L.fill("p",{{h0-4,H+14+r*.6},{h0+4,H+14+r*.6},{h0+4,H+18+r},{h0-4,H+18+r}},true)
    for _,k in ipairs{-6,6} do L.limb("=?",{{h0+k,H+20+r},{h0+k,H+12+r}},{4,1},0) end; for _,k in ipairs{-2,1} do L.pen("?",{{h0+k,H+18+r},{h0+k,H+16+r}},1) end; L.outline()
    L.map(h0-16,H-14,BHM)
  else
    for _,k in ipairs{-6,0,6} do L.limb("[]^",{{h0+k,H+12},{h0+k*1.1+w*.1,H+20},{h0+k*.8+w*.3,H+29-abs(k)*.8}},{7,6,1}); L.outline() end
    L.map(h0-16,H-14,BHM)
  end
  L.outline(); L.map(h0-11,H-22,CROWN); L.outline()
  local qx,qy=cx+38+arm*2,y-23-max(0,-arm)*12
  pec(cx+25,y-34,qx,qy,hx-1,hy,"&*+","@#$","bras droit"); local gx,gy=qx*.45+hx*.55,qy*.45+hy*.55; L.disc("z",gx,gy,5); L.disc("A",gx+1,gy-1,2)
  epaule("épaule droite",1,"@#$","=>?","zA")
  L.on("poing droit",f); L.vol("&*+",{{hx-6,hy-5},{hx+5,hy-6},{hx+8,hy},{hx+5,hy+6},{hx-4,hy+6},{hx-7,hy}},3,true); for _,k in ipairs{-3,0,3} do L.pen("k",{{hx+3,hy+k},{hx+8,hy+k}},1,true) end; L.outline()
end
------------------------------------------------------------------
local S={
 jiangshi={96,84,42,76,{"pieds","natte","robe","bras arrière","bras avant","tête","coiffe","talisman"},6,4,130,90},
 renarde={108,76,54,68,{"queue 1","queue 2","queue 3","pattes arrière","corps","pattes avant","poitrail","tête"},6,4,90,85},
 terracotta={116,88,48,80,{"cape","sabre","bras arrière","jambe arrière","jambe avant","jupe","torse","foulard","tête","bras avant"},8,4,110,95},
 taureau={250,184,106,170,{"cape","arme","jambe arrière","jambe avant","bras gauche","torse","cuirasse","tassettes","ceinture","crinière","épaule gauche","cornes","tête","bras droit","épaule droite","poing droit"},8,5,120,110}}
local V={dragon_jade={"dragon",{["%"]="12302c",["&"]="1d5548",["*"]="2f8767",["+"]="74cf9c",n="6a3410",o="a8641c",p="dd9a2e",q="ffd76a"}},
 taureau_os={"taureau",{["%"]="2f3344",["&"]="565c74",["*"]="8d94aa",["+"]="ccd2de",n="1b2a5c",o="2a4796",p="3f74d0",q="86c0ff",["["]="8a8fa6",["]"]="b9bfd0",["^"]="eef1f8"}}}
local id=app.params.kind; local variante=V[id]; if variante then id=variante[1]; for k,v in pairs(variante[2]) do L.pal[k]=v; L.col[k]=L.C(v) end end; local c=S[id]; L.new(c[1],c[2],c[3],c[4],c[6]+c[7],c[5])
local A={}
if id=="jiangshi" then local sw={0,-1.5,-3,0,3,1.5}
  for i=0,5 do A[#A+1]={(i>3) and .12 or 0,max(0,sin(T*i/6))*11,0,sw[i+1]} end
  for _,v in ipairs{{.08,0,-.8,-1.5},{0,4,.4,1.5},{.04,0,1.2,3},{0,0,.4,0}} do A[#A+1]=v end
elseif id=="renarde" then for i=0,5 do A[#A+1]={T*i/6,0,0} end; for _,v in ipairs{{.3,0,1},{1.2,.5,0},{1.6,1,0},{.6,.2,0}} do A[#A+1]=v end
elseif id=="terracotta" then for i=0,7 do A[#A+1]={T*i/8,0,0} end; for _,v in ipairs{{.3,-.5,-3},{.4,.3,3},{.5,1,5},{.4,.6,2}} do A[#A+1]=v end
else for i=0,7 do A[#A+1]={T*i/8,0,0,0} end; for _,v in ipairs{{.2,-.55,.3,0},{.3,-.8,.7,-2},{.4,.55,1,4},{.4,1,1,8},{.3,.5,.3,3}} do A[#A+1]=v end end
local only=app.params.only and tonumber(app.params.only)
for i,v in ipairs(A) do if not only or (i-1)%only==0 then D[id](i,table.unpack(v)) end end
L.tag("walk",1,c[6],c[8]); L.tag("attack",c[6]+1,c[6]+c[7],c[9])
L.save(app.params.out)
