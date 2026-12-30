-- Les trois héros : Épéiste (épée), Moine taoïste (bâton), Guerrier (guandao)
local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local poses=dofile(dir.."/poses.lua")
local blade=loadfile(dir.."/armes.lua")(L)
local sin,cos,pi,max,min,abs=math.sin,math.cos,math.pi,math.max,math.min,math.abs
local M=L.lines; local kind=app.params.kind; local K=1.34
-- 1-5 : tissu principal, 6-0 : tissu sombre, du plus foncé au plus clair
local TON={
 jian  ={"3c3a5c","70729c","a6abce","d9def0","ffffff","14121e","24213a","39365a","565280","8480b0"},
 baton ={"4c2a12","8c5418","c88826","efbe48","ffe99c","1a110e","33221a","523828","78563c","a88058"},
 guandao={"2a0812","551020","861c28","b42c30","dc5444","0f0c14","211b28","393140","5c5062","8c7e90"}}
for i,h in ipairs(TON[kind]) do L.col[tostring(i%10)]=L.C(h) end
L.col.i=L.C"7c4040"; L.col.j=L.C"c47f66"; L.col.l=L.C"f0b896"; L.col.m=L.C"ffe2c8"
L.col.f=L.C"14101c"; L.col.g=L.C"2c2438"; L.col.h=L.C"564866"; L.col.F=L.C"8a7898"
local HEAD={jian=M[[
......gghhFg.....
....gghhhhFFgg...
...gfghhhhFhhgg..
..ggfgghhhhhghhg.
..gfggghhhgghhgg.
.ggfgggghgggghgg.
.gffgggfgggflghg.
.gffggfjggjllfgg.
.gffgffjlfllllfg.
.fffjfjkkklkkkgf.
.ffjlflWtklWtkf..
.ffjjfmltkmltkf..
..fgjjlllllmll...
..fg.jjlllilll...
..gf..jjlliil....
..f....jjlll.....
........jjj......
]],baton=M[[
......lllmm......
....jlllmmmmm....
...jlllmmmmmmm...
..ijlllmmmWWmml..
..ijllllmmmmmml..
.iijlllllmmmmmll.
.iijllllplllmmll.
.iijjlllllllllll.
.ijijlkkkkllkkkk.
.jliijllllllllll.
.jjijjWkklllWkkl.
..ijjjllllmlllm..
..iijjlllljmlll..
...iijjlliiilll..
....iijjllllll...
.....iijjjlll....
.......iijjj.....
]],guandao=M[[
......gghhFg.....
....gghghhFhgg...
...gfghghhghFhg..
..gfgghgghhghhg..
..gfgghgghgghhg..
.gffgggggggjjggg.
.gffgggfjlllllgg.
.gffggfjlllllllg.
.gffgfjkkkllkkkk.
.ffjffjlkkklkkll.
.ffjlfjWpkllWpkl.
.ffjjfjlllllmlll.
..ffjjjlllljmll..
..gffjjjkkkkkll..
...gffijjiiijl...
....fffijjjjj....
......ffkjkk.....
]]}
local BLINK={jian={".ffjlfllllllllf..",".ffjjfmkkkmkkkf.."},baton={".jjijjllllllllll.","..ijjjkkkmlkkkm.."},guandao={".ffjlfjlllllllll.",".ffjjfjkkkllkkkl."}}
local FIST=M[[
.lmmm.
jllmmm
jllllm
ijjlll
.ijjl.
]]
local BOOT=M[[
..ghhF...
..gghh...
..gghhF..
.gggghhhF.
fgggggghhF
vwwxxxxxxx
]]
local TOE=M[[
..ggh..
.ggghh.
vgggghh
wwgggghF
.wwgggh
..wwfg.
]]
local SAND=M[[
..jllm...
..jlll...
..4jllm..
.224jllmm.
2222244llm
kkkkkkkkkk
]]
local function lerp(a,b,t) return {a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t} end
local function at(poly,t) local n=#poly-1; local i=min(n-1,math.floor(t*n)); return lerp(poly[i+1],poly[i+2],t*n-i) end
-- pan de tissu : haut et bas en lignes brisées, plis alternés, ourlet
local function pan(cs,top,bas,plis,ourlet)
  local all={}; for _,p in ipairs(top) do all[#all+1]=p end; for i=#bas,1,-1 do all[#all+1]=bas[i] end
  L.fill(cs:sub(3,3),all)
  for i=0,plis do local t=(i+.5)/(plis+1); local a,b=at(top,t),at(bas,t); local m=lerp(a,b,.55); m[1]=m[1]-1
    L.pen(cs:sub(i%2==0 and 2 or 1,i%2==0 and 2 or 1),{lerp(a,b,.12),m,b},i%2==0 and 2 or 1,true)
    local t2=min(1,t+.55/(plis+1)); a,b=at(top,t2),at(bas,t2); m=lerp(a,b,.5); m[1]=m[1]-1
    L.pen(cs:sub(t2>.45 and 5 or 4,t2>.45 and 5 or 4),{lerp(a,b,.05),m,lerp(a,b,.92)},t2>.45 and 2 or 1,true) end
  L.pen(cs:sub(1,1),{top[1],bas[1]},2,true)
  if ourlet then local o={}; for i,p in ipairs(bas) do o[i]={p[1],p[2]-1} end; L.pen(ourlet,o,1,true) end
  L.outline()
end
local function bras(cs,ts,sz) L.limb(cs:sub(2,4),ts,sz)
  local o={}; for i,p in ipairs(ts) do o[i]={p[1]-sz[i]*.4,p[2]+sz[i]*.42} end; L.pen(cs:sub(1,1),o,1,true)
  o={}; for i,p in ipairs(ts) do o[i]={p[1]+sz[i]*.22,p[2]-sz[i]*.36} end; L.pen(cs:sub(5,5),o,1,true) end
local C1,C2="12345","67890"

local function draw(f,q)
  local b,lean,wave,blow=(q.b or 0)*1.2,(q.lean or 0)*K,q.wave or 0,q.blow or .3
  local cr=(q.crouch or 0)*K; local ff,bf=q.ff or {5,0},q.bf or {-4,0}
  local y=L.rd(-32-b+cr); local wx=lean*.35; local nx,ny=lean,y-16; local s=sin(wave)*1.8
  local X,Y=L.rd(nx+1.5+lean*.15),L.rd(ny-16)
  local hx,hy=nx+q.hand[1]*K,ny+q.hand[2]*K+1
  local mo,gu=kind=="baton",kind=="guandao"
  -- cheveux
  L.on("cheveux",f)
  if not mo then
    local len=gu and 24 or 40; local t={}
    for i=0,6 do local u=i/6; t[#t+1]={X-5-u*(5+len*.72*blow),Y-3+sin(u*pi)*-3+u*(len-len*.62*blow)+sin(wave-u*3.6)*4*u} end
    L.limb("fgh",t,gu and {4,6,7,6,4,3,1} or {4,7,8,8,6,4,1})
    for k=-1,1 do local o={}; for i=2,6 do o[#o+1]={t[i][1]+k,t[i][2]+k*1.6} end; L.pen(k<0 and "F" or k==0 and "h" or "f",o,1,true) end; L.outline()
    if not gu then L.limb("fgh",{{X-4,Y+9},{X-8-blow*6,Y+18},{X-9-blow*14+s,Y+27-blow*7}},{4,4,1}); L.outline() end
  end
  if gu then L.on("cape",f) -- longue écharpe rouge
    local a={nx-5,ny+2}; local e1={nx-14-22*blow+s,ny+22-12*blow+s}; local e2={nx-10-18*blow+s,ny+32-12*blow-s}
    pan(C1,{a,{nx-3,ny+6}},{e1,lerp(e1,e2,.5),e2},3) end
  if q.behind then L.on("arme arrière",f); blade(kind,hx,hy,q.ang,1.22); L.outline() end
  -- robe, pan arrière flottant
  L.on("robe arrière",f)
  local bx=-9-13*blow+s; 
  pan(mo and C2 or C1,{{wx-6,y-1},{wx+4,y+1}},{{bx-4,y+21-9*blow},{bx+3,y+24-7*blow+s*.5},{(bx+4)*.4,y+22},{5,y+20}},4,mo and "8" or gu and "z" or "6")
  -- bras arrière
  L.on("bras arrière",f)
  local oh=q.offhand and {q.offhand[1]*K+nx*.2,ny+16+q.offhand[2]*K*.62} or q.two and {hx-cos(math.rad(q.ang))*13,hy+sin(math.rad(q.ang))*13} or {nx-11,ny+18+b*.3}
  local sh={nx-6,ny+4}; local m={(sh[1]+oh[1])/2-2.5,(sh[2]+oh[2])/2+1.5}
  L.limb("jll",{lerp(m,oh,.5),oh},{4,4}); L.outline()
  if q.offhand then local dx,dy=oh[1]-m[1],oh[2]-m[2]; local n=math.sqrt(dx*dx+dy*dy)+.01; dx,dy=dx/n,dy/n
    L.disc("l",oh[1],oh[2],4); L.pen("m",{oh,{oh[1]+dx*7,oh[2]+dy*7}},2); L.pen("j",{{oh[1]+1,oh[2]+2},{oh[1]+dx*4+1,oh[2]+dy*4+2}},1,true); L.outline()
  elseif not q.two then L.map(oh[1]-3,oh[2]-2,FIST); L.outline() end
  if gu then bras(C2,{lerp(m,oh,.2),lerp(m,oh,.8)},{6,5}); L.pen("y",{lerp(m,oh,.75)},4,true); L.outline(); bras("12234",{sh,m},{8,7}); L.outline()
  elseif mo then bras(C2,{lerp(m,oh,.35),lerp(m,oh,.8)},{5,5}); L.outline(); bras("67789",{sh,m},{9,8}); L.outline()
  else local e=lerp(m,oh,.72); L.fill("2",{{sh[1]-3,sh[2]-3},{sh[1]+3,sh[2]-3},{e[1]+2,e[2]-3},{e[1]+1,e[2]+4},{e[1]-5-blow*3,e[2]+10-blow*2},{m[1]-3,m[2]+5}})
    L.pen("1",{{sh[1]-1,sh[2]+3},{m[1],m[2]+2},{e[1]-3,e[2]+7}},2,true); L.pen("3",{{sh[1]+1,sh[2]-1},m,e},2,true); L.pen("6",{{e[1]+1,e[2]-3},{e[1]+1,e[2]+4},{e[1]-5-blow*3,e[2]+9-blow*2}},1,true); L.outline() end
  -- jambes
  for k,v in ipairs{{bf,"jambe arrière",-3},{ff,"jambe avant",3}} do
    local fx,li,hip=v[1][1]*K,v[1][2]*K,v[3]; L.on(v[2],f); local bk=k==1
    local kx,ky=(wx+hip+fx)/2+2+li*.35,(y-5-li)/2+1; local lift=li>3
    if mo then L.limb(bk and "vvw" or "vwx",{{kx*.6+fx*.4,ky*.6+(-6-li)*.4},{fx-(lift and 1 or 0),-6-li}},{6,5}); for i=0,2 do L.pen(bk and "i" or "v",{{fx-4+i*.4,-7-li-i*3},{fx+3+i*.4,-9-li-i*3}},1,true) end; L.outline()
    else L.limb(bk and "677" or "678",{{kx,ky},{fx-(lift and 1 or 0),-5-li}},{7,5}); if gu then L.pen("y",{{(kx+fx)/2+2,(ky-5-li)/2-4},{(kx+fx)/2+2,(ky-5-li)/2+3}},1,true); L.pen("0",{{(kx+fx)/2+1,(ky-5-li)/2-3},{(kx+fx)/2+1,(ky-5-li)/2+2}},1,true) end; L.outline() end
    bras(bk and "66778" or "67789",{{wx+hip,y+1},{kx,ky}},{10,8}); L.pen(bk and "6" or "7",{{wx+hip+2,y+6},{kx+1,ky-1}},1,true); L.outline()
    L.map(fx-4,-5-li-(lift and 1 or 0),lift and TOE or mo and SAND or BOOT); L.outline()
  end
  -- robe, pans avant
  L.on("robe",f)
  local fl=min(1,abs(ff[1]-bf[1])/22); local hem=y+22-fl*4
  pan(mo and C2 or C1,{{wx-7,y-1},{wx-1,y}},{{-13-fl*7-blow*4+s*.6,hem-1-blow*2},{-8-fl*5-blow*2+s*.5,hem+2},{-2-fl*2+s*.3,hem-3}},4,mo and "9" or gu and "z" or "6")
  pan(mo and C2 or C1,{{wx+1,y},{wx+7,y-1}},{{4+fl*3+s*.2,hem-3},{9+fl*6+s*.3,hem+1},{12+fl*8+s*.4,hem-3}},3,mo and "9" or gu and "z" or "6")
  if gu then pan(C2,{{wx-3,y},{wx+4,y}},{{-4+s*.4,y+15},{0+s*.4,y+19},{4+s*.4,y+15}},2,"z") end
  if mo then pan(C1,{{wx-7,y-2},{wx+4,y}},{{-14-fl*4-blow*6+s,y+14-blow*3},{-7-blow*3+s*.6,y+17},{1+s*.4,y+11}},4,"5") end
  -- torse
  L.on("torse",f)
  local tc=(mo or gu) and C2 or C1
  L.vol(tc:sub(2,4),{{nx-8,ny+2},{nx-3,ny-1},{nx+4,ny-1},{nx+8,ny+2},{nx+8,ny+8},{wx+6,y},{wx-6,y},{nx-8,ny+8}},4,false,2)
  if gu then
    for r=0,2 do local v=ny+5+r*4; L.pen("6",{{nx-8,v},{nx+1,v+1},{nx+9,v}},1,true); for u=-5,7,4 do L.pen("6",{{nx*(1-r*.15)+u+r%2*2,v-3},{nx*(1-r*.15)+u+r%2*2,v}},1,true); L.pen("0",{{nx*(1-r*.15)+u+1+r%2*2,v-2}},1,true) end end
    L.pen("z",{{nx-7,ny+1},{nx+1,ny+5},{nx+8,ny+1}},1,true); L.pen("4",{{nx-3,ny},{nx+1,ny+3},{nx+5,ny}},2,true)
  elseif mo then
    L.fill("3",{{nx-9,ny},{nx-2,ny-1},{nx+9,ny+12},{wx+7,y+1},{wx-7,y+1},{nx-9,ny+8}},true)
    for i=0,4 do local a={nx-8+i*1.4,ny+1+i}; L.pen(i%2==0 and "2" or "5",{a,{nx-1+i*.4,ny+7+i*1.6},{wx+6-i*2,y-1}},i%2==0 and 2 or 1,true) end; L.pen("1",{{nx-1,ny},{nx+8,ny+11}},1,true)
  else
    L.pen("5",{{nx+4,ny+3},{nx+5,ny+9},{wx+4,y-2}},3,true); L.pen("2",{{nx-4,ny+7},{wx-2,y-2}},2,true); L.pen("1",{{nx-7,ny+7},{wx-5,y-1}},2,true); L.pen("3",{{nx+1,ny+9},{wx+2,y-1}},1,true)
    L.pen("7",{{nx+5,ny},{nx+1,ny+5},{wx-4,y-3}},2,true); L.pen("7",{{nx-3,ny},{nx+1,ny+5}},2,true); L.pen("0",{{nx+4,ny+2},{nx+1,ny+6}},1,true)
  end
  L.outline()
  -- cou, ceinture
  L.pen("j",{{nx+1,ny-3},{nx+1,ny}},4); L.pen("i",{{nx,ny-2},{nx+2,ny}},2,true); L.outline()
  L.pen(mo and "2" or "7",{{wx-6,y-1},{wx+6,y-1}},4); L.pen(mo and "4" or "9",{{wx-1,y-2},{wx+6,y-2}},1,true); L.pen(mo and "1" or "6",{{wx-6,y+1},{wx+6,y+1}},1,true); L.outline()
  if gu then L.map(wx-2,y-4,{".zAz.","zyoyA","zoqoz","zyozz",".yzy."}); L.outline() elseif not mo then L.disc("t",wx+3,y,3); L.disc("u",wx+4,y-1,1); L.outline(); L.pen("t",{{wx+3,y+2},{wx+3+s*.4,y+8},{wx+2+s*.7,y+13}},1); L.pen("u",{{wx+3+s*.7,y+12},{wx+3+s*.8,y+16}},2); L.outline() end
  if mo then -- chapelet
    for i=0,9 do local a=pi*(.06+i/9*.92); local px,py=nx+1+cos(a)*8,ny-1+sin(a)*11; L.disc("I",px,py,4); L.pen("K",{{px,py-1}},1); L.pen("L",{{px+1,py-1}},1); L.outline() end end
  -- tête
  L.on("tête",f); local h={}; for i,r in ipairs(HEAD[kind]) do h[i]=r end
  if q.blink then h[11]=BLINK[kind][1]; h[12]=BLINK[kind][2] end
  if q.shout then h[14]=h[14]:gsub("lllilll","llkpkll"):gsub("lliiilll","llkppkll"):gsub("kkkkkll","kpWpkll") end
  if not mo then L.disc("g",X-3,Y-1,gu and 7 or 6); L.disc("h",X-2,Y-2,3,true); L.pen("F",{{X-2,Y-3},{X-1,Y-3}},1,true); L.outline() end
  L.map(X-8,Y,h); L.outline()
  if gu then L.map(X-6,Y-1,{".zAz.","yzpzA",".yzz."}); L.outline() elseif not mo then L.pen("5",{{X-5,Y+1},{X-1,Y+1}},2); L.pen("2",{{X-5,Y+2},{X-3,Y+2}},1,true); L.outline() end
  if not mo then L.pen("f",{{X-3,Y+9},{X-4-blow*2,Y+15},{X-4-blow*5+s*.5,Y+21}},2); L.pen("h",{{X-3,Y+10},{X-3-blow*2,Y+15}},1); end
  if not q.behind then L.on("arme",f); blade(kind,hx,hy,q.ang,1.22); L.outline() end
  -- bras avant
  L.on("bras avant",f); sh={nx+(mo and 8 or gu and 7 or 6),ny+4}; m={(sh[1]+hx)/2-1,(sh[2]+hy)/2+3}
  L.limb("jlm",{lerp(m,{hx,hy},.4),{hx,hy}},{5,4}); L.outline(); L.map(hx-3,hy-2,FIST); L.outline()
  if q.two then L.map(hx-cos(math.rad(q.ang))*13-3,hy+sin(math.rad(q.ang))*13-2,FIST); L.outline() end
  local e=lerp(m,{hx,hy},.68)
  if gu then
    bras(C2,{lerp(m,{hx,hy},.15),lerp(m,{hx,hy},.75)},{7,6}); L.disc("z",e[1],e[2],2,true); L.pen("y",{lerp(m,{hx,hy},.3)},2,true); L.outline()
    bras(C1,{sh,m},{8,8}); L.outline()
    local px,py=sh[1]+2,sh[2]-1; L.vol("790",{{px-5,py+2},{px-4,py-3},{px+1,py-4},{px+5,py-2},{px+6,py+3},{px+1,py+4}},2,true,1); L.pen("z",{{px-5,py+2},{px+1,py+4},{px+6,py+3}},1,true); L.pen("6",{{px-4,py},{px+1,py+1},{px+6,py}},1,true); L.disc("A",px+2,py-2,1,true); L.outline()
  elseif mo then
    bras(C2,{lerp(m,{hx,hy},.35),lerp(m,{hx,hy},.8)},{6,5}); L.pen("K",{lerp(m,{hx,hy},.8)},3,true); L.outline(); bras("jjllm",{sh,m},{7,6}); L.outline(); bras("78890",{sh,lerp(sh,m,.3)},{7,7}); L.pen("z",{{sh[1]-3,sh[2]+3},{sh[1]+4,sh[2]+4}},1,true); L.outline()
  else -- grande manche
    local dr=7-blow*2; local all={{sh[1]-3,sh[2]-3},{sh[1]+2,sh[2]-4},{sh[1]+4,sh[2]-2},{e[1]+2,e[2]-4},{e[1]+3,e[2]+3},{e[1]-1-blow*4,e[2]+dr+2},{m[1]-3-blow*2,m[2]+6},{sh[1]-3,sh[2]+5}}
    L.fill("4",all); L.pen("2",{{sh[1]-3,sh[2]+4},{m[1]-3,m[2]+5},{e[1]-2-blow*3,e[2]+dr}},3,true); L.pen("1",{{sh[1]-4,sh[2]+4},{m[1]-4,m[2]+6}},1,true)
    L.pen("3",{{sh[1],sh[2]+2},{m[1],m[2]+2},{e[1],e[2]+5}},2,true); L.pen("5",{{sh[1]+1,sh[2]-2},{m[1]+2,m[2]-2},{e[1]+1,e[2]-2}},2,true); L.pen("2",{{m[1]+1,m[2]+1},{e[1]+1,e[2]+3}},1,true)
    L.pen("7",{{e[1]+2,e[2]-4},{e[1]+3,e[2]+3},{e[1]-1-blow*4,e[2]+dr+2}},2,true); L.outline()
  end
end
L.new(208,150,92,132,28,{"cheveux","cape","arme arrière","robe arrière","bras arrière","jambe arrière","jambe avant","robe","torse","tête","arme","bras avant"})
local n=0; local only=app.params.only and tonumber(app.params.only)
for _,a in ipairs{{"idle",125},{"run",80},{"attack",70},{"cast",95}} do
  local s0=n+1; for _,q in ipairs(poses[kind][a[1]]) do n=n+1; if not only or (n-1)%only==0 then draw(n,q) end end
  L.tag(a[1],s0,n,a[2])
end
L.save(app.params.out)
