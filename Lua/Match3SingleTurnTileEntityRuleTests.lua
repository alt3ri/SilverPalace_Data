local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3SingleTurnTileEntityRuleTests(Catalog)
  for _, State in ipairs({0, 1}) do
    local Board = Match3Harness.Board(1, 1, {
      {
        content = Match3Harness.Animal(1),
        ground = {type = "Ice", hp = 2},
        cover = {
          type = "SingleTurnTile",
          state = State,
          countDownVal = 3
        }
      }
    })
    if not Match3LevelValidator.Check(Board.level, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3SingleTurnTileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog), 0 == State)
    Match3Harness.Eq(Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog), 0 == State)
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return RuleContext:Attack({
        RuleContext:Get(1, 1)
      }, "item")
    end)
    if not Board.cells[1].cover then
      return Match3Failure.Reject("\231\191\187\230\157\191\228\184\141\232\131\189\228\189\156\228\184\186\232\128\144\228\185\133\233\154\156\231\162\141\229\135\187\230\175\129")
    end
    if 1 == State then
      if not Board.cells[1].content or 2 ~= Board.cells[1].ground.hp then
        return Match3Failure.Reject("Tests/Entities/Match3SingleTurnTileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif Board.cells[1].content or 1 ~= Board.cells[1].ground.hp then
      return Match3Failure.Reject("Tests/Entities/Match3SingleTurnTileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Falling = Match3Harness.Board(2, 1, {
      {
        content = Match3Harness.Animal(1)
      },
      {
        cover = {
          type = "SingleTurnTile",
          state = State
        }
      }
    })
    local CoverId = Falling.cells[2].cover.id
    Match3GravityResolver.Resolve(Falling, Catalog, Match3Harness.Context(Falling, Catalog))
    if Falling.cells[2].cover.id ~= CoverId then
      return Match3Failure.Reject("Tests/Entities/Match3SingleTurnTileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Falling.cells[2].content ~= nil, 0 == State, "\228\187\133\229\188\128\230\148\190\231\169\186cover\229\133\129\232\174\184\230\142\137\232\144\189\229\133\165\230\160\188")
  end
  local Board = Match3Harness.Board(1, 1, {
    {
      cover = {
        type = "SingleTurnTile",
        state = 0,
        countDownVal = 3
      }
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  for _, Expected in ipairs({
    2,
    1,
    3
  }) do
    Match3ResolvePipeline.Run(Board, Catalog, RuleContext, nil, nil, true)
    Match3Harness.Eq(Board.cells[1].cover.countDownVal, Expected)
  end
  Match3Harness.Eq(Board.cells[1].cover.state, 1, "\230\175\143\230\172\161\230\156\137\230\149\136\230\153\174\233\128\154\228\186\164\230\141\162\228\187\133\230\142\168\232\191\155\228\184\128\230\172\161\239\188\1403\230\172\161\229\144\142\231\191\187\233\157\162")
  Match3ResolvePipeline.Run(Board, Catalog, RuleContext, nil, nil, false)
  Match3Harness.Eq(Board.cells[1].cover.countDownVal, 3, "\233\129\147\229\133\183\228\184\141\230\142\168\232\191\155")
  Board.status = "won"
  Match3ResolvePipeline.Run(Board, Catalog, RuleContext, nil, nil, true)
  Match3Harness.Eq(Board.cells[1].cover.countDownVal, 3, "Bonus\228\184\141\230\142\168\232\191\155")
  Board.status = "playing"
  Board.cells[1].cover.turnEnabled = false
  Match3ResolvePipeline.Run(Board, Catalog, RuleContext, nil, nil, true)
  Match3Harness.Eq(Board.cells[1].cover.countDownVal, 3, "\230\152\190\229\188\143\231\173\155\233\128\137\231\166\129\231\148\168\228\184\141\230\142\168\232\191\155")
  local Targets = Match3Harness.Board(1, 2, {
    {
      cover = {
        type = "SingleTurnTile",
        state = 0
      },
      content = Match3Harness.Animal(1)
    },
    {
      cover = {
        type = "SingleTurnTile",
        state = 1
      },
      content = Match3Harness.Animal(2)
    }
  })
  local Requests = Catalog.Get("Abilities", "TargetAttack").Build(Match3Harness.Context(Targets, Catalog), {id = -1}, {r = 1, c = 1}, {count = 2})
  Match3Harness.Eq(#Requests, 1, "\229\188\128\230\148\190\232\166\134\231\155\150\233\128\143\230\152\142\230\159\165\232\175\162\228\184\139\229\177\130\239\188\140\233\151\173\229\144\136\229\133\141\231\150\171\232\166\134\231\155\150\228\184\141\229\143\175\233\128\137")
  Match3Harness.Eq(Requests[1].c, 1)
  local Rule = Catalog.Get("Entities", "SingleTurnTile")
  local Opening = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "SingleTurnTile",
        state = 1,
        countDownVal = 1
      }
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  Match3ResolvePipeline.Run(Opening, Catalog, Match3Harness.Context(Opening, Catalog), nil, nil, true)
  if 0 ~= Opening.cells[2].cover.state then
    return Match3Failure.Reject("\231\191\187\233\157\162\229\144\142\228\187\141\228\191\157\231\149\153\229\155\186\229\174\154\232\166\134\231\155\150\229\177\130")
  end
  for _, Cell in ipairs(Opening.cells) do
    if Cell.content then
      return Match3Failure.Reject("\231\191\187\233\157\162\233\135\138\230\148\190\231\154\132\230\150\176\229\140\185\233\133\141\229\191\133\233\161\187\232\191\155\229\133\165\229\134\141\230\172\161\231\168\179\229\174\154\239\188\140\228\184\141\231\173\137\228\184\139\228\184\128\230\172\161\230\147\141\228\189\156")
    end
  end
  local EmptyLevel = Match3Harness.Board(1, 2, {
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
  }).level
  EmptyLevel.refill = true
  local Created = require(Match3ModulePath .. "Session/Match3Session").New(EmptyLevel, Catalog)
  if not Created.board.cells[1].content or not not Created.board.cells[2].content then
    return Match3Failure.Reject("\229\188\128\229\177\128\229\161\171\233\154\143\230\156\186\228\189\141\231\189\174\229\144\140\230\160\183\233\129\181\229\174\136\231\169\186cover\229\133\165\230\160\188\232\181\132\230\160\188")
  end
  for _, Entity in ipairs({
    {state = 2},
    {state = false},
    {countDownVal = 0},
    {countDownVal = 4},
    {countDownVal = 1.5},
    {turnEnabled = 1},
    {hp = 3}
  }) do
    if Match3Failure.Try(Rule.Validate, Entity) then
      return Match3Failure.Reject("\233\157\158\230\179\149\231\191\187\230\157\191\229\173\151\230\174\181\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3SingleTurnTileEntityRuleTests
