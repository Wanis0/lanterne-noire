local dir=app.params.dir; package.path=dir.."/?.lua;"..package.path
local L=dofile(dir.."/lib.lua"); local poses=dofile(dir.."/poses.lua")
local sin,cos,pi,max,min,abs=math.sin,math.cos,math.pi,math.max,math.min,math.abs
local M=L.lines
local HAT=M[[
..............pp
.............oppq
.............nopp
..............bcd
............abcdded
..........abbccdddeed
........abbbcccbdddcded
......aabbabccccbdddcdddd
....aabbbabbccccbddddcdddde
..aabbbbabbbccccbdddddcddddde
.abbbbbabbbbccccbddddddcdddddd
bcccccccccccddddddddddeeeeeeeed
.aaaaaaaaaaaaaaaaaaaaaaaaaaaaa
]]
local HEAD=M[[
.fgfgfijjjjjjjji
ffgfgfjkkkjjkkkj
ffgffflWkklWkkll
fjlfffmWkkmWkkmm
fijfgfmllllllmm
.ffffgjllmlllll
..fff.jllliilj
...f...jlllj
]]
local BLINK={"ffgfgfjjjjjjjjjj","ffgffflkkklkkkll","fjlfffmllllllmmm"}
local SHOUT={[5]="fijfgfmllkkklmm",[6]=".ffffgjllknkkll",[7]="..fff.jllooolj"}
local COWL=M[[
...oppppqqqqq
.noppppppppqqqq
nopponnppppppqqq
noppppponnnppppq
nnopppppppponnpp
.nnopppppppppppo
..nnooppppppppo
....nnooppppo
......nnnoo
]]
local CHEST=M[[
..sttttttttuu
.rsttttttttttu
.rssttttttttuu
.rsssttttttutt
.rsssstttutttt
..rsssttutttt
..rrssstttts
]]
local BELT=M[[
.nnooooppppqq
.nnooyzzAppqq
.nnnoyyzzoopp
]]
local BOOT=M[[
.fggggh
.fggggh
.fgggggh
.ffgggggggh
fffffgggggggh
vwwwwxxxxxxx
]]
local BOOTB=M[[
.fffggg
.fffggg
.ffffggg
.fffffffggg
ffffffffffggg
vvvvwwwwwwww
]]
local TOE=M[[
..ffggg
vfffgggg
wwffgggg
.wwffgggh
..wwffggh
....wwfg
]]
local FIST=M[[
.lmm.
jlmmm
jlllm
ijjll
.iij.
]]

local blade=loadfile(dir.."/armes.lua")(L)
local function draw(kind,f,q)
  local b,lean,ff,bf,wave,blow,crouch=q.b or 0,q.lean or 0,q.ff or {5,0},q.bf or {-4,0},q.wave or 0,q.blow or .3,q.crouch or 0
  if q.two then q.two={q.two[1],q.two[2]-3} end; if q.offhand then q.offhand={q.offhand[1],q.offhand[2]-3} end
  local y=L.rd(-17-b+crouch); local wx=lean*.4; local nx,ny=lean,y-10
  local X,Y=L.rd(nx+1.5+lean*.2),L.rd(ny-7); local hx,hy=nx+q.hand[1],ny+q.hand[2]; local s=sin(wave)*1.6
  -- queue de cheval
  L.on("queue",f)
  local t={}; for i=0,5 do local u=i/5; t[#t+1]={X-7-u*(3+20*blow),Y-1+u*(23-16*blow)+sin(wave-u*3.4)*3*u} end
  L.limb("fgh",t,{4,6,7,6,4,1}); L.pen("h",{{t[2][1],t[2][2]-1},{t[3][1],t[3][2]-1}},1,true); L.outline()
  -- pans d'écharpe
  L.on("écharpe",f)
  for k=1,0,-1 do local len=k==1 and 15 or 21; local c={}
    for i=0,4 do local u=i/4; c[#c+1]={nx-4-len*u*(.5+.55*blow),ny+2+u*(12-9*blow)+k*5*u+sin(wave+k-u*4)*2.6*u} end
    local up,lo={}, {}; for i,p in ipairs(c) do up[#up+1]={p[1],p[2]-2.4}; table.insert(lo,1,{p[1]+(i==5 and -2 or 0),p[2]+2.6}) end
    local all={}; for _,p in ipairs(up) do all[#all+1]=p end; all[#all+1]={c[5][1]+2,c[5][2]}; for _,p in ipairs(lo) do all[#all+1]=p end
    L.fill(k==1 and "o" or "p",all); local d={}; for i,p in ipairs(c) do d[i]={p[1],p[2]+2} end; L.pen(k==1 and "n" or "o",d,2,true)
    if k==0 then local d2={}; for i=2,4 do d2[#d2+1]={c[i][1],c[i][2]-2} end; L.pen("q",d2,1,true) end
    L.outline()
  end
  if q.behind then L.on("arme arrière",f); blade(kind,hx,hy,q.ang); L.outline() end
  -- manteau, pan arrière
  L.on("manteau arrière",f)
  L.fill("s",{{wx-5,y-2},{wx+3,y},{1,-5},{-4-blow*4+s*.5,-3-blow*2},{-9-blow*9+s,-4-blow*5},{-8-blow*3,y+5}})
  L.pen("r",{{wx-2,y+1},{-4-blow*2,y+5},{-7-blow*6+s,-5-blow*4}},2,true); L.pen("y",{{0,-5},{-4-blow*4+s*.5,-3-blow*2},{-9-blow*9+s,-4-blow*5}},1,true); L.outline()
  -- bras arrière
  L.on("bras arrière",f)
  local oh=q.offhand or q.two or {nx-9,ny+11+b*.3}; local m={(nx-5+oh[1])/2-1.5,(ny+3+oh[2])/2+1}
  L.limb("vvw",{m,oh},{5,4}); L.outline(); L.limb("rst",{{nx-4,ny+3},m},{7,7}); L.outline()
  if q.offhand then local dx,dy=oh[1]-m[1],oh[2]-m[2]; local n=math.sqrt(dx*dx+dy*dy)+.01; dx,dy=dx/n,dy/n
    L.disc("j",oh[1],oh[2],4); L.pen("l",{{oh[1],oh[2]},{oh[1]+dx*6,oh[2]+dy*6}},2); L.pen("j",{{oh[1]+1,oh[2]+1},{oh[1]+dx*5+1,oh[2]+dy*5+1}},1,true)
  elseif not q.two then L.map(oh[1]-2,oh[2]-2,FIST) end
  L.outline()
  -- jambes
  for k,v in ipairs{{bf,"jambe arrière",-2.5,"fBE",BOOTB,"vvw"},{ff,"jambe avant",2.5,"BEF",BOOT,"vwx"}} do
    local fx,li,hip=v[1][1],v[1][2],v[3]; L.on(v[2],f)
    local kx,ky=(wx+hip+fx)/2+1.5,(y-5-li)/2-1; local lift=li>2.5
    L.limb(v[6],{{kx*.35+fx*.65,ky*.35+(-5-li)*.65},{fx+(lift and -1 or 0),-5-li}},{5,5}); L.outline()
    L.limb(v[4],{{wx+hip,y+1},{kx,ky},{kx*.6+fx*.4,ky*.6+(-6-li)*.4}},{8,9,7})
    L.pen(v[4]:sub(1,1),{{wx+hip-1,y+3},{kx+1,ky+1}},1,true); L.outline()
    if lift then L.map(fx-4,-6-li,TOE) else L.map(fx-4,-5-li,v[5]) end
    L.outline()
  end
  -- manteau, pans avant
  L.on("manteau",f)
  local fl=min(1,abs(ff[1]-bf[1])/22)
  local hem={{8+fl*3+s*.3,y+7},{3+fl*2,y+6},{1,y+3},{-3-fl*2,y+7},{-8-fl*4-blow*2+s*.4,y+8-blow}}
  L.fill("t",{{wx-6,y-1},{wx+6.4,y-1},hem[1],hem[2],hem[3],hem[4],hem[5]})
  L.fill("s",{{wx-6,y-1},{wx-3,y-1},{-4-fl*2,y+7},hem[5]},true); L.pen("s",{{wx+3,y},{3+fl*2,y+6}},1,true)
  L.pen("u",{{wx+6,y},{hem[1][1]-1,y+5}},1,true)
  L.pen("z",{hem[1],hem[2],hem[3]},1,true); L.pen("y",{hem[3],hem[4],hem[5]},1,true); L.pen("r",{{wx+1,y},{1,y+3}},1,true); L.outline()
  -- torse
  L.on("torse",f)
  L.map(wx-7,ny,CHEST,lean*.6); L.outline(); L.map(wx-6,y-3,BELT); L.outline()
  L.pen("p",{{wx-4,y+1},{wx-5+s*.3,y+4},{wx-5+s*.5,y+8}},3); L.pen("n",{{wx-5,y+1},{wx-6+s*.5,y+8}},1,true); L.outline()
  -- tête
  L.on("tête",f)
  local h={}; for i,r in ipairs(HEAD) do h[i]=r end
  if q.blink then for i=1,3 do h[i+1]=BLINK[i] end end
  if q.shout then for i,r in pairs(SHOUT) do h[i]=r end end
  L.map(X-8,Y-3,h); L.outline()
  L.pen("f",{{X-4,Y+2},{X-4-blow,Y+6},{X-5-blow*3+s*.4,Y+10}},2); L.pen("k",{{X-5,Y+5},{X-6-blow*3+s*.4,Y+10}},1)
  -- chapeau (suit la tête avec un léger retard)
  L.on("chapeau",f)
  local tilt=lean>4 and 1 or lean<-3 and -1 or 0
  L.map(X-15+tilt,Y-15+(s>1.2 and -1 or 0),HAT); L.outline()
  -- col d'écharpe
  L.on("col",f); L.map(nx-7,ny-3,COWL); L.outline()
  if not q.behind then L.on("arme",f); blade(kind,hx,hy,q.ang); L.outline() end
  -- bras avant
  L.on("bras avant",f)
  m={(nx+5+hx)/2-.5,(ny+3+hy)/2+2}
  L.limb("vwx",{m,{hx-.4,hy}},{5,5}); L.pen("v",{{(m[1]+hx)/2-1,(m[2]+hy)/2-3},{(m[1]+hx)/2+1,(m[2]+hy)/2+3}},1,true); L.outline()
  L.map(hx-2,hy-2,FIST); L.outline()
  if q.two then L.map(q.two[1]-2,q.two[2]-2,FIST); L.outline() end
  L.limb("stu",{{nx+5,ny+3},m},{7,8}); L.pen("z",{{m[1]+(hx-m[1])*.25-(hy-m[2])*.35,m[2]+(hy-m[2])*.25+(hx-m[1])*.35},{m[1]+(hx-m[1])*.25+(hy-m[2])*.35,m[2]+(hy-m[2])*.25-(hx-m[1])*.35}},1,true); L.outline()
end

-- tenue sombre commune, une couleur vive par arme
local commun={k="0d0a10",a="0e0b12",b="221c26",c="332a34",d="463a44",e="8a5c34",v="3a2c2c",w="6a5450",x="a08a7c",r="100e18",s="1d1a2a",t="2e2a40",u="4a4560",i="7a3c34"}
local tenues={jian={},
 baton={r="140f10",s="271d1c",t="3e2e2a",u="614a40",n="0f3640",o="17606a",p="2a9a98",q="7cdcc8"},
 guandao={r="0e1412",s="1a2622",t="2a3c34",u="465e50",n="5c3408",o="a0680f",p="e2a11f",q="ffdc6c"}}
for k,v in pairs(commun) do L.pal[k]=v; L.col[k]=L.C(v) end
local kind=app.params.kind; for k,v in pairs(tenues[kind] or {}) do L.pal[k]=v; L.col[k]=L.C(v) end local set=poses[kind]
L.new(144,112,68,99,28,{"queue","écharpe","arme arrière","manteau arrière","bras arrière","jambe arrière","jambe avant","manteau","torse","tête","chapeau","col","arme","bras avant"})
local n=0; local only=app.params.only and tonumber(app.params.only)
for _,a in ipairs{{"idle",125},{"run",80},{"attack",70},{"cast",95}} do
  local s0=n+1; for i,q in ipairs(set[a[1]]) do n=n+1; if not only or (n-1)%only==0 then draw(kind,n,q) end end
  L.tag(a[1],s0,n,a[2])
end
L.save(app.params.out)
