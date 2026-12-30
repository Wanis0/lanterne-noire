local dir=app.params.dir; local L=dofile(dir.."/lib.lua"); local M=L.lines; local rd=L.rd
local blade=loadfile(dir.."/armes.lua")(L); local id=app.params.kind; local D={}
math.randomseed(7)
local function leaf(x,y,a,l,c) -- feuille pointue : corps, nervure claire
  local r=math.rad(a); local dx,dy=math.cos(r),math.sin(r); local nx,ny=-dy,dx
  local P=function(f,g) return {x+dx*l*f+nx*g,y+dy*l*f+ny*g} end
  L.fill(c:sub(1,1),{P(0,0),P(.3,-2),P(.65,-1.6),P(1,0),P(.65,1.6),P(.3,2)})
  L.pen(c:sub(2,2),{P(.1,-.6),P(.3,-1.4),P(.7,-1)},1,true)
end
local function tuft(x,y,s,c) for _,v in ipairs{{150,11},{25,12},{120,14},{60,14},{92,15}} do leaf(x,y,s>0 and v[1] or 180-v[1],v[2],c) end; L.outline() end
function D.bambou()
  L.new(104,178,52,168,1,{"feuilles arrière","tiges","feuilles avant","pied"})
  L.on("feuilles arrière",1)
  for _,v in ipairs{{-30,-128},{-14,-146},{12,-140},{30,-118},{-36,-92},{36,-84},{2,-112},{-8,-74}} do tuft(v[1],v[2],v[1],"0(") end
  L.on("tiges",1)
  for i,v in ipairs{{-20,-24,-122,"0()",6},{22,27,-112,"0()",6},{-4,-10,-152,"()-",7},{9,12,-136,"()-",7}} do
    local x0,x1,t,c,w=v[1],v[2],v[3],v[4],v[5]; local n=6
    for k=n-1,0,-1 do local a,b=k/n,(k+1)/n; local p,q={x0+(x1-x0)*a,t*a},{x0+(x1-x0)*b,t*b}
      L.fill(c:sub(2,2),{{p[1]-w/2,p[2]},{p[1]+w/2,p[2]},{q[1]+w/2-.5,q[2]+2},{q[1]-w/2+.5,q[2]+2}})
      L.pen(c:sub(1,1),{{p[1]-w/2+.6,p[2]},{q[1]-w/2+.6,q[2]+2}},2,true); L.pen(c:sub(3,3),{{p[1]+w/2-2,p[2]-3},{q[1]+w/2-2,q[2]+5}},1,true)
      if i>2 then L.pen("_",{{p[1]+w/2-2,p[2]-10},{p[1]+w/2-2,p[2]-6}},1,true) end
      L.outline(); L.pen(c:sub(3,3),{{q[1]-w/2,q[2]+2},{q[1]+w/2,q[2]+2}},1) ; L.outline()
    end end
  L.on("feuilles avant",1)
  for _,v in ipairs{{-20,-108,-1},{24,-98,1},{-14,-132,-1},{16,-124,1},{-8,-152,-1},{4,-152,1},{-26,-64,-1},{28,-58,1},{8,-88,1}} do tuft(v[1],v[2],v[3],(v[2]<-100 or v[1]>0) and ")-" or "()") end
  L.on("pied",1)
  for x=-30,30,5 do local h=5+(x*7%6); L.fill(x%2==0 and "(" or ")",{{x-2,2},{x+(x%3-1)*2,-h},{x+2,2}}) end; L.pen("-",{{8,-3},{9,0}},1,true); L.outline()
end
function D.lanterne()
  L.new(66,114,21,105,1,{"poteau","lanternes","socle"})
  L.on("poteau",1)
  L.pen("I",{{0,0},{0,-92}},5); L.pen("J",{{1,0},{1,-92}},4,true); L.pen("K",{{1,0},{1,-92}},1,true); L.pen("L",{{2,-30},{2,-88}},1,true); L.outline()
  L.pen("J",{{2,-66},{10,-76},{18,-84}},2); L.outline()
  L.pen("J",{{-9,-86},{12,-87},{26,-90},{34,-96},{35,-101}},4); L.pen("L",{{-8,-88},{12,-89},{26,-92},{33,-97}},1,true); L.outline(); L.disc("z",35,-102,4); L.disc("A",36,-103,1); L.outline()
  for _,y in ipairs{-30,-78,-4} do L.pen("y",{{-3,y},{3,y}},2); L.pen("A",{{1,y-1},{3,y-1}},1,true); L.outline() end
  L.vol("yzA",{{-3,-93},{3,-93},{4,-97},{0,-103},{-4,-97}},3); L.outline()
  L.on("lanternes",1)
  L.pen("y",{{29,-90},{29,-52}},1); L.outline()
  local function lamp(x,y,w,h) L.vol("opq",L.box(x,y,w,h),4); L.vol("q8",L.box(x+1,y,w*.62,h*.8),2); L.vol("9e",L.box(x+1,y,w*.3,h*.5),1)
    for _,u in ipairs{-.55,0,.55} do L.pen("o",{{x+u*w*.7,y-h},{x+u*w*1.25,y},{x+u*w*.7,y+h}},1,true) end; L.outline()
    for _,v in ipairs{-1,1} do L.pen("z",{{x-w*.5,y+v*h},{x+w*.5,y+v*h}},2); L.pen("A",{{x+1,y+v*h-1},{x+w*.5,y+v*h-1}},1,true); L.outline() end end
  lamp(29,-75,11,9); lamp(29,-52,8,7)
  for _,u in ipairs{-2,1} do L.pen(u<0 and "o" or "p",{{29+u,-43},{29+u,-31}},2) end; L.pen("q",{{31,-42},{31,-34}},1,true); L.outline(); L.pen("z",{{28,-42},{30,-42}},2); L.outline()
  L.on("socle",1); L.vol(":;,",{{-11,4},{-9,-3},{-4,-6},{5,-6},{10,-3},{12,4}},4); L.pen("k",{{3,-5},{5,0}},1,true); L.outline(); L.vol("()-",{{-13,5},{-11,-1},{-6,-3},{-4,1},{-5,5}},2); L.outline()
end
function D.rocher()
  L.new(60,42,30,35,1,{"pierre","mousse","herbe"})
  L.on("pierre",1)
  L.vol(":;,",{{-24,3},{-22,-11},{-13,-20},{-3,-27},{8,-25},{17,-15},{23,-8},{25,3}},7)
  L.fill(",",{{-2,-25},{8,-24},{16,-14},{8,-10},{-1,-15}},true); L.fill("/",{{2,-24},{8,-24},{13,-17},{6,-16}},true); L.fill(":",{{-13,-18},{-8,-9},{-11,3},{-24,3},{-22,-11}},true)
  L.pen("k",{{8,-10},{5,-4},{9,2}},1,true); L.pen("k",{{-1,-15},{-8,-9},{-10,-2}},1,true); L.pen("/",{{17,-14},{22,-7}},1,true); L.outline()
  L.on("mousse",1)
  L.fill(")",{{-21,-13},{-13,-22},{-3,-29},{8,-27},{12,-22},{9,-19},{6,-22},{3,-17},{0,-21},{-4,-15},{-7,-19},{-10,-12},{-13,-16},{-17,-9}}); L.fill("-",{{-10,-22},{-3,-27},{7,-26},{8,-24},{-1,-24}},true); L.pen("_",{{-3,-27},{4,-27}},1,true); L.pen("(",{{-19,-12},{-13,-17},{-8,-19}},1,true); L.outline()
  L.on("herbe",1)
  for _,v in ipairs{{-25,8,-2},{-21,11,1},{-17,6,2},{14,6,-1},{19,10,1},{23,8,3}} do L.fill(v[1]>0 and ")" or "(",{{v[1]-2,5},{v[1]+v[3],5-v[2]},{v[1]+2,5}}) end; L.outline()
end
local function arme(k,x,y) return function() L.new(56,56,28,28,1,{"arme"}); L.on("arme",1); blade(k,x,y,45); L.outline() end end
D.arme_jian=arme("jian",-10,10); D.arme_baton=arme("baton",-1,1); D.arme_guandao=arme("guandao",-9,9)
local function icone(w,s,ox,oy) return function() L.new(w,w,0,0,1,{"icône"}); L.on("icône",1); L.map(ox,oy,M(s)); L.outline() end end
D["or"]=icone(16,[==[
...yzzzz
..yzAAAAz
.yzAzzzzzz
yzAzkkkzzzA
yzAzk.kzyzA
yzAzkkkzyzz
yzzzzzyyyzz
.yzzzzzzzz
..yyzzzzz
...yyyyy
]==],2,3)
D.up_atk=icone(24,[==[
......p
.....pp
.....pq....p
....pqq...pp
....pq8q..pq
.p..pq88qpqq
.pp.pq888qqq
.pqpq8889888q
.pqqq8899988q
opqq88999988q
opq888999e98q
opq889999ee8q
opq88999eee8q
.opq8999eeeq
.oopq899ee8q
..oopq88e8q
....oopqq
]==],5,3)
D.up_vie=icone(24,[==[
...ppp.....ppp
.oppqqp...ppqqp
.opqmmqp.ppqqqqp
opqmWWqpppqqqqqqp
opqmWqqppppqqqqqp
opqqqqpppppqqqqpp
oppqqppppppppppp
nopppppppppppppp
.nopppppppppppp
..noppppppppppo
...noopppppppo
....nnoppppoo
......nopoo
.......noo
........n
]==],3,4)
D.up_vit=icone(24,[==[
............WW
..........HHWWW
...GGGGHHHHHWWWW
DGGGGHHHHHHWW
................
..............WWW
.........GGHHHWWWW
..DGGGGGHHHHHHHWWWW
DDGGGGHHHHHHWWW
....................
...........HWW
......GGHHHHWWW
..DGGGHHHHHWW
.DDGGGHHH
]==],2,5)
D[id](); L.save(app.params.out)
