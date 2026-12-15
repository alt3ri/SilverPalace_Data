local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")

local function Match3GreyCuteBallEntityRuleTests(Catalog)
  for _, Source in ipairs({
    "adjacent",
    "special",
    "item"
  }) do
    local Board = Match3Harness.Board(1, 1, {
      {
        content = Match3Harness.Animal(2),
        cover = {
          type = "GreyCuteBall",
          hp = 1
        }
      }
    })
    local Runtime = Match3Harness.Hit(Board, Catalog, function()
      local Requests = {
        {
          kind = "hit",
          r = 1,
          c = 1,
          source = Source,
          attack = 1
        },
        {
          kind = "hit",
          r = 1,
          c = 1,
          source = Source,
          attack = 1
        }
      }
      return Requests
    end)
    if not (not Board.cells[1].cover and Board.cells[1].content) or 10 ~= Board.score then
      return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Hit(Board, Catalog, function()
      local Requests = {
        {
          kind = "hit",
          r = 1,
          c = 1,
          source = "special",
          attack = 2
        }
      }
      return Requests
    end, Runtime)
    if Board.cells[1].content then
      return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Board = Match3Harness.Board(3, 2, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {hole = true},
    {hole = true},
    {},
    {hole = true},
    {}
  })
  Board.level.portals = {
    ["1,1"] = {r = 2, c = 2}
  }
  local CoverId, HostId = Board.cells[1].cover.id, Board.cells[1].content.id
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content or not not Board.cells[1].cover then
    return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[6].cover.id ~= CoverId or Board.cells[6].content.id ~= HostId then
    return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Rule = Catalog.Get("Entities", "GreyCuteBall")
  local RuleContext = Match3Harness.Context(Board, Catalog)
  if 1 ~= #Rule.Turn(RuleContext, Board.cells[6].cover, Board.cells[6]) then
    return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.events[#Board.events + 1] = {kind = "spawned", id = CoverId}
  if 0 ~= #Rule.Turn(RuleContext, Board.cells[6].cover, Board.cells[6]) then
    return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.events = {}
  Board.status = "bonus"
  if 0 ~= #Rule.Turn(RuleContext, Board.cells[6].cover, Board.cells[6]) then
    return Match3Failure.Reject("Tests/Entities/Match3GreyCuteBallEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3GreyCuteBallEntityRuleTests
