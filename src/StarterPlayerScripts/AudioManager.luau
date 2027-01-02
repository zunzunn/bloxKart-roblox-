-- Central audio playback. Cues are defined in ReplicatedStorage.SoundConfig.
local SoundService=game:GetService("SoundService")
local Config=require(game:GetService("ReplicatedStorage"):WaitForChild("SoundConfig"))
local random=Random.new()
local VOICES=2 -- copies per one-shot clip, so quick repeats overlap instead of cutting off
local Audio={}
local muted=false
local buses,pools,previous,lastPlayed,decks,notes={},{},{},{},{},{}

for name,volume in Config.Groups do
 local bus=Instance.new("SoundGroup") bus.Name="Kart"..name bus.Volume=volume bus.Parent=SoundService
 buses[name]=bus
end
local dynamics=Instance.new("CompressorSoundEffect",buses.Game)
dynamics.Threshold=-8 dynamics.Ratio=3 dynamics.Attack=.008 dynamics.Release=.18 dynamics.GainMakeup=5

local loading={}
for key,cue in Config.Cues do
 local bus=buses[cue.group or "Game"]
 local pool={}
 for i,clip in cue.clips do
  local entry={gain=clip[2],rate=clip[3],skip=clip[4] or 0,voices={},next=1}
  for v=1,cue.looped and 1 or VOICES do
   local sound=Instance.new("Sound")
   sound.Name=key..i.."_"..v
   sound.SoundId=clip[1]:find(":") and clip[1] or "rbxassetid://"..clip[1]
   sound.Looped=cue.looped==true sound.Volume=0
   sound.SoundGroup=bus sound.Parent=bus
   entry.voices[v]=sound
  end
  table.insert(pool,entry) table.insert(loading,entry.voices[1])
 end
 pools[key]=pool
end
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync(loading) end)

-- Deals the next item of a shuffled deck. A new deck never starts with the item that was dealt last.
local function deal(items,deck,last)
 if #deck==0 then
  for _,item in items do table.insert(deck,item) end
  random:Shuffle(deck)
  if #deck>1 and deck[#deck]==last then deck[1],deck[#deck]=deck[#deck],deck[1] end
 end
 return table.remove(deck)
end
local function choose(key)
 local deck=decks[key] or {} decks[key]=deck
 for _=1,#pools[key]*2 do
  local entry=deal(pools[key],deck,previous[key])
  if entry.voices[1].IsLoaded then previous[key]=entry return entry end
 end
 return previous[key]
end
local function nextNote(key,list)
 if not list then return 1 end
 local state=notes[key] or {deck={}} notes[key]=state
 state.last=deal(list,state.deck,state.last)
 return state.last
end

-- Plays a one-shot cue with fresh pitch and volume variance. level and rate scale the configured values.
function Audio.play(key,level,rate)
 local cue=Config.Cues[key]
 if not cue or cue.looped or muted then return end
 local now=os.clock()
 if cue.gap and now-(lastPlayed[key] or -1)<cue.gap then return end
 lastPlayed[key]=now
 level=level or 1 rate=rate or 1
 local entry=choose(key)
 if entry then
  local sound=entry.voices[entry.next]
  entry.next=entry.next%#entry.voices+1
  sound:Stop()
  local pitch,spread=cue.pitch or .06,cue.spread or .08
  sound.PlaybackSpeed=(entry.rate or cue.rate or 1)*nextNote(key,cue.notes)*rate*random:NextNumber(1-pitch,1+pitch)
  sound.Volume=entry.gain*level*random:NextNumber(1-spread,1+spread)
  sound.TimePosition=entry.skip sound:Play()
 end
 for _,layer in cue.layers or {} do
  local function fire() Audio.play(layer[1],level*(layer[3] or 1),rate*(layer[4] or 1)) end
  if layer[2] then task.delay(layer[2],fire) else fire() end
 end
end

-- Returns a loop handle: set(volume, rate) every frame. A volume near zero stops playback.
function Audio.loop(key)
 local entry
 return function(volume,rate)
  if volume<.01 then
   if entry then entry.voices[1]:Stop() entry=nil end
   return
  end
  if not entry then
   entry=choose(key)
   if not entry or not entry.voices[1].IsLoaded then entry=nil return end
   entry.voices[1].TimePosition=random:NextNumber(0,entry.voices[1].TimeLength*.5)
   entry.voices[1].Volume=0 entry.voices[1]:Play()
  end
  entry.voices[1].Volume=entry.gain*volume
  entry.voices[1].PlaybackSpeed=rate
 end
end

-- Full volume nearby, fading to silence at range.
function Audio.playAt(key,position,range,level,rate)
 local distance=(workspace.CurrentCamera.CFrame.Position-position).Magnitude
 if distance<range then Audio.play(key,(1-distance/range)*(level or 1),rate) end
end

function Audio.setMuted(value)
 muted=value
 for name,bus in buses do bus.Volume=value and 0 or Config.Groups[name] end
end
return Audio
