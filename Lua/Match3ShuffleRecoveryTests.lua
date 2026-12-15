local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ShuffleResolver = require(Match3ModulePath .. "Core/Match3ShuffleResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ShuffleRecoveryTests = {}

local function HasLegalMove(Board, Catalog)
  return #Match3CommandExecutor.LegalMoves(Board, Catalog) > 0
end

local function CheckIdentity(Catalog)
  local Board = Match3Harness.Board(1, 5, {
    {
      content = Match3Harness.Animal(1, "Bird"),
      underlay = {type = "Ice", hp = 2}
    },
    {
      content = Match3Harness.Animal(2, "LineV")
    },
    {
      content = {type = "Pod"}
    },
    {
      content = Match3Harness.Animal(3),
      cover = {type = "Cage", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  local First, Second = Board.cells[1].content, Board.cells[2].content
  local Before = Match3Util.Encode(Board)
  local Search = Match3ShuffleResolver.Search(Board, Catalog, HasLegalMove)
  Match3Harness.Eq(Search.status, "playable_permutation_found")
  Match3Harness.Eq(Search.cells, 2)
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\230\144\156\231\180\162\228\184\141\229\190\151\228\191\174\230\148\185\232\190\147\229\133\165/\229\177\130\230\167\189/\233\154\143\230\156\186")
  local Invalid = {
    {},
    {
      First.id
    },
    {
      First.id,
      First.id
    },
    {
      First.id,
      Board.cells[4].content.id
    },
    {
      First.id,
      999999
    },
    {
      First.id,
      Second.id,
      extra = true
    },
    {
      [1] = First.id,
      [3] = Second.id
    },
    {
      First.id,
      Second.id,
      [1.5] = 1
    }
  }
  for _, Order in ipairs(Invalid) do
    Match3Harness.Eq(Match3Failure.Try(Match3ShuffleResolver.ApplyOrder, Board, Catalog, Order), false)
    Match3Harness.Eq(Match3Util.Encode(Board), Before, "\230\139\146\231\187\157\229\141\138\230\142\146\229\136\151\230\151\182\228\184\141\232\131\189\229\133\136\231\167\187\229\138\168\228\184\128\233\131\168\229\136\134")
  end
  Match3Harness.Eq(Match3ShuffleResolver.ApplyOrder(Board, Catalog, {
    Second.id,
    First.id
  }), 2)
  Match3Harness.Eq(Board.cells[1].content == Second and Board.cells[2].content == First, true, "\230\143\144\228\186\164\229\191\133\233\161\187\228\191\157\231\149\153\229\142\159\229\175\185\232\177\161\229\143\138ID\239\188\140\228\184\141\233\135\141\233\128\160\229\144\140\232\137\178\229\174\158\228\189\147")
  local Expected = Match3Util.Copy(Board)
  Expected.cells[1].content, Expected.cells[2].content = Expected.cells[2].content, Expected.cells[1].content
  Match3Harness.Eq(Match3Util.Encode(Expected), Before, "\229\143\170\229\133\129\232\174\184\230\142\146\229\136\151\229\134\133\229\174\185\239\188\140\229\133\182\228\187\150\229\177\130/\229\186\147\229\173\152/\233\154\143\230\156\186\228\184\141\229\143\152")
end

local function CheckSearchBoundaries(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = {type = "Coin"}
    }
  })
  local Before = Match3Util.Encode(Board)
  local Search = Match3ShuffleResolver.Search(Board, Catalog, HasLegalMove)
  Match3Harness.Eq(Search.status, "no_playable_permutation")
  Match3Harness.Eq(Search.arrangements, 6, "\233\162\156\232\137\178\231\155\184\229\144\140\228\185\159\228\184\141\232\131\189\229\144\136\229\185\182\228\184\141\229\144\140\232\186\171\228\187\189\229\136\134\230\148\175")
  Match3Harness.Eq(Search.exhaustive, true)
  Match3Harness.Eq(Search.candidateOrder, nil)
  Search = Match3ShuffleResolver.Search(Board, Catalog, HasLegalMove, 1)
  Match3Harness.Eq(Search.status, "search_budget_exhausted")
  Match3Harness.Eq(Search.nodes, 1)
  Match3Harness.Eq(Search.exhaustive, false)
  Match3Harness.Eq(Search.candidateOrder, nil)
  for _, Budget in ipairs({
    false,
    true,
    0,
    1.5,
    100001,
    "1"
  }) do
    Match3Harness.Eq(Match3Failure.Try(Match3ShuffleResolver.Search, Board, Catalog, HasLegalMove, Budget), false)
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before)
  Board.level.refill, Board.level.allowDeadlock = true, false
  Before = Match3Util.Encode(Board)
  local bAccepted, Reason = Match3Failure.Try(Match3CommandExecutor.EnsurePlayable, Board, Catalog, Match3Harness.Context(Board, Catalog), false)
  Match3Harness.Eq(bAccepted, false)
  Match3Harness.Eq(Reason:find("\230\156\137\231\149\140\230\144\156\231\180\162=no_playable_permutation", 1, true) ~= nil, true)
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\229\164\177\232\180\165\232\175\149\230\142\146\228\184\141\230\179\132\230\188\143\233\154\143\230\156\186/\228\186\139\228\187\182\239\188\140\228\184\141\230\138\138\230\173\187\231\155\152\230\148\185\230\136\144lost")
end

local function CheckRandomCompatibility(Catalog)
  local bRetried = false
  for Seed = 1, 12 do
    local Cells = {}
    for Index, Color in ipairs({
      1,
      2,
      1,
      2,
      3,
      2,
      1,
      2,
      3
    }) do
      Cells[Index] = {
        content = Match3Harness.Animal(Color)
      }
    end
    local Board = Match3Harness.Board(3, 3, Cells)
    Board.level.refill, Board.level.allowDeadlock, Board.rng = true, false, Match3Random.New(Seed)
    local Expected, Attempts = Match3Util.Copy(Board), 0
    for Attempt = 1, 100 do
      local Targets, Entities = {}, {}
      for _, Cell in ipairs(Expected.cells) do
        if Match3BoardModel.Query(Expected, Cell, "movable", Catalog) and Match3BoardModel.Query(Expected, Cell, "shuffleable", Catalog) then
          Targets[#Targets + 1], Entities[#Entities + 1] = Cell, Cell.content
        end
      end
      Match3Random.Shuffle(Expected.rng, Entities)
      for Index, Cell in ipairs(Targets) do
        Cell.content = Entities[Index]
      end
      if 0 == #Match3MatchResolver.Find(Expected, Catalog) and HasLegalMove(Expected, Catalog) then
        Attempts = Attempt
        break
      end
    end
    Match3Harness.Eq(Attempts > 0, true, "\229\133\188\229\174\185\230\128\167\230\160\183\230\156\172\229\191\133\233\161\187\229\156\168\230\151\167\233\154\143\230\156\186\232\183\175\229\190\132\229\134\133\230\136\144\229\138\159")
    bRetried = bRetried or Attempts > 1
    Match3ResolveTrace.Begin(Board, {kind = "item", item = "Shuffle"})
    Match3Harness.Eq(Match3CommandExecutor.EnsurePlayable(Board, Catalog, Match3Harness.Context(Board, Catalog), true), true)
    local Trace = Match3ResolveTrace.Finish(Board, true)
    Match3Harness.Eq(#Board.events, 1, "\229\186\159\229\188\131\232\175\149\230\142\146\228\184\141\232\131\189\231\148\159\230\136\144\231\155\174\230\160\135\228\186\139\228\187\182")
    Match3Harness.Eq(Board.events[1].kind, "shuffled")
    Match3Harness.Eq(#Trace.Records, 2, "\228\184\128\230\172\161\231\156\159\229\174\158shuffle\229\146\140\230\156\128\231\187\136committed\239\188\140\228\184\141\230\146\173\230\148\190\232\162\171\230\139\146\231\187\157\231\154\132\230\142\146\229\136\151")
    Match3Harness.Eq(Trace.Records[1].Kind, "shuffle")
    Match3Harness.Eq(Trace.Records[2].Kind, "committed")
    local WithoutEvents = Match3Util.Copy(Board)
    WithoutEvents.events = {}
    Match3Harness.Eq(WithoutEvents, Expected, "\230\151\162\230\156\137\230\136\144\229\138\159\232\183\175\229\190\132\231\154\132\229\174\158\228\189\147/\233\154\143\230\156\186/\230\173\165\230\149\176/\229\186\147\229\173\152/\231\155\174\230\160\135\229\157\135\228\191\157\230\140\129\228\184\128\232\135\180")
  end
  Match3Harness.Eq(bRetried, true, "\229\191\133\233\161\187\229\174\158\233\153\133\232\166\134\231\155\150\229\164\177\232\180\165\229\144\142\233\135\141\232\175\149\239\188\140\228\184\141\229\143\170\233\170\140\232\175\129\233\166\150\230\142\146\230\136\144\229\138\159")
end

function Match3ShuffleRecoveryTests.Run(Catalog)
  CheckIdentity(Catalog)
  CheckSearchBoundaries(Catalog)
  CheckRandomCompatibility(Catalog)
end

return Match3Failure.Expose(Match3ShuffleRecoveryTests)
