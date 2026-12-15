local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3RulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintOwnerTraitRule = require(Match3RulePath .. "Rules/Traits/Match3FootprintOwnerTraitRule")

local function Match3FootprintOwnerTraitRuleTests(Catalog)
  Match3FootprintOwnerTraitRule.Validate({type = "SeaPenguin", state = 10}, Catalog)
  for _, Entity in ipairs({
    {type = "SeaBear", state = 10},
    {type = "SeaSeal", state = "10"},
    {type = "SeaPenguin", hp = 1},
    {type = "SeaSeal", special = "Bomb"}
  }) do
    if Match3Failure.Try(Match3FootprintOwnerTraitRule.Validate, Entity, Catalog) then
      return Match3Failure.Reject("Tests/Traits/Match3FootprintOwnerTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3FootprintOwnerTraitRuleTests
