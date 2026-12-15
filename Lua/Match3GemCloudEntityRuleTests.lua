local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3GemCloudEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "GemCloud", hp = 3}
    }
  })
  Board.goals = {
    {
      definition = {
        kind = "EntityClear",
        type = "GemCloud",
        count = 1
      },
      progress = 0
    }
  }
  if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3GemCloudEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local DamageRuntime = Match3DamageResolver.NewRuntime()
  local Requests = RuleContext:Attack({
    RuleContext:Get(1, 1),
    RuleContext:Get(1, 1)
  }, "adjacent")
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, DamageRuntime)
  Match3Harness.Eq(Board.cells[1].content.hp, 2)
  Match3Harness.Eq(Board.goals[1].progress, 0)
  for _, Source in ipairs({"special", "item"}) do
    Match3DamageResolver.Apply(Board, Catalog, RuleContext, RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, Source), DamageRuntime)
  end
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3GemCloudEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.goals[1].progress, 1)
  Match3Harness.Eq(Board.score, 30, "\230\156\128\231\187\136\231\167\187\233\153\164\228\184\141\232\131\189\233\135\141\229\164\141\231\187\153\233\154\156\231\162\141\229\138\160\229\136\134")
end

return Match3GemCloudEntityRuleTests
