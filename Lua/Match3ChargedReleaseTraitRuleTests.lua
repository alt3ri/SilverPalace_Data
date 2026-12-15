local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ChargedReleaseTraitRuleTests(Catalog)
  local Rule = Catalog.Get("Traits", "ChargedRelease")
  for Hp = 1, 3 do
    local Entity = {hp = Hp}
    local Before = Match3Util.Encode(Entity)
    local Outcome = Rule.Hit(Entity)
    Match3Harness.Eq(Match3Util.Encode(Entity), Before, "\231\137\185\230\128\167\228\184\141\232\131\189\228\191\174\230\148\185\228\188\160\229\133\165\229\191\171\231\133\167")
    Match3Harness.Eq(Outcome.loss, 1)
    Match3Harness.Eq(Outcome.patch.hp, math.max(1, Hp - 1))
    Match3Harness.Eq(Outcome.patch.ready, 1 == Hp)
    if not Outcome.blocks or not not Outcome.remove then
      return Match3Failure.Reject("\229\176\177\231\187\170\229\191\133\233\161\187\231\173\137\229\136\176\231\168\179\229\174\154\230\156\159\233\135\138\230\148\190")
    end
  end
  local Ready = Rule.Hit({hp = 1, ready = true})
  if not Ready.blocks or Ready.loss or Ready.patch or not not Ready.remove then
    return Match3Failure.Reject("Tests/Traits/Match3ChargedReleaseTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Rule.Hit({}).patch.hp, 2, "\231\188\186\231\156\129\232\128\144\228\185\133\228\184\142\232\167\132\229\136\153\231\186\166\229\174\154\228\184\128\232\135\180")
end

return Match3ChargedReleaseTraitRuleTests
