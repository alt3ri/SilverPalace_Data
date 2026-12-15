local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3InitialSpecialResolver = require(Match3ModulePath .. "Core/Match3InitialSpecialResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3DigInitialSpecialTests = {}
local Positions = {
  {9, 5},
  {9, 5},
  {12, 2},
  {10, 4},
  {10, 4},
  {13, 5},
  {16, 4},
  {16, 4},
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

local function HasNode(Nodes, EntityId)
  for _, Node in ipairs(Nodes) do
    if Node.entityId == EntityId then
      return true
    end
  end
  return false
end

local function CheckRollback(Before, Command, Catalog, EventKind)
  local OriginalRule = Catalog.Get("Goals", "EntityClear")
  local FailingRule = Match3Util.Copy(OriginalRule)
  local bObserved = false
  
  function FailingRule.Count(Definition, Event)
    if Event.kind == EventKind then
      bObserved = true
      return Match3Failure.Reject("ExpectedInitialSpecialRollback:" .. EventKind)
    end
    return OriginalRule.Count(Definition, Event)
  end
  
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local RolledBack, Result = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObserved or Result.ok or Result.trace or 0 ~= #Result.events or RolledBack ~= Before then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedInitialSpecialRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("\229\134\153\229\144\142\230\149\133\233\154\156\229\191\133\233\161\187\229\155\158\230\187\154\229\136\157\231\155\152\229\142\134\229\143\178\227\128\129\233\154\143\230\156\186\227\128\129\232\186\171\228\187\189\227\128\129\233\149\156\229\164\180\227\128\129\230\173\165\230\149\176\229\146\140\229\186\147\229\173\152")
  end
end

function Match3DigInitialSpecialTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigInitialSpecialDemo")
  local OriginalLevel = Match3Util.Encode(Level)
  local Mutations = {
    function(Invalid)
      Invalid.digMode.randomSpecialPolicy = nil
    end,
    function(Invalid)
      Invalid.digMode.randomSpecialPolicy = "EveryRefill"
    end,
    function(Invalid)
      Invalid.digMode.randomSpecialPolicy = false
    end,
    function(Invalid)
      Cell(Invalid, 12, 2).randomAnimal = false
    end,
    function(Invalid)
      Cell(Invalid, 12, 2).content = {type = "Coin", hp = 1}
    end,
    function(Invalid)
      Cell(Invalid, 12, 2).hole = true
    end,
    function(Invalid)
      Invalid.refill = false
    end,
    function(Invalid)
      Invalid.routes = {
        {
          nodes = {
            {r = 12, c = 2}
          },
          producer = {initialCount = 1}
        }
      }
    end
  }
  for MutationIndex, Mutate in ipairs(Mutations) do
    local Invalid = Match3Util.Copy(Level)
    Mutate(Invalid)
    local bAccepted, Reason = Match3Failure.Try(Match3InitialSpecialResolver.Validate, Invalid, Catalog)
    if bAccepted or not Reason:find("randomSpecial", 1, true) then
      return Match3Failure.Reject("\233\148\153\232\175\175\229\136\157\231\155\152\233\133\141\231\189\174\229\191\133\233\161\187\231\178\190\231\161\174\230\139\146\231\187\157\239\188\154" .. MutationIndex)
    end
    if Invalid.digMode.randomSpecialPolicy == false and Match3Failure.Try(Match3InitialSpecialResolver.Apply, Match3BoardModel.New(Invalid), Catalog) then
      return Match3Failure.Reject("\230\143\144\228\186\164\229\153\168\228\185\159\229\191\133\233\161\187\230\139\146\231\187\157\230\152\190\229\188\143false\239\188\140\228\184\141\232\131\189\229\189\147\228\189\156\230\156\170\233\133\141\231\189\174\233\157\153\233\187\152\232\191\148\229\155\158")
    end
  end
  local OldBoard = Match3BoardModel.New(Match3LevelRepository.Load("DigWindowDemo"))
  local OldAuthority = Match3Util.Encode(OldBoard)
  if Match3InitialSpecialResolver.Apply(OldBoard, Catalog) ~= OldBoard then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if OldBoard.initialSpecialResults or Match3Util.Encode(OldBoard) ~= OldAuthority then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Raw = Match3BoardModel.New(Level)
  local RawAuthority = Match3Util.Encode(Raw)
  local Initialized = Match3InitialSpecialResolver.Apply(Raw, Catalog)
  if Match3Util.Encode(Raw) ~= RawAuthority or Initialized.nextId ~= Raw.nextId + 8 then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 8 ~= #Initialized.initialSpecialResults or not not Initialized.production then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Match3InitialSpecialResolver.Apply, Initialized, Catalog) then
    return Match3Failure.Reject("\229\144\140\228\184\128\230\163\139\231\155\152\228\184\141\232\131\189\233\135\141\229\164\141\229\136\157\229\167\139\229\140\150")
  end
  local Conflict = Match3Util.Copy(Raw)
  Cell(Conflict, 12, 2).content = {
    type = "Animal",
    color = 1,
    id = 999
  }
  local ConflictAuthority = Match3Util.Encode(Conflict)
  if Match3Failure.Try(Match3InitialSpecialResolver.Apply, Conflict, Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Conflict) ~= ConflictAuthority then
    return Match3Failure.Reject("\230\143\144\228\186\164\229\153\168\228\184\141\232\131\189\228\187\133\231\155\184\228\191\161\229\133\179\229\141\161\233\133\141\231\189\174\239\188\140\229\174\158\233\153\133\230\167\189\229\134\178\231\170\129\228\185\159\229\191\133\233\161\187\229\142\159\229\173\144\230\139\146\231\187\157")
  end
  local Impossible = Match3LevelRepository.Load("DigWindowDemo")
  Impossible.digMode.randomSpecialPolicy = "SeedInitialSpecialsV1"
  Impossible.colorWeights = {
    0,
    1,
    0,
    0,
    0,
    0
  }
  Impossible.cells[82] = {randomAnimal = true, randomSpecial = "LineH"}
  Impossible.cells[101] = {randomAnimal = true, randomSpecial = "Bomb"}
  Impossible.cells[100].content.color, Impossible.cells[102].content.color = 2, 2
  local ImpossibleRaw = Match3BoardModel.New(Impossible)
  local ImpossibleAuthority = Match3Util.Encode(ImpossibleRaw)
  local bInitialized, Failure = Match3Failure.Try(Match3InitialSpecialResolver.Apply, ImpossibleRaw, Catalog)
  if bInitialized or not Failure:find("\230\151\160\229\144\136\230\179\149\233\162\156\232\137\178\239\188\154cells[101]", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(ImpossibleRaw) ~= ImpossibleAuthority then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Impossible.allowInitialMatches = true
  local AllowedMatches = Match3InitialSpecialResolver.Apply(Match3BoardModel.New(Impossible), Catalog)
  if 2 ~= Cell(AllowedMatches, 12, 2).content.color then
    return Match3Failure.Reject("\230\152\190\229\188\143\229\133\129\232\174\184\229\136\157\231\155\152\229\140\185\233\133\141\230\151\182\229\186\148\228\191\157\231\149\153\229\148\175\228\184\128\230\173\163\230\157\131\233\135\141\233\162\156\232\137\178")
  end
  for Seed = 1, 20 do
    local WeightedLevel = Match3Util.Copy(Level)
    WeightedLevel.seed = Seed
    WeightedLevel.colorWeights = {
      1,
      0,
      2,
      0,
      3,
      0
    }
    local Weighted = Match3InitialSpecialResolver.Apply(Match3BoardModel.New(WeightedLevel), Catalog)
    for _, Entry in ipairs(Weighted.initialSpecialResults) do
      if 1 ~= Entry.color and 3 ~= Entry.color and 5 ~= Entry.color then
        return Match3Failure.Reject("\233\155\182\230\157\131\233\135\141\233\162\156\232\137\178\228\184\141\232\131\189\232\162\171\228\189\156\228\184\186\229\164\135\231\148\168\232\137\178\233\128\137\228\184\173")
      end
    end
  end
  local Session = Match3Session.New(Level, Catalog)
  local Start = Session:Snapshot()
  if Match3Util.Encode(Level) ~= OriginalLevel or not Match3Util.Equal(Start, Match3Session.New(Level, Catalog):Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Start.revision or 0 ~= Start.score or Start.moves ~= Level.moves or 0 ~= #Start.commands then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local History = Match3Util.Encode(Start.initialSpecialResults)
  local HiddenId = Cell(Start, 12, 2).content.id
  local LineId = Cell(Start, 10, 4).content.id
  local BirdId = Cell(Start, 16, 4).content.id
  if "Bomb" ~= Cell(Start, 2, 2).content.special or Cell(Start, 2, 2).cover.type ~= "Cage" then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Start, Cell(Start, 2, 2), "movable", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local InitialPacket = Match3PresentationPlan.Build(Start, nil, nil, Config, "InitialSpecial", 0)
  if not HasNode(InitialPacket.nodes, Cell(Start, 2, 2).content.id) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if HasNode(InitialPacket.nodes, HiddenId) or not not HasNode(InitialPacket.nodes, BirdId) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Description = Match3Inspector.Describe(Start, 12, 2, Catalog)
  if not Description:find("\229\136\157\231\155\152\233\154\143\230\156\186\231\137\185\230\174\138\229\142\134\229\143\178", 1, true) or not Description:find("Match3InitialSpecialResolver.lua", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Field in ipairs({
    "id",
    "color",
    "special"
  }) do
    local Tampered = Match3Util.Copy(Start)
    Cell(Tampered, 16, 4).content[Field] = "special" == Field and "Bomb" or -1
    if Match3Failure.Try(Match3BoardModel.Check, Tampered, Catalog) then
      return Match3Failure.Reject("\233\154\144\232\151\143\232\186\171\228\187\189/\233\162\156\232\137\178/\231\167\141\231\177\187\228\184\141\232\131\189\230\143\144\229\137\141\230\148\185\229\143\152")
    end
  end
  local MissingHistory = Match3Util.Copy(Start)
  MissingHistory.initialSpecialResults = nil
  if Match3Failure.Try(Match3BoardModel.Check, MissingHistory, Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeHiddenCommand = Match3Util.Encode(Session.board)
  if Session:Command(Hammer({12, 2})).ok or Match3Util.Encode(Session.board) ~= BeforeHiddenCommand then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local TopRows = {
    1,
    5,
    5,
    5,
    9,
    9,
    9,
    9,
    9,
    9
  }
  local BeforeBomb, BombResult, AfterBomb, BeforeReveal
  local Activated = {}
  for CommandIndex, Position in ipairs(Positions) do
    local Before = Session:Snapshot()
    local HiddenBird = Match3Util.Encode(Cell(Before, 16, 4).content)
    local Result = Session:Command(Hammer(Position))
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if Session.board.digState.topRow ~= TopRows[CommandIndex] then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Session.board.initialSpecialResults) ~= History then
      return Match3Failure.Reject("\230\143\173\231\164\186/\230\182\136\233\153\164/\229\165\150\229\138\177\228\184\141\232\131\189\233\135\141\229\134\153\229\136\157\229\167\139\229\140\150\229\142\134\229\143\178")
    end
    if Session.board.items.Hammer ~= Level.items.Hammer - CommandIndex then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "InitialSpecial", CommandIndex)
    local QuietBoard, QuietResult = Match3CommandExecutor.Execute(Before, Hammer(Position), Catalog, false)
    if not QuietResult.ok or QuietResult.trace or not Match3Util.Equal(QuietBoard, Session.board) then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, Event in ipairs(Result.events) do
      if Event.kind == "spawned" then
        for _, Entry in ipairs(Start.initialSpecialResults) do
          if Event.id == Entry.id then
            return Match3Failure.Reject("\230\143\173\231\164\186\228\184\141\232\131\189\230\138\138\229\183\178\230\156\137\229\136\157\231\155\152\232\186\171\228\187\189\229\189\147\230\136\144\230\150\176\231\148\159\228\186\167\233\135\141\229\164\141\229\136\134\233\133\141/\229\143\145spawn\228\186\139\228\187\182")
          end
        end
      end
      if Event.kind == "activated" then
        Activated[Event.id] = (Activated[Event.id] or 0) + 1
      end
    end
    if 1 == CommandIndex then
      BeforeReveal = Session:Snapshot()
      if HasNode(Packet.nodes, HiddenId) or not not HasNode(Packet.nodes, BirdId) then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 2 == CommandIndex then
      if Cell(Session.board, 12, 2).content.id ~= HiddenId or Cell(Session.board, 10, 4).content.id ~= LineId then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not HasNode(Packet.finalNodes, HiddenId) or not not HasNode(Packet.finalNodes, BirdId) then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= #Packet.cameraTracks or Match3Util.Encode(Cell(Session.board, 16, 4).content) ~= HiddenBird then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == CommandIndex then
      BeforeBomb, BombResult, AfterBomb = Before, Result, Session:Snapshot()
      if 1 ~= Activated[HiddenId] or Cell(Session.board, 12, 2).content.id == HiddenId then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 4 == CommandIndex then
      if Cell(Session.board, 10, 4).content.id ~= LineId or not not Cell(Session.board, 10, 4).cover then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Activated[LineId] then
        return Match3Failure.Reject("\229\164\150\233\131\168\228\184\128\229\135\187\229\143\170\231\160\180\231\172\188\239\188\140\228\184\141\231\169\191\233\128\143\230\191\128\230\180\187\229\134\133\233\131\168\231\137\185\230\174\138")
      end
    elseif 5 == CommandIndex then
      if 1 ~= Activated[LineId] or 1 ~= #Packet.cameraTracks or not HasNode(Packet.finalNodes, BirdId) then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 7 == CommandIndex then
      if Cell(Session.board, 16, 4).cover or Cell(Session.board, 16, 4).content.id ~= BirdId then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 8 == CommandIndex and 1 ~= Activated[BirdId] then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3BoardModel.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[1].progress or 8 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(BeforeReveal, Hammer(Positions[2]), Catalog, "digAdvanced")
  CheckRollback(BeforeBomb, Hammer(Positions[3]), Catalog, "activated")
  CheckRollback(BeforeBomb, Hammer(Positions[3]), Catalog, "spawned")
  local ProducerLevel = Match3Util.Copy(Level)
  ProducerLevel.cells[98] = {hole = true}
  ProducerLevel.cells[116] = {
    content = {type = "Snow", hp = 5}
  }
  local ProducerSession = Match3Session.New(ProducerLevel, Catalog)
  if ProducerSession.board.production then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ProducerSession:Command(Hammer(Positions[1])).ok or not ProducerSession:Command(Hammer(Positions[2])).ok then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if (ProducerSession.board.production or {})["12,8"] then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InitialProducerId = Cell(ProducerSession.board, 12, 8).content.id
  local ProducerResult = ProducerSession:Command(Hammer({12, 8}))
  if not ProducerResult.ok then
    return Match3Failure.Reject(ProducerResult.reason)
  end
  if not (ProducerSession.board.production["12,8"].counts[1] >= 1) then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(ProducerSession.board, 12, 8).content.id == InitialProducerId or not not Cell(ProducerSession.board, 12, 8).content.special then
    return Match3Failure.Reject("\231\148\159\228\186\167\228\184\141\232\131\189\230\138\138randomSpecial\229\189\147\229\190\170\231\142\175\233\133\141\230\150\185")
  end
  for _, CoverType in ipairs({
    "GreyCuteBall",
    "BrownCuteBall"
  }) do
    local CoveredLevel = Match3Util.Copy(Level)
    Cell(CoveredLevel, 12, 2).cover = {
      type = CoverType,
      hp = "GreyCuteBall" == CoverType and 1 or nil
    }
    local CoveredSession = Match3Session.New(CoveredLevel, Catalog)
    local InitialCovered = Match3Util.Encode(Cell(CoveredSession.board, 12, 2))
    local CoveredId = Cell(CoveredSession.board, 12, 2).content.id
    if not CoveredSession:Command(Hammer(Positions[1])).ok then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Cell(CoveredSession.board, 12, 2)) ~= InitialCovered then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not CoveredSession:Command(Hammer(Positions[2])).ok then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Cell(CoveredSession.board, 12, 2).content.id ~= CoveredId then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local CoverHit = CoveredSession:Command(Hammer({12, 2}))
    if not CoverHit.ok then
      return Match3Failure.Reject(CoverHit.reason)
    end
    local ClearResult = CoverHit
    if "BrownCuteBall" == CoverType then
      if Cell(CoveredSession.board, 12, 2).content.id ~= CoveredId then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Cell(CoveredSession.board, 12, 2).cover.type ~= "GreyCuteBall" then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for _, Event in ipairs(CoverHit.events) do
        if Event.kind == "activated" and Event.id == CoveredId then
          return Match3Failure.Reject("\232\164\144\231\144\131\229\136\134\232\163\130\228\187\141\228\191\157\230\138\164\229\134\133\233\131\168\231\137\185\230\174\138")
        end
      end
      ClearResult = CoveredSession:Command(Hammer({12, 2}))
    end
    if not ClearResult.ok then
      return Match3Failure.Reject(ClearResult.reason)
    end
    if Cell(CoveredSession.board, 12, 2).cover then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local HammerAttackId
    for _, Record in ipairs(ClearResult.trace.Records) do
      if Record.Kind == "attack" and Record.Details.BindingKind == "item" and "Hammer" == Record.Details.BindingId then
        if HammerAttackId then
          return Match3Failure.Reject("\232\175\165\229\145\189\228\187\164\229\143\170\229\186\148\230\156\137\228\184\128\230\172\161\233\161\182\229\177\130\233\148\164\229\135\187")
        end
        HammerAttackId = Record.Details.AttackId
      end
    end
    if not HammerAttackId then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Count, MatchHitCount = 0, 0
    for _, Event in ipairs(ClearResult.events) do
      if Event.kind == "activated" and Event.id == CoveredId then
        Count = Count + 1
      end
      if Event.kind == "damaged" and Event.id == CoveredId then
        if Event.source ~= "match" or Event.attack == HammerAttackId then
          return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        MatchHitCount = MatchHitCount + 1
      end
    end
    if 1 ~= Count or 1 ~= MatchHitCount or not Match3BoardModel.Check(CoveredSession.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        BombExplosion = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.6,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local Authority = Match3Util.Encode(AfterBomb)
  local Replaced = Match3PresentationPlan.Build(AfterBomb, BeforeBomb, BombResult.trace, Replacement, "ReplacedBomb", 1)
  local Effects = 0
  for _, Effect in ipairs(Replaced.effects) do
    if "BombExplosion" == Effect.effectId then
      Effects = Effects + 1
      if "Match3.Effect.ColumnClear" ~= Effect.resource or 0.6 ~= Effect.duration or 0.5 ~= Effect.impact then
        return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (Effects > 0) or Match3Util.Encode(AfterBomb) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local NoDecoration = {
    Effects = {}
  }
  for EffectId in pairs(Config.Effects) do
    NoDecoration.Effects[EffectId] = {bEnabled = false}
  end
  local BasePlan = Match3PresentationPlan.Build(AfterBomb, BeforeBomb, BombResult.trace, Match3ConfigLoader.Load({LevelOverrides = NoDecoration}), "BaseBomb", 1)
  if not (0 == #BasePlan.effects and #BasePlan.tracks > 0) or Match3Util.Encode(AfterBomb) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigInitialSpecialTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigInitialSpecialTests)
