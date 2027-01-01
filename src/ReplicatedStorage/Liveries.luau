-- Kart paint schemes, shared by the server (real kart) and the garage preview.
local Liveries={
 {name="Classic",swatch="329aff",body="0044F9",accent="FF1428"},
 {name="Lagoon",swatch="22edd0",body="003D67",accent="2affc9"},
 {name="Sunset",swatch="ff684a",body="53119A",accent="ff7623"},
 {name="Volt",swatch="c3ff32",body="181c36",accent="c4ff15"},
}
local BODY={Body=true,Wing=true,Cockpit=true,Fairing=true}
local ACCENT={Nose=true,Fender=true,SidePod=true,Endplate=true}
local function apply(model,index)
 local livery=Liveries[index]
 if not livery then return false end
 local body,accent=Color3.fromHex(livery.body),Color3.fromHex(livery.accent)
 for _,part in model:GetDescendants() do
  if part:IsA("BasePart") then
   local group=part:GetAttribute("Paint")
   if group=="Kart_Blue" or BODY[part.Name] then part.Color=body
   elseif group=="Kart_Red" or ACCENT[part.Name] then part.Color=accent end
  end
 end
 return true
end
return {List=Liveries,apply=apply}
