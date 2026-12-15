local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Source201Scenario = require(Match3ModulePath .. "Tests/Match3Source201Scenario")
local Match3Source201NativeCase = {}

local function Configuration(CaseName)
  local Defaults, Overrides = Match3ConfigLoader.Load(), {}
  if "Source201Replacement" == CaseName then
    Overrides.Effects = {
      MusicBoxRetract = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.6,
        ImpactNormalizedTime = 0.5
      }
    }
  elseif "Source201NoDecoration" == CaseName then
    Overrides.Effects = {}
    for EffectId in pairs(Defaults.Effects) do
      Overrides.Effects[EffectId] = {bEnabled = false}
    end
  elseif "Source201Material" == CaseName or "Source201UMG" == CaseName then
    local Styles = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "Source201UMG" == CaseName and "UMG" or "Material"
    local Source = Styles.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.GemStyles, Overrides.ObstacleStyles = {}, {}
    for StyleId in pairs(Defaults.GemStyles) do
      Overrides.GemStyles[StyleId] = {
        Renderer = Renderer,
        ResourceId = Source.ResourceId,
        Widget = Match3Util.Copy(Source.Widget),
        Material = Match3Util.Copy(Source.Material)
      }
    end
    for _, StyleId in ipairs({
      "Obstacle.MusicBox.Head",
      "Obstacle.MusicBox.Paper"
    }) do
      Overrides.ObstacleStyles[StyleId] = {
        Renderer = Renderer,
        ResourceId = Source.ResourceId,
        Widget = Match3Util.Copy(Source.Widget),
        Material = Match3Util.Copy(Source.Material)
      }
    end
  end
  return Match3ConfigLoader.Load({LevelOverrides = Overrides})
end

function Match3Source201NativeCase.Build(CaseName, Level)
  local Allowed = {
    Source201Swap = true,
    Source201Retract = true,
    Source201BoxCollect = true,
    Source201PodCollect = true,
    Source201LineSpawn = true,
    Source201PodSpawn = true,
    Source201Win = true,
    Source201Replacement = true,
    Source201NoDecoration = true,
    Source201Material = true,
    Source201UMG = true
  }
  if not Allowed[CaseName] then
    return Match3Failure.Reject("\230\156\170\231\159\165\230\157\165\230\186\144201\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Session = Match3Source201Scenario.New(Level, Match3Catalog)
  local Before, Result, Command, bMatched
  while Session.board.status == "playing" and #Session.board.commands < 100 do
    Command = Match3Source201Scenario.NextCommand(Session, Match3Catalog)
    Before = Session:Snapshot()
    Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Count = #Session.board.commands
    bMatched = "Source201Swap" == CaseName and 1 == Count or ("Source201Retract" == CaseName or "Source201Replacement" == CaseName or "Source201NoDecoration" == CaseName or "Source201Material" == CaseName or "Source201UMG" == CaseName) and 4 == Count or "Source201Win" == CaseName and Session.board.status == "won" or "Source201PodCollect" == CaseName and Session.board.goals[1].progress > 0
    for _, Event in ipairs(Result.events) do
      bMatched = bMatched or "Source201BoxCollect" == CaseName and Event.kind == "removed" and Event.type == "MusicBox" or "Source201LineSpawn" == CaseName and Event.kind == "spawned" and Event.productionRuleId == "LineVQuota" or "Source201PodSpawn" == CaseName and Event.kind == "spawned" and Event.productionRuleId == "PodQuota"
    end
    if bMatched then
      break
    end
  end
  if not bMatched or not Result then
    return Match3Failure.Reject("\230\157\165\230\186\144201\230\156\170\230\137\167\232\161\140\229\136\176\232\175\183\230\177\130\231\154\132\231\156\159\229\174\158\228\186\139\228\187\182")
  end
  local Config = Configuration(CaseName)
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
    Source201Evidence = {
      commandCount = #Session.board.commands,
      command = Match3Util.Copy(Command),
      state = Match3Util.Copy(Session.board.sharedProductionState),
      goals = Match3Util.Copy(Session.board.goals),
      status = Session.board.status,
      moves = Session.board.moves,
      sourcePolicy = Level.source.productionPolicy,
      diagnosticRocketStock = 200
    }
  }
  return Fixture
end

return Match3Failure.Expose(Match3Source201NativeCase)
