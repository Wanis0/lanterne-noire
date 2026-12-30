-- Modelage : un corps est fait de volumes (capsules effilées) fondus entre eux, éclairés d'en haut à droite,
-- couverts de poils, d'écailles ou de peau qui suivent le membre, puis ramenés à quelques tons par matière.
return function(L)
local V={}; local floor,sqrt,max,min,abs,sin,cos,atan,pi=math.floor,math.sqrt,math.max,math.min,math.abs,math.sin,math.cos,math.atan,math.pi
local LX,LY,LZ=.46,-.68,.57
local function hash(a,b,s) local v=sin(a*127.1+b*311.7+(s or 0)*74.7)*43758.5453; return v-floor(v) end
V.hash=hash
local function noise(x,y,s) local i,j=floor(x),floor(y); local u,v=x-i,y-j; u=u*u*(3-2*u); v=v*v*(3-2*v)
  local a,b,c,d=hash(i,j,s),hash(i+1,j,s),hash(i,j+1,s),hash(i+1,j+1,s); return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v end
V.noise=noise
function V.ramp(s) local o={}; for h in s:gmatch("%x%x%x%x%x%x") do o[#o+1]=h end; return o end
-- capsule : {x1,y1,r1,x2,y2,r2, z=hauteur vers nous, a=angle du poil par rapport au membre}
local function prep(s) s.dx,s.dy=s[4]-s[1],s[5]-s[2]; s.n=s.dx*s.dx+s.dy*s.dy; s.len=sqrt(s.n)
  local a=atan(s.dy,s.dx); if s.len<.01 then a=0 end; s.ax,s.ay=cos(a),sin(a); local f=(s.a or 0); s.fx,s.fy=cos(a+f),sin(a+f); s.z=s.z or 0; return s end
local function sdf(s,x,y) local px,py=x-s[1],y-s[2]; local t=s.n>0 and (px*s.dx+py*s.dy)/s.n or 0; t=max(0,min(1,t))
  local r=s[3]+(s[6]-s[3])*t; local qx,qy=px-s.dx*t,py-s.dy*t; return sqrt(qx*qx+qy*qy)-r,r end
local function field(p,x,y) local d=1e9; local h=-1e9; local best; local bd=1e9; local k=p.k
  for i=1,#p.s do local s=p.s[i]; local e,r=sdf(s,x,y)
    if e<bd then bd=e; best=s end
    local q=max(0,min(1,.5+.5*(d-e)/k)); d=(i==1) and e or (d*(1-q)+e*q-k*q*(1-q))
    local c=1+e/r; local z=(c<1 and r*sqrt(1-c*c) or -(e)*2.2)+s.z
    if i==1 then h=z else local g=max(0,min(1,.5+.5*(z-h)/k)); h=h*(1-g)+z*g+k*g*(1-g)*.8 end end
  return d,h,best end
function V.begin(f) V.f=f; V.parts={} end
-- part : {layer=, s={capsules}, ramp=, k=fondu, poil=longueur des mèches, grain=force, tex="poil|peau|ecaille|tissu", col=fonction(u,v,ny,niv,x,y)->rampe,delta , joint={x,y,r}, bias=}
function V.part(p) p.k=p.k or 5; for _,s in ipairs(p.s) do prep(s) end; V.parts[#V.parts+1]=p; return p end
function V.cap(x1,y1,r1,x2,y2,r2,o) local t={x1,y1,r1,x2,y2,r2}; if o then for k,v in pairs(o) do t[k]=v end end; return t end
local function rast(p) local W,H=L.w,L.h; local x0,y0,x1,y1=1e9,1e9,-1e9,-1e9; local fur=p.poil or 0
  for _,s in ipairs(p.s) do local m=max(s[3],s[6])+fur+2; x0=min(x0,s[1]-m,s[4]-m); x1=max(x1,s[1]+m,s[4]+m); y0=min(y0,s[2]-m,s[5]-m); y1=max(y1,s[2]+m,s[5]+m) end
  x0=max(0,floor(x0+L.ox)); y0=max(0,floor(y0+L.oy)); x1=min(W-1,floor(x1+L.ox)); y1=min(H-1,floor(y1+L.oy)); p.x0,p.y0,p.x1,p.y1=x0,y0,x1,y1
  local lv,rp={}, {}; local n=#p.ramp; local grain=p.grain or .22; local tex=p.tex or "poil"
  local fw=p.meche or 5.2
  for j=y0,y1 do for i=x0,x1 do local x,y=i-L.ox+.0,j-L.oy+.0
    local d,h,s=field(p,x,y); local inside=d<=0; local tip=0
    if not inside and fur>0 and d<fur+1 then
      -- mèches couchées vers l'arrière : dents de scie le long du contour
      local e=.7; local gx,gy=field(p,x+e,y)-field(p,x-e,y),field(p,x,y+e)-field(p,x,y-e); local m=sqrt(gx*gx+gy*gy)+.001; gx,gy=gx/m,gy/m
      local px,py=x-s[1],y-s[2]; local u,v=px*s.fx+py*s.fy,-px*s.fy+py*s.fx; local al=gx*s.fx+gy*s.fy
      local ln
      if al>.72 then local c=floor(v/fw); ln=(1-abs((v/fw-c)*2-1))*(.45+.75*hash(c,3,p.seed))
      else local w=(u-d*.9)/(fw*1.35); local c=floor(w); ln=((w-c)^1.4)*(.35+.8*hash(c,7,p.seed))*(al<-.5 and .25 or 1) end
      if d<=ln*fur then inside=true; tip=d+.6; s.gx,s.gy=gx,gy end end
    if inside and p.coupe and not p.coupe(x,y) then inside=false end
    if inside then
      local X,Y=x,y; if tip>0 then X,Y=x-s.gx*(tip+.8),y-s.gy*(tip+.8) end; local e=1.0
      local _,hx1=field(p,X+e,Y); local _,hx0=field(p,X-e,Y); local _,hy1=field(p,X,Y+e); local _,hy0=field(p,X,Y-e)
      local gx,gy=-(hx1-hx0)/(2*e),-(hy1-hy0)/(2*e); local m=sqrt(gx*gx+gy*gy+1); local nx,ny,nz=gx/m,gy/m,1/m
      local l=.40+.60*(nx*LX+ny*LY+nz*LZ)
      local px,py=x-s[1],y-s[2]; local u,v=px*s.fx+py*s.fy+(s.l0 or 0),-px*s.fy+py*s.fx
      if tex=="poil" then l=l+(noise(u/6.5,v/1.35,p.seed)-.5)*grain*1.5+(noise(u/10,v/4.2,(p.seed or 0)+5)-.5)*grain*1.3
      elseif tex=="peau" then l=l+(noise(u/3.2,v/3.2,p.seed)-.5)*grain*1.4
      elseif tex=="tissu" then l=l+(noise(u/16,v/2.6,p.seed)-.5)*grain*2.2
      elseif tex=="lames" then local w=p.maille or 5; local fa=u/w-floor(u/w); local b=v/(w*.8); local fb=abs(b-floor(b)-.5); l=l+(fa<1.05/w and -.62 or (.30-.55*fa))*grain*1.5-(fb>.5-.55/(w*.8) and .2*grain or 0)
      elseif tex=="ecaille" then local w=p.maille or 5; local r1=floor(u/w); local best=9; local fa1=0
        for k=0,1 do local r=r1-k; local b=v/w+(r%2)*.5; local fb=(b-floor(b)-.5)*w; local du=u-r*w; local e=sqrt(fb*fb+du*du)/(w*.98); if e<1 and best==9 then best=e; fa1=k end end
        l=l+((best>.80 and best<9) and -.5 or (.22-.4*min(1,best)))*grain*1.6 end
      if tip>0 then l=l-.02*tip end
      l=l+(p.bias or 0); local ramp=p.ramp
      if p.col then local r2,dl=p.col(u,v,ny,l,x,y,s); if r2 then ramp=r2 end; if dl then l=l+dl end end
      local q=j*W+i; lv[q]=l; rp[q]=ramp end end end
  if fur>0 then local o={}
    for q in pairs(lv) do local c=0; for _,k in ipairs{-1,1,-W,W} do if lv[q+k] then c=c+1 end end; if c<2 then o[#o+1]=q end end
    for _,q in ipairs(o) do lv[q]=nil; rp[q]=nil end end
  p.lv,p.rp=lv,rp end
function V.render()
  local W,H=L.w,L.h; local occ={}
  for _,p in ipairs(V.parts) do rast(p); for q in pairs(p.lv) do occ[q]=true end end
  -- ombre portée de chaque partie sur celles qui sont dessous
  for a=1,#V.parts do local p=V.parts[a]
    for b=a+1,#V.parts do local t=V.parts[b]; if t.ombre~=0 and not (p.x1<t.x0-5 or t.x1<p.x0-5 or p.y1<t.y0-5 or t.y1<p.y0-5) then local r=t.ombre or 3
      for q in pairs(p.lv) do if not t.lv[q] then local h=0; for k=1,r do if t.lv[q+k-k*W] or t.lv[q-k*W] then h=max(h,(r+1-k)/r) end end; if h>0 then p.lv[q]=p.lv[q]-.24*h end end end end end end
  for _,p in ipairs(V.parts) do local lv,rp=p.lv,p.rp; local ix={}
    for q,l in pairs(lv) do local n=#rp[q]; ix[q]=max(1,min(n,floor(l*n)+1)) end
    -- pas de pixel isolé : il prend le ton le plus présent autour de lui
    for pass=1,2 do local ch={}
      for q,v in pairs(ix) do local same=0; local cnt={}
        for _,o in ipairs{-1,1,-W,W,-W-1,-W+1,W-1,W+1} do local w=ix[q+o]; if w then if w==v and rp[q+o]==rp[q] then same=same+1 end; if rp[q+o]==rp[q] then cnt[w]=(cnt[w] or 0)+1 end end end
        if same<(p.net or 2) then local bw,bc=v,0; for w,c in pairs(cnt) do if c>bc or (c==bc and w<bw) then bw,bc=w,c end end; ch[q]=bw end end
      for q,v in pairs(ch) do ix[q]=v end end
    local im=Image(W,H); local cc={}
    local function put(q,h) local c=cc[h]; if not c then c=L.C(h); cc[h]=c end; im:drawPixel(q%W,q//W,c) end
    for q,v in pairs(ix) do put(q,rp[q][v]) end
    if p.trait~=false then local ring={}
      for q in pairs(ix) do for _,o in ipairs{-1,1,-W,W} do local r=q+o; if not ix[r] and not ring[r] and (r%W-q%W)^2<=1 then ring[r]=rp[q] end end end
      for r,ramp in pairs(ring) do local x,y=r%W,r//W; if x>=0 and y>=0 and x<W and y<H then
        local ext=not occ[r]
        local jn=false; if p.joint and not ext then local J=p.joint; jn=(x-L.ox-J[1])^2+(y-L.oy-J[2])^2<J[3]^2 end
        if not jn then put(r,ext and "140d14" or (p.trait or ramp[1])) end end end end
    local ly=L.ly[p.layer] or error("calque ? "..p.layer); local fr=L.s.frames[V.f]; local d=ly:cel(fr)
    if d then local base=Image(W,H); base:drawImage(d.image,d.position); base:drawImage(im,Point(0,0)); im=base; L.s:deleteCel(d) end
    local bd=im:shrinkBounds(); if bd.width>0 then L.s:newCel(ly,fr,Image(im,bd),Point(bd.x,bd.y)) end
  end
end
-- deux os : articulation du milieu, pliée vers sens (+1 avant, -1 arrière)
function V.ik(ax,ay,bx,by,l1,l2,sens) local dx,dy=bx-ax,by-ay; local d=min(sqrt(dx*dx+dy*dy),l1+l2-.05); d=max(d,abs(l1-l2)+.05); local a=atan(dy,dx)
  local c=(l1*l1+d*d-l2*l2)/(2*l1*d); local b=math.acos(max(-1,min(1,c))); return ax+cos(a-b*sens)*l1,ay+sin(a-b*sens)*l1 end
-- pas : pied posé la moitié du temps, puis ramené en l'air
function V.pas(p,amp,lift) p=(p%(2*pi))/(2*pi); if p<.55 then return amp*(1-2*p/.55),0 end; local u=(p-.55)/.45; return amp*(-1+2*u),-lift*sin(u*pi) end
-- repère incliné (tête, arme) : capsule, point, et passage inverse
function V.repere(nx,ny,a) local ca,sa=cos(a),sin(a); local function P(u,w) return nx+ca*u-sa*w,ny+sa*u+ca*w end
  return function(u1,w1,r1,u2,w2,r2,o) local x1,y1=P(u1,w1); local x2,y2=P(u2,w2); return V.cap(x1,y1,r1,x2,y2,r2,o) end,
    function(u,w) local x,y=P(u,w); return {x,y} end, function(x,y) local dx,dy=x-nx,y-ny; return ca*dx+sa*dy,-sa*dx+ca*dy end end
return V end
