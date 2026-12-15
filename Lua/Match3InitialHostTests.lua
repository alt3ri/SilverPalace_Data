local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3InitialHostResolver = require(Match3ModulePath .. "Core/Match3InitialHostResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3InitialHostTests = {}
local Positions = {
  {2, 2},
  {9, 5},
  {9, 5},
  {10, 4},
  {12, 8},
  {12, 8},
  {13, 5},
  {15, 2},
  {16, 4},
  {17, 5},
  {17, 5},
  {17, 5}
}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Hammer(Position)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = Position[1],
    c = Position[2]
  }
  return Command
end

local function CheckRollback(Before, Command, Catalog, EventKind)
  local Original = Catalog.Get("Goals", "EntityClear")
  local Failing = Match3Util.Copy(Original)
  local bObserved = false
  
  function Failing.Count(Definition, Event)
    if Event.kind == EventKind then
      bObserved = true
      return Match3Failure.Reject("ExpectedInitialHostRollback:" .. EventKind)
    end
    return Original.Count(Definition, Event)
  end
  
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(Failing)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local RolledBack, Result = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObserved or Result.ok or Result.trace or 0 ~= #Result.events or RolledBack ~= Before then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedInitialHostRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("\229\134\153\229\144\142\229\164\177\232\180\165\233\161\187\229\155\158\230\187\154\229\174\191\228\184\187\229\142\134\229\143\178\227\128\129\233\154\143\230\156\186\227\128\129ID\227\128\129\229\186\147\229\173\152\229\146\140\233\149\156\229\164\180")
  end
end

local function CheckColorRecovery(Catalog)
  local Cells = {}
  for Index = 1, 15 do
    Cells[Index] = {hole = true}
  end
  for _, Index in ipairs({
    3,
    5,
    13
  }) do
    Cells[Index] = {
      randomAnimal = true,
      cover = {type = "Cage", hp = 1}
    }
  end
  Cells[13].randomSpecial = "LineH"
  Cells[8] = {
    content = {type = "Animal", color = 5}
  }
  Cells[11] = {
    content = {type = "Animal", color = 6}
  }
  Cells[12] = {
    content = {type = "Animal", color = 6}
  }
  local Before = Match3Harness.Board(3, 5, Cells)
  Before.level.refill, Before.level.colorWeights = true, {
    0,
    0,
    0,
    0,
    2,
    3
  }
  Before.rng = Match3Random.New(4)
  local Original = Match3Util.Encode(Before)
  local ExpectedRng = Match3Util.Copy(Before.rng)
  Match3Harness.Eq(Match3Random.Index(ExpectedRng, 5), 2, "\233\166\150\233\128\1375\233\128\160\230\136\144\231\156\159\229\174\158\229\144\142\231\188\128\230\173\187\232\183\175")
  Match3Random.Index(ExpectedRng, 5)
  Match3Random.Index(ExpectedRng, 2)
  local After = Match3InitialHostResolver.Apply(Before, Catalog)
  Match3Harness.Eq(After.cells[3].content.color, 6, "\232\183\168\232\182\138\228\184\173\233\151\180\230\151\160\229\133\179\229\174\191\228\184\187\229\155\158\230\186\175")
  Match3Harness.Eq(After.cells[13].content.color, 5)
  Match3Harness.Eq(After.cells[13].content.special, "LineH")
  Match3Harness.Eq(#Match3MatchResolver.Find(After, Catalog), 0)
  Match3Harness.Eq(After.rng, ExpectedRng, "\230\156\128\231\187\136\229\137\141\231\188\128\230\175\143\229\174\191\228\184\187\228\184\128\230\172\161\230\138\189\229\143\150\239\188\140\229\186\159\229\188\131\229\136\134\230\148\175\228\184\141\230\179\132\230\188\143\233\154\143\230\156\186")
  Match3Harness.Eq(After.nextId, Before.nextId + 3, "\230\142\162\230\181\139/\229\155\158\230\186\175\228\184\141\229\136\134\233\133\141\229\174\158\228\189\147\232\186\171\228\187\189")
  for EntryIndex, Index in ipairs({
    3,
    5,
    13
  }) do
    Match3Harness.Eq(After.cells[Index].content.id, Before.nextId + EntryIndex - 1)
    Match3Harness.Eq(After.initialHostResults[EntryIndex].id, After.cells[Index].content.id)
    Match3Harness.Eq(After.cells[Index].cover, Before.cells[Index].cover)
  end
  Match3Harness.Eq(Match3Util.Encode(Before), Original)
  Match3Harness.Eq(Match3InitialHostResolver.Apply(Before, Catalog), After, "\233\135\141\229\164\141\230\150\176\229\136\157\229\167\139\229\140\150\229\174\140\229\133\168\231\161\174\229\174\154")
  local ImpossibleCells = {
    {
      content = {type = "Animal", color = 5}
    },
    {
      content = {type = "Animal", color = 5}
    },
    {
      randomAnimal = true,
      cover = {type = "Cage", hp = 1}
    },
    {
      content = {type = "Animal", color = 6}
    },
    {
      content = {type = "Animal", color = 6}
    }
  }
  local Impossible = Match3Harness.Board(1, 5, ImpossibleCells)
  Impossible.level.refill, Impossible.level.colorWeights = true, {
    0,
    0,
    0,
    0,
    2,
    3
  }
  local ImpossibleBefore = Match3Util.Encode(Impossible)
  local Accepted, Reason = Match3Failure.Try(Match3InitialHostResolver.Apply, Impossible, Catalog)
  Match3Harness.Eq(Accepted, false)
  Match3Harness.Eq(Reason:find("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\230\151\160\229\144\136\230\179\149\233\162\156\232\137\178\239\188\154cells[3]", 1, true) ~= nil, true)
  Match3Harness.Eq(Match3Util.Encode(Impossible), ImpossibleBefore)
  local BudgetCells = {}
  for Index = 1, 75 do
    BudgetCells[Index] = {hole = true}
  end
  for RowIndex = 1, 14 do
    local ColumnIndex = 1 == RowIndex % 2 and 1 or 5
    BudgetCells[(RowIndex - 1) * 5 + ColumnIndex] = {
      randomAnimal = true,
      cover = {type = "Cage", hp = 1}
    }
  end
  for ColumnIndex, Definition in ipairs(ImpossibleCells) do
    BudgetCells[70 + ColumnIndex] = Match3Util.Copy(Definition)
  end
  local Limited = Match3Harness.Board(15, 5, BudgetCells)
  Limited.level.refill, Limited.level.colorWeights = true, {
    0,
    0,
    0,
    0,
    2,
    3
  }
  local LimitedBefore = Match3Util.Encode(Limited)
  Accepted, Reason = Match3Failure.Try(Match3InitialHostResolver.Apply, Limited, Catalog)
  Match3Harness.Eq(Accepted, false)
  Match3Harness.Eq(nil ~= Reason:find("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\230\144\156\231\180\162\232\182\133\232\191\1358192\230\172\161\232\181\139\232\137\178\239\188\140\230\156\170\232\175\129\230\152\142\230\151\160\232\167\163", 1, true), true)
  Match3Harness.Eq(Match3Util.Encode(Limited), LimitedBefore)
end

function Match3InitialHostTests.Run(Catalog)
  CheckColorRecovery(Catalog)
  local PlainLevel = Match3LevelRepository.Load("BombExplosionDemo")
  local PlainBoard = Match3BoardModel.New(PlainLevel)
  if Match3InitialHostResolver.Apply(PlainBoard, Catalog) ~= PlainBoard or not not PlainBoard.initialHostResults then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Covers = {
    {type = "Cage", hp = 1},
    {type = "Honey", hp = 1},
    {
      type = "GreyCuteBall",
      hp = 1
    },
    {
      type = "BrownCuteBall"
    },
    {
      type = "SingleTurnTile",
      state = 1,
      countDownVal = 3
    }
  }
  for _, Cover in ipairs(Covers) do
    local Level = Match3Util.Copy(PlainLevel)
    Level.cells[1] = {
      randomAnimal = true,
      cover = Match3Util.Copy(Cover)
    }
    local Session = Match3Session.New(Level, Catalog)
    if Session.board.cells[1].content.type ~= "Animal" or 1 ~= #Session.board.initialHostResults then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.initialHostResults[1].id ~= Session.board.cells[1].content.id then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Empty = Match3Util.Copy(Session.board.cells[1])
    Empty.content = nil
    if Match3BoardModel.CanReceiveContent(Session.board, Empty, Catalog) then
      return Match3Failure.Reject("\229\136\157\231\155\152\229\183\178\229\187\186\229\174\191\228\184\187\228\184\141\232\131\189\230\148\190\229\174\189\229\176\129\233\151\173\232\166\134\231\155\150\231\154\132\230\142\137\232\144\189/\231\148\159\228\186\167\229\133\165\230\160\188\232\181\132\230\160\188\239\188\154" .. Cover.type)
    end
  end
  local OpenLevel = Match3Util.Copy(PlainLevel)
  OpenLevel.cells[1] = {
    randomAnimal = true,
    cover = {
      type = "SingleTurnTile",
      state = 0
    }
  }
  local OpenSession = Match3Session.New(OpenLevel, Catalog)
  if not OpenSession.board.cells[1].content or not not OpenSession.board.initialHostResults then
    return Match3Failure.Reject("\229\188\128\230\148\190\232\166\134\231\155\150\228\191\157\230\140\129\230\151\167\229\161\171\229\133\133\233\161\186\229\186\143\239\188\140\228\184\141\232\131\189\230\151\160\230\149\133\230\148\185\229\143\152\229\183\178\230\156\137\230\149\136\229\133\179\229\141\161\231\154\132\233\154\143\230\156\186\230\181\129")
  end
  local FixedLevel = Match3Util.Copy(PlainLevel)
  FixedLevel.cells[1].randomAnimal = true
  FixedLevel.cells[1].cover = {type = "Cage", hp = 1}
  local FixedBoard = Match3BoardModel.New(FixedLevel)
  if Match3InitialHostResolver.Apply(FixedBoard, Catalog) ~= FixedBoard then
    return Match3Failure.Reject("\229\155\186\229\174\154\229\134\133\229\174\185\228\188\152\229\133\136\239\188\140\228\184\141\232\166\134\231\155\150\233\135\141\230\138\189")
  end
  local SpecialLevel = Match3Util.Copy(PlainLevel)
  SpecialLevel.cells[1] = {
    randomAnimal = true,
    randomSpecial = "LineV",
    cover = {type = "Cage", hp = 1}
  }
  if "LineV" ~= Match3Session.New(SpecialLevel, Catalog).board.cells[1].content.special then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DigSpecial = Match3Session.New(Match3LevelRepository.Load("DigInitialSpecialDemo"), Catalog)
  if 8 ~= #DigSpecial.board.initialSpecialResults or not not DigSpecial.board.initialHostResults then
    return Match3Failure.Reject("\229\183\178\231\148\177\231\137\185\230\174\138\231\173\150\231\149\165\229\187\186\231\171\139\231\154\132\229\174\191\228\184\187\228\184\141\229\136\134\233\133\141\231\172\172\228\186\140\228\187\189\232\186\171\228\187\189\230\136\150\229\142\134\229\143\178")
  end
  local Level = Match3LevelRepository.Load("InitialHostDemo")
  for _, InvalidValue in ipairs({"true", 1}) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.cells[11].randomAnimal = InvalidValue
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\233\154\143\230\156\186\230\160\135\232\174\176\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148\239\188\140\228\184\141\232\131\189\233\157\160Lua\231\156\159\229\128\188\230\148\190\232\161\140")
    end
  end
  local NoRefill = Match3Util.Copy(Level)
  NoRefill.refill = false
  if Match3Failure.Try(Match3Session.New, NoRefill, Catalog) then
    return Match3Failure.Reject("\231\166\129\230\173\162\231\148\159\230\136\144\230\151\182\228\184\141\232\131\189\233\129\151\231\149\153\231\169\186\229\174\191\228\184\187")
  end
  local Collision = Match3Util.Copy(Level)
  Collision.routes = {
    {
      nodes = {
        {r = 15, c = 2}
      },
      producer = {initialCount = 1}
    }
  }
  if Match3Failure.Try(Match3InitialHostResolver.Validate, Collision, Catalog) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Occupied = Match3BoardModel.New(Level)
  Occupied.cells[11].content = Match3BoardModel.Entity(Occupied, {type = "Animal", color = 2})
  local OriginalOccupied = Match3Util.Encode(Occupied)
  if Match3Failure.Try(Match3InitialHostResolver.Apply, Occupied, Catalog) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Occupied) ~= OriginalOccupied then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local NoColor = Match3Util.Copy(PlainLevel)
  NoColor.cells[1] = {
    randomAnimal = true,
    cover = {
      type = "GreyCuteBall",
      hp = 1
    }
  }
  NoColor.cells[25] = {
    randomAnimal = true,
    cover = {type = "Cage", hp = 1}
  }
  NoColor.cells[23].content.color, NoColor.cells[24].content.color = 1, 1
  NoColor.colorWeights = {
    1,
    0,
    0,
    0,
    0,
    0
  }
  local Unchanged = Match3BoardModel.New(NoColor)
  local OriginalUnchanged = Match3Util.Encode(Unchanged)
  local bAccepted, ColorError = Match3Failure.Try(Match3InitialHostResolver.Apply, Unchanged, Catalog)
  if bAccepted or not ColorError:find("cells[25]", 1, true) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Unchanged) ~= OriginalUnchanged then
    return Match3Failure.Reject("\229\137\141\228\184\128\229\174\191\228\184\187\229\183\178\233\128\137\232\137\178\229\144\142\229\164\177\232\180\165\239\188\140\229\142\159\232\176\131\231\148\168\232\128\133\228\187\141\229\191\133\233\161\187\229\174\140\230\149\180\228\184\141\229\143\152")
  end
  NoColor.allowInitialMatches = true
  if 2 ~= #Match3InitialHostResolver.Apply(Match3BoardModel.New(NoColor), Catalog).initialHostResults then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Seed = 1, 20 do
    local Weighted = Match3Util.Copy(Level)
    Weighted.seed, Weighted.colorWeights = Seed, {
      0,
      2,
      0,
      3,
      0,
      5
    }
    for _, Entry in ipairs(Match3Session.New(Weighted, Catalog).board.initialHostResults) do
      if not (Weighted.colorWeights[Entry.color] > 0) then
        return Match3Failure.Reject("\233\155\182\230\157\131\233\135\141\233\162\156\232\137\178\228\184\141\232\131\189\233\128\137\228\184\173")
      end
    end
  end
  local OriginalLevel = Match3Util.Encode(Level)
  local Session, WithoutTrace = Match3Session.New(Level, Catalog), Match3Session.New(Level, Catalog)
  WithoutTrace.board.traceEnabled = false
  if 5 ~= #Session.board.initialHostResults or Session.board.moves ~= Level.moves or 0 ~= Session.board.revision then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.production or 0 ~= #Session.board.commands or 0 ~= #Session.board.events then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HiddenId = Cell(Session.board, 15, 2).content.id
  local HiddenCell = Match3Util.Encode(Cell(Session.board, 15, 2))
  local InitialIds = {}
  for _, Entry in ipairs(Session.board.initialHostResults) do
    InitialIds[Entry.id] = true
  end
  if not Match3Inspector.Describe(Session.board, 15, 2, Catalog):find("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187", 1, true) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeInvalid = Match3Util.Encode(Session.board)
  if Session:Command(Hammer({15, 2})).ok or Match3Util.Encode(Session.board) ~= BeforeInvalid then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Mutate in ipairs({
    function(Invalid)
      Invalid.initialHostResults[1] = nil
    end,
    function(Invalid)
      Invalid.initialHostResults[4].id = Invalid.initialHostResults[1].id
    end,
    function(Invalid)
      Invalid.initialHostResults[4].coverId = nil
    end,
    function(Invalid)
      Cell(Invalid, 15, 2).content.color = 6
    end,
    function(Invalid)
      Cell(Invalid, 15, 2).content.id = 99999
    end,
    function(Invalid)
      Cell(Invalid, 15, 2).cover = nil
    end
  }) do
    local Invalid = Session:Snapshot()
    Mutate(Invalid)
    if Match3Failure.Try(Match3InitialHostResolver.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\228\184\141\232\131\189\231\175\161\230\148\185\233\154\144\232\151\143\229\174\191\228\184\187\230\136\150\229\142\134\229\143\178")
    end
  end
  local Configuration = Match3ConfigLoader.Load()
  local FirstBefore, FirstAfter, FirstResult, BeforeReveal
  for CommandIndex, Position in ipairs(Positions) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Hammer(Position))
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if not WithoutTrace:Command(Hammer(Position)).ok then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Comparable = WithoutTrace:Snapshot()
    Comparable.traceEnabled = nil
    if not Match3Util.Equal(Comparable, Session:Snapshot()) then
      return Match3Failure.Reject("\232\191\135\231\168\139\232\174\176\229\189\149\228\184\141\230\148\185\229\143\152\229\174\191\228\184\187/\233\154\143\230\156\186/\232\167\132\229\136\153")
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Configuration, "InitialHost", CommandIndex)
    if not (Packet.duration > 0) or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, Event in ipairs(Result.events) do
      if Event.kind == "spawned" and InitialIds[Event.id] then
        return Match3Failure.Reject("\230\152\190\233\156\178\229\142\159\229\174\191\228\184\187\228\184\141\232\131\189\228\188\170\233\128\160\229\134\141\230\172\161\229\135\186\231\148\159")
      end
    end
    if 1 == CommandIndex then
      FirstBefore, FirstAfter, FirstResult = Before, Session:Snapshot(), Result
      if Cell(Session.board, 2, 2).cover or Cell(Session.board, 2, 2).content.id ~= Before.cells[11].content.id then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 2 == CommandIndex then
      if Match3Util.Encode(Cell(Session.board, 15, 2)) ~= HiddenCell then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == CommandIndex then
      BeforeReveal = Before
      if 5 ~= Session.board.digState.topRow or Cell(Session.board, 15, 2).content.id ~= HiddenId then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 5 == CommandIndex then
      if "GreyCuteBall" ~= Cell(Session.board, 12, 8).cover.type then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 7 == CommandIndex then
      if 9 ~= Session.board.digState.topRow or Cell(Session.board, 15, 2).content.id ~= HiddenId then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 8 == CommandIndex and (Cell(Session.board, 15, 2).cover or Cell(Session.board, 15, 2).content.id ~= HiddenId) then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3BoardModel.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[1].progress or 8 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Level) ~= OriginalLevel then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(FirstBefore, Hammer(Positions[1]), Catalog, "removed")
  CheckRollback(BeforeReveal, Hammer(Positions[3]), Catalog, "digAdvanced")
  CheckRollback(BeforeReveal, Hammer(Positions[3]), Catalog, "spawned")
  local ProducerLevel = Match3Util.Copy(Level)
  ProducerLevel.cells[119] = {hole = true}
  ProducerLevel.cells[137] = {
    content = {type = "Snow", hp = 5}
  }
  ProducerLevel.producers = {
    ["15,2"] = {
      queue = {
        {
          entity = {type = "Animal", color = 3},
          totalMax = 2
        }
      }
    }
  }
  local ProducerSession = Match3Session.New(ProducerLevel, Catalog)
  local InitialProducerId = Cell(ProducerSession.board, 15, 2).content.id
  if ProducerSession.board.production then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Position in ipairs({
    {9, 5},
    {9, 5},
    {13, 5}
  }) do
    if not ProducerSession:Command(Hammer(Position)).ok then
      return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if (ProducerSession.board.production or {})["15,2"] then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ProducerSession:Command(Hammer({15, 2})).ok then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(ProducerSession.board, 15, 2).content.id ~= InitialProducerId then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ProductionResult = ProducerSession:Command(Hammer({15, 2}))
  if not ProductionResult.ok then
    return Match3Failure.Reject(ProductionResult.reason)
  end
  if not (ProducerSession.board.production["15,2"].counts[1] >= 1) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(ProducerSession.board, 15, 2).content.id == InitialProducerId or not not Cell(ProducerSession.board, 15, 2).content.special then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        ObstacleClear = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.6,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local Authority = Match3Util.Encode(FirstAfter)
  local Packet = Match3PresentationPlan.Build(FirstAfter, FirstBefore, FirstResult.trace, Replacement, "ReplacedHost", 1)
  local Count = 0
  for _, Effect in ipairs(Packet.effects) do
    if "ObstacleClear" == Effect.effectId then
      Count = Count + 1
      if "Match3.Effect.ColumnClear" ~= Effect.resource or Effect.duration ~= 0.6 or 0.5 ~= Effect.impact then
        return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (Count > 0) or Match3Util.Encode(FirstAfter) ~= Authority then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = {
    Effects = {}
  }
  for EffectId in pairs(Configuration.Effects) do
    Disabled.Effects[EffectId] = {bEnabled = false}
  end
  local BasePacket = Match3PresentationPlan.Build(FirstAfter, FirstBefore, FirstResult.trace, Match3ConfigLoader.Load({LevelOverrides = Disabled}), "HostNoDecoration", 1)
  if 0 ~= #BasePacket.effects or not (#BasePacket.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3InitialHostTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3InitialHostTests)
