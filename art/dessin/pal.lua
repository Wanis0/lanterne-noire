-- variantes de couleurs : remplace des tons de la palette
return function(L,t) for k,v in pairs(t) do L.pal[k]=v; L.col[k]=L.C(v) end end
