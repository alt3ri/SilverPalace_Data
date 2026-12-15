local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ShuffleItemRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 5, {
    {
      content = Match3Harness.Animal(1, "Bird")
    },
    {
      content = Match3Harness.Animal(2, "LineV")
    },
    {
      content = {type = "Pod"}
    },
    {
      content = Match3Harness.Animal(3),
      cover = {type = "Cage", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  local Before = {
    Board.cells[1].content.id,
    Board.cells[2].content.id
  }
  table.sort(Before)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Hit(Board, Catalog, function()
    return Catalog.Get("Items", "Shuffle").Build(RuleContext, {})
  end)
  local After = {
    Board.cells[1].content.id,
    Board.cells[2].content.id
  }
  table.sort(After)
  Match3Harness.Eq(After, Before)
  Match3Harness.Eq(Board.cells[3].content.type, "Pod")
  Match3Harness.Eq(Board.cells[4].content.color, 3)
  Match3Harness.Eq(Board.cells[5].content.hp, 2)
end

return Match3ShuffleItemRuleTests
