local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3RoutePlayfield = require(Match3ModulePath .. "Core/Match3RoutePlayfield")
local Match3RouteMotionResolver = require(Match3ModulePath .. "Core/Match3RouteMotionResolver")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3DigRouteTests = {}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Execute(Session, Command)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Authority = Match3Util.Encode(Session.board)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), "DigRouteTest", Session.board.revision)
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("\232\161\168\231\142\176\228\184\141\229\190\151\228\191\174\230\148\185\232\183\175\231\186\191/\233\154\143\230\156\186/\231\148\159\228\186\167\232\174\161\230\149\176")
  end
  return Before, Result, Packet
end

local function Hammer(Session, RowIndex, ColumnIndex)
  return Execute(Session, {
    kind = "item",
    item = "Hammer",
    r = RowIndex,
    c = ColumnIndex
  })
end

local function CheckRollback(Catalog, Before, Command, EventKind)
  local OriginalGoal = Catalog.Get("Goals", "ExitCollect")
  local FailingGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailingGoal.Count(Definition, Event)
    if Event.kind == EventKind then
      bObserved = true
      return Match3Failure.Reject("ExpectedDigRouteRollback:" .. EventKind)
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "ExitCollect" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local Board, Result = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObserved or Result.ok or Result.trace or 0 ~= #Result.events or Board ~= Before then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedDigRouteRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckTransmissionEdges(Session, Catalog)
  local Board = Session:Snapshot()
  local Original = Match3Util.Encode(Board)
  if 0 ~= Match3RouteMotionResolver.Advance(Board, Catalog, {
    routeId = "Belt.Frontier"
  }, {}) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Board) ~= Original then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Route = Board.level.routes[3]
  Route.nodes = {
    {r = 8, c = 1},
    {r = 9, c = 1},
    {r = 10, c = 1}
  }
  local Hidden = Match3Util.Copy(Cell(Board, 10, 1))
  local MovingId = Cell(Board, 8, 1).content.id
  Cell(Board, 9, 1).content = nil
  if 1 ~= Match3RouteMotionResolver.Advance(Board, Catalog, {
    routeId = Route.id
  }, {}) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Board, 9, 1).content.id ~= MovingId or not Match3Util.Equal(Cell(Board, 10, 1), Hidden) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Route.nodes = {
    {r = 10, c = 1},
    {r = 9, c = 1},
    {r = 8, c = 1}
  }
  Cell(Board, 9, 1).content, Cell(Board, 8, 1).content = nil, nil
  local Before = Match3Util.Encode(Board)
  if 0 ~= Match3RouteMotionResolver.Advance(Board, Catalog, {
    routeId = Route.id
  }, {}) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Board) ~= Before then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

function Match3DigRouteTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigRouteDemo")
  for _, Policy in ipairs({
    false,
    "Guess",
    1
  }) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.digMode.routePolicy = Policy or nil
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\232\183\175\231\186\191\229\191\133\233\161\187\230\152\190\229\188\143\229\163\176\230\152\142\232\183\168\231\170\151\229\144\136\229\144\140")
    end
  end
  local UnsupportedCatalog = setmetatable({}, {__index = Catalog})
  local UnsupportedRule = Match3Util.Copy(Catalog.Get("Mechanisms", "Transmission"))
  UnsupportedRule.digRoutePolicy = nil
  
  function UnsupportedCatalog.Get(Category, Id)
    if "Mechanisms" == Category and "Transmission" == Id then
      return UnsupportedRule
    end
    return Catalog.Get(Category, Id)
  end
  
  local bSupported, SupportError = Match3Failure.Try(Match3Session.New, Level, UnsupportedCatalog)
  if bSupported or not tostring(SupportError):find("Belt.Frontier", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Skipped = Match3Util.Copy(Level)
  Skipped.rows = 18
  for ColumnIndex = 1, 9 do
    Skipped.cells[#Skipped.cells + 1] = {
      content = {
        type = "Animal",
        color = ColumnIndex % 6 + 1
      }
    }
  end
  Skipped.digMode.stages = {
    {
      topRow = 1,
      gates = {
        {
          r = 9,
          c = 9,
          slot = "content"
        }
      }
    },
    {
      topRow = 10,
      gates = {}
    }
  }
  local bSkipped, SkippedError = Match3Failure.Try(Match3Session.New, Skipped, Catalog)
  if bSkipped or not tostring(SkippedError):find("Music.Frontier", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Session = Match3Session.New(Level, Catalog)
  CheckTransmissionEdges(Session, Catalog)
  local Initial = Session:Snapshot()
  local Producer = Session.board.routeStates["Snail.Hidden"].producer
  if not Producer.initialPending or 0 ~= Producer.produced or 0 ~= Producer.pending or 0 ~= Producer.elapsedSwaps then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if nil ~= Cell(Session.board, 10, 8).content or Cell(Session.board, 9, 6).content.type ~= "Snail" then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 7 ~= #Match3RouteQueueResolver.States(Session.board) or 1 ~= #Match3RouteQueueResolver.States(Session.board, true) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Session.board)
  for _, Command in ipairs({
    {
      kind = "item",
      item = "Hammer",
      r = 10,
      c = 3
    },
    {
      kind = "swap",
      r = 9,
      c = 1,
      tr = 10,
      tc = 1
    }
  }) do
    if Session:Command(Command).ok or Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local HiddenLight = Session:Snapshot()
  Match3RouteQueueResolver.LightCell(HiddenLight, Catalog, {
    r = 11,
    c = 8,
    kind = "removed",
    type = "Animal"
  })
  if Match3Util.Encode(HiddenLight) ~= Authority then
    return Match3Failure.Reject("\233\154\144\232\151\143\232\175\183\230\177\130\228\184\141\232\131\189\231\130\185\228\186\174\232\183\175\231\186\191")
  end
  local HiddenActorLevel = Match3Util.Copy(Level)
  Cell(HiddenActorLevel, 9, 6).content = {type = "Animal", color = 2}
  Cell(HiddenActorLevel, 11, 6).content = {
    type = "Snail",
    routeId = "Snail.Frontier",
    nodeIndex = 3
  }
  local HiddenActorSession = Match3Session.New(HiddenActorLevel, Catalog)
  if 0 ~= HiddenActorSession.board.goals[2].progress or Cell(HiddenActorSession.board, 11, 6).content.type ~= "Snail" then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(HiddenActorSession, 9, 9)
  Hammer(HiddenActorSession, 3, 6)
  Hammer(HiddenActorSession, 3, 6)
  if 5 ~= HiddenActorSession.board.digState.topRow or 1 ~= HiddenActorSession.board.goals[2].progress then
    return Match3Failure.Reject("\233\154\144\232\151\143\230\148\182\233\155\134\229\143\163\229\143\170\229\156\168\230\143\173\231\164\186\229\144\142\231\154\132\230\173\163\229\184\184\231\168\179\229\174\154\230\156\159\231\148\159\230\149\136")
  end
  local RetireLevel = Match3Util.Copy(Level)
  table.remove(RetireLevel.routes, 1)
  Cell(RetireLevel, 3, 6).content = {
    type = "Snail",
    routeId = "Snail.Retire",
    nodeIndex = 1
  }
  Cell(RetireLevel, 3, 7).content = {type = "Animal", color = 2}
  RetireLevel.routes[#RetireLevel.routes + 1] = {
    id = "Snail.Retire",
    kind = "SnailPath",
    bLoop = false,
    movementPolicy = "ConsumeLightQueueV1",
    sharedLightPolicy = "AllMembershipsV1",
    collectorIndex = 2,
    initialLights = {},
    nodes = {
      {r = 3, c = 6},
      {r = 3, c = 7}
    }
  }
  local RetireSession = Match3Session.New(RetireLevel, Catalog)
  Hammer(RetireSession, 9, 9)
  local RetireBlocker = Match3RoutePlayfield.FindRetirementBlocker(RetireSession.board, Catalog, 5)
  if 1 ~= RetireSession.board.digState.topRow or RetireBlocker.type ~= "Snail" then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(RetireSession, 3, 7)
  if 5 ~= RetireSession.board.digState.topRow then
    return Match3Failure.Reject("\231\156\159\229\174\158\230\148\182\233\155\134\230\180\187\232\156\151\231\137\155\229\144\142\230\137\141\232\131\189\233\128\128\229\156\186\239\188\140\228\184\141\228\184\186\230\187\154\229\177\143\229\136\160\230\188\148\229\145\152")
  end
  local CreditLevel = Match3Util.Copy(Level)
  CreditLevel.routes[5].producer.initialCount, CreditLevel.routes[5].producer.swapInterval = 0, 2
  local CreditSession = Match3Session.New(CreditLevel, Catalog)
  Execute(CreditSession, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  local Credit = CreditSession.board.routeStates["Snail.Hidden"].producer
  if 0 ~= Credit.elapsedSwaps or 0 ~= Credit.pending or 0 ~= Credit.produced then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Cell(CreditSession.board, 10, 1), Cell(Initial, 10, 1)) then
    return Match3Failure.Reject("\229\155\158\229\144\136\228\188\160\233\128\129\229\184\166\228\184\141\232\131\189\230\144\172\233\154\144\232\151\143\232\189\189\232\141\183")
  end
  Cell(Level, 9, 3).ground = {type = "Ice", hp = 3}
  local Protected = Match3Session.New(Level, Catalog)
  local HiddenTail = Match3Util.Copy(Cell(Protected.board, 10, 4))
  local _, Partial, PartialPacket = Hammer(Protected, 9, 3)
  if not Match3Util.Equal(Cell(Protected.board, 10, 4), HiddenTail) or 3 ~= Cell(Protected.board, 9, 3).ground.hp then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Protected.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Effect in ipairs(PartialPacket.effects) do
    if Effect.effectId == "MusicBoxRetract" or Effect.effectId == "MusicBoxCollect" then
      return Match3Failure.Reject("\229\143\175\230\146\173\230\148\190\233\148\164\229\173\144/\229\133\141\231\150\171\229\143\141\233\166\136\239\188\140\228\189\134\228\184\141\232\131\189\232\153\154\230\158\132\231\186\184\229\184\166\230\148\182\231\188\169\230\136\150\230\148\182\233\155\134")
    end
  end
  for _, Event in ipairs(Partial.events) do
    if Event.kind == "routeRetracted" or Event.kind == "damaged" then
      return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Hammer(Session, 9, 3)
  Hammer(Session, 9, 9)
  if 1 ~= Session.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Blocker = Match3RoutePlayfield.FindRetirementBlocker(Session.board, Catalog, 5)
  if Blocker.type ~= "MusicBox" or 3 ~= Blocker.r or 6 ~= Blocker.c then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Session.board, 9, 9, Catalog):find("\229\173\152\230\180\187\232\183\175\231\186\191\231\155\174\230\160\135", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 3, 6)
  local BeforeReveal = Session:Snapshot()
  local RevealCommand = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 6
  }
  for _, Kind in ipairs({
    "digAdvanced",
    "spawned",
    "collected"
  }) do
    CheckRollback(Catalog, BeforeReveal, RevealCommand, Kind)
  end
  local _, Reveal, RevealPacket = Execute(Session, RevealCommand)
  if 5 ~= Session.board.digState.topRow or 1 ~= Session.board.goals[1].progress or 1 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Producer = Session.board.routeStates["Snail.Hidden"].producer
  if Producer.initialPending or 1 ~= Producer.produced or 0 ~= Producer.pending or 0 ~= Producer.elapsedSwaps then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Session.board, 10, 8).content.type ~= "Snail" or 1 ~= #RevealPacket.cameraTracks then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RevealCollectEffects = 0
  for _, Effect in ipairs(RevealPacket.effects) do
    if Effect.effectId == "SnailCollect" then
      RevealCollectEffects = RevealCollectEffects + 1
    end
  end
  if 1 ~= RevealCollectEffects then
    return Match3Failure.Reject("\229\141\149\230\172\161\231\156\159\229\174\158\230\148\182\233\155\134\229\143\170\232\131\189\230\146\173\230\148\190\228\184\128\228\184\170\232\156\151\231\137\155\230\148\182\233\155\134\232\163\133\233\165\176\239\188\140\228\184\141\229\133\129\232\174\184\233\128\128\229\135\186\229\133\156\229\186\149\229\134\141\229\143\145\228\184\128\230\172\161")
  end
  local SnapshotPacket = Match3PresentationPlan.Build(BeforeReveal, nil, nil, Match3ConfigLoader.Load(), "DigRouteInitial", 0)
  local HiddenFixedIds = {}
  for _, State in ipairs(Match3RouteQueueResolver.States(BeforeReveal)) do
    if State.Row > 9 then
      HiddenFixedIds[State.Entity.id] = true
    end
  end
  for _, Node in ipairs(SnapshotPacket.nodes) do
    if HiddenFixedIds[Node.entityId] then
      return Match3Failure.Reject("\229\191\171\231\133\167\228\184\141\229\190\151\229\184\184\233\169\187\233\154\144\232\151\143\231\129\175/\231\148\159\230\136\144\229\143\163")
    end
  end
  local FirstFixedBirth = {}
  for _, Node in ipairs(RevealPacket.nodes) do
    if HiddenFixedIds[Node.entityId] then
      FirstFixedBirth[Node.entityId] = math.min(FirstFixedBirth[Node.entityId] or math.huge, Node.birth)
    end
  end
  local RevealedFixedCount = 0
  for _, Birth in pairs(FirstFixedBirth) do
    if Birth ~= RevealPacket.cameraTracks[1].delay then
      return Match3Failure.Reject("\229\155\186\229\174\154\231\138\182\230\128\129\230\143\173\231\164\186\229\141\179\229\133\165\233\149\156\239\188\140\228\184\141\229\190\151\229\156\168\233\149\156\229\164\180\231\187\147\230\157\159\229\144\142\228\188\170\233\128\160\230\153\174\233\128\154\229\135\186\231\148\159")
    end
    RevealedFixedCount = RevealedFixedCount + 1
  end
  if 6 ~= RevealedFixedCount then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace, Quiet = Match3CommandExecutor.Execute(BeforeReveal, RevealCommand, Catalog, false)
  if not Quiet.ok or Quiet.trace or Match3Util.Encode(WithoutTrace) ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Record in ipairs(Reveal.trace.Records) do
    if Record.Kind == "routeMove" then
      return Match3Failure.Reject("\230\143\173\231\164\186\228\184\141\232\161\165\229\143\145Turn\239\188\140\228\184\141\232\131\189\229\133\141\232\180\185\231\167\187\229\138\168\228\188\160\233\128\129\229\184\166")
    end
  end
  for _, State in ipairs(Match3RouteQueueResolver.States(BeforeReveal)) do
    local bFound = false
    for _, Current in ipairs(Match3RouteQueueResolver.States(Session.board)) do
      bFound = bFound or Current.Entity.id == State.Entity.id
    end
    if not bFound then
      return Match3Failure.Reject("\229\155\186\229\174\154\231\129\175/\231\148\159\228\186\167\229\143\163\232\186\171\228\187\189\228\184\141\232\131\189\229\156\168\230\143\173\231\164\186\230\151\182\233\135\141\230\150\176\229\136\134\233\133\141")
    end
  end
  local MoveSession = Match3Session.New(BeforeReveal.level, Catalog)
  MoveSession.board = Match3Util.Copy(Session.board)
  local _, MoveResult = Execute(MoveSession, {
    kind = "swap",
    r = 5,
    c = 2,
    tr = 6,
    tc = 2
  })
  local Moved = 0
  for _, Event in ipairs(MoveResult.events) do
    if Event.kind == "routeMoved" then
      if not (Event.r >= 5 and Event.tr >= 5 and Event.r <= 13) or not (Event.tr <= 13) then
        return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Moved = Moved + 1
    end
  end
  if 3 ~= Moved then
    return Match3Failure.Reject("\229\174\140\230\149\180\230\152\190\233\156\178\231\154\132\228\184\137\232\138\130\231\130\185\233\151\173\231\142\175\229\186\148\230\173\163\229\184\184\229\144\140\230\173\165\231\167\187\229\138\168\228\184\128\230\172\161")
  end
  Hammer(Session, 9, 3)
  Hammer(Session, 9, 3)
  Hammer(Session, 9, 3)
  if 2 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 11, 8)
  CheckRollback(Catalog, Session:Snapshot(), {
    kind = "item",
    item = "Hammer",
    r = 12,
    c = 8
  }, "routeLit")
  local _, _, CollectPacket = Hammer(Session, 12, 8)
  local CollectEffects = 0
  for _, Effect in ipairs(CollectPacket.effects) do
    if Effect.effectId == "SnailCollect" then
      CollectEffects = CollectEffects + 1
    end
  end
  if 1 ~= CollectEffects then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Session.board.goals[2].progress or 1 ~= Producer.produced then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 13, 9)
  if 9 ~= Session.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for HitIndex = 1, 3 do
    Hammer(Session, 17, 5)
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replay = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
  if Match3Util.Encode(Replay.board) ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("Tests/Match3DigRouteTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigRouteTests)
