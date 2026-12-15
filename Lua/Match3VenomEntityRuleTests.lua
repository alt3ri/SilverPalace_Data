local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3VenomEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Rule = Catalog.Get("Entities", "Venom")
  local Effects = Rule.Turn(RuleContext, RuleContext:Get(1, 1).content, RuleContext:Get(1, 1))
  Match3Harness.Eq(#Effects, 1)
  require(Match3ModulePath .. "Core/Match3DamageResolver").Apply(Board, Catalog, RuleContext, Effects, require(Match3ModulePath .. "Core/Match3DamageResolver").NewRuntime())
  Match3Harness.Eq(Board.cells[2].content.type, "Venom")
  Board.events = {
    {kind = "removed", type = "Venom"}
  }
  Match3Harness.Eq(#Rule.Turn(RuleContext, RuleContext:Get(1, 1).content, RuleContext:Get(1, 1)), 0)
end

return Match3VenomEntityRuleTests
