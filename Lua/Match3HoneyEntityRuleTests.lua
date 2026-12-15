local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3HoneyEntityRuleTests(Catalog)
  for _, Source in ipairs({
    "match",
    "adjacent",
    "special",
    "item"
  }) do
    local Board = Match3Harness.Board(1, 1, {
      {
        content = Match3Harness.Animal(1),
        cover = {type = "Honey", hp = 1},
        ground = {type = "Ice", hp = 1}
      }
    })
    if not Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3BoardModel.Query(Board, Board.cells[1], "visuallyLocked", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return RuleContext:Attack({
        RuleContext:Get(1, 1),
        RuleContext:Get(1, 1)
      }, Source)
    end)
    if Board.cells[1].cover then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if "match" == Source then
      if Board.cells[1].content or not not Board.cells[1].ground then
        return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    else
      if not Board.cells[1].content or not Board.cells[1].ground then
        return Match3Failure.Reject("\229\164\150\233\131\168\233\135\141\229\164\141\232\140\131\229\155\180\228\184\141\232\131\189\231\169\191\233\128\143\229\136\154\230\184\133\233\153\164\231\154\132\232\166\134\231\155\150\229\177\130")
      end
      if not Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
        return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, Source in ipairs({"special", "adjacent"}) do
    local Board = Match3Harness.Board(1, 1, {
      {
        content = Match3Harness.Animal(1),
        cover = {type = "Honey", hp = 1},
        ground = {type = "Ice", hp = 2}
      }
    })
    local RuleContext = Match3Harness.Context(Board, Catalog)
    local Effects = RuleContext:Attack({
      RuleContext:Get(1, 1),
      RuleContext:Get(1, 1)
    }, "special", {
      LayerPolicy = "CoverAndContentV1"
    })
    for _, Effect in ipairs(Effects) do
      Effect.source = Source
    end
    Match3Harness.Hit(Board, Catalog, function()
      return Effects
    end)
    if Board.cells[1].cover then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if "special" == Source then
      if Board.cells[1].content or 1 ~= Board.cells[1].ground.hp then
        return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif not Board.cells[1].content or 2 ~= Board.cells[1].ground.hp then
      return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Board = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Honey", hp = 1},
      ground = {type = "Ice", hp = 2}
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    local FirstAttack = RuleContext:Attack({
      RuleContext:Get(1, 1),
      RuleContext:Get(1, 1)
    }, "special")
    local SecondAttack = RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
    for _, Effect in ipairs(SecondAttack) do
      FirstAttack[#FirstAttack + 1] = Effect
    end
    return FirstAttack
  end)
  if Board.cells[1].cover or Board.cells[1].content or 1 ~= Board.cells[1].ground.hp then
    return Match3Failure.Reject("\233\162\157\229\164\150\231\139\172\231\171\139\230\148\187\229\135\187\231\187\167\231\187\173\229\145\189\228\184\173\229\134\133\233\131\168\239\188\140\228\189\134\229\144\140\230\148\187\229\135\187\233\135\141\229\164\141\232\140\131\229\155\180\228\184\141\231\169\191\233\128\143")
  end
  local RuleContext = Match3Harness.Context(Board, Catalog)
  if Match3Failure.Try(RuleContext.Attack, RuleContext, {}, "special", {LayerPolicy = "Typo"}) then
    return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(RuleContext.Attack, RuleContext, {}, "match", {
    LayerPolicy = "CoverAndContentV1"
  }) then
    return Match3Failure.Reject("Tests/Entities/Match3HoneyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3HoneyEntityRuleTests
