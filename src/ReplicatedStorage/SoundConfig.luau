-- Every sound in the game. To swap one, change its id here; nothing else needs editing.
--
-- clips   {id, volume, rate, skip} (rate and skip are optional; skip = silent seconds to jump over at the start). They are shuffled like a deck of cards: every recording
--         is heard once before any comes back, and never the same one twice in a row.
-- notes   PlaybackSpeed multipliers, shuffled the same way, so a chime varies but always stays in tune.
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
  Hover={group="UI",clips={{BUILTIN.."clickfast.wav",.42},{"9117848646",0.21,1.3,0.03},{"9117848338",0.249,1.3,0.03}},rate=1.48,pitch=.1,spread=.12,gap=.035},
  Press={group="UI",clips={{BUILTIN.."switch.wav",.8},{"9113650982",0.771,1.3,0.38},{"9113651135",0.542,1.3,0.15}},rate=.9,pitch=.07,spread=.1},
  Click={group="UI",clips={{BUILTIN.."snap.mp3",.34},{"9117848644",0.345,0.8,0.06},{"9117848338",0.284,0.85,0.07},{"9117848646",0.385,0.75,0.08}},rate=1.5,pitch=.08,spread=.1},
  Open={group="UI",clips={{BUILTIN.."swoosh.wav",.34},{"9126229255",0.0722,0.9},{"9120704978",0.509,0.95},{"9120704709",0.763,1}},rate=1.12,pitch=.06,spread=.1},
  Close={group="UI",clips={{BUILTIN.."swoosh.wav",.26},{"9120716870",0.0742,1,0.04},{"9120714022",0.0908,1.05,0.17},{"9120710896",0.0735,0.95,0.12}},rate=.84,pitch=.06,spread=.1},
  Select={group="UI",clips={{BUILTIN.."electronicpingshort.wav",.34}},rate=1.5,pitch=.012,spread=.08,layers={{"SelectTail",.07}},notes={1,1.122,1.26,1.335}},
  SelectTail={group="UI",clips={{BUILTIN.."electronicpingshort.wav",.26}},rate=2,pitch=.012,spread=.08,notes={1,1.122,1.26}},
  Deny={group="UI",clips={{BUILTIN.."bass.wav",.3},{"9113085801",0.831,1},{"9113085665",0.844,1}},rate=1.7,pitch=.05,spread=.08,gap=.2},
  Start={group="UI",clips={{BUILTIN.."unsheath.wav",.4}},rate=1.15,pitch=.05,spread=.08,layers={{"Open",.03}}},
  Reward={group="UI",clips={{BUILTIN.."victory.wav",.5},{"9120974911",0.347,1.0},{"9120974378",0.628,1.0,0.35},{"9120974507",0.418,1.0,0.35}},rate=1,pitch=.05,spread=.05,gap=1},

  -- Weapons (volumes level out differences between the recordings)
  Rocket={clips={{"96135146979061",.516},{"84020364203750",.564},{"72810717949927",.48},{"9117988736",0.574,1.25},{"9117985848",0.473,1.3,0.15}},pitch=.07,spread=.1},
  Homing={clips={{"9126229255",.288},{"111254855668531",.408},{"9125648149",0.704,1.1},{"9125647922",0.695,1.15,0.03}},pitch=.07,spread=.1},
  Pulse={clips={{"115842676995967",.216},{"98057736053507",0.58,1.0}},pitch=.1,spread=.1,notes={.9,1,1.1}},
  Cannon={clips={{"177172187",.6},{"9119319842",1.044},{"9116973611",0.372,1.15},{"9116973593",0.297,1.1},{"9116973348",0.337,1.2}},pitch=.07,spread=.1},
  Lob={clips={{"114084372675009",.492},{"136137302295080",.252},{"9116406610",0.634,1.1},{"9116406643",1.01,1.15},{"9113535217",0.86,1.2}},pitch=.07,spread=.1},
  Mine={clips={{"135388655505998",.744},{"73481731186697",.708},{"9116973855",0.353,1.2},{"9116974047",0.344,1.2}},pitch=.08,spread=.1},
  Shield={clips={{"138277374585498",.324},{"135996502799215",.276}},pitch=.05,spread=.08,notes={.9,1,1.1}},
  Nitro={clips={{"7993386297",.756},{"8388940512",.72},{"9117985933",0.334,1.1,0.16},{"9117983605",0.151,1.05,0.18},{"9117987278",0.261,1.1,0.16}},pitch=.06,spread=.08},

  -- Driver abilities: the same recordings at their own pitch
  BurningRubber={clips={{"7993386297",.756,0.85},{"8388940512",.72,0.85},{"9117985933",0.334,0.94,0.16},{"9117983605",0.151,0.89,0.18},{"9117987278",0.261,0.94,0.16}},pitch=.07,spread=.1},
  FlowerPower={clips={{"7993386297",.756,1.20},{"8388940512",.72,1.20},{"9117985933",0.334,1.32,0.16},{"9117983605",0.151,1.26,0.18},{"9117987278",0.261,1.32,0.16}},pitch=.07,spread=.1},
  BallBlaster={clips={{"114084372675009",.492,1.30},{"136137302295080",.252,1.30},{"9116406610",0.634,1.43},{"9116406643",1.01,1.49},{"9113535217",0.86,1.56}},pitch=.07,spread=.1},
  JunkTrunk={clips={{"135388655505998",.744,0.90},{"73481731186697",.708,0.90},{"9116973855",0.353,1.08},{"9116974047",0.344,1.08}},pitch=.07,spread=.1},
  TikiHex={clips={{"138277374585498",.324,0.62},{"135996502799215",.276,0.62}},pitch=.07,spread=.1},
  DanceFever={clips={{"115842676995967",.216,0.80},{"98057736053507",0.58,0.80}},pitch=.07,spread=.1,layers={{"SelectTail",.1},{"SelectTail",.22}}},
  OffTheRopes={clips={{"7993386297",.756,1.05},{"8388940512",.72,1.05},{"9117985933",0.334,1.16,0.16},{"9117983605",0.151,1.10,0.18},{"9117987278",0.261,1.16,0.16}},pitch=.07,spread=.1,layers={{"HitBody",.05}}},
  RollerDerby={clips={{"7993386297",.756,0.95},{"8388940512",.72,0.95},{"9117985933",0.334,1.04,0.16},{"9117983605",0.151,1.00,0.18},{"9117987278",0.261,1.04,0.16}},pitch=.07,spread=.1,layers={{"ShieldBlock",.06,.7}}},
  Ghost={clips={{"138277374585498",.324,1.35},{"135996502799215",.276,1.35}},pitch=.07,spread=.1,layers={{"Open",.05}}},
  CarrotCannon={clips={{"177172187",.6,1.35},{"9119319842",1.044,1.35},{"9116973611",0.372,1.55},{"9116973593",0.297,1.49},{"9116973348",0.337,1.62}},pitch=.07,spread=.1},
  Warp={clips={{"9126229255",.288,1.50},{"111254855668531",.408,1.50},{"9125648149",0.704,1.65},{"9125647922",0.695,1.72,0.03}},pitch=.07,spread=.1,layers={{"Open",.08}}},
  MonsterHead={clips={{"9126229255",.288,0.60},{"111254855668531",.408,0.60},{"9125648149",0.704,0.66},{"9125647922",0.695,0.69,0.03}},pitch=.07,spread=.1},
  PumpkinPatch={clips={{"114084372675009",.492,0.75},{"136137302295080",.252,0.75},{"9116406610",0.634,0.83},{"9116406643",1.01,0.86},{"9113535217",0.86,0.90}},pitch=.07,spread=.1},
  BassDrop={clips={{"177172187",.6,0.55},{"9119319842",1.044,0.55},{"9116973611",0.372,0.63},{"9116973593",0.297,0.61},{"9116973348",0.337,0.66}},pitch=.07,spread=.1,layers={{"BlastBody",.03}}},
  Autopilot={clips={{"138277374585498",.324,1.15},{"135996502799215",.276,1.15}},pitch=.07,spread=.1,layers={{"SelectTail",.12}}},
  LiftOff={clips={{"96135146979061",.516,0.75},{"84020364203750",.564,0.75},{"72810717949927",.48,0.75},{"9117988736",0.574,0.94},{"9117985848",0.473,0.98,0.15}},pitch=.07,spread=.1},

  -- Combat feedback
  Blast={clips={{"131585771931109",.288},{"91831872689971",.168},{"101050781341924",.288},{"9119236749",0.716,1.05},{"9119236757",1.16,1.1}},pitch=.1,spread=.12,gap=.06,layers={{"BlastBody"}}},
  BlastBody={clips={{BUILTIN.."impact_explosion_03.mp3",.3}},rate=1.25,pitch=.12,spread=.12},
  HitMarker={clips={{BUILTIN.."snap.mp3",.6},{"9113498325",1.2,.9}},rate=1.85,pitch=.08,spread=.08,gap=.05,layers={{"HitBody"}}},
  HitBody={clips={{BUILTIN.."hit.wav",.34},{"9120381716",0.577,1,0.19},{"9120381949",0.471,1,0.13},{"9116524438",0.247,1.1}},rate=1.35,pitch=.08,spread=.1},
  Elimination={clips={{BUILTIN.."electronicpingshort.wav",.5}},rate=1.25,pitch=.05,spread=.06,layers={{"HitMarker"},{"EliminationTop",.09},{"EliminationEnd",.18}}},
  EliminationTop={clips={{BUILTIN.."electronicpingshort.wav",.46}},rate=1.575,pitch=.05,spread=.06},
  EliminationEnd={clips={{BUILTIN.."electronicpingshort.wav",.5}},rate=1.875,pitch=.05,spread=.06},
  Knockout={clips={{BUILTIN.."bass.wav",.384}},pitch=.06,spread=.08,layers={{"KnockoutCrunch"}}},
  KnockoutCrunch={clips={{BUILTIN.."collide.wav",.4},{"9116889113",0.419,1,0.11},{"9116887596",0.265,1.05,0.14},{"9116887564",0.393,0.95,0.15},{"9116889418",0.538,1,0.12}},rate=.9,pitch=.08,spread=.1},
  ShieldBlock={clips={{BUILTIN.."metal.ogg",.5},{"9116751108",0.164,1},{"9116684884",0.148,1,0.12},{"9116684830",0.21,1.05}},rate=1.5,pitch=.08,spread=.1,gap=.08},

  -- Pickups and match flow
  Pickup={clips={{BUILTIN.."electronicpingshort.wav",.44}},rate=1.46,pitch=.012,spread=.08,layers={{"PickupPop"},{"SelectTail",.08}},notes={1,1.122,1.26,1.498}},
  PickupPop={clips={{BUILTIN.."Kerplunk.wav",.34},{"9117848644",0.185,0.9,0.05},{"9117848646",0.246,0.95,0.06}},rate=1.5,pitch=.1,spread=.1},
  BoxReady={clips={{BUILTIN.."electronicpingshort.wav",.2}},rate=2.1,pitch=.012,spread=.12,gap=.08,notes={1,1.122,1.26,1.498}},
  Respawn={clips={{BUILTIN.."action_get_up.mp3",.5},{"9125648149",0.127,0.8}},rate=1.15,pitch=.06,spread=.08,layers={{"Open",.04}}},

  -- Kart
  Jump={clips={{"6586979979",.168},{"106984966606682",.108},{"9120709477",0.247,1,0.12},{"9126283272",0.484,1.05,0.12}},rate=1.21,pitch=.06,spread=.1,gap=.12},
  Land={clips={{"140520742498646",.132},{"138226184376147",.132},{"9120068200",0.192,1,0.16},{"9120068543",0.168,1.05},{"9120068816",0.222,1.1}},rate=.85,pitch=.08,spread=.12,gap=.12},
  Fall={clips={{"119640843764660",.204},{"9119467841",0.314,0.85,0.32},{"9119466840",0.373,0.9,0.33}},rate=.97,pitch=.05,spread=.08,gap=.12},
  Slide={looped=true,clips={{"103723782639124",.948},{"116688724116942",.492}}},
  Engine={looped=true,clips={{"80317022777602",1}}},
 },
}
