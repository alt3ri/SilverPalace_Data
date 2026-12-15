local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3VenomSourcesDemoLevel = require(Match3ModulePath .. "Data/Match3VenomSourcesDemoLevel")
local Match3VenomSpreadPresentationTests = {}
local FirstSwap = {
  kind = "swap",
  r = 1,
  c = 2,
  tr = 2,
  tc = 2
}
local SecondSwap = {
  kind = "swap",
  r = 1,
  c = 6,
  tr = 2,
  tc = 6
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

local function FindSpread(Result)
  local Found
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and Record.Details.Source == "spread" then
      if Found then
        return Match3Failure.Reject("\229\133\168\231\155\152\230\138\149\230\175\146\228\184\141\229\186\148\230\140\137\230\157\165\230\186\144\230\149\176\233\135\143\233\135\141\229\164\141")
      end
      Found = Record
    end
  end
  return Found
end

function Match3VenomSpreadPresentationTests.Run(Catalog)
  local Session = Match3Session.New(Match3VenomSourcesDemoLevel, Catalog)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        Bindings = {
          spread = {AudioID = 1001}
        }
      }
    }
  })
  local Before = Session:Snapshot()
  local Result = Session:Command(FirstSwap)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Spread = FindSpread(Result)
  if not Spread then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Spread.Details.SourceEntityId ~= Before.cells[32].content.id or Spread.Details.BindingId ~= "Octopus" then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[33].content.type ~= "Venom" or Session.board.cells[30].content.type ~= "Animal" then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "venom-source", 1)
  local Flight = FindEffects(Packet, "OctopusSpreadFlight")[1]
  if not Flight then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Spawn = FindEffects(Packet, "VenomSpawn")[1]
  if not Spawn then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #FindEffects(Packet, "OctopusSpreadFlight") or 0 ~= #FindEffects(Packet, "VenomSpreadFlight") then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Flight.position, {3.5, 4.5})
  Match3Harness.Eq(Flight.targetPosition, {4.5, 4.5})
  local Arrival = Flight.delay + Flight.duration
  if not (math.abs(Spawn.delay - Arrival) < 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Impact = Spawn.delay + Spawn.duration * Spawn.impact
  local NewId = Session.board.cells[33].content.id
  local bFoundBirth, bFoundSound = false, false
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == NewId then
      if not (Node.birth >= Impact - 1.0E-6) then
        return Match3Failure.Reject("\230\138\149\230\175\146\231\155\174\230\160\135\228\184\141\232\131\189\229\156\168\229\136\176\232\190\190/\229\135\186\231\148\159\229\145\189\228\184\173\229\137\141\230\152\190\231\164\186")
      end
      bFoundBirth = true
    end
  end
  for _, Marker in ipairs(Packet.markers) do
    if 1001 == Marker.audioId then
      if not (math.abs(Marker.time - Impact) < 1.0E-6) then
        return Match3Failure.Reject("spread\229\163\176\233\159\179\229\191\133\233\161\187\232\183\159\233\154\143\229\174\158\233\153\133\231\155\174\230\160\135\229\135\186\231\148\159\229\145\189\228\184\173")
      end
      bFoundSound = true
    end
  end
  if not bFoundBirth or not bFoundSound then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SecondBefore = Session:Snapshot()
  local SecondResult = Session:Command(SecondSwap)
  if not SecondResult.ok then
    return Match3Failure.Reject(SecondResult.reason)
  end
  local SecondSpread = FindSpread(SecondResult)
  if not SecondSpread then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if SecondSpread.Details.BindingId ~= "Venom" or SecondSpread.Details.SourceEntityId ~= Before.cells[46].content.id then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SecondPacket = Match3PresentationPlan.Build(Session.board, SecondBefore, SecondResult.trace, Config, "venom-source", 2)
  local SecondFlight = FindEffects(SecondPacket, "VenomSpreadFlight")[1]
  if not SecondFlight then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(SecondFlight.position, {3.5, 6.5})
  Match3Harness.Eq(SecondFlight.targetPosition, {4.5, 6.5})
  if 0 ~= #FindEffects(SecondPacket, "OctopusSpreadFlight") then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        OctopusSpreadFlight = {bEnabled = false}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Octopus = {FlightEffectId = ""}
        }
      }
    }
  }) do
    local Disabled = Match3ConfigLoader.Load({LevelOverrides = Overrides})
    local Basic = Match3PresentationPlan.Build(SecondBefore, Before, Result.trace, Disabled, "disabled", 1)
    if 0 ~= #FindEffects(Basic, "OctopusSpreadFlight") or 1 ~= #FindEffects(Basic, "VenomSpawn") then
      return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Arrival > FindEffects(Basic, "VenomSpawn")[1].delay) or not (Basic.duration < Packet.duration) then
      return Match3Failure.Reject("\229\133\179\233\151\173\230\157\165\230\186\144\232\163\133\233\165\176\228\184\141\232\131\189\231\149\153\228\184\139\233\163\158\232\161\140\231\169\186\231\173\137")
    end
  end
  local NoSpawn = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        VenomSpawn = {bEnabled = false}
      }
    }
  })
  local FlightOnly = Match3PresentationPlan.Build(SecondBefore, Before, Result.trace, NoSpawn, "flight-only", 1)
  local FlightOnlyArrival = FindEffects(FlightOnly, "OctopusSpreadFlight")[1]
  FlightOnlyArrival = FlightOnlyArrival.delay + FlightOnlyArrival.duration
  if 0 ~= #FindEffects(FlightOnly, "VenomSpawn") then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Node in ipairs(FlightOnly.nodes) do
    if Node.entityId == NewId and not (Node.birth >= FlightOnlyArrival - 1.0E-6) then
      return Match3Failure.Reject("\229\133\179\233\151\173\232\144\189\231\130\185\232\163\133\233\165\176\228\187\141\233\161\187\231\173\137\229\190\133\229\174\158\233\153\133\233\163\158\232\161\140\229\136\176\232\190\190")
    end
  end
  local Zero = Match3Util.Copy(Config)
  Zero.MaxEffectInstances = 0
  local ZeroPacket = Match3PresentationPlan.Build(SecondBefore, Before, Result.trace, Zero, "zero", 1)
  if not (0 == #ZeroPacket.effects and #ZeroPacket.tracks > 0) or not (ZeroPacket.duration < Packet.duration) then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        OctopusSpreadFlight = {
          DurationSeconds = 0.6,
          WidgetResourceId = "Match3.Effect.BombExplosion",
          FlightCurve = "Linear",
          FlightArcHeightCells = 0,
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
  local Replaced = FindEffects(Match3PresentationPlan.Build(SecondBefore, Before, Result.trace, Replacement, "replace", 1), "OctopusSpreadFlight")[1]
  if "Match3.Effect.BombExplosion" ~= Replaced.resource or Replaced.duration ~= 0.6 or "Linear" ~= Replaced.travelCurve then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Replaced.tint, {
    0.2,
    1,
    0.2,
    1
  })
  local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local StyleOverrides = {}
    if "Sprite" ~= Renderer then
      local Reference = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
      for _, StyleId in ipairs({
        "Obstacle.Octopus",
        "Obstacle.Octopus.Frozen"
      }) do
        StyleOverrides[StyleId] = {
          Renderer = Renderer,
          ResourceId = Reference.ResourceId,
          Widget = Match3Util.Copy(Reference.Widget),
          Material = Match3Util.Copy(Reference.Material)
        }
      end
    end
    local RendererConfig = Match3ConfigLoader.Load({
      LevelOverrides = {ObstacleStyles = StyleOverrides}
    })
    local Snapshot = Match3PresentationPlan.Build(Before, nil, nil, RendererConfig, Renderer, 0)
    local Labels = {}
    for _, Node in ipairs(Snapshot.nodes) do
      Labels[Node.entityId] = Node
    end
    if "Obstacle.Octopus.Frozen" ~= Labels[Before.cells[29].content.id].styleSource then
      return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Labels[Before.cells[29].content.id].label ~= "\229\134\187\231\171\160" or Labels[Before.cells[29].content.id].renderer ~= Renderer then
      return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if "Obstacle.Octopus" ~= Labels[Before.cells[32].content.id].styleSource then
      return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3StyleResolver.BuildPreparationStyles(RendererConfig)["Obstacle.Octopus.Frozen"] then
      return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local TieBoard = Match3Harness.Board(1, 3, {
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Octopus"}
    }
  })
  local TieRequest = Catalog.Get("Abilities", "Spread").Build(Match3Harness.Context(TieBoard, Catalog), "Venom", "venomSource")[1]
  if 1 ~= #TieRequest.candidates or TieRequest.origins["1,2"].id ~= TieBoard.cells[1].content.id then
    return Match3Failure.Reject("\229\133\177\233\130\187\231\155\174\230\160\135\229\191\133\233\161\187\231\161\174\229\174\154\230\128\167\229\189\146\229\177\158\233\166\150\228\184\170\231\155\184\233\130\187\230\186\144\239\188\140\228\184\141\229\164\154\230\182\136\232\128\151\228\184\128\230\172\161\230\157\165\230\186\144\233\154\143\230\156\186")
  end
  for _, Variant in ipairs({
    "FrozenOnly",
    "NoTarget",
    "Item",
    "ClearVenom"
  }) do
    local Level = Match3Util.Copy(Match3VenomSourcesDemoLevel)
    if "FrozenOnly" == Variant then
      Level.cells[32].content.frozen = true
      Level.cells[46].content = {type = "Snow", hp = 5}
    elseif "NoTarget" == Variant then
      Level.cells[33].content = {type = "Snow", hp = 5}
      Level.cells[47].content = {type = "Snow", hp = 5}
    elseif "ClearVenom" == Variant then
      Level.cells[8].content = {type = "Venom", hp = 1}
    end
    local Quiet = Match3Session.New(Level, Catalog)
    local QuietResult = Quiet:Command("Item" == Variant and {
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 7
    } or FirstSwap)
    if not QuietResult.ok then
      return Match3Failure.Reject(QuietResult.reason)
    end
    if FindSpread(QuietResult) then
      return Match3Failure.Reject("\229\134\187\231\187\147/\230\151\160\229\144\136\230\179\149\231\155\174\230\160\135/\233\129\147\229\133\183/\230\184\133\230\175\146\230\138\145\229\136\182\228\184\141\229\186\148\228\186\167\231\148\159\230\138\149\230\175\146\230\157\165\230\186\144\230\136\150\233\163\158\232\161\140")
    end
  end
  local PlainBoard, PlainResult = Match3CommandExecutor.Execute(Before, FirstSwap, Catalog, false)
  if not PlainResult.ok or not not PlainResult.trace then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(PlainBoard, SecondBefore)
  Match3Harness.Eq(Match3Util.Encode(SecondBefore), Authority)
  Match3Harness.Eq(Match3Util.Encode(Result.trace), TraceBytes)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Broken = Match3Util.Copy(Result.trace)
  for _, Record in ipairs(Broken.Records) do
    if Record.Kind == "entityFeedback" and "spread" == Record.Details.Source then
      Record.Details.SourceEntityId = Before.cells[29].content.id + 100000
    end
  end
  if Match3Failure.Try(Match3PresentationPlan.Build, SecondBefore, Before, Broken, Config, "broken", 1) then
    return Match3Failure.Reject("Tests/Match3VenomSpreadPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Effects = {
        OctopusSpreadFlight = {ImpactNormalizedTime = 0.5}
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Venom = {
            FlightEffectId = "MissileFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          Octopus = {
            ActivateEffectId = "VenomSpreadFlight"
          }
        }
      }
    },
    {
      ObstacleStyles = {
        ["Obstacle.Octopus.Frozen"] = {EntityType = "Venom"}
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\229\157\143\233\163\158\232\161\140/\229\167\191\230\128\129\231\187\145\229\174\154\229\191\133\233\161\187\229\174\154\228\189\141\229\185\182\230\139\146\231\187\157")
    end
  end
  local OriginalResolve, bWritten = Match3GravityResolver.Resolve, false
  
  function Match3GravityResolver.Resolve(Board, CurrentCatalog, RuleContext)
    if Board.cells[33].content and Board.cells[33].content.type == "Venom" then
      bWritten = true
      return Match3Failure.Reject("VenomSpreadPostWriteFailure")
    end
    return OriginalResolve(Board, CurrentCatalog, RuleContext)
  end
  
  local bCalled, NextBoard, Failed = Match3Failure.Try(Match3CommandExecutor.Execute, Before, FirstSwap, Catalog)
  Match3GravityResolver.Resolve = OriginalResolve
  if not (bCalled and bWritten) or Failed.ok or not not Failed.trace then
    return Match3Failure.Reject("\229\191\133\233\161\187\229\156\168\230\138\149\230\175\146/\233\154\143\230\156\186\229\183\178\229\134\153\229\133\165\229\144\142\230\149\133\233\154\156\229\185\182\229\155\158\230\187\154")
  end
  Match3Harness.Eq(NextBoard, Before)
end

return Match3Failure.Expose(Match3VenomSpreadPresentationTests)
