local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3SharedProductionNativeCase = {}

function Match3SharedProductionNativeCase.Build(CaseName)
  local PrefixLengths = {
    SharedProductionGate = 0,
    SharedProductionFirst = 1,
    SharedProductionQuota = 2,
    SharedProductionJarHit = 4,
    SharedProductionWin = 6,
    SharedProductionReplacement = 4,
    SharedProductionNoDecoration = 4,
    SharedProductionMaterial = 2,
    SharedProductionUMG = 2
  }
  local PrefixLength = PrefixLengths[CaseName]
  if not PrefixLength then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\133\177\228\186\171\231\148\159\228\186\167\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Commands = {
    {
      kind = "swap",
      r = 1,
      c = 2,
      tr = 2,
      tc = 2
    },
    {
      kind = "item",
      item = "RocketH",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    }
  }
  local Session = Match3Session.New(require(Match3ModulePath .. "Session/Match3LevelRepository").Load("SharedProductionDemo"), Match3Catalog)
  local Before, Result
  if 0 == PrefixLength then
    Before = Session:Snapshot()
    Result = Session:Command({
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
  else
    for CommandIndex = 1, PrefixLength do
      Before = Session:Snapshot()
      Result = Session:Command(Commands[CommandIndex])
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
    end
  end
  local DefaultConfig, Overrides = Match3ConfigLoader.Load(), {}
  if "SharedProductionReplacement" == CaseName then
    Overrides.Effects = {
      ObstacleHit = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.6,
        ImpactNormalizedTime = 0.5
      }
    }
  elseif "SharedProductionNoDecoration" == CaseName then
    Overrides.Effects = {}
    for EffectId in pairs(DefaultConfig.Effects) do
      Overrides.Effects[EffectId] = {bEnabled = false}
    end
  elseif "SharedProductionMaterial" == CaseName or "SharedProductionUMG" == CaseName then
    local StyleConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "SharedProductionMaterial" == CaseName and "Material" or "UMG"
    local SourceStyle = StyleConfig.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.GemStyles = {}
    for StyleId in pairs(DefaultConfig.GemStyles) do
      Overrides.GemStyles[StyleId] = {
        Renderer = Renderer,
        ResourceId = SourceStyle.ResourceId,
        Widget = Match3Util.Copy(SourceStyle.Widget),
        Material = Match3Util.Copy(SourceStyle.Material)
      }
    end
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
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
    SharedProductionEvidence = {
      commandCount = #Session.board.commands,
      state = Match3Util.Copy(Session.board.sharedProductionState),
      goals = Match3Util.Copy(Session.board.goals),
      status = Session.board.status,
      moves = Session.board.moves
    }
  }
  return Fixture
end

return Match3Failure.Expose(Match3SharedProductionNativeCase)
