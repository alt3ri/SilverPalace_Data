local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3CoreTests = {}

function Match3CoreTests.Run(Catalog)
  local FixedMatchLevel = {
    schemaVersion = 2,
    rows = 2,
    cols = 4,
    moves = 10,
    seed = 1,
    allowInitialMatches = true,
    allowDeadlock = true,
    goals = {
      {kind = "Score", count = 9999}
    },
    cells = {
      [1] = {
        content = Match3Harness.Animal(1)
      },
      [2] = {
        content = Match3Harness.Animal(1)
      },
      [3] = {
        content = Match3Harness.Animal(1)
      },
      [4] = {hole = true},
      [5] = {hole = true},
      [6] = {hole = true},
      [7] = {hole = true}
    }
  }
  local ExpectedColor = Match3Random.Index(Match3Random.New(1), 6)
  local FixedMatchSession = Match3Session.New(FixedMatchLevel, Catalog)
  Match3Harness.Eq(FixedMatchSession.board.cells[8].content.color, ExpectedColor, "\232\191\156\229\164\132\229\133\129\232\174\184\231\154\132\229\155\186\229\174\154\229\140\185\233\133\141\228\184\141\232\131\189\232\174\169\229\173\164\231\171\139\233\154\143\230\156\186\230\160\188\228\184\162\229\188\131\233\166\150\233\128\137\230\157\131\233\135\141\231\187\147\230\158\156")
  local RowIndex = Match3Random.New(1)
  Match3Harness.Eq(Match3Random.Next(RowIndex), 270369)
  Match3Harness.Eq(Match3Random.Next(RowIndex), 67634689)
  Match3Harness.Eq(Match3Random.Next(RowIndex), 2647435461)
  local Board = Match3Harness.Board(3, 4, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(4)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(4)
    },
    {
      content = Match3Harness.Animal(5)
    }
  })
  local Before = Match3Util.Encode(Board)
  local EmptyLevel = Match3Util.Copy(Board.level)
  EmptyLevel.refill = true
  EmptyLevel.allowDeadlock = false
  EmptyLevel.items = {}
  EmptyLevel.cells[4] = {
    initialEmpty = true,
    ground = {type = "Ice", hp = 1}
  }
  local EmptySource = Match3Util.Encode(EmptyLevel)
  local EmptySession = Match3Session.New(EmptyLevel, Catalog)
  Match3Harness.Eq(EmptySession.board.cells[4].content, nil, "\230\152\190\229\188\143\229\136\157\231\155\152\231\169\186\230\160\188\228\184\141\232\131\189\232\135\170\229\138\168\229\161\171\232\137\178")
  Match3Harness.Eq(EmptySession.board.cells[4].ground.hp, 1)
  Match3Harness.Eq(EmptySession.board.rng, Match3Random.New(EmptyLevel.seed), "\228\191\157\231\149\153\231\169\186\230\160\188\228\184\141\230\138\189\233\154\143\230\156\186")
  Match3Harness.Eq(EmptySession.board.revision, 0)
  Match3Harness.Eq(EmptySession.board.production, nil, "\230\178\161\230\156\137\231\148\159\228\186\167\229\174\154\228\185\137\230\151\182\228\184\141\229\136\155\229\187\186\232\153\154\229\129\135\230\184\184\230\160\135")
  Match3Harness.Eq(EmptySession.board.items, {})
  local EmptyCommand = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local EmptyResult = EmptySession:Command(EmptyCommand)
  Match3Harness.Eq(EmptyResult.ok, true)
  Match3Harness.Eq(EmptySession.board.moves, EmptyLevel.moves - 1)
  Match3Harness.Eq(EmptySession.board.cells[4].content.type, "Animal", "\233\166\150\230\172\161\230\173\163\229\184\184\229\145\189\228\187\164\229\133\129\232\174\184\229\161\171\229\133\165\229\136\157\231\155\152\231\169\186\230\160\188")
  local Spawned = false
  for _, Record in ipairs(EmptyResult.trace.Records) do
    for _, Change in ipairs(Record.Changes or {}) do
      if not Change.Before and Change.After and 1 == Change.After.Row and 4 == Change.After.Column then
        Spawned = true
      end
    end
  end
  Match3Harness.Eq(Spawned, true, "\229\136\157\231\155\152\231\169\186\230\160\188\232\161\165\230\163\139\229\191\133\233\161\187\231\149\153\228\184\139\231\156\159\229\174\158\232\161\168\231\142\176\232\191\135\231\168\139")
  local EmptyReplay = Match3Replay.Play(Match3Replay.Export(EmptySession.board), Catalog)
  Match3Harness.Eq(EmptyReplay:Snapshot(), EmptySession:Snapshot(), "\231\169\186\230\160\188\231\173\150\231\149\165\231\148\177\230\150\176\228\188\154\232\175\157\233\135\141\230\148\190\239\188\140\228\184\141\228\190\157\232\181\150\230\151\167\231\187\136\230\128\129")
  Match3Harness.Eq(Match3Util.Encode(EmptyLevel), EmptySource, "Session\228\184\141\229\190\151\228\191\174\230\148\185\230\157\165\230\186\144\232\167\132\230\160\188")
  local LegacyLevel = Match3Util.Copy(EmptyLevel)
  LegacyLevel.cells[4].initialEmpty = nil
  Match3Harness.Eq(Match3Session.New(LegacyLevel, Catalog).board.cells[4].content.type, "Animal", "\230\151\167\231\156\129\231\149\165\230\160\188\228\187\141\229\161\171\232\137\178")
  for _, InvalidCell in ipairs({
    {initialEmpty = false},
    {initialEmpty = 1},
    {initialEmpty = true, hole = true},
    {
      initialEmpty = true,
      content = Match3Harness.Animal(1)
    },
    {initialEmpty = true, randomAnimal = true},
    {initialEmpty = true, randomSpecial = "Bird"},
    {
      initialEmpty = true,
      cover = {type = "Cage", hp = 1}
    }
  }) do
    local InvalidLevel = Match3Util.Copy(EmptyLevel)
    InvalidLevel.cells[4] = InvalidCell
    Match3Harness.Eq(Match3Failure.Try(Match3Session.New, InvalidLevel, Catalog), false)
  end
  local UnchangedBoard, Result = Match3CommandExecutor.Execute(Board, {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 3,
    tc = 4
  }, Catalog)
  Match3Harness.Eq(Result.ok, false)
  if UnchangedBoard ~= Board then
    return Match3Failure.Reject("Tests/Match3CoreTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\230\151\160\230\149\136\229\145\189\228\187\164\228\184\141\229\190\151\230\142\168\232\191\155\233\154\143\230\156\186/\229\186\147\229\173\152/ID")
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Snapshot = RuleContext:Get(1, 1)
  Snapshot.content.color = 6
  Match3Harness.Eq(Board.cells[1].content.color, 1, "\229\143\170\232\175\187\230\159\165\232\175\162\228\184\141\232\131\189\230\179\132\233\156\178\229\174\158\228\189\147\229\188\149\231\148\168")
  local NextBoard, bValid = Match3CommandExecutor.Execute(Board, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog)
  if not bValid.ok then
    return Match3Failure.Reject(bValid.reason)
  end
  Match3Harness.Eq(NextBoard.moves, 9)
  if not (NextBoard.score >= 30) then
    return Match3Failure.Reject("Tests/Match3CoreTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before, "\230\136\144\229\138\159\228\186\139\229\138\161\228\185\159\228\184\141\232\131\189\229\142\159\229\156\176\228\191\174\230\148\185\230\151\167\229\191\171\231\133\167")
  local Wand, Used = Match3CommandExecutor.Execute(Board, {
    kind = "item",
    item = "Wand",
    r = 1,
    c = 1,
    direction = "LineH"
  }, Catalog)
  if not Used.ok then
    return Match3Failure.Reject(Used.reason)
  end
  Match3Harness.Eq(Wand.cells[1].content.special, "LineH")
  Match3Harness.Eq(Wand.moves, 10)
  Match3Harness.Eq(Wand.items.Wand, 8)
  local Locked = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage", hp = 1}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  Match3Harness.Eq(#Match3MatchResolver.Find(Locked, Catalog), 1, "\231\137\162\231\172\188\228\184\141\232\131\189\233\152\187\230\173\162\229\134\133\233\131\168\229\140\185\233\133\141")
  Match3Harness.Eq(Match3BoardModel.Query(Locked, Locked.cells[1], "movable", Catalog), false)
  local Spawn = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(2),
      cover = {type = "Cage", hp = 1},
      ground = {type = "Ice", hp = 2}
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local SpawnCtx = Match3Harness.Context(Spawn, Catalog)
  local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
  Match3ResolvePipeline.Run(Spawn, Catalog, SpawnCtx, Match3ResolvePipeline.MatchEffects(Spawn, SpawnCtx, Match3MatchResolver.Find(Spawn, Catalog)), nil, false)
  Match3Harness.Eq(Spawn.cells[1].content.special, "LineH", "\230\150\176\231\148\159\230\136\144\229\134\133\229\174\185\231\137\169\228\184\141\232\162\171\230\156\172\230\172\161\229\140\185\233\133\141\230\184\133\233\153\164")
  if Spawn.cells[1].cover then
    return Match3Failure.Reject("\231\148\159\230\136\144\231\130\185\231\137\162\231\172\188\228\187\141\233\161\187\229\147\141\229\186\148\232\135\170\232\186\171\229\140\185\233\133\141")
  end
  Match3Harness.Eq(Spawn.cells[1].ground.hp, 1, "\231\148\159\230\136\144\231\130\185\228\184\141\232\131\189\230\138\138\229\186\149\229\177\130\229\134\176\228\184\128\232\181\183\228\191\157\230\138\164")
  Match3Harness.Hit(Locked, Catalog, function(ColumnIndex)
    return ColumnIndex:Attack({
      ColumnIndex:Get(1, 1)
    }, "match")
  end)
  if Locked.cells[1].cover or not not Locked.cells[1].content then
    return Match3Failure.Reject("\232\135\170\232\186\171\229\140\185\233\133\141\229\186\148\230\184\133\231\137\162\231\172\188\229\146\140\229\138\168\231\137\169")
  end
  local Snow = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 3}
    }
  })
  Match3Harness.Hit(Snow, Catalog, function(ColumnIndex)
    local Hits = ColumnIndex:Attack({
      ColumnIndex:Get(1, 1)
    }, "special")
    Hits[#Hits + 1] = Match3Util.Copy(Hits[1])
    return Hits
  end)
  Match3Harness.Eq(Snow.cells[1].content.hp, 2, "\229\144\140\230\148\187\229\135\187\228\184\141\232\131\189\233\135\141\229\164\141\229\135\143\229\177\130")
  local bInvalid = Match3Util.Copy(Board.level)
  bInvalid.portals = {
    ["3,1"] = {r = 1, c = 1}
  }
  Match3Harness.Eq(Match3Failure.Try(Match3LevelValidator.Check, bInvalid, Catalog), false, "\230\139\147\230\137\145\231\142\175\229\191\133\233\161\187\230\139\146\231\187\157")
  local Level = {
    schemaVersion = 2,
    rows = 6,
    cols = 6,
    moves = 30,
    seed = 42,
    goals = {
      {kind = "Score", count = 9999999}
    },
    items = {Hammer = 3, Wand = 3},
    stars = {
      100,
      500,
      1000
    }
  }
  local Session = Match3Session.New(Level, Catalog)
  for Index = 1, 20 do
    local Moves = Match3CommandExecutor.LegalMoves(Session.board, Catalog)
    if not (#Moves > 0) then
      return Match3Failure.Reject("Tests/Match3CoreTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Result = Session:Command(Moves[Index % #Moves + 1])
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
  end
  local Restored = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
  Match3Harness.Eq(Match3Util.Encode(Restored.board), Match3Util.Encode(Session.board), "\229\144\140\231\137\136\230\156\172\229\144\140\231\167\141\229\173\144\229\144\140\229\145\189\228\187\164\229\191\133\233\161\187\233\128\144\229\173\151\230\174\181\228\184\128\232\135\180")
  local Last = Match3Util.Copy(Board)
  Last.moves = 1
  Last.goals = {
    {
      definition = {
        kind = "AnimalCollect",
        count = 3
      },
      progress = 0
    }
  }
  local Won, Result = Match3CommandExecutor.Execute(Last, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  Match3Harness.Eq(Won.status, "won", "\230\156\128\229\144\142\228\184\128\230\173\165\229\133\136\229\136\164\232\131\156")
  local Results = 0
  for _, Event in ipairs(Won.events) do
    if Event.kind == "result" then
      Results = Results + 1
    end
  end
  Match3Harness.Eq(Results, 1)
  local Again, SecondResult = Match3CommandExecutor.Execute(Won, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if Again ~= Won then
    return Match3Failure.Reject("Tests/Match3CoreTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(SecondResult.ok, false)
end

function Match3CoreTests.Stress(Catalog, Commands, Progress)
  local Successes, Seeds = 0, 0
  while Commands > Successes do
    Seeds = Seeds + 1
    local Level = {
      schemaVersion = 2,
      rows = 6,
      cols = 6,
      moves = 100,
      seed = Seeds,
      goals = {
        {kind = "Score", count = 99999999}
      }
    }
    local Session = Match3Session.New(Level, Catalog)
    for Step = 1, 100 do
      if Commands <= Successes or Session.board.status ~= "playing" then
        break
      end
      local Moves = Match3CommandExecutor.LegalMoves(Session.board, Catalog)
      if not (#Moves > 0) then
        return Match3Failure.Reject("\230\151\160\229\144\136\230\179\149\230\147\141\228\189\156 seed=" .. Seeds)
      end
      local Result = Session:Command(Moves[Step % #Moves + 1])
      if not Result.ok then
        return Match3Failure.Reject("seed=" .. Seeds .. " step=" .. Step .. " " .. tostring(Result.reason))
      end
      if not Match3BoardModel.Check(Session.board) then
        return Match3Failure.Reject("Tests/Match3CoreTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Successes = Successes + 1
      if Progress and 0 == Successes % 1000 then
        Progress(Successes)
      end
    end
    local Snapshot = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
    Match3Harness.Eq(Match3Util.Encode(Snapshot.board), Match3Util.Encode(Session.board), "\229\142\139\229\138\155\229\155\158\230\148\190\229\164\177\232\180\165 seed=" .. Seeds)
  end
  local StressReport = {commands = Successes, seeds = Seeds}
  return StressReport
end

return Match3Failure.Expose(Match3CoreTests)
