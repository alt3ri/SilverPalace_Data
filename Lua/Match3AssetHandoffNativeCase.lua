local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3AssetHandoffScenario")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AssetHandoffNativeCase = {}

function Match3AssetHandoffNativeCase.Build(CaseName)
  local Session, Before, Result, Config = Match3Scenario.Open(CaseName, Match3Catalog)
  local Evidence = {
    initialMoves = Before.moves,
    finalMoves = Session.board.moves,
    status = Session.board.status,
    command = Match3Util.Copy(Result.trace.Command),
    balloons = {},
    events = {},
    feedback = {},
    hud = {}
  }
  for _, Cell in ipairs(Before.cells) do
    if Cell.content and Cell.content.type == "Balloon" then
      Evidence.balloons[#Evidence.balloons + 1] = {
        entityId = Cell.content.id,
        color = Cell.content.color,
        row = Cell.r,
        column = Cell.c,
        countdown = Cell.content.countDownVal
      }
    end
  end
  for _, Event in ipairs(Result.events) do
    if Event.type == "Balloon" or Event.kind == "movesGranted" then
      Evidence.events[#Evidence.events + 1] = Match3Util.Copy(Event)
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and "Balloon" == Record.Details.State.Entity.type then
      Evidence.feedback[#Evidence.feedback + 1] = Match3Util.Copy(Record.Details)
    end
    if Record.HUD then
      Evidence.hud[#Evidence.hud + 1] = {
        sequence = Record.Sequence,
        kind = Record.Kind,
        moves = Record.HUD.Moves
      }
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
    AssetHandoffEvidence = Evidence
  }
  return Fixture
end

return Match3Failure.Expose(Match3AssetHandoffNativeCase)
