local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ExplodeOnClearTraitRuleTests(Catalog)
  local Board = Match3Harness.Board(3, 3)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Trait = Catalog.Get("Traits", "ExplodeOnClear")
  local Entity = {hp = 2}
  local Before = Match3Util.Encode(Entity)
  local First = Trait.Hit(RuleContext, Entity, {r = 2, c = 2}, 1)
  if 1 ~= First.loss or First.remove or First.effects or 1 ~= First.patch.hp then
    return Match3Failure.Reject("Tests/Traits/Match3ExplodeOnClearTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Final = Trait.Hit(RuleContext, {hp = 1}, {r = 2, c = 2}, 1)
  if not Final.remove or 9 ~= #Final.effects then
    return Match3Failure.Reject("Tests/Traits/Match3ExplodeOnClearTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Index, Request in ipairs(Final.effects) do
    if 1 ~= Request.attack or Request.source ~= "special" then
      return Match3Failure.Reject("\230\153\174\233\128\154\229\135\143\229\177\130\228\184\141\232\131\189\229\129\183\229\136\134\233\133\141\230\148\187\229\135\187\231\188\150\229\143\183")
    end
    if Request.r ~= math.floor((Index - 1) / 3) + 1 or Request.c ~= (Index - 1) % 3 + 1 then
      return Match3Failure.Reject("Tests/Traits/Match3ExplodeOnClearTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Edge = Trait.Hit(RuleContext, {hp = 1}, {r = 1, c = 1}, 1)
  if 4 ~= #Edge.effects or 2 ~= Edge.effects[1].attack then
    return Match3Failure.Reject("Tests/Traits/Match3ExplodeOnClearTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Entity), Before)
  for _, Radius in ipairs({
    0,
    -1,
    1.5,
    10,
    "1",
    false
  }) do
    if Match3Failure.Try(Trait.Hit, RuleContext, Entity, {r = 2, c = 2}, Radius) then
      return Match3Failure.Reject("Tests/Traits/Match3ExplodeOnClearTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3ExplodeOnClearTraitRuleTests
