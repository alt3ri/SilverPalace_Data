local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFixtures")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3SameColorLineAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "SameColorLine")
  for Color = 1, 6 do
    local Board = Match3BoardModel.New(Match3Fixtures.Level(1, Color))
    local Before = Match3Util.Copy(Board)
    local Context = Match3Harness.Context(Board, Catalog)
    local Entity = Board.cells[25].content
    local Requests = Ability.Build(Context, Entity, Board.cells[25], Entity)
    if 3 ~= #Requests then
      return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for Index, CellIndex in ipairs({
      1,
      10,
      19
    }) do
      local Request = Requests[Index]
      if Request.kind ~= "transform" or Request.id ~= Board.cells[CellIndex].content.id then
        return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Request.special ~= (2 == Index and "LineV" or "LineH") or not Request.activate then
        return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Request.sourceEntityId ~= Entity.id then
        return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    Match3Harness.Eq(Board, Before, "\233\128\137\231\130\185\228\184\141\228\191\174\230\148\185\230\163\139\231\155\152/\233\154\143\230\156\186/\228\186\139\228\187\182")
    Board.cells[1].cover = Match3BoardModel.Entity(Board, {type = "Cage", hp = 1})
    Board.cells[10].content.special = "Bomb"
    Board.cells[19].content = Match3BoardModel.Entity(Board, {
      type = "Balloon",
      color = Color,
      countDownVal = 3
    })
    Requests = Ability.Build(Context, Entity, Board.cells[25], Entity)
    if 1 ~= #Requests or Requests[1].id ~= Board.cells[29].content.id then
      return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Board.cells[29].hole = true
    Board.cells[29].content = nil
    if 0 ~= #Ability.Build(Context, Entity, Board.cells[25], Entity) then
      return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Specials in ipairs({
    {},
    {"LineH", "LineH"},
    {"Bomb"},
    {9},
    {
      "LineH",
      "LineV",
      "LineH"
    }
  }) do
    if Match3Failure.Try(Ability.Validate, {selectionPolicy = "RowMajorV1", lineSpecials = Specials}) then
      return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Ability.Validate, {
    selectionPolicy = "RandomGuess",
    lineSpecials = {"LineH"}
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Ability.Validate, {
    selectionPolicy = "RowMajorV1",
    lineSpecials = {
      [1] = "LineH",
      [3] = "LineV"
    }
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3SameColorLineAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3SameColorLineAbilityRuleTests
