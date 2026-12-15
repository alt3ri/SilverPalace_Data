local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3MagicStoneFlightScenario")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3MagicStoneFlightNativeCase = {}

function Match3MagicStoneFlightNativeCase.Build(CaseName)
  local Kinds = {
    MagicStoneFlightUp = "Up",
    MagicStoneFlightRight = "Right",
    MagicStoneFlightDown = "Down",
    MagicStoneFlightLeft = "Left",
    MagicStoneFlightClipped = "Clipped",
    MagicStoneFlightSelfOnly = "SelfOnly",
    MagicStoneFlightIce = "Ice",
    MagicStoneFlightPair = "Pair",
    MagicStoneFlightChain = "Chain",
    MagicStoneFlightOnly = "Up",
    MagicStoneFlightDisabled = "Up",
    MagicStoneFlightPartial = "Up",
    MagicStoneFlightReplacement = "Up",
    MagicStoneFlightMaterial = "Up",
    MagicStoneFlightUMG = "Up",
    MagicStoneFlightNoDecoration = "Up"
  }
  local Kind = Kinds[CaseName]
  if not Kind then
    return Match3Failure.Reject("\230\156\170\231\159\165\233\173\148\230\179\149\231\159\179\228\188\160\230\146\173\229\183\165\228\187\182\239\188\154" .. tostring(CaseName))
  end
  local Overrides = {}
  if "MagicStoneFlightOnly" == CaseName then
    Overrides.Effects = {
      MagicStoneRelease = {bEnabled = false}
    }
  elseif "MagicStoneFlightDisabled" == CaseName then
    Overrides.Effects = {
      MagicStoneFlight = {bEnabled = false}
    }
  elseif "MagicStoneFlightNoDecoration" == CaseName then
    Overrides.Effects = {}
    for EffectId in pairs(Match3ConfigLoader.Load().Effects) do
      Overrides.Effects[EffectId] = {bEnabled = false}
    end
  elseif "MagicStoneFlightReplacement" == CaseName then
    Overrides.Effects = {
      MagicStoneFlight = {
        WidgetResourceId = "Match3.Effect.BombExplosion",
        DurationSeconds = 0.6,
        FlightCurve = "Linear",
        FlightArcHeightCells = 0.4,
        FlightTint = {
          0.2,
          1,
          0.2,
          1
        }
      },
      MagicStoneRelease = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.4,
        ImpactNormalizedTime = 0.5
      }
    }
  elseif "MagicStoneFlightMaterial" == CaseName or "MagicStoneFlightUMG" == CaseName then
    local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "MagicStoneFlightUMG" == CaseName and "UMG" or "Material"
    local SourceStyle = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.ObstacleStyles = {}
    for _, DirectionName in ipairs({
      "Up",
      "Right",
      "Down",
      "Left"
    }) do
      Overrides.ObstacleStyles["Obstacle.MagicStone" .. DirectionName] = {
        Renderer = Renderer,
        ResourceId = SourceStyle.ResourceId,
        Widget = Match3Util.Copy(SourceStyle.Widget),
        Material = Match3Util.Copy(SourceStyle.Material)
      }
    end
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  if "MagicStoneFlightPair" == CaseName or "MagicStoneFlightPartial" == CaseName then
    Config = Match3Util.Copy(Config)
    Config.MaxEffectInstances = "MagicStoneFlightPair" == CaseName and 256 or 2
  end
  local Level, Command = Match3Scenario.Build(Kind)
  local Session = Match3Session.New(Level, Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Evidence = {
    kind = Kind,
    command = Match3Util.Copy(Command),
    attacks = {},
    sources = {}
  }
  for _, Cell in ipairs(Before.cells) do
    if Cell.content and Cell.content.type == "MagicStone" then
      Evidence.sources[#Evidence.sources + 1] = {
        entityId = Cell.content.id,
        row = Cell.r,
        column = Cell.c,
        direction = Cell.content.state
      }
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" and "MagicStone" == Record.Details.BindingId then
      Evidence.attacks[#Evidence.attacks + 1] = Match3Util.Copy(Record.Details)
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
    MagicStoneFlightEvidence = Evidence
  }
  return Fixture
end

return Match3Failure.Expose(Match3MagicStoneFlightNativeCase)
