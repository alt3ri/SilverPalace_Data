local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3TimedCoverTraitRuleTests(Catalog)
  local Trait = Catalog.Get("Traits", "TimedCover")
  for _, Property in ipairs({
    "movable",
    "matchable",
    "specialConvertible",
    "throwTarget",
    "collectible"
  }) do
    if Trait.Query(Property, {state = 0}) ~= nil then
      return Match3Failure.Reject("\229\188\128\230\148\190\233\161\187\231\187\167\230\137\191\229\134\133\229\174\185\231\137\169\232\181\132\230\160\188")
    end
    if Trait.Query(Property, {state = 1}) ~= false then
      return Match3Failure.Reject("\233\151\173\229\144\136\233\161\187\230\139\146\231\187\157\230\156\172\230\160\188\229\138\168\228\189\156")
    end
  end
  if nil ~= Trait.Query("lineStop", {state = 1}) then
    return Match3Failure.Reject("\228\184\141\232\135\134\233\128\160\232\191\156\231\171\175\229\176\132\231\186\191\230\136\170\230\150\173")
  end
  if not Trait.Query("acceptsContent", {state = 0}) or not not Trait.Query("acceptsContent", {state = 1}) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Trait.Query("attackTransparent", {}) or not Trait.Query("visuallyLocked", {state = 1}) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3Harness.Board(1, 2, {
    {
      cover = {
        type = "SingleTurnTile",
        state = 0
      }
    },
    {
      cover = {
        type = "SingleTurnTile",
        state = 1
      }
    }
  })
  if not Match3BoardModel.CanReceiveContent(Board, Board.cells[1], Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.CanReceiveContent(Board, Board.cells[2], Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.cells[1].content = Match3BoardModel.Entity(Board, {type = "Snow", hp = 1})
  if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.CanReceiveContent(Board, Board.cells[1], Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3TimedCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3TimedCoverTraitRuleTests
