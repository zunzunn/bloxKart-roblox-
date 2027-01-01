-- Applies a map's look to Lighting. The server uses it for the match, the client to restore it after the lobby.
local Lighting=game:GetService("Lighting")
local function set(object,property,value,color)
 if object and value~=nil then object[property]=color and Color3.fromHex(value) or value end
end
return function(arena,cfg)
 local own=arena and arena:FindFirstChild("LightingConfig")
 local src=own and next(own:GetAttributes()) and own:GetAttributes() or cfg.lighting
 if not src then return end
 set(Lighting,"ClockTime",src.ClockTime) set(Lighting,"Brightness",src.Brightness)
 set(Lighting,"Ambient",src.Ambient,true) set(Lighting,"OutdoorAmbient",src.OutdoorAmbient,true)
 local air=Lighting:FindFirstChildOfClass("Atmosphere")
 set(air,"Density",src.AtmosphereDensity) set(air,"Haze",src.AtmosphereHaze)
 set(air,"Color",src.AtmosphereColor,true) set(air,"Decay",src.AtmosphereDecay,true)
 local grade=Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
 set(grade,"TintColor",src.CCTint,true) set(grade,"Saturation",src.CCSaturation) set(grade,"Contrast",src.CCContrast)
end
