local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3BirdBirdComboRuleTests(Catalog)
  local Cells = {}
  for Index = 1, 25 do
    Cells[Index] = {
      content = {type = "Snow", hp = 2}
    }
  end
  local Board = Match3Harness.Board(5, 5, Cells)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Effects = Catalog.Get("Combos", "BirdBird").Build(RuleContext, RuleContext:Get(3, 2), RuleContext:Get(3, 3))
  Match3Harness.Eq(#Effects, 25)
  Match3Harness.Hit(Board, Catalog, function()
    return Effects
  end)
  Match3Harness.Eq(Board.cells[13].content.hp, 1, "\231\187\132\229\144\136\233\135\141\229\143\160\229\140\186\229\143\170\230\137\163\228\184\128\229\177\130")
  Match3Harness.Eq(Board.score, 250)
  local HoleBoard = Match3Harness.Board(1, 3, {
    {
      content = {type = "Snow", hp = 2}
    },
    {hole = true},
    {
      content = {type = "Snow", hp = 2}
    }
  })
  local HoleContext = Match3Harness.Context(HoleBoard, Catalog)
  local HoleEffects = Catalog.Get("Combos", "BirdBird").Build(HoleContext)
  if 2 ~= #HoleEffects or 1 ~= HoleEffects[1].c or 3 ~= HoleEffects[2].c then
    return Match3Failure.Reject("\229\133\168\229\177\143\230\148\187\229\135\187\228\184\141\230\138\138\231\169\186\230\180\158\228\188\170\232\163\133\230\136\144\229\174\158\233\153\133\229\143\151\229\135\187\231\155\174\230\160\135\230\136\150\230\181\170\232\180\185\233\128\144\230\160\188\232\163\133\233\165\176\233\162\132\231\174\151")
  end
  if HoleEffects[1].attack ~= HoleEffects[2].attack or HoleEffects[1].layerPolicy ~= "CoverAndContentV1" then
    return Match3Failure.Reject("Tests/Combos/Match3BirdBirdComboRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3BirdBirdComboRuleTests
