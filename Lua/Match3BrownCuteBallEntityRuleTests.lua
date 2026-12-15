local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")

local function Match3BrownCuteBallEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "BrownCuteBall"
      }
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local Runtime = Match3Harness.Hit(Board, Catalog, function()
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
        source = "match",
        attack = 1
      }
    }
    return Requests
  end)
  if Board.cells[1].cover.ready or 0 ~= Board.score or not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3BrownCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "special",
        attack = 1
      },
      {
        kind = "hit",
        r = 1,
        c = 1,
        source = "item",
        attack = 2
      }
    }
    return Requests
  end, Runtime)
  if not Board.cells[1].cover.ready or 10 ~= Board.score or not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3BrownCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3ResolvePipeline.Run(Board, Catalog, Match3Harness.Context(Board, Catalog), {}, nil, false, Runtime)
  if Board.cells[1].cover.type ~= "GreyCuteBall" or Board.cells[2].cover.type ~= "GreyCuteBall" then
    return Match3Failure.Reject("Tests/Entities/Match3BrownCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 10 ~= Board.score then
    return Match3Failure.Reject("\229\136\134\232\163\130\228\184\141\232\131\189\229\134\141\230\140\137\231\167\187\233\153\164\232\191\189\229\138\160\229\190\151\229\136\134")
  end
  Match3EntitySpecValidator.Check({
    type = "BrownCuteBall"
  }, "cover", Catalog)
  for _, Invalid in ipairs({
    {
      type = "BrownCuteBall",
      hp = 1
    },
    {
      type = "BrownCuteBall",
      state = 1
    },
    {
      type = "BrownCuteBall",
      ready = true
    }
  }) do
    if Match3Failure.Try(Match3EntitySpecValidator.Check, Invalid, "cover", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BrownCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3BrownCuteBallEntityRuleTests
