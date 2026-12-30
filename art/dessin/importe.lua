-- range une bande d'images dans un fichier Aseprite (une image par vue, étiquettes d'animation)
local p=app.params; local im=Image{fromFile=p.src}; local w,h=tonumber(p.w),tonumber(p.h); local n=im.width//w
local s=Sprite(w,h); s.layers[1].name=p.calque or "dessin"
for i=2,n do s:newEmptyFrame(i) end
for i=1,n do local c=Image(w,h); c:drawImage(im,Point(-(i-1)*w,0)); local b=c:shrinkBounds(); local cel=s.layers[1]:cel(i); if cel then s:deleteCel(cel) end; s:newCel(s.layers[1],i,Image(c,b),Point(b.x,b.y)) end
if p.walk then local k=tonumber(p.walk); local a=s:newTag(1,k); a.name="walk"; local b=s:newTag(k+1,n); b.name="attack"; for i=1,n do s.frames[i].duration=i<=k and .11 or .14 end end
app.activeSprite=s; app.command.ColorQuantization{ui=false,withAlpha=true,maxColors=80,useRange=false}
s:saveAs(p.out)
