local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3HUDGraphicNativeCase = {}

function Match3HUDGraphicNativeCase.Build(CaseName)
  local Variants = {
    HUDGraphics = "HUDDemo",
    HUDGraphicsWin = "ResultWinDemo",
    HUDGraphicsLose = "ResultLoseDemo",
    HUDGraphicsDisabled = "HUDDemo",
    HUDGraphicsReplacement = "HUDDemo",
    HUDGraphicsMaterial = "HUDDemo",
    HUDGraphicsZeroTime = "HUDDemo"
  }
  local LevelId = Variants[CaseName]
  if not LevelId then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\155\190\229\189\162HUD\229\183\165\228\187\182\239\188\154" .. tostring(CaseName))
  end
  local Level = Match3LevelRepository.Load(LevelId)
  local Overrides = Match3Util.Copy(Level.presentationOverrides or {})
  if "HUDGraphicsDisabled" == CaseName then
    Overrides.HUDGraphics = {bEnabled = false}
  elseif "HUDGraphicsReplacement" == CaseName then
    Overrides.HUDGraphics = {
      StarLitResourceId = "Match3.Sprite.Technical",
      StarLitTint = {
        0.2,
        1,
        0.6,
        1
      },
      StarPulseDurationSeconds = 0.6,
      StarPulseScale = 1.5,
      ColorIcons = {
        ["1"] = {
          ResourceId = "Match3.HUD.Star",
          Tint = {
            0.3,
            0.6,
            1,
            1
          }
        }
      }
    }
  elseif "HUDGraphicsMaterial" == CaseName then
    Overrides.HUDGraphics = {
      StarLitResourceId = "Match3.Style.GemMaterial",
      StarUnlitResourceId = "Match3.Style.GemMaterial",
      ColorIcons = {
        ["1"] = {
          ResourceId = "Match3.Style.GemMaterial",
          Tint = {
            0.3,
            0.6,
            1,
            1
          }
        }
      }
    }
  elseif "HUDGraphicsZeroTime" == CaseName then
    Overrides.HUDGraphics = {StarPulseDurationSeconds = 0, GoalPulseDurationSeconds = 0}
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  local Session = Match3Session.New(Level, Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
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
    HUDGraphicEvidence = {
      initialScore = Before.score,
      finalScore = Session.board.score,
      initialGoals = Match3Util.Copy(Before.goals),
      finalGoals = Match3Util.Copy(Session.board.goals),
      thresholds = Match3Util.Copy(Level.stars),
      status = Session.board.status,
      settings = Match3Util.Copy(Config.HUDGraphics)
    }
  }
  return Fixture
end

return Match3Failure.Expose(Match3HUDGraphicNativeCase)
