local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")

local function Match3FullBoardAttackAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(2, 3, {
    [2] = {hole = true}
  })
  local Seed = Board.rng.state
  local Hits = Catalog.Get("Abilities", "FullBoardAttack").Build(Match3Context.New(Board, Catalog), {id = 99}, {r = 1, c = 1})
  if 5 ~= #Hits or Board.rng.state ~= Seed then
    return Match3Failure.Reject("Tests/Abilities/Match3FullBoardAttackAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Hit in ipairs(Hits) do
    if Hit.attack ~= Hits[1].attack or 1 == Hit.r and 2 == Hit.c then
      return Match3Failure.Reject("Tests/Abilities/Match3FullBoardAttackAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3FullBoardAttackAbilityRuleTests
