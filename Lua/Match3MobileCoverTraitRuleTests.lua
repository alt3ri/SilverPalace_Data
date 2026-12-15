local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function Match3MobileCoverTraitRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(2),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {}
  })
  local Origin, Target = Board.cells[1], Board.cells[2]
  for _, Property in ipairs({
    "swappable",
    "matchable",
    "shuffleable",
    "specialConvertible",
    "throwTarget",
    "collectible"
  }) do
    if Match3BoardModel.Query(Board, Origin, Property, Catalog) then
      return Match3Failure.Reject(Property)
    end
  end
  if not Match3BoardModel.Query(Board, Origin, "movable", Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, Origin, "visuallyLocked", Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, Origin, "colorAttackTarget", Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.CanMoveContent(Board, Origin, Target, Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Target.cover = {
    id = 99,
    type = "SingleTurnTile",
    state = 0
  }
  if not Match3BoardModel.CanReceiveContent(Board, Target, Catalog) then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.CanMoveContent(Board, Origin, Target, Catalog) then
    return Match3Failure.Reject("\228\184\141\232\131\189\229\143\160\231\155\150\231\155\174\230\160\135\229\188\128\230\148\190\232\166\134\231\155\150\231\137\169")
  end
  Target.cover = nil
  local Content, Cover = Origin.content, Origin.cover
  if Match3BoardModel.MoveContent(Board, Origin, Target, Catalog) ~= Cover then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Origin.content or Origin.cover or Target.content ~= Content or Target.cover ~= Cover then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if nil ~= Catalog.Get("Traits", "MobileCover").Query("movable", Cover, "content") then
    return Match3Failure.Reject("Tests/Traits/Match3MobileCoverTraitRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3MobileCoverTraitRuleTests
