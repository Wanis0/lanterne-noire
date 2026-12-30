-- les trois armes, dessinées à l'angle voulu (x, y : la main)
local L=...
local sin,cos=math.sin,math.cos
return function(kind,x,y,deg,S)
  S=S or 1
  local a=math.rad(deg); local ca,sa=cos(a),sin(a)
  local function P(f,g) g=g or 0; return {x+(ca*f-sa*g)*S, y-(sa*f+ca*g)*S} end
  if kind=="jian" then
    L.fill("G",{P(3,1.6),P(28,1.4),P(33,0),P(28,-1.4),P(3,-1.6)})
    L.pen("H",{P(5,1),P(28,.8),P(32,0)},1,true); L.pen("D",{P(5,-1),P(27,-1)},1,true)
    L.pen("W",{P(12,1),P(18,1)},1,true)
    L.outline()
    L.pen("J",{P(-5),P(2)},2); L.pen("L",{P(-4,.5),P(1,.5)},1)
    L.pen("y",{P(3,-3.4),P(3,3.4)},2); L.pen("A",{P(3.4,2.6),P(3.4,1)},1)
    L.pen("z",{P(-6)},2)
    local t=P(-7); L.pen("p",{t,{t[1]-1,t[2]+4},{t[1]-2,t[2]+8}},2); L.pen("n",{{t[1]-2,t[2]+3},{t[1]-3,t[2]+8}},1,true)
  elseif kind=="baton" then
    L.pen("J",{P(-23),P(26)},3); L.pen("L",{P(-22,1),P(25,1)},1,true); L.pen("I",{P(-22,-1),P(25,-1)},1,true)
    for _,u in ipairs{{-25,-18},{20,27}} do L.pen("z",{P(u[1]),P(u[2])},4); L.pen("A",{P(u[1],1),P(u[2],1)},1,true); L.pen("y",{P(u[1],-1.4),P(u[2],-1.4)},1,true) end
    for _,u in ipairs{-16,18} do L.pen("y",{P(u,1.6),P(u,-1.6)},1) end
  else
    L.pen("I",{P(-22),P(20)},3); L.pen("K",{P(-21,1),P(19,1)},1,true)
    L.pen("z",{P(-24),P(-20)},3)
    local up={P(20,-2),P(27,-4.4),P(36,-3),P(43,1),P(47,7)}
    local lo={P(41,6.4),P(37,9),P(34,5.4),P(29,9),P(26,3),P(20,2)}
    local all={}; for _,p in ipairs(up) do all[#all+1]=p end; for _,p in ipairs(lo) do all[#all+1]=p end
    L.fill("G",all); L.fill("D",{P(20,2),P(22,1),P(30,2),P(38,4),P(47,7),P(41,6.4),P(37,9),P(34,5.4),P(29,9),P(26,3)},true)
    L.pen("H",up,1,true); L.pen("W",{P(28,-3.6),P(35,-2.6)},1,true); L.pen("D",{P(25,-1),P(33,0)},1,true)
    L.outline()
    L.disc("z",P(20)[1],P(20)[2],5); L.disc("A",P(20,1)[1],P(20,1)[2],2,true); L.pen("y",{P(18,-2),P(21,-2)},1,true)
    local t=P(17); L.limb("nop",{t,{t[1]-1,t[2]+5},{t[1]-1,t[2]+9}},{3,4,2})
  end
end


