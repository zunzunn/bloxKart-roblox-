-- Every sound in the game. To swap one, change its id here; nothing else needs editing.
--
-- clips   {id, volume} pairs. One is picked at random and never twice in a row when there is a choice.
-- rate    base PlaybackSpeed.      pitch   random +/- applied to rate on every play.
-- spread  random +/- applied to volume (0.1 = 10%).
-- gap     shortest time in seconds between two plays of the cue.
-- layers  extra cues fired with this one: {cue, delay, volume, rate}.
-- group   "UI" or "Game" mixer channel (Game is the default).
-- looped  continuous sound, driven through AudioManager.loop().
local BUILTIN="rbxasset://sounds/"
return {
 Groups={UI=1,Game=1},
 Cues={
  -- Interface
  Hover={group="UI",clips={{BUILTIN.."clickfast.wav",.42}},rate=1.48,pitch=.1,spread=.12,gap=.035},
  Press={group="UI",clips={{BUILTIN.."switch.wav",.8}},rate=.9,pitch=.07,spread=.1},
  Click={group="UI",clips={{BUILTIN.."snap.mp3",.34}},rate=1.5,pitch=.08,spread=.1},
  Open={group="UI",clips={{BUILTIN.."swoosh.wav",.34}},rate=1.12,pitch=.06,spread=.1},
  Close={group="UI",clips={{BUILTIN.."swoosh.wav",.26}},rate=.84,pitch=.06,spread=.1},
  Select={group="UI",clips={{BUILTIN.."electronicpingshort.wav",.34}},rate=1.5,pitch=.05,spread=.08,layers={{"SelectTail",.07}}},
  SelectTail={group="UI",clips={{BUILTIN.."electronicpingshort.wav",.26}},rate=2,pitch=.05,spread=.08},
  Deny={group="UI",clips={{BUILTIN.."bass.wav",.3}},rate=1.7,pitch=.05,spread=.08,gap=.2},
  Start={group="UI",clips={{BUILTIN.."unsheath.wav",.4}},rate=1.15,pitch=.05,spread=.08,layers={{"Open",.03}}},
  Reward={group="UI",clips={{BUILTIN.."victory.wav",.5}},rate=1,pitch=.05,spread=.05,gap=1},

  -- Weapons (volumes level out differences between the recordings)
  Rocket={clips={{"96135146979061",.516},{"84020364203750",.564},{"72810717949927",.48}},pitch=.07,spread=.1},
  Homing={clips={{"9126229255",.288},{"111254855668531",.408}},pitch=.07,spread=.1},
  Pulse={clips={{"115842676995967",.216},{"98057736053507",.696}},pitch=.1,spread=.1},
  Cannon={clips={{"177172187",.6},{"9119319842",1.044}},pitch=.07,spread=.1},
  Lob={clips={{"114084372675009",.492},{"136137302295080",.252}},pitch=.07,spread=.1},
  Mine={clips={{"135388655505998",.744},{"73481731186697",.708}},pitch=.08,spread=.1},
  Shield={clips={{"138277374585498",.324},{"135996502799215",.276}},pitch=.05,spread=.08},
  Nitro={clips={{"7993386297",.756},{"8388940512",.72}},pitch=.06,spread=.08},

  -- Combat feedback
  Blast={clips={{"131585771931109",.288},{"91831872689971",.168},{"101050781341924",.288}},pitch=.1,spread=.12,gap=.06,layers={{"BlastBody"}}},
  BlastBody={clips={{BUILTIN.."impact_explosion_03.mp3",.3}},rate=1.25,pitch=.12,spread=.12},
  HitMarker={clips={{BUILTIN.."snap.mp3",.6}},rate=1.85,pitch=.08,spread=.08,gap=.05,layers={{"HitBody"}}},
  HitBody={clips={{BUILTIN.."hit.wav",.34}},rate=1.35,pitch=.08,spread=.1},
  Elimination={clips={{BUILTIN.."electronicpingshort.wav",.5}},rate=1.25,pitch=.05,spread=.06,layers={{"HitMarker"},{"EliminationTop",.09},{"EliminationEnd",.18}}},
  EliminationTop={clips={{BUILTIN.."electronicpingshort.wav",.46}},rate=1.575,pitch=.05,spread=.06},
  EliminationEnd={clips={{BUILTIN.."electronicpingshort.wav",.5}},rate=1.875,pitch=.05,spread=.06},
  Knockout={clips={{BUILTIN.."bass.wav",.384}},pitch=.06,spread=.08,layers={{"KnockoutCrunch"}}},
  KnockoutCrunch={clips={{BUILTIN.."collide.wav",.4}},rate=.9,pitch=.08,spread=.1},
  ShieldBlock={clips={{BUILTIN.."metal.ogg",.5}},rate=1.5,pitch=.08,spread=.1,gap=.08},

  -- Pickups and match flow
  Pickup={clips={{BUILTIN.."electronicpingshort.wav",.44}},rate=1.46,pitch=.06,spread=.08,layers={{"PickupPop"},{"SelectTail",.08}}},
  PickupPop={clips={{BUILTIN.."Kerplunk.wav",.34}},rate=1.5,pitch=.1,spread=.1},
  BoxReady={clips={{BUILTIN.."electronicpingshort.wav",.2}},rate=2.1,pitch=.1,spread=.12,gap=.08},
  Respawn={clips={{BUILTIN.."action_get_up.mp3",.5}},rate=1.15,pitch=.06,spread=.08,layers={{"Open",.04}}},

  -- Kart
  Jump={clips={{"6586979979",.168},{"106984966606682",.108}},rate=1.21,pitch=.06,spread=.1,gap=.12},
  Land={clips={{"140520742498646",.132},{"138226184376147",.132}},rate=.85,pitch=.08,spread=.12,gap=.12},
  Fall={clips={{"119640843764660",.204}},rate=.97,pitch=.05,spread=.08,gap=.12},
  DriftCharge={clips={{BUILTIN.."flashbulb.wav",.34}},rate=1.2,pitch=.06,spread=.08},
  MiniTurbo={clips={{"8388940512",.5}},rate=1.28,pitch=.07,spread=.1,layers={{"Open"}}},
  Slide={looped=true,clips={{"103723782639124",.948},{"116688724116942",.492}}},
  Engine={looped=true,clips={{"80317022777602",1}}},
 },
}
