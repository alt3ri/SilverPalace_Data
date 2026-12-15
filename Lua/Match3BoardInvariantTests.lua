local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3BoardInvariantTests = {}

local function Board()
  local Cells = {}
  for Index, Color in ipairs({
    1,
    2,
    1,
    3,
    2,
    1,
    3,
    4,
    3,
    1,
    4,
    5
  }) do
    Cells[Index] = {
      content = Match3Harness.Animal(Color)
    }
  end
  return Match3Harness.Board(3, 4, Cells)
end

local function Corruptions()
  local Mutations = {
    function(B)
      B.cells[2] = nil
    end,
    function(B)
      B.cells[12] = nil
    end,
    function(B)
      B.cells[2].c = 1
    end,
    function(B)
      B.cells[2].r = 0
    end,
    function(B)
      B.cells.extra = {}
    end,
    function(B)
      B.cells[13] = {}
    end,
    function(B)
      B.cells[0] = {}
    end,
    function(B)
      B.cells[1.5] = {}
    end,
    function(B)
      B.cells[2].hole = nil
    end,
    function(B)
      B.cells[12].hole = true
    end,
    function(B)
      B.cells[12].content.id = 0
    end,
    function(B)
      B.cells[12].content.id = -1
    end,
    function(B)
      B.cells[12].content.id = 1.5
    end,
    function(B)
      B.cells[12].content.id = "2"
    end,
    function(B)
      B.cells[12].content.id = nil
    end,
    function(B)
      B.cells[12].content.id = B.cells[11].content.id
    end,
    function(B)
      B.cells[12].content.id = B.nextId
    end,
    function(B)
      B.cells[12].content = false
    end,
    function(B)
      B.cells[12].content.hp = 0
    end,
    function(B)
      B.cells[12].content.hp = 1.5
    end,
    function(B)
      B.nextId = 1
    end,
    function(B)
      B.nextId = math.huge
    end,
    function(B)
      B.nextId = 1.5
    end,
    function(B)
      B.rows = 2
    end,
    function(B)
      B.cols = 0
    end,
    function(B)
      B.moves = -1
    end,
    function(B)
      B.score = math.huge
    end
  }
  return Mutations
end

local function CheckStructure(Catalog)
  local Original = Board()
  local Before = Match3Util.Encode(Original)
  local bValid, Reason = Match3BoardModel.Check(Original, Catalog)
  Match3Harness.Eq(bValid, true)
  Match3Harness.Eq(Reason, nil, "\230\136\144\229\138\159\228\184\141\232\131\189\230\144\186\229\184\166\232\180\159\230\173\165\230\149\176\233\148\153\232\175\175\230\182\136\230\129\175")
  for Index, Corrupt in ipairs(Corruptions()) do
    local Broken = Match3Util.Copy(Original)
    Corrupt(Broken)
    local Encoded = Match3Util.Encode(Broken)
    Match3Harness.Eq(Match3Failure.Try(Match3BoardModel.Check, Broken, Catalog), false, "\228\184\141\229\143\152\233\135\143\229\191\133\233\161\187\230\139\146\231\187\157\231\160\180\229\157\143 " .. Index)
    Match3Harness.Eq(Match3Util.Encode(Broken), Encoded, "\230\160\161\233\170\140\229\143\170\232\175\187")
  end
  Match3Harness.Eq(Match3Util.Encode(Original), Before)
  for _, Path in ipairs({
    "Data/Match3IcicleDemoLevel",
    "Data/Match3SnailProductionDemoLevel"
  }) do
    local Session = Match3Session.New(require(Match3ModulePath .. Path), Catalog)
    Match3Harness.Eq(Match3BoardModel.Check(Session.board, Catalog), true)
    local Broken = Session:Snapshot()
    local States = Path:find("Icicle", 1, true) and require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").States(Broken) or require(Match3ModulePath .. "Core/Match3RouteQueueResolver").States(Broken)
    Match3Harness.Eq(#States > 0, true)
    local Id = States[1].Entity.id
    for _, Cell in ipairs(Broken.cells) do
      if Cell.content then
        Cell.content.id = Id
        break
      end
    end
    Match3Harness.Eq(Match3Failure.Try(Match3BoardModel.Check, Broken, Catalog), false)
  end
end

local function Command()
  local SwapCommand = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  return SwapCommand
end

local function CheckRollback(Catalog)
  for _, bTrace in ipairs({true, false}) do
    for Index, Corrupt in ipairs(Corruptions()) do
      local Original = Board()
      local Before = Match3Util.Encode(Original)
      local Run = Match3ResolvePipeline.Run
      local bWritten = false
      
      function Match3ResolvePipeline.Run(B, ...)
        Run(B, ...)
        bWritten = B.moves == Original.moves - 1 and #B.events > 0
        Corrupt(B)
      end
      
      local bCalled, After, Result = Match3Failure.Try(Match3CommandExecutor.Execute, Original, Command(), Catalog, bTrace)
      Match3ResolvePipeline.Run = Run
      Match3Harness.Eq(bCalled, true)
      Match3Harness.Eq(bWritten, true)
      Match3Harness.Eq(Result.ok, false, "\231\156\159\229\174\158\229\134\153\229\144\142\233\151\168\231\166\129 " .. Index)
      Match3Harness.Eq(After == Original, true)
      Match3Harness.Eq(Result.events, {})
      Match3Harness.Eq(Result.trace, nil)
      Match3Harness.Eq(Match3Util.Encode(Original), Before)
    end
  end
end

local function CheckTraceBoundary(Catalog)
  for _, Mode in ipairs({
    "begin",
    "finish",
    "cleanup"
  }) do
    local Session = Match3Session.New(Board().level, Catalog)
    local Original, Before = Session.board, Match3Util.Encode(Session.board)
    local Begin, Finish = Match3ResolveTrace.Begin, Match3ResolveTrace.Finish
    local FailedBoard, bWritten
    if "begin" == Mode or "cleanup" == Mode then
      function Match3ResolveTrace.Begin(B, ...)
        Begin(B, ...)
        
        FailedBoard = B
        return Match3Failure.Reject("ExpectedTraceBeginFailure")
      end
    end
    
    function Match3ResolveTrace.Finish(B, bCommit)
      FailedBoard = B
      if bCommit and "finish" == Mode then
        bWritten = B.revision == Original.revision + 1 and 1 == #B.commands and #B.events > 0
        return Match3Failure.Reject("ExpectedTraceFinishFailure")
      end
      if not bCommit and "cleanup" == Mode then
        Finish(B, false)
        return Match3Failure.Reject("ExpectedTraceCleanupFailure")
      end
      return Finish(B, bCommit)
    end
    
    local bCalled, Result = Match3Failure.Try(Session.Command, Session, Command())
    Match3ResolveTrace.Begin, Match3ResolveTrace.Finish = Begin, Finish
    Match3Harness.Eq(bCalled, true, "Session\228\184\141\232\131\189\229\155\160nil\231\187\147\230\158\156\228\184\173\230\150\173")
    Match3Harness.Eq(Result.ok, false)
    Match3Harness.Eq(Result.reason:find("finish" == Mode and "ExpectedTraceFinishFailure" or "ExpectedTraceBeginFailure", 1, true) ~= nil, true, "\228\191\157\231\149\153\231\172\172\228\184\128\229\142\159\229\155\160")
    Match3Harness.Eq(Result.events, {})
    Match3Harness.Eq(Result.trace, nil)
    Match3Harness.Eq(Session.board == Original, true)
    Match3Harness.Eq(Match3Util.Encode(Session.board), Before)
    Match3Harness.Eq(Finish(FailedBoard, false), nil, "\229\164\177\232\180\165Trace\229\186\148\232\167\163\233\153\164\229\133\179\232\129\148")
    if "finish" == Mode then
      Match3Harness.Eq(bWritten, true)
    end
    Match3Harness.Eq(Session:Command(Command()).ok, true, "\228\184\139\230\157\161\229\144\136\230\179\149\229\145\189\228\187\164\229\143\170\230\137\163\228\184\128\230\172\161\230\173\165")
    Match3Harness.Eq(Session.board.moves, Original.moves - 1)
  end
end

function Match3BoardInvariantTests.Run(Catalog)
  CheckStructure(Catalog)
  CheckRollback(Catalog)
  CheckTraceBoundary(Catalog)
  local Initialize = Match3CommandExecutor.InitializeStable
  
  function Match3CommandExecutor.InitializeStable(B, ...)
    Initialize(B, ...)
    B.nextId = 1
  end
  
  local bCalled = Match3Failure.Try(Match3Session.New, Board().level, Catalog)
  Match3CommandExecutor.InitializeStable = Initialize
  Match3Harness.Eq(bCalled, false, "\230\151\160\229\188\128\229\177\128\232\175\183\230\177\130\228\185\159\229\191\133\233\161\187\229\156\168\228\186\164\228\187\152Session\229\137\141\233\170\140\231\155\152")
end

return Match3BoardInvariantTests
