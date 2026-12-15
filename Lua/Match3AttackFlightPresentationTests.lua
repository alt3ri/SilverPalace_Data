local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AttackFlightPresentationTests = {}

local function FindEffects(Packet, EffectId)
  local Instances = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Instances[#Instances + 1] = Effect
    end
  end
  return Instances
end

local function Level(EntityType)
  local Definition = {
    schemaVersion = 2,
    rows = 1,
    cols = 7,
    moves = 10,
    seed = 771,
    refill = false,
    allowDeadlock = true,
    goals = {
      {
        kind = "EntityClear",
        type = "Snow",
        count = 99
      }
    },
    items = {Hammer = 20},
    cells = {
      {
        content = {type = "Snow", hp = 2}
      },
      {
        content = {type = "Octopus"}
      },
      {hole = true},
      {
        content = {
          type = EntityType,
          hp = 1,
          attackCount = 3
        }
      },
      {
        content = {type = "Snow", hp = 2}
      },
      {
        content = {type = "Octopus"}
      },
      {
        content = {type = "Snow", hp = 2}
      }
    }
  }
  return Definition
end

function Match3AttackFlightPresentationTests.Run(Catalog)
  for _, EntityType in ipairs({"Missile", "GlowFlower"}) do
    local Session = Match3Session.New(Level(EntityType), Catalog)
    local Before = Session:Snapshot()
    local SourceId = Before.cells[4].content.id
    local Result = Session:Command({
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 4
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Authority = Match3Util.Encode(Session.board)
    local TraceBytes = Match3Util.Encode(Result.trace)
    local Config = Match3ConfigLoader.Load({
      LevelOverrides = {
        Audio = {
          bEnabled = true,
          Bindings = {
            ["entity." .. EntityType] = {AudioID = 1001}
          }
        }
      }
    })
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "flight", 1)
    local Flights = FindEffects(Packet, EntityType .. "Flight")
    local Impacts = FindEffects(Packet, EntityType .. "Release")
    if 3 ~= #Flights or 3 ~= #Impacts then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local SourceDeath
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == SourceId then
        SourceDeath = math.max(SourceDeath or 0, Node.death)
      end
    end
    local Targets = {
      {0.5, 0.5},
      {4.5, 0.5},
      {6.5, 0.5}
    }
    local Arrival = Flights[1].delay + Flights[1].duration
    local HitTime = Impacts[1].delay + Impacts[1].duration * Impacts[1].impact
    for Index, Flight in ipairs(Flights) do
      Match3Harness.Eq(Flight.position, {3.5, 0.5})
      Match3Harness.Eq(Flight.targetPosition, Targets[Index])
      if not (Flight.delay >= SourceDeath - 1.0E-6) then
        return Match3Failure.Reject("\230\157\165\230\186\144\233\128\128\229\135\186\229\137\141\228\184\141\232\131\189\232\181\183\233\163\158")
      end
      if Flight.delay + Flight.duration ~= Arrival or Impacts[Index].delay ~= Arrival then
        return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(Flight.arcHeightCells, Config.Effects[EntityType .. "Flight"].FlightArcHeightCells)
      Match3Harness.Eq(Flight.travelCurve, Config.Effects[EntityType .. "Flight"].FlightCurve)
      for _, Node in ipairs(Packet.nodes) do
        if Node.entityId == Before.cells[({
          1,
          5,
          7
        })[Index]].content.id and Node.birth > 0 and not (Node.birth >= HitTime - 1.0E-6) then
          return Match3Failure.Reject("\229\135\143\229\177\130\230\141\162\231\154\174\228\184\141\232\131\189\230\151\169\228\186\142\233\163\158\232\161\140\230\138\181\232\190\190\229\146\140\231\136\134\231\130\185\229\145\189\228\184\173")
        end
      end
    end
    local AudioCount = 0
    for _, Marker in ipairs(Packet.markers) do
      if 1001 == Marker.audioId then
        if not (math.abs(Marker.time - HitTime) < 1.0E-6) then
          return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        AudioCount = AudioCount + 1
      end
    end
    if 1 ~= AudioCount then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local FlightOnly = Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          [EntityType .. "Release"] = {bEnabled = false}
        }
      }
    })
    local FlightOnlyPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, FlightOnly, "flight", 1)
    if 0 ~= #FindEffects(FlightOnlyPacket, EntityType .. "Release") then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 3 ~= #FindEffects(FlightOnlyPacket, EntityType .. "Flight") then
      return Match3Failure.Reject("\229\133\179\233\151\173\231\136\134\231\130\185\228\184\141\232\131\189\232\191\158\229\184\166\229\133\179\233\151\173\231\139\172\231\171\139\233\163\158\232\161\140")
    end
    for _, Settings in ipairs({
      {
        Effects = {
          [EntityType .. "Flight"] = {bEnabled = false}
        }
      },
      {
        Bindings = {
          EntityEffectBindings = {
            [EntityType] = {FlightEffectId = ""}
          }
        }
      }
    }) do
      local Disabled = Match3ConfigLoader.Load({LevelOverrides = Settings})
      local DisabledPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "flight", 1)
      if 0 ~= #FindEffects(DisabledPacket, EntityType .. "Flight") then
        return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local DisabledImpacts = FindEffects(DisabledPacket, EntityType .. "Release")
      if 3 ~= #DisabledImpacts or not (Arrival > DisabledImpacts[1].delay) then
        return Match3Failure.Reject("\229\133\179\233\151\173\233\163\158\232\161\140\228\184\141\232\131\189\228\191\157\231\149\153\231\169\186\231\173\137\230\151\182\233\149\191")
      end
    end
    local ZeroBudget = Match3Util.Copy(Config)
    ZeroBudget.MaxEffectInstances = 0
    local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, ZeroBudget, "flight", 1)
    if not (0 == #Basic.effects and #Basic.tracks > 0) or not (Basic.duration < Packet.duration) then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local OneBudget = Match3Util.Copy(Config)
    OneBudget.MaxEffectInstances = 1
    local Limited = Match3PresentationPlan.Build(Session.board, Before, Result.trace, OneBudget, "flight", 1)
    if not (#Limited.effects <= 1) or not (#Limited.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 0 ~= #FindEffects(Limited, EntityType .. "Flight") or not (Limited.duration < Packet.duration) then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Replaced = Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          [EntityType .. "Flight"] = {
            WidgetResourceId = "Match3.Effect.BombExplosion",
            DurationSeconds = 0.7,
            FlightCurve = "Linear",
            FlightArcHeightCells = 0,
            DecorativeScale = 0.25
          }
        }
      }
    })
    local Changed = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Replaced, "flight", 1)
    local ChangedFlights = FindEffects(Changed, EntityType .. "Flight")
    if 3 ~= #ChangedFlights or ChangedFlights[1].duration ~= 0.7 or 0 ~= ChangedFlights[1].arcHeightCells then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if "Match3.Effect.BombExplosion" ~= ChangedFlights[1].resource or ChangedFlights[1].travelCurve ~= "Linear" then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
    Match3Harness.Eq(Match3Util.Encode(Result.trace), TraceBytes)
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
    local Widget = {Submissions = 0}
    
    function Widget:GetCapabilities()
      return "{\"version\":2,\"lifecycle\":true,\"pooledUMG\":true,\"visualStateVersion\":1,\"textPresentationVersion\":1,\"imagePresentationVersion\":1,\"anchorEffectsVersion\":1,\"screenEffects\":true}"
    end
    
    function Widget:PrepareResources()
      return true
    end
    
    function Widget:GetLastError()
      return ""
    end
    
    function Widget:SetVisualStateContext()
      return true
    end
    
    function Widget:ApplySnapshot()
      return true
    end
    
    function Widget:SetInteractionPolicy()
    end
    
    function Widget:SubmitBatch()
      self.Submissions = self.Submissions + 1
      return true
    end
    
    local Adapter = Match3NativeAdapter.New(Widget, "old-flight", Config, function()
    end)
    Adapter:Snapshot(Before)
    local bAccepted, Reason = Adapter:Submit(Session.board, Before, Result.trace)
    if not (not bAccepted and tostring(Reason):find("boardFlightVersion", 1, true)) or 0 ~= Widget.Submissions then
      return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Empty = Level("Missile")
  for Index, Cell in ipairs(Empty.cells) do
    if 4 ~= Index then
      Cell.content = nil
      Cell.hole = true
    end
  end
  local Session = Match3Session.New(Empty, Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 4
  })
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), "empty-flight", 1)
  if 0 ~= #FindEffects(Packet, "MissileFlight") or 0 ~= #FindEffects(Packet, "MissileRelease") then
    return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ChainedLevel = Level("Missile")
  ChainedLevel.cells[1].content = {
    type = "Animal",
    color = 1,
    special = "Bomb"
  }
  local ChainedSession = Match3Session.New(ChainedLevel, Catalog)
  local ChainBefore = ChainedSession:Snapshot()
  local ChainResult = ChainedSession:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 4
  })
  if not ChainResult.ok then
    return Match3Failure.Reject(ChainResult.reason)
  end
  local ChainPacket = Match3PresentationPlan.Build(ChainedSession.board, ChainBefore, ChainResult.trace, Match3ConfigLoader.Load(), "flight-chain", 1)
  local ChainImpacts = FindEffects(ChainPacket, "MissileRelease")
  local ChainExplosions = FindEffects(ChainPacket, "BombExplosion")
  if 3 ~= #FindEffects(ChainPacket, "MissileFlight") or 2 ~= #ChainExplosions then
    return Match3Failure.Reject("Tests/Match3AttackFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FirstHit = ChainImpacts[1].delay + ChainImpacts[1].duration * ChainImpacts[1].impact
  if not (ChainExplosions[2].delay >= FirstHit - 1.0E-6) then
    return Match3Failure.Reject("\231\139\172\231\171\139\231\130\184\229\188\185\233\147\190\231\136\134\228\184\141\232\131\189\230\151\169\228\186\142\233\163\158\232\161\140\228\184\142\231\136\182\230\148\187\229\135\187\229\145\189\228\184\173")
  end
  for _, Override in ipairs({
    {
      Effects = {
        MissileFlight = {ImpactNormalizedTime = 0.5}
      }
    },
    {
      Effects = {
        MissileFlight = {FlightCurve = "Typo"}
      }
    },
    {
      Effects = {
        MissileFlight = {
          Layer = "ScreenEffects"
        }
      }
    },
    {
      Effects = {
        MissileFlight = {FlightArcHeightCells = -1}
      }
    },
    {
      Effects = {
        MissileRelease = {FlightCurve = "Linear"}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Missile = {FlightEffectId = "Unknown"}
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Missile = {
            FlightEffectId = "MissileRelease"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Roost = {
            FlightEffectId = "MissileFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Missile = {
            ActivateEffectId = "MissileFlight"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Override}) then
      return Match3Failure.Reject("\233\157\158\230\179\149\233\163\158\232\161\140\229\173\151\230\174\181/\231\187\145\229\174\154\229\191\133\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157")
    end
  end
end

return Match3Failure.Expose(Match3AttackFlightPresentationTests)
