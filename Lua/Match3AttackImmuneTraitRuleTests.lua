local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3AttackImmuneTraitRuleTests(Catalog)
  local Entity = {type = "Pod"}
  local Outcome = Catalog.Get("Traits", "AttackImmune").Hit(Entity)
  Match3Harness.Eq(Outcome.blocks, true)
  Match3Harness.Eq(Outcome.remove, nil)
  Match3Harness.Eq(Outcome.feedback, "Immune", "\230\152\190\229\188\143\229\133\141\231\150\171\229\143\141\233\166\136\228\184\141\231\173\137\228\186\142\230\156\137\230\149\136\228\188\164\229\174\179")
  Match3Harness.Eq(Entity.type, "Pod")
end

return Match3AttackImmuneTraitRuleTests
