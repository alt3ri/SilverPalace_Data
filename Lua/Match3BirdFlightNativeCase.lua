local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3BirdFlightScenario = require(Match3ModulePath .. "Tests/Match3BirdFlightScenario")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BirdFlightNativeCase = {}

function Match3BirdFlightNativeCase.Build(CaseName)
  local Kinds = {
    BirdFlightColor = "Bird",
    BirdFlightAnimal = "BirdAnimal",
    BirdFlightLine = "BirdLine",
    BirdFlightBomb = "BirdBomb",
    BirdFlightReverse = "BirdAnimal",
    BirdFlightChain = "BirdChain",
    BirdFlightDisabled = "Bird",
    BirdFlightOnly = "Bird",
    BirdFlightReplacement = "Bird",
    BirdFlightMaterial = "Bird",
    BirdFlightUMG = "Bird",
    BirdFlightPartial = "BirdLine",
    BirdFlightNoTargets = "NoTargets",
    BirdFlightDoubleBird = "BirdBird"
  }
  local Kind = Kinds[CaseName]
  if not Kind then
    return Match3Failure.Reject("\230\156\170\231\159\165\233\173\148\229\138\155\233\184\159\229\142\159\231\148\159\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Overrides = {}
  if "BirdFlightDisabled" == CaseName then
    Overrides.Effects = {
      BirdColorFlight = {bEnabled = false}
    }
  elseif "BirdFlightOnly" == CaseName then
    Overrides.Effects = {
      BirdColorAttack = {bEnabled = false}
    }
  elseif "BirdFlightReplacement" == CaseName then
    Overrides.Effects = {
      BirdColorFlight = {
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
  elseif "BirdFlightMaterial" == CaseName or "BirdFlightUMG" == CaseName then
    local StyleConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "BirdFlightUMG" == CaseName and "UMG" or "Material"
    local Source = StyleConfig.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.GemStyles = {}
    for StyleId in pairs(StyleConfig.GemStyles) do
      Overrides.GemStyles[StyleId] = {
        Renderer = Renderer,
        ResourceId = Source.ResourceId,
        Widget = Match3Util.Copy(Source.Widget),
        Material = Match3Util.Copy(Source.Material)
      }
    end
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  if "BirdFlightPartial" == CaseName then
    Config = Match3Util.Copy(Config)
    Config.MaxEffectInstances = 1
  end
  local Level, Command = Match3BirdFlightScenario.Build(Kind, "BirdFlightReverse" == CaseName)
  local Session = Match3Session.New(Level, Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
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
    BirdFlightEvidence = {
      kind = Kind,
      command = Match3Util.Copy(Command),
      status = Session.board.status,
      sourceEntityId = Before.cells[2].content.id,
      originalSourceColumn = 2,
      actualLaunchColumn = ("Bird" == Kind or "BirdChain" == Kind) and 2 or 3
    }
  }
  return Fixture
end

return Match3Failure.Expose(Match3BirdFlightNativeCase)
