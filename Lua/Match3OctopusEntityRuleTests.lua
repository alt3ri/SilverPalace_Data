local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3OctopusEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = {type = "Octopus", frozen = true}
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  local Rule = Catalog.Get("Entities", "Octopus")
  Match3Harness.Eq(#Rule.Turn(Match3Harness.Context(Board, Catalog), Board.cells[1].content), 0)
  for _, Source in ipairs({
    "adjacent",
    "special",
    "item"
  }) do
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return RuleContext:Attack({
        RuleContext:Get(1, 1)
      }, Source)
    end)
  end
  if not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3OctopusEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 0)
  Board.cells[1].content.frozen = false
  local Requests = Rule.Turn(Match3Harness.Context(Board, Catalog), Board.cells[1].content)
  Match3Harness.Eq(#Requests, 1)
  Match3Harness.Eq(Requests[1].candidates, {
    {r = 1, c = 2}
  })
  Board.level.cells[1].content.frozen = "yes"
  if Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog) then
    return Match3Failure.Reject("\228\184\141\232\131\189\233\157\153\233\187\152\229\191\189\231\149\165\233\157\158\230\179\149\229\134\187\231\187\147\229\143\130\230\149\176")
  end
  Board.level.cells[1].content.frozen = false
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3OctopusEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.level.cells[1].content.unknownField = true
  if Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog) then
    return Match3Failure.Reject("\232\167\132\229\136\153\232\135\170\229\174\154\228\185\137\229\173\151\230\174\181\228\184\141\232\131\189\229\143\150\230\182\136\230\156\170\231\159\165\229\173\151\230\174\181\230\163\128\230\159\165")
  end
end

return Match3OctopusEntityRuleTests
