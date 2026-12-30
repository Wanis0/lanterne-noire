local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local M=L.lines
local sin,cos,pi,max,min,abs=math.sin,math.cos,math.pi,math.max,math.min,math.abs
local T=2*pi; local D={}
------------------------------------------------------------------ crapaud bandit : bond, coutelas, cape de paille
local TH=M[==[
.....---_........---_
....)Azzz_......)Azzz_
....)zkkzA-----))zkkzA_
....(zkkzz)-----(zkkzz-
...()yzzz))------)yzz---
..(()))))))------------_
.((())))))----(k----(k-__
.(()))))))-------------__
((0kk)))))-----------kk-_-
((0xkkkkk))-------kkkk?--_
(((0xx?xkkkkkkkkkkkx?xk-)-
.((00nnnnnnnnnnnnnnnnk)))
.(((0000nnnooooonnn00))))
..((wwwwww0000000wwwww))
...wxxxxxxxxxxxxxxxxxw
....wwxxxxxxxxxxxxxw
]==]
function D.crapaud(f,p,arm,up,sq)
  local y=-up; local h=1-sq; local by=y-15*h
  -- pattes arrière repliées ou tendues
  for k,v in ipairs{{-9,"0()","patte arrière"},{8,"()-","patte avant"}} do L.on(v[3],f); local x=v[1]; local st=up>3
    if st then L.limb(v[2],{{x,by+2},{x-5,y-5},{x-10,y+3}},{12,8,5}); L.outline(); L.limb(v[2],{{x-9,y+3},{x-15,y+6}},{5,3}); L.outline()
    else L.limb(v[2],{{x-1,by+3},{x+(k==1 and -6 or 5),y-6}},{13,10}); L.outline(); L.limb(v[2],{{x-3,y-2},{x+7,y-2}},{5,5}); for g=0,2 do L.pen(v[2]:sub(3,3),{{x+6+g,y-3+g},{x+9,y-3+g}},1) end; L.outline() end end
  L.on("bras arrière",f); L.limb("0()",{{-11,by-10},{-17,by-3},{-15,by+3-arm*4}},{8,7,6}); L.outline()
  L.on("corps",f)
  L.vol("()-",{{-13,by-15},{-3,by-19},{10,by-17},{15,by-6},{13,by+6},{2,by+10},{-10,by+8},{-16,by-2}},5,true)
  L.vol("wx",{{1,by-13},{11,by-13},{14,by-3},{10,by+7},{2,by+8},{-1,by-2}},3,true); for i=0,2 do L.pen("w",{{0,by-6+i*4},{13,by-7+i*4}},1,true) end; L.outline()
  L.on("cape",f); L.vol("bcd",{{-16,by-14},{-6,by-20},{4,by-17},{1,by-9},{-2,by-3},{-5,by+1},{-9,by-2},{-13,by+3},{-17,by-1},{-21,by+3},{-20,by-6}},4)
  for i=0,5 do L.pen(i%2==0 and "a" or "d",{{-10+i*2,by-17},{-19+i*3.4,by-2+i%2}},1,true) end; L.outline()
  L.on("ceinture",f); L.pen("o",{{-14,by+4},{0,by+8},{13,by+4}},3); L.pen("q",{{2,by+7},{12,by+4}},1,true); L.outline(); L.pen("o",{{11,by+6},{14,by+12}},2); L.outline()
  L.on("tête",f); local H=L.rd(by-28); L.map(-10+arm*2,H,TH); L.outline()
  L.on("arme",f); local a=math.rad(48-arm*82); local hx,hy=21+arm*6,by-3+arm*3-max(0,-arm)*12
  local function P(u,g) return {hx+cos(a)*u-sin(a)*g,hy-sin(a)*u-cos(a)*g} end
  L.fill("G",{P(4,-3),P(20,-4),P(23,-1),P(22,6),P(5,5)}); L.fill("D",{P(5,2),P(22,2),P(22,6),P(5,5)},true); L.pen("H",{P(5,-3),P(20,-4),P(23,-1)},1,true); L.pen("D",{P(18,0)},2,true); L.outline()
  L.pen("K",{P(-5,0),P(4,0)},3); L.outline()
  L.on("bras avant",f); L.limb("()-",{{9,by-9},{(9+hx)/2+1,(by-6+hy)/2+4},{hx,hy}},{8,7,6}); L.outline(); L.disc("-",hx,hy,5); L.pen("_",{{hx,hy-2},{hx+1,hy-1}},1); L.outline()
end
------------------------------------------------------------------ mariée fantôme : flotte, voile rouge, longues manches
local MH=M[==[
......zAzAzAz
....yzpzzpzzpzy
...ooppppppppqqo
..nopfffffffffpqo
.nopffgfffffgffqpo
.nofffgxxxxxggfpqo
.nofgxxxxxxxxxfpqo
.nofxkkkxxxkkkfpqo
.nofxwkkxxxwkkfpqo
.noffxpxxxxxpxfpqo
.noffxpxxwxxpffpqo
.nofffxxxppxxffpqo
.nofffwxxxxxfffpqo
.nofgffwxxxfgffpqo
.nofgfffffffgffpqo
.nofgfff...ffgfpqo
]==]
function D.mariee(f,p,arm,up,sq)
  local y=-10-up-sin(p)*2; local s=sin(p)*2.4; local ln=arm*5
  L.on("cheveux",f); for k,v in ipairs{{-7,22,"fgh"},{-3,26,"fgh"}} do L.limb(v[3],{{v[1]+ln,y-40},{v[1]-6+ln*.5+s*.4,y-28},{v[1]-9-arm*6+s,y-40+v[2]},{v[1]-14-arm*8+s*1.6,y-34+v[2]}},{9,9,6,1}); L.outline() end
  L.on("manche arrière",f); L.limb("vwx",{{4+ln,y-26},{13+ln+arm*3,y-25-arm*4}},{4,3}); L.outline()
  L.vol("no",{{-2+ln,y-31},{9+ln,y-29-arm*3},{12+ln+arm*2,y-22-arm*3},{8+s,y-8},{4+s,y-14},{1+s,y-6},{-3,y-20}},3); L.outline()
  L.on("robe",f)
  local t={{-6+ln,y-33},{6+ln,y-33},{9+ln*.6,y-20},{11,y-8},{8+s*.5,y+1},{5+s*.5,y-3},{1+s,y+5},{-3+s,y},{-8+s*1.3,y+7},{-10+s,y},{-17+s*1.6-arm*4,y+6},{-13+s*.6,y-6},{-9,y-19}}
  L.vol("nop",t,5); for i=0,3 do L.pen(i%2==0 and "n" or "q",{{-3+i*3+ln*.7,y-20},{-7+i*4.4+s*.7,y-1}},1,true) end
  L.pen("z",{{-15+s*1.4-arm*4,y+1},{-8+s*1.2,y+2},{-2+s,y-2},{5+s*.5,y-5},{10,y-7}},1,true); L.outline()
  L.on("ceinture",f); L.pen("z",{{-7+ln*.7,y-22},{8+ln*.7,y-22}},4); L.pen("y",{{-7+ln*.7,y-20},{8+ln*.7,y-20}},1,true); L.pen("A",{{2+ln*.7,y-23},{8+ln*.7,y-23}},1,true); L.disc("o",2+ln*.7,y-22,3); L.outline()
  L.on("tête",f); L.map(-9+L.rd(ln*1.2),L.rd(y-50),MH); L.outline()
  L.on("manche avant",f); local hx,hy=12+ln+arm*8,y-21-arm*8
  L.limb("wx",{{6+ln,y-26},{hx,hy}},{4,4}); for g=-1,1 do L.pen("x",{{hx,hy+g},{hx+5,hy+g*2+1}},1) end; L.outline()
  local mx,my=(5+ln+hx)/2,(y-27+hy)/2; L.vol("opq",{{ln,y-32},{6+ln,y-32},{hx-1,hy-4},{hx,hy+4},{mx+1+s,my+17},{mx-3+s,my+11},{mx-6+s*1.3,my+16},{mx-6,my+3}},4); L.pen("n",{{4+ln,y-26},{mx-1+s*.6,my+10}},1,true); L.pen("z",{{hx-1,hy-4},{hx,hy+4},{mx+1+s,my+16}},1,true); L.outline()
end
------------------------------------------------------------------ lanterne hantée
local LF=M[==[
..kkkkkkkkk
.kWWWWWWWWWk
kWWWWppppWWWk
kWWWpkkkkpWWk
kWWWpkkWkpWWk
kwWWpkkkkpWwk
.kwWWppppWwk
..kkkkkkkkk
]==]
function D.lanterne_hantee(f,p,arm,up,sq)
  local y=-18-up-sin(p)*3; local s=sin(p); local x=arm*7; local h=1-sq
  L.on("flamme",f); local ft=s*2; L.vol("q8",{{x-6,y-32},{x-7+ft,y-41},{x-2,y-38},{x+1+ft,y-50},{x+4,y-39},{x+8+ft,y-43},{x+7,y-32}},2); L.fill("9",{{x-3,y-32},{x-2+ft*.5,y-37},{x+2+ft*.6,y-42},{x+4,y-32}},true); L.outline()
  L.on("armature",f); L.vol("IJK",{{x-15,y-27},{x-7,y-33},{x+8,y-33},{x+16,y-27}},2); L.outline(); for _,g in ipairs{-14,15} do L.pen("p",{{x+g,y-26},{x+g+s,y-21}},2); L.outline(); L.pen("z",{{x+g+s,y-19}},2); L.outline() end
  L.on("papier",f)
  L.vol("V8",{{x-9,y-28},{x+10,y-28},{x+14,y-21},{x+15,y-10},{x+13,y+1},{x+9,y+7},{x+5,y+3},{x+1,y+8},{x-3,y+3},{x-8,y+6},{x-12,y+1},{x-14,y-10},{x-13,y-21}},6,false)
  L.fill("9",{{x+1,y-22},{x+9,y-19},{x+13,y-10},{x+9,y-3},{x+2,y-4}},true)
  for _,v in ipairs{-23,-17,-11,-5,1} do L.pen("V",{{x-16,y+v-1},{x,y+v+2},{x+17,y+v-1}},1,true) end; L.pen("U",{{x-15,y-16},{x-15,y-4},{x-9,y+3}},1,true)
  L.pen("k",{{x-14,y-6},{x-9,y-10}},1,true); L.outline()
  L.on("visage",f); L.map(x-4,y-21,LF)
  local mo=3+arm*3+abs(s); L.vol("nk",{{x-9,y-9},{x+12,y-9},{x+10,y-6+mo},{x+2,y-4+mo},{x-7,y-6+mo}},1); L.outline(); for _,u in ipairs{-7,-3,4,8} do L.pen("?",{{x+u,y-9},{x+u,y-7}},2) end
  L.on("langue",f); L.limb("opq",{{x+2,y-5},{x+6+arm*5,y+3},{x+9+arm*13+s*2,y+4-arm*5},{x+13+arm*20+s*3,y+8-arm*10}},{6,6,5,3}); L.pen("o",{{x+3,y-4},{x+7+arm*5,y+3}},1,true); L.outline()
end
------------------------------------------------------------------ racine de ginseng
local GF=M[==[
kkk......kkk
.kkkk..kkkk
..WWk..WWk
..Wkk..Wkk
............
..kkkkkkkk
..k?k?k?kk
...kkkkkk
]==]
function D.ginseng(f,p,arm,up,sq)
  local y=-up; local s=sin(p); local h=1-sq; local ln=arm*4; local b=abs(s)*1.6
  for k,v in ipairs{{-5,-s,"445","racine arrière"},{5,s,"456","racine avant"}} do L.on(v[4],f); local li=max(0,v[2])*5; L.limb(v[3],{{v[1]*.8,y-13},{v[1]+v[2]*3,y-7-li},{v[1]+v[2]*6,y-2-li},{v[1]+v[2]*6+6,y-1-li}},{9,7,5,2}); L.pen("4",{{v[1]+v[2]*3-2,y-7-li},{v[1]+v[2]*3+2,y-6-li}},1,true); L.outline() end
  local by=y-12-b
  L.on("bras arrière",f); L.limb("445",{{-9+ln,by-10},{-16+ln,by-5+s*3},{-20,by-10+s*4}},{6,4,1}); L.outline()
  L.on("feuilles",f)
  for k,v in ipairs{{-150,13},{-30,13},{-118,15},{-62,15},{-90,15}} do local a=math.rad(v[1]+s*5-arm*8); local dx,dy=cos(a),sin(a); local ox,oy=1+ln*1.4,by-27*h
    local function P(u,g) return {ox+dx*u-dy*g,oy+dy*u+dx*g} end
    L.fill(")",{P(0,-1),P(v[2]*.45,-4),P(v[2],0),P(v[2]*.45,4),P(0,1)}); L.fill(k%2==0 and "_" or "-",{P(1,0),P(v[2]*.45,dx>=0 and -4 or 4),P(v[2],0)},true); L.pen("(",{P(1,0),P(v[2]-2,0)},1,true); L.outline() end
  for _,u in ipairs{-3,1,5} do L.disc("p",u+1+ln*1.4,by-29*h-(u==1 and 3 or 0),4); L.pen("q",{{u+2+ln*1.4,by-30*h-(u==1 and 3 or 0)}},1); L.outline() end
  L.on("corps",f)
  L.vol("567",{{-7+ln,by-26*h},{3+ln,by-28*h},{11+ln,by-23*h},{13+ln*.7,by-13},{10,by-2},{2,by+4},{-7,by-1},{-12+ln*.6,by-11},{-11+ln,by-20*h}},5,true,2)
  for _,v in ipairs{{-10,-15,-5},{-9,-6,-4},{6,-1,11}} do L.pen("4",{{v[1]+ln*.6,by+v[2]},{v[3]+ln*.6,by+v[2]+1}},1,true) end; L.outline()
  L.map(-3+ln,by-21*h,GF)
  L.on("bras avant",f); L.limb("567",{{9+ln,by-9},{15+ln+arm*4,by-4-arm*6+s*2},{20+ln+arm*9,by-9-arm*3+s*3}},{6,5,2}); L.outline(); L.limb("56",{{15+ln+arm*4,by-4-arm*6+s*2},{18+ln+arm*6,by+1-arm*5+s*2}},{3,1}); L.outline()
end
------------------------------------------------------------------ dragon des braises (boss)
local EYE=M[==[
kkkk
.kkkkkk
..k99kkkk
...k9Wkk
....kkk
]==]
function D.dragon(f,p,arm,roar,cr)
  local s=sin(p); local c=cos(p)
  local spine={{-70+s*3,-10},{-84+c*3,-24},{-74+c*3,-42},{-48+s*3,-46},{-20+s*2,-34},{8+c*2,-20},{36,-22+c*2},{48+s*2,-42},{36+s*3,-66},{8+s*3,-84+c*2},{-6+arm*14,-108+c*2+cr}}
  local size={6,12,18,23,27,30,31,31,29,26,24}
  -- spline
  local pt,sz={}, {}
  for i=1,#spine-1 do local a,b,d,e=spine[max(1,i-1)],spine[i],spine[i+1],spine[min(#spine,i+2)]
    for k=0,5 do local u=k/6; local r={}; for j=1,2 do r[j]=.5*(2*b[j]+(d[j]-a[j])*u+(2*a[j]-5*b[j]+4*d[j]-e[j])*u*u+(3*b[j]-a[j]-3*d[j]+e[j])*u*u*u) end; pt[#pt+1]=r; sz[#sz+1]=size[i]+(size[i+1]-size[i])*u end end
  local function nrm(i) local a,b=pt[max(1,i-1)],pt[min(#pt,i+1)]; local dx,dy=b[1]-a[1],b[2]-a[2]; local n=math.sqrt(dx*dx+dy*dy)+.01; return dx/n,dy/n end
  local function seg(name,i0,i1,dk) L.on(name,f)
    -- crête de flammes, côté dos
    for i=i0,i1,3 do local dx,dy=nrm(i); local x,y=pt[i][1]+dy*sz[i]*.42,pt[i][2]-dx*sz[i]*.42; local len=9+sz[i]*.3+((i//3)%2)*4
      L.limb(dk and "noo" or "opq",{{x,y},{x+dy*len*.6-dx*3,y-dx*len*.6-dy*3},{x+dy*len-dx*9+s,y-dx*len-dy*9}},{8,5,1}) end; L.outline()
    for i=i0,i1 do L.disc(dk and "%" or "&",pt[i][1],pt[i][2],L.rd(sz[i])) end
    for i=i0,i1 do L.disc(dk and "&" or "*",pt[i][1]+sz[i]*.10,pt[i][2]-sz[i]*.12,L.rd(sz[i]*.72),true) end
    -- ventre
    for i=i0,i1 do local dx,dy=nrm(i); L.disc(dk and "=" or ">",pt[i][1]-dy*sz[i]*.30,pt[i][2]+dx*sz[i]*.30,L.rd(sz[i]*.42),true) end
    for i=i0,i1,2 do local dx,dy=nrm(i); L.pen(dk and "<" or "=",{{pt[i][1]-dy*sz[i]*.12,pt[i][2]+dx*sz[i]*.12},{pt[i][1]-dy*sz[i]*.5,pt[i][2]+dx*sz[i]*.5}},1,true) end
    -- écailles
    for i=i0,i1,2 do local dx,dy=nrm(i); for q=0,1 do local g=.12+q*.2; local x,y=pt[i][1]+dy*sz[i]*g+(q*dx*2),pt[i][2]-dx*sz[i]*g; L.pen(dk and "%" or "&",{{x-2,y-1},{x,y+1},{x+2,y-1}},1,true); if not dk and (dy*1-dx*-1)>.2 then L.pen("+",{{x,y-1}},1,true) end end end
    L.outline() end
  seg("queue",1,20,true); seg("corps",18,38,false)
  L.on("patte",f); L.limb("%&*",{{30,-14},{42+arm*8,-6-arm*6},{50+arm*14,-3-arm*8}},{16,12,10}); for g=-1,1 do L.limb("=?",{{52+arm*14,-3-arm*8+g*4},{60+arm*16,1-arm*8+g*4}},{4,1},0) end; L.outline()
  seg("cou",36,#pt,false)
  L.on("tête",f)
  local X,Y=L.rd(4+arm*22),L.rd(-124+c*2+cr); local o=roar*10
  -- crinière
  for k=0,7 do local a=math.rad(100+k*24); local r=30+(k%2)*8+s*2; L.limb("nop",{{X-6+cos(a)*8,Y-sin(a)*8},{X-6+cos(a)*r*.6,Y-sin(a)*r*.55},{X-10+cos(a)*r,Y-sin(a)*r*.8+4}},{14,10,1}); L.outline() end
  -- cornes
  for _,v in ipairs{{-4,"<=>"},{6,"=>?"}} do L.limb(v[2],{{X+v[1],Y-12},{X+v[1]-8,Y-24},{X+v[1]-20,Y-31},{X+v[1]-33,Y-33}},{8,7,5,1}); L.outline(); L.limb(v[2],{{X+v[1]-11,Y-26},{X+v[1]-12,Y-36}},{5,1}); L.outline() end
  -- mâchoire
  L.vol("%&*",{{X-4,Y+6},{X+18,Y+8+o*.6},{X+40,Y+9+o},{X+38,Y+15+o},{X+16,Y+18+o*.8},{X-2,Y+15}},3); L.fill("n",{{X+4,Y+6},{X+36,Y+7+o*.4},{X+36,Y+10+o},{X+12,Y+11+o*.7}},true); if o>3 then L.fill("p",{{X+10,Y+8+o*.5},{X+30,Y+9+o*.75},{X+28,Y+11+o*.9},{X+12,Y+10+o*.7}},true) end; L.outline()
  for _,u in ipairs{18,25,32} do L.pen("?",{{X+u,Y+10+o*(u/40)},{X+u,Y+7+o*(u/40)}},2) end
  -- crâne et museau
  L.vol("&*+",{{X-14,Y-12},{X-2,Y-18},{X+12,Y-14},{X+20,Y-7},{X+38,Y-9},{X+46,Y-4},{X+46,Y+4},{X+38,Y+8},{X+16,Y+8},{X+2,Y+12},{X-12,Y+8}},4,true,2)
  L.pen("k",{{X+16,Y+8},{X+30,Y+7},{X+44,Y+5}},1,true); L.disc("k",X+41,Y-3,3,true); L.pen("+",{{X+24,Y-5},{X+36,Y-7}},2,true); L.pen("%",{{X+20,Y-3},{X+34,Y-3}},1,true); L.outline()
  for _,u in ipairs{22,29,36,42} do L.pen("?",{{X+u,Y+8},{X+u,Y+11}},2) end
  L.map(X+3,Y-10,EYE); L.limb("89",{{X-2,Y-13},{X+8,Y-14},{X+17,Y-9}},{3,4,2},0)
  -- moustaches, barbiche
  L.limb("zzA",{{X+42,Y+1},{X+54,Y+8+s*3},{X+50,Y+22+c*3},{X+60,Y+30+s*4}},{3,2,2,1}); L.outline()
  for k=0,2 do L.limb("opq",{{X+4+k*6,Y+14+o*.6},{X+1+k*6+s,Y+24+o*.6},{X-3+k*6+s*2,Y+32+o*.6-k*3}},{6,5,1}); L.outline() end
end
------------------------------------------------------------------
local S={
 crapaud={108,92,48,82,{"patte arrière","bras arrière","corps","cape","ceinture","patte avant","tête","arme","bras avant"},6,4,100,90},
 mariee={100,92,50,80,{"cheveux","manche arrière","robe","ceinture","tête","manche avant"},6,4,120,95},
 lanterne_hantee={110,84,46,76,{"flamme","armature","papier","visage","langue"},6,4,110,90},
 ginseng={92,72,44,64,{"racine arrière","bras arrière","feuilles","racine avant","corps","bras avant"},6,4,95,85},
 dragon={250,196,112,182,{"queue","corps","patte","cou","tête"},8,5,120,110}}
local V={dragon_jade={"dragon",{["%"]="12302c",["&"]="1d5548",["*"]="2f8767",["+"]="74cf9c",n="6a3410",o="a8641c",p="dd9a2e",q="ffd76a"}},
 taureau_os={"taureau",{["%"]="2f3344",["&"]="565c74",["*"]="8d94aa",["+"]="ccd2de",n="1b2a5c",o="2a4796",p="3f74d0",q="86c0ff",["["]="8a8fa6",["]"]="b9bfd0",["^"]="eef1f8"}}}
local id=app.params.kind; local variante=V[id]; if variante then id=variante[1]; for k,v in pairs(variante[2]) do L.pal[k]=v; L.col[k]=L.C(v) end end; local c=S[id]; L.new(c[1],c[2],c[3],c[4],c[6]+c[7],c[5]); local A={}
if id=="dragon" then for i=0,7 do A[#A+1]={T*i/8,0,0,0} end; for _,v in ipairs{{.2,-.4,.3,3},{.3,-.6,.6,5},{.4,.6,1,2},{.4,1,1,6},{.3,.4,.4,2}} do A[#A+1]=v end
elseif id=="crapaud" then for _,v in ipairs{{0,0,0,.12},{1,0,7,0},{2,0,12,0},{3,0,8,0},{4,0,0,.16},{5,0,0,.04},{0,-.7,0,.1},{0,.3,5,0},{0,1,2,.06},{0,.5,0,.04}} do A[#A+1]=v end
else for i=0,5 do A[#A+1]={T*i/6,0,0,0} end; for _,v in ipairs{{.3,-.5,1,.06},{1,.5,2,0},{1.4,1,1,0},{.6,.4,0,0}} do A[#A+1]=v end end
for i,v in ipairs(A) do D[id](i,table.unpack(v)) end
L.tag("walk",1,c[6],c[8]); L.tag("attack",c[6]+1,c[6]+c[7],c[9]); L.save(app.params.out)
