-- Atelier : tout est tracé avec les outils d'Aseprite (crayon, contour, encre "verrou alpha", commande Contour).
local L = {}
local function C(h) return Color{r=tonumber(h:sub(1,2),16),g=tonumber(h:sub(3,4),16),b=tonumber(h:sub(5,6),16),a=255} end
L.C = C
L.pal = {
  k="1c1217",                                             -- trait
  a="4a2c18", b="85562a", c="bd8a42", d="e4b968", e="fbe3a0",  -- paille
  f="1b1624", g="332a42", h="584c70",                     -- cheveux
  i="8a4638", j="c97c5a", l="f3ba8e", m="ffdfbd",         -- peau
  n="561221", o="93202b", p="cf3a30", q="f4754a",         -- rouge
  r="151a2e", s="22304f", t="35497a", u="5877ad",         -- bleu
  v="6a5a5c", w="b3a393", x="ebe0c8",                     -- bandes
  y="8a5220", z="e2a53a", A="ffe691",                     -- or
  B="2b2331", E="4b3f52", F="75687a",                     -- cuir
  D="53637d", G="97adc2", H="dbe7f0", W="ffffff",         -- acier
  I="4c1a18", J="7c2a22", K="ad4530", L="d8714a",         -- laque
  M="33504e", N="55776f", O="82a893", P="b9d8b6",         -- chair morte
  Q="262a44", R="3b4468", S="5a6892", T="8593ba",         -- soie qing
  U="6e2a1c", V="a8441f", X="dc742c", Y="f8ab55",         -- renard
  Z="1c4cc0", ["1"]="2f8cf0", ["2"]="74d4ff", ["3"]="eaffff", -- feu bleu
  ["4"]="4e2e24", ["5"]="7d4f38", ["6"]="ad7a54", ["7"]="d9ac7c", -- argile
  ["8"]="ff9a38", ["9"]="ffe58a",                         -- braise
  ["!"]="25232f", ["@"]="3c3a48", ["#"]="5b5966", ["$"]="8b8996", -- fer
  ["%"]="45181b", ["&"]="742723", ["*"]="a63f2e", ["+"]="d2694a", -- cuir de taureau
  ["<"]="6a5646", ["="]="a08a68", [">"]="d2bd92", ["?"]="f6e9ca", -- corne
  ["["]="1c1518", ["]"]="33272a", ["^"]="54423f",         -- crinière
  ["0"]="16281f", ["("]="24493a", [")"]="3b6d46", ["-"]="6b9b52", ["_"]="abcb74",  -- bambou, mousse
  [":"]="2b2f40", [";"]="434a60", [","]="626b84", ["/"]="8d96ac",  -- pierre
  ["{"]="5a3022", ["|"]="8a5240", ["}"]="b97f5e", ["~"]="e0b084", -- mufle
}
L.col = {}
for k,v in pairs(L.pal) do L.col[k]=C(v) end

function L.new(w,h,ox,oy,n,names)
  local s=Sprite(w,h); app.activeSprite=s
  local keys={}; for k in pairs(L.pal) do keys[#keys+1]=k end; table.sort(keys)
  local p=Palette(#keys+1); p:setColor(0,Color{a=0}); for i,k in ipairs(keys) do p:setColor(i,L.col[k]) end; s:setPalette(p)
  for i=2,n do s:newEmptyFrame() end
  L.s,L.ox,L.oy,L.w,L.h=s,ox,oy,w,h
  L.ly={}
  for i,nm in ipairs(names) do local l=(i==1) and s.layers[1] or s:newLayer(); l.name=nm; L.ly[nm]=l end
  return s
end
-- chaque forme est tracée sur un calque de travail, cernée, puis déposée sur son calque
function L.flush()
  local c=L.fr and L.cur:cel(L.fr); if not c then return end
  local im=Image(L.w,L.h); local d=L.dst:cel(L.fr)
  if d then im:drawImage(d.image,d.position); L.s:deleteCel(d) end
  im:drawImage(c.image,c.position); L.s:deleteCel(c)
  local bd=im:shrinkBounds(); L.s:newCel(L.dst,L.fr,Image(im,bd),Point(bd.x,bd.y))
end
function L.on(name,f)
  if L.cur then L.flush() end
  L.cur=L.cur or L.s:newLayer(); L.cur.name="travail"
  L.dst=L.ly[name] or error(name); L.fr=L.s.frames[f]; app.activeLayer=L.cur; app.activeFrame=L.fr
end
function L.save(p) L.flush(); L.s:deleteLayer(L.cur); L.s:saveAs(p) end
local function rd(v) return math.floor(v+.5) end
L.rd=rd
local function pt(p) return Point(rd(p[1])+L.ox, rd(p[2])+L.oy) end
local function pts(t) local o={}; for i,p in ipairs(t) do o[i]=pt(p) end; if #o==1 then o[2]=o[1] end; return o end
-- crayon : ligne brisée, taille ts, lock = seulement sur les pixels déjà peints du calque
function L.pen(c,ts,size,lock)
  local tgt=(lock and not L.cur:cel(L.fr)) and L.dst or L.cur
  app.useTool{tool="pencil",color=L.col[c],brush=Brush{size=size or 1,type=BrushType.CIRCLE},points=pts(ts),layer=tgt,frame=L.fr,ink=lock and Ink.LOCK_ALPHA or Ink.SIMPLE,freehandAlgorithm=(size or 1)==1 and 1 or 0}
end
function L.fill(c,ts,lock)
  app.useTool{tool="contour",color=L.col[c],brush=Brush(1),points=pts(ts),layer=L.cur,frame=L.fr,ink=lock and Ink.LOCK_ALPHA or Ink.SIMPLE}
end
function L.disc(c,x,y,d,lock) L.pen(c,{{x,y}},d,lock) end
-- membre : brosses rondes de tailles différentes, puis ombre et lumière avec le verrou alpha
function L.limb(cs,ts,sz,sh)
  local n=#ts
  for i=1,n-1 do
    local a,b=ts[i],ts[i+1]; local d=math.max(1,math.ceil(math.max(math.abs(a[1]-b[1]),math.abs(a[2]-b[2]))))
    local sa,sb=sz[i],sz[i+1]
    if sa==sb then L.pen(cs:sub(2,2),{a,b},sa)
    else for k=0,d do local t=k/d; L.pen(cs:sub(2,2),{{a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t}},rd(sa+(sb-sa)*t)) end end
  end
  L.shade(cs,ts,sz,sh)
end
function L.shade(cs,ts,sz,sh)
  local n=#ts; sh=sh or 1
  local function off(dx,dy,k) local o={}; for i=1,n do o[i]={ts[i][1]+dx*sz[i]*k,ts[i][2]+dy*sz[i]*k} end; return o end
  local m=0; for _,v in ipairs(sz) do m=math.max(m,v) end
  if sh>0 and m>=3 then L.pen(cs:sub(1,1),off(-.42,.42,1),math.max(1,rd(m*.5)),true) end
  if #cs>2 and m>=4 then L.pen(cs:sub(3,3),off(.27,-.33,1),1,true) end
end
-- dessin pixel par pixel : chaque caractère est une couleur de la palette, skew décale les lignes
function L.map(x,y,rows,skew,flip)
  x,y=rd(x),rd(y); local cel=L.cur:cel(L.fr); local im
  if cel then im=Image(L.w,L.h); im:drawImage(cel.image,cel.position) else im=Image(L.w,L.h) end
  local wd=0; for _,r in ipairs(rows) do wd=math.max(wd,#r) end
  for j,r in ipairs(rows) do
    local dx=skew and rd(skew*(#rows-j)/#rows) or 0
    for i=1,#r do local ch=r:sub(i,i)
      if ch~="." and ch~=" " then
        local c=L.col[ch]; if not c then error("couleur ? "..ch.." ligne "..r) end
        local px=(flip and x+wd-i or x+i-1)+dx+L.ox; local py=y+j-1+L.oy
        if px>=0 and py>=0 and px<L.w and py<L.h then im:drawPixel(px,py,c) end
      end end end
  if cel then L.s:deleteCel(cel) end
  L.s:newCel(L.cur,L.fr,im,Point(0,0))
end
-- forme pleine : ombre d'abord, puis ton de base resserré vers la lumière (haut droite), puis reflet
function L.smooth(t)
  local n=#t; local o={}
  for i=1,n do local a,b,c,d=t[(i-2)%n+1],t[i],t[i%n+1],t[(i+1)%n+1]
    for k=0,5 do local u=k/6; local r={}
      for j=1,2 do r[j]=.5*(2*b[j]+(c[j]-a[j])*u+(2*a[j]-5*b[j]+4*c[j]-d[j])*u*u+(3*b[j]-a[j]-3*c[j]+d[j])*u*u*u) end
      o[#o+1]=r end end
  return o
end
function L.vol(cs,t,sh,round,hi)
  if round then t=L.smooth(t) end
  local x0,x1,y0,y1=1e9,-1e9,1e9,-1e9
  for _,p in ipairs(t) do x0=math.min(x0,p[1]);x1=math.max(x1,p[1]);y0=math.min(y0,p[2]);y1=math.max(y1,p[2]) end
  local function sc(d,cx,cy) local kx,ky=1-d/math.max(1,x1-x0),1-d*.8/math.max(1,y1-y0); local o={}
    for i,p in ipairs(t) do o[i]={cx+(p[1]-cx)*kx,cy+(p[2]-cy)*ky} end; return o end
  L.fill(cs:sub(1,1),t); L.fill(cs:sub(2,2),sc(sh or 3,x1,y0),true)
  if #cs>2 and hi~=0 then
    local e={}; for _,p in ipairs(t) do if (p[1]-x0)/(x1-x0+.01)-(p[2]-y0)/(y1-y0+.01)>.12 then e[#e+1]={p[1]-1,p[2]+1} end end
    if #e>1 then L.pen(cs:sub(3,3),e,hi or 1,true) end
  end
end
function L.box(x,y,rx,ry) local o={}; for i=0,11 do local a=i*math.pi/6; o[#o+1]={x+math.cos(a)*rx,y+math.sin(a)*ry} end; return o end
function L.lines(s) local o={}; for r in (s.."\n"):gmatch("(.-)\n") do o[#o+1]=r end; if o[1]=="" then table.remove(o,1) end; if o[#o]:match("^%s*$") then o[#o]=nil end; return o end
function L.outline(mat)
  if not L.cur:cel(L.fr) then return end
  app.activeLayer=L.cur; app.activeFrame=L.fr
  app.command.Outline{ui=false,color=L.col.k,place="outside",matrix=mat or "circle",bgColor=Color{a=0}}
  L.flush()
end
function L.tag(name,a,b,ms) local t=L.s:newTag(a,b); t.name=name; for i=a,b do L.s.frames[i].duration=ms/1000 end end
return L
