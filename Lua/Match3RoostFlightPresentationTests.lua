local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3RoostDemoLevel = require(Match3ModulePath .. "Data/Match3RoostDemoLevel")
local Match3RoostFlightPresentationTests = {}

local function FindEffects(Packet, EffectId)
  local Instances = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Instances[#Instances + 1] = Effect
    end
  end
  return Instances
end

local function Hatch(Catalog)
  local Session = Match3Session.New(Match3RoostDemoLevel, Catalog)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  if not Session:Command(Command).ok or not Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  return Session, Before, Result
end

function Match3RoostFlightPresentationTests.Run(Catalog)
  local Session, Before, Result = Hatch(Catalog)
  local Authority, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        Bindings = {
          transform = {AudioID = 1001}
        }
      }
    }
  })
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "roost-flight", 1)
  local Flights, Conversions = FindEffects(Packet, "RoostFlight"), FindEffects(Packet, "RoostConvert")
  local Hatches = FindEffects(Packet, "RoostHatch")
  if 3 ~= #Flights or 3 ~= #Conversions or 1 ~= #Hatches then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Arrival = Flights[1].delay + Flights[1].duration
  local HitTime = Conversions[1].delay + Conversions[1].duration * Conversions[1].impact
  local Targets = {
    {0.5, 0.5},
    {2.5, 1.5},
    {4.5, 2.5}
  }
  for TargetIndex, Flight in ipairs(Flights) do
    Match3Harness.Eq(Flight.position, {3.5, 3.5})
    Match3Harness.Eq(Flight.targetPosition, Targets[TargetIndex])
    if not (Flight.delay >= Hatches[1].delay + Hatches[1].duration - 1.0E-6) then
      return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Flight.delay ~= Flights[1].delay or Flight.delay + Flight.duration ~= Arrival then
      return Match3Failure.Reject("\231\166\187\230\149\163\231\155\174\230\160\135\229\191\133\233\161\187\229\185\182\232\161\140\233\163\158\232\161\140\239\188\140\228\184\141\232\131\189\230\140\137transform\232\174\176\229\189\149\233\161\186\229\186\143\228\184\178\230\136\144\228\184\137\230\174\181\231\173\137\229\190\133")
    end
    if Conversions[TargetIndex].delay ~= Arrival then
      return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local TargetId = Before.cells[({
      1,
      10,
      19
    })[TargetIndex]].content.id
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == TargetId and Node.birth > 0 and not (Node.birth >= HitTime - 1.0E-6) then
        return Match3Failure.Reject("\230\150\176\233\187\132\232\137\178\229\167\191\230\128\129\228\184\141\232\131\189\229\156\168\233\163\158\232\161\140\229\136\176\232\190\190/\232\189\172\230\141\162\229\145\189\228\184\173\229\137\141\230\152\190\231\164\186")
      end
    end
  end
  local Sounds = 0
  for _, Marker in ipairs(Packet.markers) do
    if 1001 == Marker.audioId then
      Sounds = Sounds + 1
      if not (math.abs(Marker.time - HitTime) < 1.0E-6) then
        return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if 1 ~= Sounds then
    return Match3Failure.Reject("\231\155\184\229\144\140\230\151\182\233\151\180\231\154\132transform\229\163\176\233\159\179\230\140\137\233\133\141\231\189\174\229\144\136\229\185\182\239\188\140\228\184\141\232\131\189\229\156\168\229\173\181\229\140\150\230\151\182\230\143\144\229\137\141\229\147\141")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        RoostFlight = {bEnabled = false}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Roost = {FlightEffectId = ""}
        }
      }
    }
  }) do
    local Disabled = Match3ConfigLoader.Load({LevelOverrides = Overrides})
    local Minimal = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "roost-flight", 1)
    if 0 ~= #FindEffects(Minimal, "RoostFlight") or 3 ~= #FindEffects(Minimal, "RoostConvert") then
      return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Arrival > FindEffects(Minimal, "RoostConvert")[1].delay) or not (Minimal.duration < Packet.duration) then
      return Match3Failure.Reject("\229\133\179\233\151\173\233\163\158\232\161\140\228\184\141\232\131\189\228\191\157\231\149\153\231\169\186\231\173\137\229\190\133")
    end
  end
  local FlightOnly = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        RoostConvert = {bEnabled = false}
      }
    }
  })
  local FlightOnlyPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, FlightOnly, "roost-flight", 1)
  if 3 ~= #FindEffects(FlightOnlyPacket, "RoostFlight") or 0 ~= #FindEffects(FlightOnlyPacket, "RoostConvert") then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Node in ipairs(FlightOnlyPacket.nodes) do
    if Node.birth > 0 and (Node.entityId == Before.cells[1].content.id or Node.entityId == Before.cells[10].content.id or Node.entityId == Before.cells[19].content.id) and not (Node.birth >= Arrival - 1.0E-6) then
      return Match3Failure.Reject("\229\133\179\233\151\173\231\155\174\230\160\135\232\163\133\233\165\176\228\185\159\232\166\129\231\173\137\233\163\158\232\161\140\229\136\176\232\190\190\239\188\140\229\159\186\231\161\128\230\141\162\232\137\178\228\184\141\232\131\189\230\143\144\229\137\141")
    end
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        RoostFlight = {
          WidgetResourceId = "Match3.Effect.BombExplosion",
          DurationSeconds = 0.6,
          FlightArcHeightCells = 0,
          FlightCurve = "Linear",
          FlightTint = {
            0.2,
            1,
            0.2,
            1
          }
        }
      }
    }
  })
  local Replaced = FindEffects(Match3PresentationPlan.Build(Session.board, Before, Result.trace, Replacement, "replace", 1), "RoostFlight")
  if 3 ~= #Replaced or "Match3.Effect.BombExplosion" ~= Replaced[1].resource or Replaced[1].duration ~= 0.6 or "Linear" ~= Replaced[1].travelCurve or 0 ~= Replaced[1].arcHeightCells then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Replaced[1].tint, {
    0.2,
    1,
    0.2,
    1
  })
  local ZeroBudget, PartialBudget = Match3Util.Copy(Config), Match3Util.Copy(Config)
  ZeroBudget.MaxEffectInstances = 0
  PartialBudget.MaxEffectInstances = 4
  local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, ZeroBudget, "zero", 1)
  local Partial = Match3PresentationPlan.Build(Session.board, Before, Result.trace, PartialBudget, "partial", 1)
  if not (0 == #Basic.effects and #Basic.tracks > 0) or not (Basic.duration < Packet.duration) then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (#Partial.effects <= 4) or 1 ~= #FindEffects(Partial, "RoostFlight") then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #FindEffects(Partial, "RoostConvert") or not (#Partial.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for TargetCount = 0, 1 do
    local Level = Match3Util.Copy(Match3RoostDemoLevel)
    Level.cells[25].content.hp = 1
    for TargetIndex, CellIndex in ipairs({
      1,
      10,
      19
    }) do
      if TargetCount < TargetIndex then
        Level.cells[CellIndex].content = {type = "Snow", hp = 5}
      end
    end
    local Sparse = Match3Session.New(Level, Catalog)
    local SparseBefore = Sparse:Snapshot()
    local SparseResult = Sparse:Command({
      kind = "item",
      item = "Hammer",
      r = 4,
      c = 4
    })
    if not SparseResult.ok then
      return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local SparsePacket = Match3PresentationPlan.Build(Sparse.board, SparseBefore, SparseResult.trace, Config, "sparse", 1)
    if #FindEffects(SparsePacket, "RoostFlight") ~= TargetCount or 1 ~= #FindEffects(SparsePacket, "RoostHatch") then
      return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local PairLevel = Match3Util.Copy(Match3RoostDemoLevel)
  PairLevel.cells[25].content.hp = 1
  PairLevel.cells[25].content.throwCount = 1
  PairLevel.cells[32].content = {
    type = "Roost",
    hp = 1,
    throwCount = 3
  }
  for _, CellIndex in ipairs({
    29,
    38,
    47
  }) do
    PairLevel.cells[CellIndex].content = {type = "Animal", color = 2}
  end
  local Pair = Match3Session.New(PairLevel, Catalog)
  local PairBefore = Pair:Snapshot()
  local PairResult = Pair:Command({
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 4
  })
  if not PairResult.ok then
    return Match3Failure.Reject(PairResult.reason)
  end
  local PairFlights = FindEffects(Match3PresentationPlan.Build(Pair.board, PairBefore, PairResult.trace, Config, "pair", 1), "RoostFlight")
  if 3 ~= #PairFlights then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for FlightIndex, Flight in ipairs(PairFlights) do
    Match3Harness.Eq(Flight.position, 1 == FlightIndex and {3.5, 3.5} or {3.5, 4.5})
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
  Match3Harness.Eq(Match3Util.Encode(Result.trace), TraceBytes)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local WithoutTrace, PlainResult = Match3CommandExecutor.Execute(Before, {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }, Catalog, false)
  if not PlainResult.ok or not not PlainResult.trace then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board)
  local BrokenTrace = Match3Util.Copy(Result.trace)
  for _, Record in ipairs(BrokenTrace.Records) do
    if "transform" == Record.Kind and "Roost" == Record.Details.BindingId then
      Record.Details.SourceEntityId = nil
    end
  end
  if Match3Failure.Try(Match3PresentationPlan.Build, Session.board, Before, BrokenTrace, Config, "bad", 1) then
    return Match3Failure.Reject("Tests/Match3RoostFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        RoostFlight = {ImpactNormalizedTime = 0.5}
      }
    },
    {
      Effects = {
        RoostFlight = {
          Layer = "ScreenEffects"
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
            FlightEffectId = "RoostFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Roost = {
            ActivateEffectId = "RoostFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Roost = {
            HitEffectId = "RoostFlight"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\233\148\153\232\175\175\233\163\158\232\161\140\229\174\154\228\189\141/\231\187\145\229\174\154\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3Failure.Expose(Match3RoostFlightPresentationTests)
