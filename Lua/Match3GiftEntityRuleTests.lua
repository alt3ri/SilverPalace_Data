local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3GiftEntityRuleTests(Catalog)
  local Gift = {
    type = "Gift",
    color = 2,
    propList = {
      {item = "Hammer", count = 2},
      {item = "RocketV", count = 1}
    }
  }
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(2)
    },
    {content = Gift},
    {
      content = Match3Harness.Animal(2)
    }
  })
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3GiftEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return Match3ResolvePipeline.MatchEffects(Board, RuleContext, Match3MatchResolver.Find(Board, Catalog))
  end)
  if Board.cells[2].content then
    return Match3Failure.Reject("Tests/Entities/Match3GiftEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.items.Hammer, 11)
  Match3Harness.Eq(Board.items.RocketV, 10)
  local Direct = Match3Harness.Board(1, 1, {
    {content = Gift}
  })
  Match3Harness.Hit(Direct, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "adjacent",
        attack = 1
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 1
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 1
      }
    }
    return Requests
  end)
  Match3Harness.Eq(Direct.items.Hammer, 11)
  Match3Harness.Eq(Direct.score, 10)
  local ItemBoard = Match3Harness.Board(1, 1, {
    {content = Gift}
  })
  local Final, Result = Match3CommandExecutor.Execute(ItemBoard, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  Match3Harness.Eq(Final.items.Hammer, 10, "9-1+2\239\188\140\230\136\144\229\138\159\230\182\136\232\180\185\229\144\142\230\137\141\230\143\144\228\186\164\229\165\150\229\138\177")
  Match3Harness.Eq(Final.moves, 10)
  Match3Harness.Eq(ItemBoard.items.Hammer, 9, "\229\142\159\228\186\139\229\138\161\230\156\170\232\162\171\228\191\174\230\148\185")
  local Invalid = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "Gift",
        color = 1,
        propList = {
          {item = "hammer", count = 1}
        }
      }
    }
  })
  if Match3Failure.Try(Match3LevelValidator.Check, Invalid.level, Catalog) then
    return Match3Failure.Reject("\232\191\144\232\161\140\230\151\182\228\184\141\230\138\138\229\142\159\229\167\139\233\129\147\229\133\183\229\144\141\231\140\156\230\136\144\233\161\185\231\155\174ID")
  end
end

return Match3GiftEntityRuleTests
