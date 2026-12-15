local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3SpreadAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Venom"}
    }
  })
  local Effects = Catalog.Get("Abilities", "Spread").Build(Match3Harness.Context(Board, Catalog), "Venom")
  Match3Harness.Eq(#Effects, 1)
  Match3Harness.Eq(#Effects[1].candidates, 1, "\233\135\141\229\164\141\233\130\187\230\142\165\229\128\153\233\128\137\229\191\133\233\161\187\229\142\187\233\135\141")
end

return Match3SpreadAbilityRuleTests
