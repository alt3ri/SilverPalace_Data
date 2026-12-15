local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3FlightScenario = require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFlightScenario")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BigEyeMonsterFlightNativeCase = {}

function Match3BigEyeMonsterFlightNativeCase.Build(CaseName)
  local Kinds = {
    BigEyeFlight = "Normal",
    BigEyeFlightRemove = "Remove",
    BigEyeFlightFalling = "Falling",
    BigEyeFlightPair = "Pair",
    BigEyeFlightNoTargets = "NoTargets",
    BigEyeFlightOneTarget = "OneTarget",
    BigEyeFlightOnly = "Normal",
    BigEyeFlightDisabled = "Normal",
    BigEyeFlightNoDecoration = "Normal",
    BigEyeFlightReplacement = "Normal",
    BigEyeFlightMaterial = "Normal",
    BigEyeFlightUMG = "Normal",
    BigEyeFlightPartial = "Normal"
  }
  local Kind = Kinds[CaseName]
  if not Kind then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\164\167\231\156\188\228\187\148\233\163\158\232\161\140\229\142\159\231\148\159\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Overrides = {}
  if "BigEyeFlightOnly" == CaseName then
    Overrides.Effects = {
      BigEyeMonsterConvert = {bEnabled = false}
    }
  elseif "BigEyeFlightDisabled" == CaseName then
    Overrides.Effects = {
      BigEyeMonsterFlight = {bEnabled = false}
    }
  elseif "BigEyeFlightNoDecoration" == CaseName then
    Overrides.Effects = {}
    for EffectId in pairs(Match3ConfigLoader.Load().Effects) do
      Overrides.Effects[EffectId] = {bEnabled = false}
    end
  elseif "BigEyeFlightReplacement" == CaseName then
    Overrides.Effects = {
      BigEyeMonsterFlight = {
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
      },
      BigEyeMonsterConvert = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.4,
        ImpactNormalizedTime = 0.5
      }
    }
  elseif "BigEyeFlightMaterial" == CaseName or "BigEyeFlightUMG" == CaseName then
    local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "BigEyeFlightUMG" == CaseName and "UMG" or "Material"
    local SourceStyle = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.GemStyles, Overrides.ObstacleStyles = {}, {}
    local StyleOverride = {
      Renderer = Renderer,
      ResourceId = SourceStyle.ResourceId,
      Widget = Match3Util.Copy(SourceStyle.Widget),
      Material = Match3Util.Copy(SourceStyle.Material)
    }
    for StyleId in pairs(StyleDemo.GemStyles) do
      Overrides.GemStyles[StyleId] = Match3Util.Copy(StyleOverride)
    end
    for _, ColorName in ipairs({
      "Blue",
      "Green",
      "Brown",
      "Purple",
      "Red",
      "Yellow"
    }) do
      Overrides.ObstacleStyles["Obstacle.BigEyeMonster." .. ColorName] = Match3Util.Copy(StyleOverride)
    end
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  if "BigEyeFlightPair" == CaseName or "BigEyeFlightPartial" == CaseName then
    Config = Match3Util.Copy(Config)
    Config.MaxEffectInstances = "BigEyeFlightPair" == CaseName and 128 or 4
  end
  local Level, Command = Match3FlightScenario.Build(Kind)
  local Session = Match3Session.New(Level, Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Evidence = {
    kind = Kind,
    command = Match3Util.Copy(Command),
    status = Session.board.status,
    sources = {},
    targets = {}
  }
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and Record.Details.FeedbackKind == "StateChange" and Record.Details.State.Entity.type == "BigEyeMonster" then
      local State = Record.Details.State
      Evidence.sources[#Evidence.sources + 1] = {
        entityId = State.Entity.id,
        launchRow = State.Row,
        launchColumn = State.Column
      }
    elseif Record.Kind == "transform" and Record.Details.BindingKind == "entity" and "BigEyeMonster" == Record.Details.BindingId then
      for _, Change in ipairs(Record.Changes) do
        Evidence.targets[#Evidence.targets + 1] = {
          sourceEntityId = Record.Details.SourceEntityId,
          entityId = Change.Id,
          row = Change.After.Row,
          column = Change.After.Column
        }
      end
    end
  end
  local Fixture = {
    Resources = Match3Util.Copy({
      Resources = Config.Resources,
      Effects = Config.Effects,
      Input = Config.Input,
      Styles = Match3StyleResolver.BuildPreparationStyles(Config),
      VisualStates = Config.VisualStates,
      VisualStateBindings = Config.VisualStateBindings,
      ConfigDigest = Config.VersionDigest,
      AnchorTemplates = Match3HUDAnchorPreparation.Preparation(Config)
    }),
    Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "NativeCase." .. CaseName, 0),
    Batch = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "NativeCase." .. CaseName, 1),
    BigEyeFlightEvidence = Evidence
  }
  return Fixture
end

return Match3Failure.Expose(Match3BigEyeMonsterFlightNativeCase)
