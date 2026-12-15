local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3DigModeTests = {}

local function NewSession(Catalog)
  return Match3Session.New(Match3LevelRepository.Load("DigWindowDemo"), Catalog)
end

local function Rows(Board, FirstRow, LastRow)
  local Cells = {}
  for RowIndex = FirstRow, LastRow do
    for ColumnIndex = 1, Board.cols do
      Cells[#Cells + 1] = Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
    end
  end
  return Match3Util.Encode(Cells)
end

local function CheckCamera(Packet, FromOffset, ToOffset, DurationSeconds)
  if Packet.camera.offsetRows ~= FromOffset or not not Packet.camera.bAllowManualScroll then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if #Packet.cameraTracks ~= (FromOffset == ToOffset and 0 or 1) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if FromOffset ~= ToOffset then
    local Track = Packet.cameraTracks[1]
    if Track.from ~= FromOffset or Track.to ~= ToOffset or Track.duration ~= DurationSeconds then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Track.delay >= 0) or not (Track.delay + Track.duration <= Packet.duration) then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Nodes = {}
    for _, Node in ipairs(Packet.nodes) do
      Nodes[Node.id] = Node
    end
    for _, Motion in ipairs(Packet.tracks) do
      local Node = Nodes[Motion.id]
      if Node.cell[2] >= FromOffset + 9 and Motion.channel == "position" and not (Motion.delay >= Track.delay + Track.duration) then
        return Match3Failure.Reject("\230\150\176\232\161\140\228\184\141\232\131\189\229\156\168\233\149\156\229\164\180\229\137\141\230\143\144\229\137\141\230\146\173\230\148\190\230\142\137\232\144\189")
      end
    end
  end
end

function Match3DigModeTests.Run(Catalog)
  local Configuration = Match3ConfigLoader.Load()
  for _, Override in ipairs({
    {DurationSeconds = 0},
    {DurationSeconds = 5.001},
    {DurationSeconds = "0.5"},
    {Curve = "Unknown"},
    {Speed = 1}
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {DigCamera = Override}
    }) then
      return Match3Failure.Reject("\233\149\156\229\164\180\230\156\170\231\159\165\229\173\151\230\174\181\227\128\129\231\177\187\229\158\139\227\128\129\232\140\131\229\155\180\230\136\150\230\155\178\231\186\191\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local Session = NewSession(Catalog)
  if 1 ~= Session.board.digState.topRow or 9 ~= Session.board.digState.revealedBottomRow then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Context = Match3Context.New(Session.board, Catalog)
  if 81 ~= #Context:Cells() or not not Context:Get(10, 1) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Get(Session.board, 10, 1) then
    return Match3Failure.Reject("\231\187\147\230\158\132\230\159\165\232\175\162\228\184\141\232\131\189\228\184\162\229\188\131\230\156\170\230\143\173\231\164\186\230\149\176\230\141\174")
  end
  if Context:Query(10, 1, "movable") or not not Context:QuerySlot(10, 1, "content", "attackTarget") then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HiddenRows = Rows(Session.board, 10, 17)
  for _, Command in ipairs({
    {
      kind = "item",
      item = "Hammer",
      r = 13,
      c = 5
    },
    {
      kind = "item",
      item = "Wand",
      r = 10,
      c = 1
    },
    {
      kind = "item",
      item = "RocketV",
      r = 17,
      c = 1
    },
    {
      kind = "swap",
      r = 9,
      c = 1,
      tr = 10,
      tc = 1
    }
  }) do
    local Before = Match3Util.Encode(Session.board)
    if Session:Command(Command).ok then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Session.board) ~= Before then
      return Match3Failure.Reject("\230\151\160\230\149\136\231\155\152\229\164\150\229\145\189\228\187\164\229\191\133\233\161\187\229\174\140\230\149\180\229\155\158\230\187\154")
    end
  end
  local Probe = Session:Snapshot()
  for ColumnIndex = 1, 3 do
    Probe.cells[81 + ColumnIndex].content.color = 1
  end
  for _, Group in ipairs(Match3MatchResolver.Find(Probe, Catalog)) do
    for _, Index in ipairs(Group.cells) do
      if not (Index <= 81) then
        return Match3Failure.Reject("\230\156\170\230\143\173\231\164\186\228\184\137\232\191\158\232\162\171\232\175\134\229\136\171")
      end
    end
  end
  local ProbeContext = Match3Context.New(Probe, Catalog)
  Match3ResolveTrace.Begin(Probe, {})
  local Effects = ProbeContext:Attack({
    {r = 9, c = 5},
    {r = 13, c = 5}
  }, "item")
  if 1 ~= #Effects then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Probe, Catalog, ProbeContext, {
    {
      kind = "hit",
      r = 13,
      c = 5,
      source = "item",
      attack = 100
    }
  }, Match3DamageResolver.NewRuntime())
  local ProbeTrace = Match3ResolveTrace.Finish(Probe, true)
  if 1 ~= #ProbeTrace.Records[1].Details.Cells or 1 ~= Probe.cells[113].content.hp then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RocketSession = NewSession(Catalog)
  local RocketResult = RocketSession:Command({
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 5
  })
  if not RocketResult.ok then
    return Match3Failure.Reject(RocketResult.reason)
  end
  if Rows(RocketSession.board, 10, 17) ~= HiddenRows then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= RocketSession.board.cells[77].content.hp or 1 ~= RocketSession.board.digState.stage then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Record in ipairs(RocketResult.trace.Records) do
    if "attack" == Record.Kind then
      for _, Cell in ipairs(Record.Details.Cells) do
        if not (Cell.r <= 9) then
          return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  local Commands = {
    {
      kind = "item",
      item = "Hammer",
      r = 9,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 9,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 13,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    }
  }
  local TopRows = {
    1,
    5,
    9,
    9,
    9,
    9
  }
  local RetiredRows
  for CommandIndex, Command in ipairs(Commands) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject("\230\140\150\229\156\176\229\145\189\228\187\164" .. CommandIndex .. "\239\188\154" .. tostring(Result.reason))
    end
    if Session.board.digState.topRow ~= TopRows[CommandIndex] then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 == CommandIndex then
      if Rows(Session.board, 10, 17) ~= HiddenRows or 0 ~= Session.board.goals[2].progress then
        return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 2 == CommandIndex then
      if 4 ~= Session.board.goals[2].progress then
        return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      RetiredRows = Rows(Session.board, 1, 4)
    elseif CommandIndex >= 3 and (8 ~= Session.board.goals[2].progress or Rows(Session.board, 1, 4) ~= RetiredRows) then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if CommandIndex < #Commands and (Session.board.status ~= "playing" or 0 ~= Session.board.goals[1].progress) then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Configuration, "dig-test", CommandIndex)
    CheckCamera(Packet, Before.digState.topRow - 1, Session.board.digState.topRow - 1, Configuration.DigCamera.DurationSeconds)
    local Authority = Match3Util.Encode(Session.board)
    local CustomConfiguration = Match3ConfigLoader.Load({
      LevelOverrides = {
        DigCamera = {DurationSeconds = 0.9, Curve = "Linear"}
      }
    })
    local CustomPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, CustomConfiguration, "dig-test", CommandIndex)
    CheckCamera(CustomPacket, Before.digState.topRow - 1, Session.board.digState.topRow - 1, 0.9)
    if Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("\230\141\162\233\149\156\229\164\180\233\133\141\231\189\174\228\184\141\229\190\151\228\191\174\230\148\185\231\142\169\230\179\149")
    end
    local WithoutTrace, QuietResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not QuietResult.ok or QuietResult.trace or not Match3Util.Equal(WithoutTrace, Session.board) then
      return Match3Failure.Reject("\229\133\179\233\151\173Trace\228\184\141\229\190\151\230\148\185\229\143\152\233\152\182\230\174\181/\233\154\143\230\156\186/\231\155\174\230\160\135")
    end
    if not Match3BoardModel.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog).board, Session.board) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SparseLevel = Match3LevelRepository.Load("DigWindowDemo")
  SparseLevel.cells[100].content = nil
  SparseLevel.cells[100].randomAnimal = true
  local Sparse = Match3Session.New(SparseLevel, Catalog)
  if Sparse.board.cells[100].content then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Sparse:Command(Commands[1]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SparseResult = Sparse:Command(Commands[2])
  if not SparseResult.ok or not Sparse.board.cells[100].content then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bRefilled, bRevealedMove = false, false
  for _, Event in ipairs(SparseResult.events) do
    bRefilled = bRefilled or Event.kind == "spawned" and Event.r >= 5 and Event.r <= 13
    bRevealedMove = bRevealedMove or Event.kind == "moved" and Event.tr >= 10 and Event.tr <= 13
  end
  if not bRefilled or not bRevealedMove then
    return Match3Failure.Reject("\230\150\176\232\161\140\230\142\165\229\143\151\231\156\159\229\174\158\230\142\137\232\144\189\239\188\140\232\167\134\231\170\151\233\161\182\233\131\168\232\161\165\230\163\139\239\188\140\228\184\141\232\131\189\229\143\170\231\167\187\229\138\168\233\149\156\229\164\180")
  end
  local RollbackSession = NewSession(Catalog)
  if not RollbackSession:Command(Commands[1]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeFailure = RollbackSession:Snapshot()
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  local FailingDepthGoal = Match3Util.Copy(Catalog.Get("Goals", "DigDepth"))
  
  function FailingDepthGoal.Count(Goal, Event)
    if Event.kind == "digAdvanced" then
      return Match3Failure.Reject("ExpectedFailureAfterDigStateWrite")
    end
    return 0
  end
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "DigDepth" == Id then
      return Match3Failure.Expose(FailingDepthGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local UnchangedBoard, FailedResult = Match3CommandExecutor.Execute(BeforeFailure, Commands[2], FailingCatalog)
  if FailedResult.ok or not FailedResult.reason:find("ExpectedFailureAfterDigStateWrite", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if UnchangedBoard ~= BeforeFailure or FailedResult.trace or 0 ~= #FailedResult.events then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(UnchangedBoard, RollbackSession.board) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LongLevel = Match3LevelRepository.Load("DigWindowDemo")
  LongLevel.rows, LongLevel.refill = 30, false
  LongLevel.goals = {
    {
      kind = "EntityClear",
      type = "GemCloud",
      count = 1
    },
    {kind = "DigDepth", count = 21}
  }
  for RowIndex = 1, 30 do
    for ColumnIndex = 1, 9 do
      LongLevel.cells[(RowIndex - 1) * 9 + ColumnIndex] = {
        content = {
          type = "Animal",
          color = (RowIndex * 2 + ColumnIndex) % 6 + 1
        }
      }
    end
  end
  LongLevel.digMode.stages = {
    {
      topRow = 1,
      gates = {
        {
          r = 9,
          c = 5,
          slot = "content"
        }
      }
    },
    {
      topRow = 8,
      gates = {
        {
          r = 16,
          c = 5,
          slot = "content"
        }
      }
    },
    {
      topRow = 15,
      gates = {
        {
          r = 23,
          c = 5,
          slot = "content"
        }
      }
    },
    {
      topRow = 22,
      gates = {}
    }
  }
  for _, RowIndex in ipairs({
    9,
    16,
    23
  }) do
    LongLevel.cells[(RowIndex - 1) * 9 + 5].content = {type = "DigCloud", hp = 1}
  end
  LongLevel.cells[266].content = {type = "GemCloud", hp = 1}
  local LongSession = Match3Session.New(LongLevel, Catalog)
  for StageIndex, RowIndex in ipairs({
    9,
    16,
    23
  }) do
    if not LongSession:Command({
      kind = "item",
      item = "Hammer",
      r = RowIndex,
      c = 5
    }).ok then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if LongSession.board.digState.stage ~= StageIndex + 1 then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if 22 ~= LongSession.board.digState.topRow or LongSession.board.status ~= "playing" then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not LongSession:Command({
    kind = "item",
    item = "Hammer",
    r = 30,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if LongSession.board.status ~= "won" or 21 ~= LongSession.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ChainedSession = Match3Session.New(Match3LevelRepository.Load("DigChainedAdvanceDemo"), Catalog)
  local ChainedBefore = ChainedSession:Snapshot()
  local ChainedCommand = {
    kind = "item",
    item = "RocketH",
    r = 9,
    c = 1
  }
  local ChainedResult = ChainedSession:Command(ChainedCommand)
  if not ChainedResult.ok then
    return Match3Failure.Reject(ChainedResult.reason)
  end
  if 3 ~= ChainedSession.board.digState.stage or 9 ~= ChainedSession.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 8 ~= ChainedSession.board.goals[2].progress or 0 ~= ChainedSession.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if ChainedSession.board.status ~= "playing" or ChainedSession.board.moves ~= ChainedBefore.moves then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ChainedPacket = Match3PresentationPlan.Build(ChainedSession.board, ChainedBefore, ChainedResult.trace, Configuration, "dig-chained", 1)
  if 2 ~= #ChainedPacket.cameraTracks then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FirstCamera, SecondCamera = ChainedPacket.cameraTracks[1], ChainedPacket.cameraTracks[2]
  if 0 ~= FirstCamera.from or 4 ~= FirstCamera.to or 4 ~= SecondCamera.from or 8 ~= SecondCamera.to then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (SecondCamera.delay >= FirstCamera.delay + FirstCamera.duration) then
    return Match3Failure.Reject("\229\144\140\229\145\189\228\187\164\229\164\154\228\184\170\233\152\182\230\174\181\228\185\159\229\191\133\233\161\187\228\190\157\230\172\161\228\186\164\230\142\165\239\188\140\228\184\141\232\131\189\233\149\156\229\164\180\232\189\168\233\129\147\233\135\141\229\143\160")
  end
  if not (SecondCamera.delay + SecondCamera.duration <= ChainedPacket.duration) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ChainedQuiet, ChainedQuietResult = Match3CommandExecutor.Execute(ChainedBefore, ChainedCommand, Catalog, false)
  if not ChainedQuietResult.ok or not Match3Util.Equal(ChainedQuiet, ChainedSession.board) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(ChainedSession.board), Catalog).board, ChainedSession.board) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ProducerLevel = Match3LevelRepository.Load("DigWindowDemo")
  ProducerLevel.cells[91] = {hole = true}
  ProducerLevel.cells[100] = {}
  ProducerLevel.producers = {
    ["12,1"] = {
      queue = {
        {
          entity = {type = "Coin", hp = 1},
          totalMax = 1
        }
      }
    }
  }
  local ProducerSession = Match3Session.New(ProducerLevel, Catalog)
  if ProducerSession.board.production or not not ProducerSession.board.cells[100].content then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ProducerSession:Command(Commands[1]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if (ProducerSession.board.production or {})["12,1"] then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ProducerSession:Command(Commands[2]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= ProducerSession.board.production["12,1"].counts[1] then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local TimedLevel = Match3LevelRepository.Load("DigWindowDemo")
  TimedLevel.refill = false
  TimedLevel.cells[77].content.hp = 1
  TimedLevel.cells[91] = {hole = true}
  TimedLevel.cells[100].content = {
    type = "Balloon",
    color = 6,
    countDownVal = 3
  }
  local TimedSession = Match3Session.New(TimedLevel, Catalog)
  if not TimedSession:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= TimedSession.board.cells[100].content.countDownVal then
    return Match3Failure.Reject("\231\155\152\229\164\150\230\176\148\231\144\131\228\184\141\232\131\189\230\182\136\232\128\151\229\155\158\229\144\136")
  end
  if not TimedSession:Command(Commands[1]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Balloon
  for _, Cell in ipairs(TimedSession.board.cells) do
    if Cell.content and Cell.content.type == "Balloon" then
      Balloon = Cell.content
    end
  end
  if not Balloon or 3 ~= Balloon.countDownVal then
    return Match3Failure.Reject("\230\143\173\231\164\186\228\184\141\232\161\165\229\143\145\229\155\158\229\144\136")
  end
  local NextMoves = Match3CommandExecutor.LegalMoves(TimedSession.board, Catalog)
  if not (#NextMoves > 0) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not TimedSession:Command(NextMoves[1]).ok then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= Balloon.countDownVal then
    return Match3Failure.Reject("\230\151\167\229\191\171\231\133\167\229\174\158\228\189\147\228\184\141\232\131\189\232\162\171\230\150\176\228\186\139\229\138\161\229\134\153\229\133\165")
  end
  for _, Cell in ipairs(TimedSession.board.cells) do
    if Cell.content and Cell.content.type == "Balloon" and 2 ~= Cell.content.countDownVal then
      return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Widget = {}
  
  function Widget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      visualStateVersion = 1,
      textPresentationVersion = 1,
      imagePresentationVersion = 1,
      anchorEffectsVersion = 1,
      screenEffects = true
    })
  end
  
  function Widget:PrepareResources()
    return true
  end
  
  function Widget:GetLastError()
    return ""
  end
  
  function Widget:SetVisualStateContext()
    return true
  end
  
  local Adapter = Match3NativeAdapter.New(Widget, "dig-old-native", Configuration, function()
  end)
  
  function Widget:SetInteractionPolicy()
  end
  
  local bAccepted, Reason = Adapter:Snapshot(NewSession(Catalog).board)
  if bAccepted or not tostring(Reason):find("cameraPresentationVersion=1", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigModeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigModeTests)
