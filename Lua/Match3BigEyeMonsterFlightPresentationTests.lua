local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFlightScenario")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BigEyeMonsterFlightPresentationTests = {}

local function Effects(Packet, EffectId)
  local Instances = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Instances[#Instances + 1] = Effect
    end
  end
  return Instances
end

local function ConversionTargets(Trace)
  local Targets, TargetIds = {}, {}
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "transform" and Record.Details.BindingKind == "entity" and Record.Details.BindingId == "BigEyeMonster" then
      if not Record.Details.SourceEntityId then
        return Match3Failure.Reject("\231\156\159\229\174\158\232\189\172\230\141\162\229\191\133\233\161\187\228\191\157\231\149\153\230\157\165\230\186\144\232\186\171\228\187\189")
      end
      for _, Change in ipairs(Record.Changes) do
        local State = Change.After
        if not State then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        local Key = State.Row .. "," .. State.Column
        if Targets[Key] then
          return Match3Failure.Reject("\229\144\140\228\184\128\231\156\159\229\174\158\231\155\174\230\160\135\228\184\141\232\131\189\232\162\171\228\184\164\228\184\170\230\157\165\230\186\144\232\166\134\231\155\150\232\189\172\230\141\162")
        end
        Targets[Key], TargetIds[Change.Id] = true, true
      end
    end
  end
  return Targets, TargetIds
end

function Match3BigEyeMonsterFlightPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        Bindings = {
          transform = {AudioID = 1001},
          ["entity.BigEyeMonster"] = {AudioID = 1002}
        }
      }
    }
  })
  local Counts = {
    Normal = 3,
    Remove = 3,
    Falling = 3,
    Pair = 6,
    NoTargets = 0,
    OneTarget = 1
  }
  for _, Kind in ipairs({
    "Normal",
    "Remove",
    "Falling",
    "Pair",
    "NoTargets",
    "OneTarget"
  }) do
    local Level, Command = Match3Scenario.Build(Kind)
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Authority, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
    local FullConfig = Match3Util.Copy(Config)
    FullConfig.MaxEffectInstances = 128
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, FullConfig, "big-eye-flight", 1)
    local Flights, Converts = Effects(Packet, "BigEyeMonsterFlight"), Effects(Packet, "BigEyeMonsterConvert")
    local Releases = Effects(Packet, "BigEyeMonsterRelease")
    if #Flights ~= Counts[Kind] or #Converts ~= Counts[Kind] or #Releases ~= ("Pair" == Kind and 2 or 1) then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local ActualTargets, TargetIds = ConversionTargets(Result.trace)
    local VisualTargets, Arrival = {}, 0
    for Index, Flight in ipairs(Flights) do
      local SourceRow = ("Falling" == Kind or "Pair" == Kind and Index > 3) and 5 or 4
      Match3Harness.Eq(Flight.position, {
        3.5,
        SourceRow - 0.5
      }, "\229\191\133\233\161\187\228\187\142\231\168\179\229\174\154\233\135\138\230\148\190\231\156\159\229\174\158\228\189\141\231\189\174\229\143\145\229\176\132")
      local Key = string.format("%d,%d", Flight.targetPosition[2] + 0.5, Flight.targetPosition[1] + 0.5)
      if not ActualTargets[Key] or not not VisualTargets[Key] then
        return Match3Failure.Reject("\229\143\170\232\131\189\229\175\185\229\174\158\233\153\133\230\136\144\229\138\159\232\189\172\230\141\162\230\160\188\231\148\159\230\136\144\228\184\128\230\172\161\233\163\158\232\161\140")
      end
      VisualTargets[Key] = true
      local SourceRelease
      for _, Release in ipairs(Releases) do
        if Release.position[1] == Flight.position[1] and Release.position[2] == Flight.position[2] then
          SourceRelease = Release
        end
      end
      if not SourceRelease or not (Flight.delay >= SourceRelease.delay + SourceRelease.duration - 1.0E-6) then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local EndTime = Flight.delay + Flight.duration
      Arrival = math.max(Arrival, EndTime)
      if Converts[Index].delay ~= EndTime then
        return Match3Failure.Reject("\233\163\158\232\161\140\231\187\147\230\157\159\229\144\142\230\137\141\229\188\128\229\167\139\231\155\174\230\160\135\232\163\133\233\165\176")
      end
      if "Remove" == Kind then
        for _, Node in ipairs(Packet.nodes) do
          if Node.entityId == Before.cells[25].content.id and not (Node.death <= Flight.delay + 1.0E-6) then
            return Match3Failure.Reject("\230\157\165\230\186\144\233\128\128\229\135\186\229\144\142\228\187\141\228\191\157\231\149\153\229\142\134\229\143\178\229\143\145\229\176\132\231\130\185")
          end
        end
      end
    end
    Match3Harness.Eq(VisualTargets, ActualTargets)
    local ConvertedVersions = {}
    for _, Node in ipairs(Packet.nodes) do
      if TargetIds[Node.entityId] and Node.birth > 0 then
        local HitTime
        for _, Convert in ipairs(Converts) do
          if Convert.position[1] == Node.cell[1] + 0.5 and Convert.position[2] == Node.cell[2] + 0.5 then
            HitTime = Convert.delay + Convert.duration * Convert.impact
          end
        end
        if not HitTime or not (Node.birth >= HitTime - 1.0E-6) then
          return Match3Failure.Reject("\231\137\185\230\174\138\230\150\176\230\160\183\229\188\143\228\184\141\229\190\151\230\151\169\228\186\142\233\163\158\232\161\140/\232\189\172\230\141\162\229\145\189\228\184\173")
        end
        if ConvertedVersions[Node.entityId] then
          return Match3Failure.Reject("\230\175\143\228\184\170\230\136\144\229\138\159\231\155\174\230\160\135\229\143\170\231\148\159\230\136\144\228\184\128\228\184\170\231\137\185\230\174\138\230\152\190\231\164\186\231\137\136\230\156\172")
        end
        ConvertedVersions[Node.entityId] = true
      end
    end
    Match3Harness.Eq(ConvertedVersions, TargetIds, "\230\137\128\230\156\137\230\136\144\229\138\159\231\155\174\230\160\135\229\157\135\233\161\187\229\174\158\233\153\133\233\170\140\232\175\129\230\150\176\231\137\185\230\174\138\229\135\186\231\148\159\239\188\140\228\184\141\229\133\129\232\174\184\231\169\186\230\150\173\232\168\128")
    for _, Child in ipairs(Effects(Packet, "ColumnClear")) do
      if ("Pair" ~= Kind or Child.delay > 0) and not (Child.delay >= Arrival - 1.0E-6) then
        return Match3Failure.Reject("\229\173\144\231\155\180\231\186\191\228\184\141\232\131\189\230\151\169\228\186\142\233\163\158\232\161\140\230\138\181\232\190\190")
      end
    end
    local SoundCount = 0
    for _, Marker in ipairs(Packet.markers) do
      if 1001 == Marker.audioId then
        SoundCount = SoundCount + 1
        local bAtImpact = false
        for _, Convert in ipairs(Converts) do
          bAtImpact = bAtImpact or math.abs(Marker.time - Convert.delay - Convert.duration * Convert.impact) < 1.0E-6
        end
        if not bAtImpact then
          return Match3Failure.Reject("\232\189\172\230\141\162\233\159\179\230\149\136\229\143\170\229\156\168\229\174\158\233\153\133\232\189\172\230\141\162\229\145\189\228\184\173\230\151\182\229\136\187\232\175\183\230\177\130")
        end
      end
      if 1002 == Marker.audioId then
        return Match3Failure.Reject("\232\189\172\230\141\162\228\184\141\230\152\175\229\174\158\228\189\147\228\188\164\229\174\179Attack\239\188\140\228\184\141\232\131\189\228\188\170\229\143\145entity.BigEyeMonster\230\148\187\229\135\187\229\163\176\233\159\179")
      end
    end
    if SoundCount ~= (#Flights > 0 and 1 or 0) then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if #Flights > 0 then
      for _, Override in ipairs({
        {
          Effects = {
            BigEyeMonsterFlight = {bEnabled = false}
          }
        },
        {
          Bindings = {
            EntityEffectBindings = {
              BigEyeMonster = {FlightEffectId = ""}
            }
          }
        }
      }) do
        local Disabled = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({LevelOverrides = Override}), "disabled", 1)
        if 0 ~= #Effects(Disabled, "BigEyeMonsterFlight") then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not (Effects(Disabled, "BigEyeMonsterConvert")[1].delay < Flights[1].delay + Flights[1].duration) then
          return Match3Failure.Reject("\229\133\179\233\151\173\230\136\150\232\167\163\231\187\145\229\191\133\233\161\187\229\142\187\230\142\137\233\163\158\232\161\140\228\190\157\232\181\150\239\188\140\228\184\141\231\149\153\231\169\186\231\173\137")
        end
      end
      local FlightOnly = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({
        LevelOverrides = {
          Effects = {
            BigEyeMonsterConvert = {bEnabled = false}
          }
        }
      }), "flight-only", 1)
      if #Effects(FlightOnly, "BigEyeMonsterFlight") ~= #Flights or 0 ~= #Effects(FlightOnly, "BigEyeMonsterConvert") then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    local QuietConfig = Match3Util.Copy(Config)
    QuietConfig.DecorationDensity = 0
    local Quiet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, QuietConfig, "quiet", 1)
    if not (0 == #Quiet.effects and #Quiet.tracks > 0) or not (Quiet.duration < Packet.duration) then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for Budget = 1, 6 do
      local LimitedConfig = Match3Util.Copy(Config)
      LimitedConfig.MaxEffectInstances = Budget
      local Limited = Match3PresentationPlan.Build(Session.board, Before, Result.trace, LimitedConfig, "limited", 1)
      if not (Budget >= #Limited.effects) or not (#Limited.tracks > 0) then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    local Plain, PlainResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not PlainResult.ok or PlainResult.trace ~= nil then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Plain, Session.board)
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog).board, Session.board)
    Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
    Match3Harness.Eq(Match3Util.Encode(Result.trace), TraceBytes)
  end
  for Color = 1, 6 do
    local Level, Command = Match3Scenario.Build("Normal")
    Level.cells[25].content.color = Color
    for _, Index in ipairs({
      1,
      10,
      19,
      29
    }) do
      Level.cells[Index].content.color = Color
    end
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Replaced = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          BigEyeMonsterFlight = {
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
          },
          BigEyeMonsterConvert = {
            WidgetResourceId = "Match3.Effect.ColumnClear",
            DurationSeconds = 0.4,
            ImpactNormalizedTime = 0.5
          }
        }
      }
    }), "replaced", 1)
    local Flights, Converts = Effects(Replaced, "BigEyeMonsterFlight"), Effects(Replaced, "BigEyeMonsterConvert")
    if 3 ~= #Flights or 3 ~= #Converts then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Flights[1].duration ~= 0.6 or 0 ~= Flights[1].arcHeightCells or "Linear" ~= Flights[1].travelCurve or "Match3.Effect.BombExplosion" ~= Flights[1].resource then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Flights[1].tint, {
      0.2,
      1,
      0.2,
      1
    })
    if "Match3.Effect.ColumnClear" ~= Converts[1].resource or Converts[1].duration ~= 0.4 or 0.5 ~= Converts[1].impact then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Override in ipairs({
    {
      Bindings = {
        EntityEffectBindings = {
          BigEyeMonster = {
            FlightEffectId = "MissileFlight"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          BigEyeMonster = {
            ActivateEffectId = "BombExplosion"
          }
        }
      }
    },
    {
      Bindings = {
        EntityEffectBindings = {
          BigEyeMonster = {FlightEffectId = "Missing"}
        }
      }
    },
    {
      Effects = {
        BigEyeMonsterFlight = {ImpactNormalizedTime = 0.5}
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Override}) then
      return Match3Failure.Reject("\231\188\186\232\181\132\230\186\144\230\136\150\230\148\187\229\135\187/\229\138\168\228\189\156\233\148\153\231\187\145\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3Failure.Expose(Match3BigEyeMonsterFlightPresentationTests)
