local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3MagicStoneFlightScenario")
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MagicStoneFixtures")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MagicStoneFlightPresentationTests = {}

local function FindEffects(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

local function Execute(Catalog, Kind, Config)
  local Level, Command = Match3Scenario.Build(Kind)
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "MagicStoneFlightTests", 1)
  return Session, Before, Result, Packet
end

local function VerifyAttackPaths(Before, Result, Packet)
  local Flights = FindEffects(Packet, "MagicStoneFlight")
  local Impacts = FindEffects(Packet, "MagicStoneRelease")
  local Hammer = FindEffects(Packet, "BombExplosion")[1]
  local ParentHammerImpact = Hammer.delay + Hammer.duration * Hammer.impact
  local FlightIndex, AttackCount, AttackImpacts, FirstTargetImpacts = 0, 0, {}, {}
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingId == "MagicStone" then
      local Details = Record.Details
      AttackCount = AttackCount + 1
      local First = Flights[FlightIndex + 1]
      if not First then
        return Match3Failure.Reject("\229\174\158\233\153\133\230\148\187\229\135\187\228\184\141\232\131\189\231\188\186\229\176\145\228\188\160\230\146\173\229\174\158\228\190\139")
      end
      local Arrival = First.delay + First.duration
      local Impact = Arrival + Impacts[FlightIndex + 1].duration * Impacts[FlightIndex + 1].impact
      if not (First.delay >= (AttackImpacts[Details.ParentAttackId] or ParentHammerImpact) - 1.0E-6) then
        return Match3Failure.Reject("\229\173\144\231\159\179\233\135\138\230\148\190\228\184\141\232\131\189\229\133\136\228\186\142\231\156\159\229\174\158\231\136\182\230\148\187\229\135\187\229\145\189\228\184\173")
      end
      AttackImpacts[Details.AttackId] = Impact
      for _, Cell in ipairs(Details.Cells) do
        FlightIndex = FlightIndex + 1
        local Flight, TargetImpact = Flights[FlightIndex], Impacts[FlightIndex]
        Match3Harness.Eq(Flight.position, {
          Details.Origin.c - 0.5,
          Details.Origin.r - 0.5
        })
        Match3Harness.Eq(Flight.targetPosition, {
          Cell.c - 0.5,
          Cell.r - 0.5
        })
        if Flight.delay ~= First.delay or not (math.abs(TargetImpact.delay - Arrival) < 1.0E-6) then
          return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 0 ~= Flight.arcHeightCells then
          return Match3Failure.Reject("\233\187\152\232\174\164\230\150\185\229\144\145\228\188\160\230\146\173\228\184\141\230\139\177\229\135\186\233\162\157\229\164\150\229\188\167\231\186\191")
        end
        local Entity = Before.cells[(Cell.r - 1) * Before.cols + Cell.c].content
        if Entity and Entity.type == "Snow" and not FirstTargetImpacts[Entity.id] then
          FirstTargetImpacts[Entity.id] = Impact
        end
      end
    end
  end
  if FlightIndex ~= #Flights or #Flights ~= #Impacts or not (AttackCount > 0) then
    return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for EntityId, Impact in pairs(FirstTargetImpacts) do
    local FirstBirth
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == EntityId and Node.birth > 0 then
        FirstBirth = math.min(FirstBirth or Node.birth, Node.birth)
      end
    end
    if not FirstBirth or not (FirstBirth >= Impact - 1.0E-6) then
      return Match3Failure.Reject("\229\143\151\229\135\187\230\141\162\231\154\174\228\184\141\232\131\189\230\151\169\228\186\142\232\175\165\229\174\158\228\189\147\231\172\172\228\184\128\230\172\161\231\156\159\229\174\158\228\188\160\230\146\173\229\145\189\228\184\173")
    end
  end
  return AttackCount
end

function Match3MagicStoneFlightPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local ExpectedPositions = {
    Up = {
      {2, 2},
      {2, 3},
      {2, 4},
      {2, 5},
      {2, 6},
      {3, 3},
      {3, 4},
      {3, 5},
      {4, 4}
    },
    Right = {
      {2, 6},
      {3, 5},
      {3, 6},
      {4, 4},
      {4, 5},
      {4, 6},
      {5, 5},
      {5, 6},
      {6, 6}
    },
    Down = {
      {4, 4},
      {5, 3},
      {5, 4},
      {5, 5},
      {6, 2},
      {6, 3},
      {6, 4},
      {6, 5},
      {6, 6}
    },
    Left = {
      {2, 2},
      {3, 2},
      {3, 3},
      {4, 2},
      {4, 3},
      {4, 4},
      {5, 2},
      {5, 3},
      {6, 2}
    },
    Clipped = {
      {1, 2},
      {1, 3},
      {2, 2}
    },
    SelfOnly = {
      {4, 4}
    }
  }
  for _, Kind in ipairs({
    "Up",
    "Right",
    "Down",
    "Left",
    "Clipped",
    "SelfOnly",
    "Ice",
    "Pair",
    "Chain"
  }) do
    local ScenarioConfig = Match3Util.Copy(Config)
    ScenarioConfig.MaxEffectInstances = 256
    local Session, Before, Result, Packet = Execute(Catalog, Kind, ScenarioConfig)
    local Authority, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
    local AttackCount = VerifyAttackPaths(Before, Result, Packet)
    if AttackCount ~= ("Pair" == Kind and 6 or 1) then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Flights = FindEffects(Packet, "MagicStoneFlight")
    if ExpectedPositions[Kind] then
      local Positions = {}
      for _, Flight in ipairs(Flights) do
        local RowIndex = math.tointeger(Flight.targetPosition[2] + 0.5)
        local ColumnIndex = math.tointeger(Flight.targetPosition[1] + 0.5)
        if not RowIndex or not ColumnIndex then
          return Match3Failure.Reject("\233\173\148\230\179\149\231\159\179\233\163\158\232\161\140\232\144\189\231\130\185\229\191\133\233\161\187\229\175\185\229\186\148\230\149\180\230\149\176\230\160\188\229\157\144\230\160\135")
        end
        Positions[#Positions + 1] = {RowIndex, ColumnIndex}
      end
      Match3Harness.Eq(Positions, ExpectedPositions[Kind], "\231\156\159\229\174\158\229\155\155\229\144\145/\231\169\186\230\180\158\232\163\129\229\137\170\231\154\132\231\155\174\230\160\135\233\155\134\229\144\136")
    end
    if "SelfOnly" == Kind then
      Match3Harness.Eq(Flights[1].position, Flights[1].targetPosition, "\232\135\170\232\186\171\230\160\188\230\152\175\230\156\137\230\149\136\230\148\187\229\135\187\239\188\140\230\156\172\230\160\188\232\132\137\229\134\178\228\184\141\231\188\150\233\128\160\232\191\156\231\171\175\231\155\174\230\160\135")
    elseif "Ice" == Kind then
      if Session.board.cells[25].content.id ~= Before.cells[25].content.id or 1 ~= Session.board.cells[25].content.hp or 1 ~= Session.board.cells[25].ground.hp then
        return Match3Failure.Reject("\230\157\165\230\186\144\232\186\171\228\187\189\229\133\141\228\188\164\228\184\141\231\173\137\228\186\142\230\149\180\230\160\188\229\133\141\231\150\171\239\188\140\233\148\164\229\135\187\228\184\142\233\135\138\230\148\190\229\144\132\229\164\132\231\144\134\231\156\159\229\174\158\229\134\176\229\177\130\228\184\128\230\172\161")
      end
    elseif "Chain" == Kind then
      local Explosions = FindEffects(Packet, "BombExplosion")
      local Impact = FindEffects(Packet, "MagicStoneRelease")[1]
      if 2 ~= #Explosions or not (Explosions[2].delay >= Impact.delay + Impact.duration * Impact.impact - 1.0E-6) then
        return Match3Failure.Reject("\231\130\184\229\188\185\229\173\144\230\148\187\229\135\187\229\191\133\233\161\187\231\173\137\230\157\165\230\186\144\228\188\160\230\146\173\229\146\140\231\136\134\231\130\185\229\145\189\228\184\173")
      end
    end
    local _, Command = Match3Scenario.Build(Kind)
    local QuietBoard, QuietResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not QuietResult.ok or not not QuietResult.trace then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(QuietBoard, Session.board, "Trace\229\188\128\229\133\179\228\184\141\230\148\185\229\143\152\232\140\131\229\155\180/\228\184\137\230\172\161\233\162\132\231\174\151/\233\154\143\230\156\186")
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
    Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "RebuildOnly", 2)
    if Match3Util.Encode(Session.board) ~= Authority or Match3Util.Encode(Result.trace) ~= TraceBytes then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Session, Before, Result, Packet = Execute(Catalog, "Up", Config)
  for _, Overrides in ipairs({
    {
      Effects = {
        MagicStoneFlight = {bEnabled = false}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          MagicStone = {FlightEffectId = ""}
        }
      }
    }
  }) do
    local Disabled = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({LevelOverrides = Overrides}), "NoMagicFlight", 1)
    if 0 ~= #FindEffects(Disabled, "MagicStoneFlight") or 9 ~= #FindEffects(Disabled, "MagicStoneRelease") then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Disabled.duration < Packet.duration) then
      return Match3Failure.Reject("\230\178\161\230\156\137\228\188\160\230\146\173\229\174\158\228\190\139\230\151\182\228\184\141\232\131\189\228\191\157\231\149\153\231\169\186\231\173\137")
    end
  end
  local OnlyFlight = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        MagicStoneRelease = {bEnabled = false}
      }
    }
  }), "FlightOnly", 1)
  if 9 ~= #FindEffects(OnlyFlight, "MagicStoneFlight") or 0 ~= #FindEffects(OnlyFlight, "MagicStoneRelease") then
    return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Budget in ipairs({
    0,
    1,
    2
  }) do
    local LimitedConfig = Match3Util.Copy(Config)
    LimitedConfig.MaxEffectInstances = Budget
    local Limited = Match3PresentationPlan.Build(Session.board, Before, Result.trace, LimitedConfig, "LimitedMagic", 1)
    if #Limited.effects ~= Budget or not (#Limited.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if #FindEffects(Limited, "MagicStoneFlight") ~= (2 == Budget and 1 or 0) then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local ReplacedConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        MagicStoneFlight = {
          WidgetResourceId = "Match3.Effect.BombExplosion",
          DurationSeconds = 0.6,
          FlightArcHeightCells = 0.4,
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
  local Changed = Match3PresentationPlan.Build(Session.board, Before, Result.trace, ReplacedConfig, "ChangedMagic", 1)
  local ChangedFlights = FindEffects(Changed, "MagicStoneFlight")
  if 9 ~= #ChangedFlights then
    return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Flight in ipairs(ChangedFlights) do
    if "Match3.Effect.BombExplosion" ~= Flight.resource or Flight.duration ~= 0.6 or 0.4 ~= Flight.arcHeightCells or "Linear" ~= Flight.travelCurve then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Flight.tint, {
      0.2,
      1,
      0.2,
      1
    })
  end
  local AudioConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        Bindings = {
          ["entity.MagicStone"] = {AudioID = 1001}
        }
      }
    }
  })
  local Audible = Match3PresentationPlan.Build(Session.board, Before, Result.trace, AudioConfig, "MagicAudio", 1)
  local FirstImpact = FindEffects(Audible, "MagicStoneRelease")[1]
  local AudioCount = 0
  for _, Marker in ipairs(Audible.markers) do
    if 1001 == Marker.audioId then
      if not (math.abs(Marker.time - FirstImpact.delay - FirstImpact.duration * FirstImpact.impact) < 1.0E-6) then
        return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      AudioCount = AudioCount + 1
    end
  end
  if 1 ~= AudioCount then
    return Match3Failure.Reject("\229\174\158\228\189\147\233\135\138\230\148\190\233\159\179\230\149\136\232\183\159\231\156\159\229\174\158\230\152\190\231\164\186\229\145\189\228\184\173\239\188\140\228\184\141\228\184\186\228\185\157\228\184\170\231\155\174\230\160\135\229\144\132\232\175\183\230\177\130\228\184\128\230\172\161")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        MagicStoneFlight = {
          Placement = "ActionTraceFlights"
        }
      }
    },
    {
      Effects = {
        MagicStoneFlight = {ImpactNormalizedTime = 0.5}
      }
    },
    {
      Effects = {
        MagicStoneFlight = {WidgetResourceId = "Missing"}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          MagicStone = {
            FlightEffectId = "MagicStoneRelease"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\233\157\158\230\179\149\232\181\132\230\186\144/\229\174\154\228\189\141/\229\145\189\228\184\173\231\187\145\229\174\154\228\184\141\232\131\189\233\157\153\233\187\152\229\191\189\231\149\165")
    end
  end
  local InvalidBefore = Session:Snapshot()
  local Invalid = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 0,
    c = 4
  })
  if Invalid.ok or not not Invalid.trace then
    return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session:Snapshot(), InvalidBefore)
  local Charging = Match3Session.New(Match3Fixtures.Level(3, 0), Catalog)
  for _ = 1, 2 do
    local ChargingBefore = Charging:Snapshot()
    local ChargeResult = Charging:Command({
      kind = "item",
      item = "Hammer",
      r = 4,
      c = 4
    })
    if not ChargeResult.ok then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local ChargePlan = Match3PresentationPlan.Build(Charging.board, ChargingBefore, ChargeResult.trace, Config, "Charging", 1)
    if 0 ~= #FindEffects(ChargePlan, "MagicStoneFlight") or 1 ~= #FindEffects(ChargePlan, "MagicStoneCharge") then
      return Match3Failure.Reject("Tests/Match3MagicStoneFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3MagicStoneFlightPresentationTests)
