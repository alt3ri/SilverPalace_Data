local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResultSummary = {}

local function DescribeGoal(Definition, Configuration)
  local Settings = Configuration.Result
  local GoalName = Settings.GoalKindNames[Definition.kind]
  if not GoalName then
    return Match3Failure.Reject("Result.GoalKindNames\231\188\186\229\176\145\231\155\174\230\160\135\239\188\154" .. tostring(Definition.kind))
  end
  if Definition.type then
    local Card = Configuration.Guide.Entries["Entities/" .. Definition.type]
    if not Card then
      return Match3Failure.Reject("\231\187\147\230\158\156\231\155\174\230\160\135\231\188\186\229\176\145\229\174\158\228\189\147\232\175\180\230\152\142\239\188\154" .. Definition.type)
    end
    GoalName = Card.Title .. " \194\183 " .. GoalName
  end
  if Definition.color then
    GoalName = Settings.ColorNames[Definition.color] .. " \194\183 " .. GoalName
  end
  return GoalName
end

function Match3ResultSummary.Build(Board, Configuration)
  if Board.status == "playing" then
    return nil
  end
  if Board.status ~= "won" and Board.status ~= "lost" then
    return Match3Failure.Reject("\231\187\147\230\158\156\233\161\181\229\143\170\230\148\175\230\140\129\230\152\142\231\161\174\231\187\136\229\177\128")
  end
  local Settings = Configuration.Result
  local bWon = Board.status == "won"
  local Summary = {
    Status = Board.status,
    Revision = Board.revision,
    Score = Board.score,
    Moves = Board.moves,
    Stars = 0,
    LevelId = Board.level.id,
    LevelName = Board.level.name or Board.level.id,
    Title = bWon and Settings.WonTitle or Settings.LostTitle,
    Description = bWon and Settings.WonDescription or Settings.LostDescription,
    TitleTint = Match3Util.Copy(bWon and Settings.WonTint or Settings.LostTint),
    Goals = {}
  }
  for _, Threshold in ipairs(Board.level.stars or {}) do
    if Threshold <= Board.score then
      Summary.Stars = Summary.Stars + 1
    end
  end
  for Index, Goal in ipairs(Board.goals) do
    local bCompleted = Goal.progress >= Goal.definition.count
    local GoalSummary = {
      Name = DescribeGoal(Goal.definition, Configuration),
      Progress = Goal.progress,
      Required = Goal.definition.count,
      bCompleted = bCompleted,
      StateLabel = bCompleted and Settings.CompletedLabel or Settings.IncompleteLabel,
      Tint = Match3Util.Copy(bCompleted and Settings.CompletedTint or Settings.IncompleteTint)
    }
    Summary.Goals[Index] = GoalSummary
  end
  return Summary
end

return Match3Failure.Expose(Match3ResultSummary)
