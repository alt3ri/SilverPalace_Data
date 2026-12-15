local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3IndependentPartTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3IndependentPartTraitRule")

local function Match3IndependentPartTraitRuleTests(Catalog)
  local Part = {id = 1, type = "Body"}
  local Outcome = Match3IndependentPartTraitRule.Hit(Part)
  if not (1 == Outcome.loss and Outcome.patch.partCleared) or not not Outcome.remove then
    return Match3Failure.Reject("Tests/Traits/Match3IndependentPartTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Part.partCleared then
    return Match3Failure.Reject("\231\137\185\230\128\167\228\184\141\229\190\151\230\148\185\229\134\153\230\159\165\232\175\162\229\191\171\231\133\167")
  end
  local Repeated = Match3IndependentPartTraitRule.Hit({
    id = 1,
    type = "Body",
    partCleared = true
  })
  if next(Repeated) ~= nil then
    return Match3Failure.Reject("\229\183\178\231\160\180\230\160\188\228\184\141\229\134\141\229\136\182\233\128\160\229\136\134\230\149\176/\232\161\165\228\184\129")
  end
end

return Match3IndependentPartTraitRuleTests
