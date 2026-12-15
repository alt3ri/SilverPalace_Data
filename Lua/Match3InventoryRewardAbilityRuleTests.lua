local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")

local function Match3InventoryRewardAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "InventoryReward")
  local Rewards = {
    {item = "Hammer", count = 2},
    {item = "RocketV", count = 1}
  }
  Ability.Validate(Rewards, Catalog)
  local Board = Match3Harness.Board(1, 1)
  local Requests = Ability.Build(Match3Harness.Context(Board, Catalog), {id = 100}, {r = 1, c = 1}, {rewards = Rewards})
  Rewards[1].count = 999
  Match3Harness.Hit(Board, Catalog, function()
    return Requests
  end)
  Match3Harness.Eq(Board.items.Hammer, 11)
  Match3Harness.Eq(Board.items.RocketV, 10)
  Match3Harness.Eq(Board.moves, 10)
  Match3Harness.Eq(Board.score, 0)
  local InvalidLists = {
    {},
    {
      {item = "Unknown", count = 1}
    },
    {
      {item = "Hammer", count = 0}
    },
    {
      {item = "Hammer", count = 1.5}
    },
    {
      {item = "Hammer", count = 1000}
    },
    {
      {
        item = "Hammer",
        count = 1,
        typo = true
      }
    },
    {
      {item = "Hammer", count = 1},
      {item = "Hammer", count = 2}
    },
    {
      [1] = {item = "Hammer", count = 1},
      [3] = {item = "RocketV", count = 1}
    }
  }
  for _, Invalid in ipairs(InvalidLists) do
    if Match3Failure.Try(Ability.Validate, Invalid, Catalog) then
      return Match3Failure.Reject("Tests/Abilities/Match3InventoryRewardAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3InventoryRewardAbilityRuleTests
