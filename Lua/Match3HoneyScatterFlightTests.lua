local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3HoneyProductionDemoLevel = require(Match3ModulePath .. "Data/Match3HoneyProductionDemoLevel")
local Match3HoneyScatterFlightTests = {}
local BottleCommand = {
  kind = "item",
  item = "Hammer",
  r = 4,
  c = 4
}

local function FindEffects(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

local function AssertCausality(Before, Result, Packet, ExpectedCount)
  local SourcePositions, SourceDeaths, SpawnRecords = {}, {}, {}
  for _, Cell in ipairs(Before.cells) do
    if Cell.content and Cell.content.type == "HoneyBottle" then
      SourcePositions[Cell.content.id] = {
        Cell.c - 0.5,
        Cell.r - 0.5
      }
    end
  end
  for _, Node in ipairs(Packet.nodes) do
    if SourcePositions[Node.entityId] and Node.death then
      SourceDeaths[Node.entityId] = math.max(SourceDeaths[Node.entityId] or 0, Node.death)
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and Record.Details.Source == "scatter" then
      if Record.Details.BindingKind ~= "entity" or "HoneyBottle" ~= Record.Details.BindingId then
        return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      SpawnRecords[#SpawnRecords + 1] = Record
    end
  end
  local Flights, Spawns = FindEffects(Packet, "HoneyBottleFlight"), FindEffects(Packet, "HoneySpawn")
  if #SpawnRecords ~= ExpectedCount or #Flights ~= ExpectedCount or #Spawns ~= ExpectedCount then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for RecordIndex, Record in ipairs(SpawnRecords) do
    local Details = Record.Details
    local Flight, Spawn = Flights[RecordIndex], Spawns[RecordIndex]
    local SourcePosition = SourcePositions[Details.SourceEntityId]
    local SourceDeath = SourceDeaths[Details.SourceEntityId]
    if not SourcePosition or not SourceDeath then
      return Match3Failure.Reject("\232\156\130\232\156\156\230\149\163\229\184\131\231\188\186\229\176\145\231\156\159\229\174\158\230\157\165\230\186\144\228\189\141\231\189\174\230\136\150\233\128\128\229\135\186\230\151\182\229\136\187")
    end
    Match3Harness.Eq(Flight.position, SourcePosition)
    Match3Harness.Eq(Flight.targetPosition, {
      Details.State.Column - 0.5,
      Details.State.Row - 0.5
    })
    if not (Flight.delay >= SourceDeath - 1.0E-6) then
      return Match3Failure.Reject("\229\183\178\233\128\128\229\135\186\230\157\165\230\186\144\228\185\159\229\191\133\233\161\187\231\173\137\231\160\180\231\162\142\229\174\140\230\136\144\239\188\140\228\184\141\232\131\189\228\187\142\228\187\141\229\143\175\232\167\129\231\154\132\231\189\144\228\189\147\230\143\144\229\137\141\229\143\145\229\176\132")
    end
    local Arrival = Flight.delay + Flight.duration
    if not (math.abs(Spawn.delay - Arrival) < 1.0E-6) then
      return Match3Failure.Reject("\232\144\189\231\130\185\229\143\141\233\166\136\230\142\165\231\187\173\230\156\172\230\157\161\229\174\158\233\153\133\233\163\158\232\161\140\239\188\140\228\184\141\231\173\137\229\190\133\229\133\182\228\187\150\230\157\165\230\186\144")
    end
    local bFoundNode = false
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == Details.State.Entity.id then
        if not (Node.birth >= Arrival + Spawn.duration * Spawn.impact - 1.0E-6) then
          return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        bFoundNode = true
      end
    end
    if not bFoundNode then
      return Match3Failure.Reject("\230\175\143\230\157\161\230\136\144\229\138\159\230\149\163\229\184\131\233\131\189\230\156\137\231\139\172\231\171\139\229\135\186\231\148\159\229\175\191\229\145\189")
    end
  end
end

function Match3HoneyScatterFlightTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        MergeWindowSeconds = 0,
        Bindings = {
          produce = {AudioID = 1001}
        }
      }
    }
  })
  local Session = Match3Session.New(Match3HoneyProductionDemoLevel, Catalog)
  local Before, Result, Packet
  for HitIndex = 1, 3 do
    Before = Session:Snapshot()
    Result = Session:Command(BottleCommand)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "honey-flight", HitIndex)
    if HitIndex < 3 and 0 ~= #FindEffects(Packet, "HoneyBottleFlight") then
      return Match3Failure.Reject("\230\156\170\230\187\161\232\147\132\231\167\175\228\184\141\232\131\189\231\148\187\229\129\135\230\138\149\230\148\190")
    end
  end
  AssertCausality(Before, Result, Packet, 3)
  local BoardBytes, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
  local Arrivals = {}
  for _, Spawn in ipairs(FindEffects(Packet, "HoneySpawn")) do
    Arrivals[#Arrivals + 1] = Spawn.delay + Spawn.duration * Spawn.impact
  end
  local AudioCount = 0
  for _, Marker in ipairs(Packet.markers) do
    if 1001 == Marker.audioId then
      AudioCount = AudioCount + 1
      if not (math.abs(Marker.time - Arrivals[AudioCount]) < 1.0E-6) then
        return Match3Failure.Reject("produce\229\163\176\233\159\179\229\191\133\233\161\187\232\183\159\233\154\143\229\174\158\233\153\133\229\135\186\231\148\159\229\145\189\228\184\173\239\188\140\228\184\141\232\131\189\229\156\168\233\128\187\232\190\145\230\149\163\229\184\131\230\136\150\232\181\183\233\163\158\230\151\182\229\147\141")
      end
    end
  end
  if 3 ~= AudioCount then
    return Match3Failure.Reject("\229\133\179\233\151\173\229\144\136\229\185\182\229\144\142\230\175\143\228\184\170\231\156\159\229\174\158\229\135\186\231\148\159\233\131\189\230\156\137\228\184\128\228\184\170\229\163\176\233\159\179\230\160\135\232\174\176\239\188\155\228\184\141\232\182\179\228\191\161\231\148\168\230\151\160produce\233\159\179")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        HoneyBottleFlight = {bEnabled = false}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          HoneyBottle = {FlightEffectId = ""}
        }
      }
    }
  }) do
    local Disabled = Match3ConfigLoader.Load({LevelOverrides = Overrides})
    local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "off", 1)
    if 0 ~= #FindEffects(Basic, "HoneyBottleFlight") or 3 ~= #FindEffects(Basic, "HoneySpawn") then
      return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Basic.duration < Packet.duration) then
      return Match3Failure.Reject("\229\133\179\233\151\173\233\163\158\232\161\140\228\184\141\231\149\153\228\184\139\228\184\141\229\143\175\232\167\129\231\173\137\229\190\133")
    end
  end
  local FlightOnly = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        HoneySpawn = {bEnabled = false}
      }
    }
  })
  local FlightOnlyPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, FlightOnly, "flight-only", 1)
  local FlightOnlyEnd = FindEffects(FlightOnlyPacket, "HoneyBottleFlight")[1]
  FlightOnlyEnd = FlightOnlyEnd.delay + FlightOnlyEnd.duration
  if 0 ~= #FindEffects(FlightOnlyPacket, "HoneySpawn") then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SpawnIds = {}
  for _, Event in ipairs(Result.events) do
    if Event.kind == "spawned" then
      SpawnIds[Event.id] = true
    end
  end
  local CheckedBirths = 0
  for _, Node in ipairs(FlightOnlyPacket.nodes) do
    if SpawnIds[Node.entityId] then
      if not (FlightOnlyEnd <= Node.birth) then
        return Match3Failure.Reject("\229\133\179\233\151\173\232\144\189\231\130\185\232\163\133\233\165\176\228\184\141\232\131\189\232\174\169\231\156\159\229\174\158\232\156\130\232\156\156\230\151\169\228\186\142\229\136\176\232\190\190")
      end
      CheckedBirths = CheckedBirths + 1
    end
  end
  if 3 ~= CheckedBirths then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Zero = Match3Util.Copy(Config)
  Zero.MaxEffectInstances = 0
  local ZeroPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Zero, "zero", 1)
  if not (0 == #ZeroPacket.effects and #ZeroPacket.tracks > 0) or not (ZeroPacket.duration < Packet.duration) then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local PartialConfig = Match3Util.Copy(Config)
  PartialConfig.MaxEffectInstances = 4
  local Partial = Match3PresentationPlan.Build(Session.board, Before, Result.trace, PartialConfig, "partial", 1)
  local PartialFlights = FindEffects(Partial, "HoneyBottleFlight")
  if 4 ~= #Partial.effects or 1 ~= #PartialFlights then
    return Match3Failure.Reject("\233\131\168\229\136\134\233\162\132\231\174\151\229\143\170\228\184\186\229\174\158\233\153\133\232\142\183\233\133\141\231\155\174\230\160\135\229\136\155\229\187\186\233\163\158\232\161\140")
  end
  local PartialArrival = PartialFlights[1].delay + PartialFlights[1].duration
  local bHasImmediateFallback = false
  for _, Node in ipairs(Partial.nodes) do
    if SpawnIds[Node.entityId] and PartialArrival > Node.birth then
      bHasImmediateFallback = true
    end
  end
  if not bHasImmediateFallback then
    return Match3Failure.Reject("\230\156\170\232\142\183\233\133\141\233\163\158\232\161\140\231\154\132\231\155\174\230\160\135\228\184\141\232\131\189\232\162\171\232\191\171\231\173\137\229\190\133\229\136\171\230\160\188\232\163\133\233\165\176")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        HoneyBottleFlight = {
          WidgetResourceId = "Match3.Effect.BombExplosion",
          DurationSeconds = 0.6,
          FlightCurve = "Linear",
          FlightArcHeightCells = 0,
          FlightTint = {
            1,
            0.3,
            0.2,
            1
          }
        }
      }
    }
  })
  local Replaced = FindEffects(Match3PresentationPlan.Build(Session.board, Before, Result.trace, Replacement, "replace", 1), "HoneyBottleFlight")
  if 3 ~= #Replaced or "Match3.Effect.BombExplosion" ~= Replaced[1].resource or Replaced[1].duration ~= 0.6 or "Linear" ~= Replaced[1].travelCurve or 0 ~= Replaced[1].arcHeightCells then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Replaced[1].tint, {
    1,
    0.3,
    0.2,
    1
  })
  local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({"Material", "UMG"}) do
    local Style = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    local StyleOverrides = {}
    for _, TypeId in ipairs({
      "Honey",
      "HoneyBottle"
    }) do
      StyleOverrides["Obstacle." .. TypeId] = {
        Renderer = Renderer,
        ResourceId = Style.ResourceId,
        Widget = Match3Util.Copy(Style.Widget),
        Material = Match3Util.Copy(Style.Material)
      }
    end
    local RendererConfig = Match3ConfigLoader.Load({
      LevelOverrides = {ObstacleStyles = StyleOverrides}
    })
    local RendererPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, RendererConfig, Renderer, 1)
    AssertCausality(Before, Result, RendererPacket, 3)
  end
  for _, HostCount in ipairs({0, 1}) do
    local Level = Match3Util.Copy(Match3HoneyProductionDemoLevel)
    Level.cells[25].content.hp = 1
    for HostIndex, CellIndex in ipairs({
      1,
      10,
      19
    }) do
      if HostCount < HostIndex then
        Level.cells[CellIndex].content = {type = "Snow", hp = 5}
      end
    end
    local Limited = Match3Session.New(Level, Catalog)
    local LimitedBefore = Limited:Snapshot()
    local LimitedResult = Limited:Command(BottleCommand)
    if not LimitedResult.ok then
      return Match3Failure.Reject(LimitedResult.reason)
    end
    local LimitedPacket = Match3PresentationPlan.Build(Limited.board, LimitedBefore, LimitedResult.trace, Config, "limited", 1)
    AssertCausality(LimitedBefore, LimitedResult, LimitedPacket, HostCount)
  end
  local PairLevel = Match3Util.Copy(Match3HoneyProductionDemoLevel)
  PairLevel.cells[25].content.hp, PairLevel.cells[25].content.honeys = 1, 1
  PairLevel.cells[27].content = {
    type = "HoneyBottle",
    hp = 1,
    honeys = 2
  }
  local Pair = Match3Session.New(PairLevel, Catalog)
  local PairBefore = Pair:Snapshot()
  local PairResult = Pair:Command({
    kind = "item",
    item = "RocketH",
    r = 4,
    c = 1
  })
  if not PairResult.ok then
    return Match3Failure.Reject(PairResult.reason)
  end
  local PairPacket = Match3PresentationPlan.Build(Pair.board, PairBefore, PairResult.trace, Config, "pair", 1)
  AssertCausality(PairBefore, PairResult, PairPacket, 3)
  local PairFlights = FindEffects(PairPacket, "HoneyBottleFlight")
  if PairFlights[1].position[1] ~= 3.5 or PairFlights[2].position[1] ~= 5.5 or PairFlights[3].position[1] ~= 5.5 then
    return Match3Failure.Reject("\229\144\142\228\184\128\228\184\170\231\189\144\229\173\144\229\191\133\233\161\187\228\189\191\231\148\168\232\135\170\229\183\177\231\154\132\229\142\134\229\143\178\233\135\138\230\148\190\230\160\188\239\188\140\228\184\141\229\164\141\231\148\168\231\172\172\228\184\128\228\184\170\230\186\144")
  end
  local Broken = Match3Util.Copy(Result.trace)
  for _, Record in ipairs(Broken.Records) do
    if Record.Kind == "entityFeedback" and Record.Details.Source == "scatter" then
      Record.Details.SourceEntityId = 999999
    end
  end
  if Match3Failure.Try(Match3PresentationPlan.Build, Session.board, Before, Broken, Config, "broken", 1) then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        HoneyBottleFlight = {ImpactNormalizedTime = 0.5}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          HoneyBottle = {
            FlightEffectId = "MissileFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          HoneyBottle = {
            ActivateEffectId = "HoneyBottleFlight"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\233\148\153\232\175\175\229\174\154\228\189\141/\229\145\189\228\184\173/\231\187\145\229\174\154\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157")
    end
  end
  local PlainBoard, PlainResult = Match3CommandExecutor.Execute(Before, BottleCommand, Catalog, false)
  if not PlainResult.ok or not not PlainResult.trace then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(PlainBoard), BoardBytes)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  if Match3Util.Encode(Result.trace) ~= TraceBytes or Match3Util.Encode(Session.board) ~= BoardBytes then
    return Match3Failure.Reject("Tests/Match3HoneyScatterFlightTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3HoneyScatterFlightTests)
