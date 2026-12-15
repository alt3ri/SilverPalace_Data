local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3BirdFlightScenario = require(Match3ModulePath .. "Tests/Match3BirdFlightScenario")
local Match3ActionEffectPresentation = require(Match3ModulePath .. "Presentation/Match3ActionEffectPresentation")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BirdFlightPresentationTests = {}

local function Effects(Packet, EffectId)
  local Instances = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Instances[#Instances + 1] = Effect
    end
  end
  return Instances
end

local function Targets(Trace, BindingKind, BindingId)
  local CellSet, EntityIds = {}, {}
  for _, Record in ipairs(Trace.Records) do
    if Record.Details.BindingKind == BindingKind and Record.Details.BindingId == BindingId then
      local Cells = Record.Kind == "attack" and Record.Details.Cells or Match3ActionEffectPresentation.BuildCells(Record)
      for _, Cell in ipairs(Cells) do
        CellSet[Cell.r .. "," .. Cell.c] = true
      end
      for _, Change in ipairs(Record.Changes or {}) do
        EntityIds[Change.Id] = true
      end
    end
  end
  return CellSet, EntityIds
end

function Match3BirdFlightPresentationTests.Run(Catalog)
  local Cases = {
    {
      Kind = "Bird",
      Flight = "BirdColorFlight",
      Impact = "BirdColorAttack",
      BindingKind = "special",
      BindingId = "Bird"
    },
    {
      Kind = "BirdAnimal",
      Flight = "BirdColorFlight",
      Impact = "BirdColorAttack",
      BindingKind = "combo",
      BindingId = "BirdAnimal"
    },
    {
      Kind = "BirdLine",
      Flight = "BirdLineFlight",
      Impact = "BirdLineConvert",
      BindingKind = "combo",
      BindingId = "BirdLine"
    },
    {
      Kind = "BirdBomb",
      Flight = "BirdBombFlight",
      Impact = "BirdBombConvert",
      BindingKind = "combo",
      BindingId = "BirdBomb"
    }
  }
  for _, Case in ipairs(Cases) do
    for _, bReverse in ipairs({false, true}) do
      local Level, Command = Match3BirdFlightScenario.Build(Case.Kind, bReverse)
      local Session = Match3Session.New(Level, Catalog)
      local Before = Session:Snapshot()
      local Result = Session:Command(Command)
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
      local Authority, TraceBytes = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
      local SoundKey = Case.BindingKind == "special" and "activate.Bird" or "combo." .. Case.BindingId
      local Config = Match3ConfigLoader.Load({
        LevelOverrides = {
          Audio = {
            bEnabled = true,
            Bindings = {
              [SoundKey] = {AudioID = 1001}
            }
          }
        }
      })
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "bird-flight", 1)
      local Flights, Impacts = Effects(Packet, Case.Flight), Effects(Packet, Case.Impact)
      local ActualCells, ConvertedIds = Targets(Result.trace, Case.BindingKind, Case.BindingId)
      local FlightCells = {}
      if not Flights[1] or not Impacts[1] then
        return Match3Failure.Reject("\231\156\159\229\174\158\231\155\174\230\160\135\229\191\133\233\161\187\228\186\167\231\148\159\233\163\158\232\161\140\229\146\140\229\145\189\228\184\173\230\149\136\230\158\156")
      end
      local Arrival = Flights[1].delay + Flights[1].duration
      local HitTime = Impacts[1].delay + Impacts[1].duration * Impacts[1].impact
      local SourceDeath = 0
      for _, Node in ipairs(Packet.nodes) do
        if Node.entityId == Before.cells[2].content.id or Case.BindingKind == "combo" and Node.entityId == Before.cells[3].content.id then
          if not Node.death then
            return Match3Failure.Reject("\233\163\158\232\161\140\230\157\165\230\186\144\229\191\133\233\161\187\230\156\137\233\128\128\229\135\186\230\151\182\229\136\187")
          end
          SourceDeath = math.max(SourceDeath, Node.death)
        end
      end
      for _, Flight in ipairs(Flights) do
        Match3Harness.Eq(Flight.position, {
          Case.BindingKind == "combo" and 2.5 or 1.5,
          0.5
        }, "\230\173\163\229\143\141\228\186\164\230\141\162\233\131\189\228\187\142\233\173\148\229\138\155\233\184\159\231\156\159\229\174\158\232\144\189\231\130\185\229\143\145\229\176\132\239\188\140\228\184\141\228\187\142\233\188\160\230\160\135\232\181\183\231\130\185/\231\187\136\231\155\152\231\140\156")
        local Key = string.format("%d,%d", Flight.targetPosition[2] + 0.5, Flight.targetPosition[1] + 0.5)
        if not ActualCells[Key] or not not FlightCells[Key] then
          return Match3Failure.Reject("\231\155\174\230\160\135\229\191\133\233\161\187\231\156\159\229\174\158\228\184\148\228\184\141\232\131\189\233\135\141\229\164\141\239\188\154" .. Key)
        end
        FlightCells[Key] = true
        if not (Flight.delay >= SourceDeath - 1.0E-6) or Flight.delay + Flight.duration ~= Arrival then
          return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
      Match3Harness.Eq(FlightCells, ActualCells, "\228\184\141\232\131\189\229\144\145\231\169\186\230\180\158/\233\157\158\231\155\174\230\160\135\230\160\188\232\161\165\231\148\187\233\163\158\232\161\140\239\188\140\228\185\159\228\184\141\232\131\189\230\188\143\231\155\174\230\160\135")
      if #Flights ~= #Impacts or Impacts[1].delay ~= Arrival then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for _, Node in ipairs(Packet.nodes) do
        if ConvertedIds[Node.entityId] and Node.birth > 0 and not (Node.birth >= HitTime - 1.0E-6) then
          return Match3Failure.Reject("\230\150\176\231\137\185\230\174\138\230\160\183\229\188\143\228\184\141\232\131\189\230\151\169\228\186\142\233\163\158\232\161\140/\232\189\172\230\141\162\229\145\189\228\184\173")
        end
      end
      local SoundCount = 0
      for _, Marker in ipairs(Packet.markers) do
        if 1001 == Marker.audioId then
          SoundCount = SoundCount + 1
          if not (math.abs(Marker.time - HitTime) < 1.0E-6) then
            return Match3Failure.Reject("\233\161\182\229\177\130\229\163\176\233\159\179\231\173\137\229\190\133\233\163\158\232\161\140\229\146\140\231\156\159\229\174\158\233\166\150\228\184\170\229\145\189\228\184\173")
          end
        end
      end
      if 1 ~= SoundCount then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Case.BindingId == "BirdLine" or Case.BindingId == "BirdBomb" then
        local ChildId = Case.BindingId == "BirdLine" and "ColumnClear" or "BombExplosion"
        for _, Child in ipairs(Effects(Packet, ChildId)) do
          if not (Child.delay >= HitTime - 1.0E-6) then
            return Match3Failure.Reject("\232\189\172\230\141\162\229\144\142\231\154\132\231\139\172\231\171\139\230\191\128\230\180\187\228\184\141\232\131\189\230\138\162\229\156\168\233\163\158\232\161\140/\230\141\162\231\154\174\228\185\139\229\137\141")
          end
        end
      end
      for _, Override in ipairs({
        {
          Effects = {
            [Case.Flight] = {bEnabled = false}
          }
        },
        Case.BindingKind == "special" and {
          Bindings = {
            SpecialEffectBindings = {
              Bird = {FlightEffectId = ""}
            }
          }
        } or {
          Sequences = {
            ["Combo." .. Case.BindingId] = {FlightEffectId = ""}
          }
        }
      }) do
        local Disabled = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({LevelOverrides = Override}), "disabled", 1)
        if 0 ~= #Effects(Disabled, Case.Flight) or #Effects(Disabled, Case.Impact) ~= #Impacts then
          return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not (Arrival > Effects(Disabled, Case.Impact)[1].delay) or not (Disabled.duration < Packet.duration) then
          return Match3Failure.Reject("\231\166\129\231\148\168/\232\167\163\231\187\145\233\163\158\232\161\140\229\191\133\233\161\187\229\142\187\233\153\164\231\156\159\229\174\158\229\145\189\228\184\173\227\128\129HUD\229\146\140\230\148\182\230\157\159\228\190\157\232\181\150\239\188\140\228\184\141\232\131\189\231\169\186\231\173\137")
        end
      end
      local FlightOnly = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({
        LevelOverrides = {
          Effects = {
            [Case.Impact] = {bEnabled = false}
          }
        }
      }), "flight-only", 1)
      if #Effects(FlightOnly, Case.Flight) ~= #Flights or 0 ~= #Effects(FlightOnly, Case.Impact) then
        return Match3Failure.Reject("\229\133\179\233\151\173\231\155\174\230\160\135\232\163\133\233\165\176\228\184\141\232\191\158\229\184\166\229\133\179\233\151\173\231\139\172\231\171\139\233\163\158\232\161\140")
      end
      local Replacement = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load({
        LevelOverrides = {
          Effects = {
            [Case.Flight] = {
              WidgetResourceId = "Match3.Effect.BombExplosion",
              DurationSeconds = 0.6,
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
      }), "replacement", 1)
      local Replaced = Effects(Replacement, Case.Flight)
      if #Replaced ~= #Flights or Replaced[1].duration ~= 0.6 or 0 ~= Replaced[1].arcHeightCells or "Linear" ~= Replaced[1].travelCurve or "Match3.Effect.BombExplosion" ~= Replaced[1].resource then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(Replaced[1].tint, {
        0.2,
        1,
        0.2,
        1
      })
      local Zero = Match3Util.Copy(Config)
      Zero.DecorationDensity = 0
      local Minimal = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Zero, "zero", 1)
      if not (0 == #Minimal.effects and #Minimal.tracks > 0) or not (Minimal.duration < Packet.duration) then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for Budget = 1, 3 do
        local LimitedConfig = Match3Util.Copy(Config)
        LimitedConfig.MaxEffectInstances = Budget
        local Limited = Match3PresentationPlan.Build(Session.board, Before, Result.trace, LimitedConfig, "limited", 1)
        if not (Budget >= #Limited.effects) or not (#Limited.tracks > 0) then
          return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 0 == #Effects(Limited, Case.Flight) and not (Limited.duration < Packet.duration) then
          return Match3Failure.Reject("\233\155\182\232\142\183\233\133\141\233\163\158\232\161\140\228\184\141\232\131\189\228\191\157\231\149\153\228\184\141\229\143\175\232\167\129\231\173\137\229\190\133")
        end
      end
      local PlainBoard, PlainResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
      if not PlainResult.ok or PlainResult.trace ~= nil then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(PlainBoard, Session.board)
      Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog).board, Session.board)
      Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
      Match3Harness.Eq(Match3Util.Encode(Result.trace), TraceBytes)
    end
  end
  for _, Kind in ipairs({
    "BirdChain",
    "NoTargets",
    "BirdBird"
  }) do
    local Level, Command = Match3BirdFlightScenario.Build(Kind)
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), Kind, 1)
    if "BirdChain" == Kind then
      local Hit = Effects(Packet, "BirdColorAttack")[1]
      local Chain = Effects(Packet, "BombExplosion")
      if 3 ~= #Effects(Packet, "BirdColorFlight") or 2 ~= #Chain then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not (Chain[2].delay >= Hit.delay + Hit.duration * Hit.impact - 1.0E-6) then
        return Match3Failure.Reject("Tests/Match3BirdFlightPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 0 ~= #Effects(Packet, "BirdColorFlight") or 0 ~= #Effects(Packet, "BirdLineFlight") or 0 ~= #Effects(Packet, "BirdBombFlight") then
      return Match3Failure.Reject("\233\155\182\232\189\172\230\141\162/\229\143\140\233\184\159\228\184\141\228\188\170\233\128\160\229\141\149\233\184\159\233\163\158\232\161\140")
    end
  end
  for _, Override in ipairs({
    {
      Bindings = {
        SpecialEffectBindings = {
          Bird = {
            FlightEffectId = "BirdLineFlight"
          }
        }
      }
    },
    {
      Bindings = {
        SpecialEffectBindings = {
          Bomb = {
            FlightEffectId = "BirdColorFlight"
          }
        }
      }
    },
    {
      Bindings = {
        SpecialEffectBindings = {
          Bird = {FlightEffectId = "Unknown"}
        }
      }
    },
    {
      Sequences = {
        ["Combo.BirdLine"] = {
          FlightEffectId = "BirdColorFlight"
        }
      }
    },
    {
      Sequences = {
        ["Combo.BirdAnimal"] = {
          FlightEffectId = "BirdBombFlight"
        }
      }
    },
    {
      Sequences = {
        ["Combo.BirdBird"] = {
          FlightEffectId = "BirdColorFlight"
        }
      }
    },
    {
      Effects = {
        BirdColorFlight = {ImpactNormalizedTime = 0.5}
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Override}) then
      return Match3Failure.Reject("\233\148\153\232\175\175\232\131\189\229\138\155/\229\174\154\228\189\141/\232\181\132\230\186\144\229\191\133\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157")
    end
  end
end

return Match3Failure.Expose(Match3BirdFlightPresentationTests)
