local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3GlowFlowerEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = {
        type = "GlowFlower",
        hp = 3,
        attackCount = 16
      }
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Octopus"}
    }
  })
  Board.goals[#Board.goals + 1] = {
    definition = {
      kind = "EntityClear",
      type = "GlowFlower",
      count = 1
    },
    progress = 0
  }
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3GlowFlowerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3GlowFlowerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3GlowFlowerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LastResult
  for HitIndex = 1, 3 do
    Board, LastResult = Match3CommandExecutor.Execute(Board, {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 1
    }, Catalog)
    if not LastResult.ok then
      return Match3Failure.Reject(LastResult.reason)
    end
    Match3Harness.Eq(Board.moves, 10, "\233\129\147\229\133\183\232\147\132\231\167\175\228\184\141\232\128\151\230\173\165")
    if HitIndex < 3 then
      Match3Harness.Eq(Board.cells[1].content.hp, 3 - HitIndex)
      Match3Harness.Eq(Board.goals[2].progress, 0, "\230\156\170\233\135\138\230\148\190\228\184\141\230\143\144\229\137\141\232\174\161\230\184\133\233\153\164\231\155\174\230\160\135")
    end
  end
  if Board.cells[1].content or not Board.cells[3].content then
    return Match3Failure.Reject("Tests/Entities/Match3GlowFlowerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.cells[2].content.hp, 1, "\228\187\133\228\184\128\228\184\170\229\144\136\230\179\149\231\155\174\230\160\135\239\188\140\228\184\141\232\131\189\233\135\141\229\164\141\230\137\147\230\187\16116\230\172\161")
  Match3Harness.Eq(Board.goals[2].progress, 1)
  Match3Harness.Eq(Board.score, 40, "\228\184\137\230\172\161\232\147\132\231\167\175\229\138\160\228\184\128\230\172\161\231\155\174\230\160\135\229\135\143\229\177\130\239\188\140\228\184\141\233\135\141\229\164\141\232\174\161\231\167\187\233\153\164\229\136\134")
  local Attacks = 0
  for _, Record in ipairs(LastResult.trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" then
      Attacks = Attacks + 1
      Match3Harness.Eq(Record.Details.BindingId, "GlowFlower")
      Match3Harness.Eq(#Record.Details.Cells, 1)
      Match3Harness.Eq(Record.Details.Origin, {r = 1, c = 1})
    end
  end
  Match3Harness.Eq(Attacks, 1)
  for _, Count in ipairs({
    0,
    17,
    0.5,
    "2"
  }) do
    Board.level.cells[1].content.attackCount = Count
    if Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3GlowFlowerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Board.level.cells[1].content.attackCount = nil
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("\231\155\174\230\160\135\228\184\138\233\153\144\229\143\175\231\188\186\231\156\129")
  end
  Board.level.cells[1].content.ready = true
  if Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog) then
    return Match3Failure.Reject("\229\133\179\229\141\161\228\184\141\230\142\165\229\143\151\232\191\144\232\161\140\230\151\182\229\176\177\231\187\170\229\173\151\230\174\181")
  end
end

return Match3GlowFlowerEntityRuleTests
