local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3LayeredTraitRuleTests(Catalog)
  local Definition = Catalog.Get("Traits", "Layered")
  local Entity = {hp = 2}
  local Candidate = Definition.Hit(Entity)
  Match3Harness.Eq(Candidate.loss, 1)
  Match3Harness.Eq(Candidate.remove, false)
  Match3Harness.Eq(Candidate.patch.hp, 1)
  Match3Harness.Eq(Entity.hp, 2)
  Match3Harness.Eq(Definition.Hit({hp = 1}).remove, true)
end

return Match3LayeredTraitRuleTests
