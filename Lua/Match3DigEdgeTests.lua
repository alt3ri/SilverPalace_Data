local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3EdgeObstacleResolver = require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver")
local Match3EdgePlayfield = require(Match3ModulePath .. "Core/Match3EdgePlayfield")
local Match3DigModeResolver = require(Match3ModulePath .. "Core/Match3DigModeResolver")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3DigEdgeTests = {}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Nodes(Packet, EntityId)
  local Result = {}
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == EntityId then
      Result[#Result + 1] = Node
    end
  end
  return Result
end

local function Effects(Packet, EffectId)
  local Result = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Result[#Result + 1] = Effect
    end
  end
  return Result
end

local function CheckRollback(Catalog, Before, Command, EventKind)
  local OriginalGoal = Catalog.Get("Goals", "EntityClear")
  local FailingGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailingGoal.Count(Definition, Event)
    if Event.kind == EventKind and ("damaged" ~= EventKind or Event.type == "Icicle") then
      bObserved = true
      return Match3Failure.Reject("ExpectedDigEdgeRollback:" .. EventKind)
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local Board, Result = Match3CommandExecutor.Execute(Before, Command, FailureCatalog)
  if not bObserved or Result.ok or Result.trace or 0 ~= #Result.events or Board ~= Before then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedDigEdgeRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("\232\190\185\229\177\130/\231\155\174\230\160\135/\233\154\143\230\156\186/\229\186\147\229\173\152/\233\149\156\229\164\180\229\133\168\233\131\168\229\191\133\233\161\187\229\155\158\230\187\154")
  end
end

local function CheckBoundaryQueries(Before, Catalog)
  local Board = Match3Util.Copy(Before)
  local Edge = Board.edgeObstacles["4,7:5,7"]
  if not Edge or not Match3EdgePlayfield.IsActive(Board, Edge) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3EdgeObstacleResolver.BlocksGeneration(Board, Catalog, Cell(Board, 5, 7)) then
    return Match3Failure.Reject("\233\128\128\228\188\145\231\171\175\231\130\185\228\184\141\228\187\164\228\184\138\230\150\185\229\134\176\232\190\185\229\164\177\230\149\136\239\188\140\228\184\141\232\131\189\231\169\191\232\190\185\232\161\165\230\163\139")
  end
  if not Match3EdgeObstacleResolver.BlocksEntry(Board, Cell(Board, 10, 2)) then
    return Match3Failure.Reject("A\228\190\167\233\153\144\229\136\182\228\187\141\231\186\166\230\157\159\229\183\178\230\143\173\231\164\186\231\148\159\230\136\144/\228\188\160\233\128\129\229\135\186\229\143\163")
  end
  local Context = Match3Context.New(Board, Catalog)
  if not Context:BlocksEdge(8, 8, 9, 8, "blocksFall") then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Context:BlocksEdge(8, 8, 9, 8, "blocksCover") then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Context:BlocksEdge(8, 8, 9, 8, "blocksSwap") then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Line = Catalog.Get("Abilities", "Line").Build(Context, 8, 8, false, true)
  for _, Request in ipairs(Line) do
    if not (Request.r <= 8) then
      return Match3Failure.Reject("\229\138\168\231\137\169\231\186\191\229\191\133\233\161\187\229\156\168\232\183\168\232\190\185\229\137\141\230\136\170\230\150\173")
    end
  end
  local Rocket = Catalog.Get("Abilities", "Line").Build(Context, 8, 8, false, false)
  local bCrossed = false
  for _, Request in ipairs(Rocket) do
    bCrossed = bCrossed or 9 == Request.r
    if not (Request.r >= 5) or not (Request.r <= 13) then
      return Match3Failure.Reject("\231\129\171\231\174\173\228\184\141\229\190\151\232\183\168\231\142\169\230\179\149\232\167\134\231\170\151")
    end
  end
  if not bCrossed then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, Context, Rocket, Match3DamageResolver.NewRuntime())
  if Board.edgeObstacles["8,8:9,8"] then
    return Match3Failure.Reject("\229\144\140\228\184\128\231\129\171\231\174\173\232\166\134\231\155\150\228\184\164\231\171\175\228\185\159\232\131\189\231\156\159\229\174\158\230\184\133\233\153\164\229\141\149\229\177\130\232\190\185")
  end
  local HoleBoard = Match3Util.Copy(Before)
  Cell(HoleBoard, 5, 7).hole = true
  if Match3EdgePlayfield.IsActive(HoleBoard, HoleBoard.edgeObstacles["4,7:5,7"]) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "4,7:5,7" ~= Match3EdgePlayfield.FindRetirementBlocker(HoleBoard, 5).key then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Context.New(HoleBoard, Catalog):HasEdgeTarget(5, 7) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local MatchBoard = Match3Util.Copy(Before)
  local MatchContext = Match3Context.New(MatchBoard, Catalog)
  local Runtime = Match3DamageResolver.NewRuntime()
  local Requests = MatchContext:Attack({
    Cell(MatchBoard, 11, 6),
    Cell(MatchBoard, 11, 7)
  }, "match")
  Match3DamageResolver.Apply(MatchBoard, Catalog, MatchContext, Requests, Runtime)
  if 1 ~= MatchBoard.edgeObstacles["11,6:11,7"].entity.hp then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(MatchBoard, Catalog, MatchContext, MatchContext:Attack({
    Cell(MatchBoard, 11, 6)
  }, "item"), Runtime)
  if MatchBoard.edgeObstacles["11,6:11,7"] then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckMotionAndEmptyTargets(Before, Catalog)
  local Empty = Match3Util.Copy(Before)
  Empty.level.refill = false
  for RowIndex = 5, 13 do
    for ColumnIndex = 1, 9 do
      local Target = Cell(Empty, RowIndex, ColumnIndex)
      Target.content, Target.cover, Target.ground, Target.underlay = nil, nil, nil, nil
    end
  end
  local Falling = Match3Util.Copy(Empty)
  local Animal = Match3BoardModel.Entity(Falling, {type = "Animal", color = 1})
  Cell(Falling, 8, 8).content = Animal
  if Match3GravityResolver.Resolve(Falling, Catalog, Match3Context.New(Falling, Catalog)) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Falling, 8, 8).content.id ~= Animal.id or not not Cell(Falling, 9, 8).content then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Context = Match3Context.New(Falling, Catalog)
  Match3DamageResolver.Apply(Falling, Catalog, Context, Catalog.Get("Items", "Hammer").Build(Context, {r = 9, c = 8}), Match3DamageResolver.NewRuntime())
  if Falling.edgeObstacles["8,8:9,8"] then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3GravityResolver.Resolve(Falling, Catalog, Context) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Falling, 13, 8).content.id ~= Animal.id then
    return Match3Failure.Reject("\230\184\133\232\190\185\229\144\142\231\156\159\229\174\158\229\138\168\231\137\169\230\178\191\230\156\128\230\150\176\229\155\190\230\142\137\232\144\189\239\188\140\228\184\141\233\135\141\233\128\160\232\186\171\228\187\189")
  end
  local Production = Match3Util.Copy(Empty)
  Production.level.refill = true
  Match3GravityResolver.Resolve(Production, Catalog, Match3Context.New(Production, Catalog))
  if Cell(Production, 5, 7).content or not not Cell(Production, 10, 2).content then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Portal = Match3Util.Copy(Empty)
  Portal.level.portals = {
    ["5,1"] = {r = 10, c = 2}
  }
  local PortalAnimal = Match3BoardModel.Entity(Portal, {type = "Animal", color = 2})
  Cell(Portal, 5, 1).content = PortalAnimal
  if Match3GravityResolver.Resolve(Portal, Catalog, Match3Context.New(Portal, Catalog)) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Portal, 5, 1).content.id ~= PortalAnimal.id or not not Cell(Portal, 10, 2).content then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local PortalContext = Match3Context.New(Portal, Catalog)
  for _ = 1, 2 do
    Match3DamageResolver.Apply(Portal, Catalog, PortalContext, Catalog.Get("Items", "Hammer").Build(PortalContext, {r = 10, c = 2}), Match3DamageResolver.NewRuntime())
  end
  if not Match3GravityResolver.Resolve(Portal, Catalog, PortalContext) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Portal, 13, 2).content.id ~= PortalAnimal.id then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Belt = Match3Util.Copy(Empty)
  Belt.level.routes = {
    {
      id = "DigEdge.Belt",
      kind = "Transmission",
      bLoop = false,
      carryPolicy = "MovableContents",
      nodes = {
        {r = 8, c = 8},
        {r = 9, c = 8},
        {r = 10, c = 8}
      }
    }
  }
  local BeltAnimal = Match3BoardModel.Entity(Belt, {type = "Animal", color = 3})
  Cell(Belt, 8, 8).content = BeltAnimal
  local Motion = require(Match3ModulePath .. "Core/Match3RouteMotionResolver")
  if 0 ~= Motion.Advance(Belt, Catalog, {
    routeId = "DigEdge.Belt"
  }, {}) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeltContext = Match3Context.New(Belt, Catalog)
  Match3DamageResolver.Apply(Belt, Catalog, BeltContext, Catalog.Get("Items", "Hammer").Build(BeltContext, {r = 9, c = 8}), Match3DamageResolver.NewRuntime())
  if 1 ~= Motion.Advance(Belt, Catalog, {
    routeId = "DigEdge.Belt"
  }, {}) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Belt, 9, 8).content.id ~= BeltAnimal.id then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Pod = Match3Util.Copy(Empty)
  local PodEntity = Match3BoardModel.Entity(Pod, {type = "Pod"})
  Cell(Pod, 5, 7).content = PodEntity
  local PodContext = Match3Context.New(Pod, Catalog)
  Match3DamageResolver.Apply(Pod, Catalog, PodContext, Catalog.Get("Items", "Hammer").Build(PodContext, {r = 5, c = 7}), Match3DamageResolver.NewRuntime())
  if Pod.edgeObstacles["4,7:5,7"] or Cell(Pod, 5, 7).content.id ~= PodEntity.id then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Catalog.Get("Items", "Hammer").Build, PodContext, {r = 5, c = 7}) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckHoleAndExteriorLevels(Level, Catalog)
  local HoleLevel = Match3Util.Copy(Level)
  HoleLevel.cells[43] = {hole = true}
  local HoleSession = Match3Session.New(HoleLevel, Catalog)
  for _, Position in ipairs({
    {9, 9},
    {1, 5},
    {3, 3},
    {3, 3}
  }) do
    local Result = HoleSession:Command({
      kind = "item",
      item = "Hammer",
      r = Position[1],
      c = Position[2]
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
  end
  if 1 ~= HoleSession.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3EdgePlayfield.FindRetirementBlocker(HoleSession.board, 5).key ~= "4,7:5,7" then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Result = HoleSession:Command({
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 7
  })
  if not Result.ok or 5 ~= HoleSession.board.digState.topRow then
    return Match3Failure.Reject(Result.reason)
  end
  local ExteriorLevel = Match3Util.Copy(Level)
  ExteriorLevel.edgeObstacles = {
    ["10,0:10,1"] = {
      entity = {type = "Icicle", hp = 1}
    },
    ["9,10:9,9"] = {
      entity = {type = "Icicle", hp = 1}
    }
  }
  local Exterior = Match3Session.New(ExteriorLevel, Catalog).board
  if Match3EdgePlayfield.IsActive(Exterior, Exterior.edgeObstacles["10,0:10,1"]) then
    return Match3Failure.Reject("\233\154\144\232\151\143\229\183\166\231\149\140\229\164\150\228\184\141\232\131\189\230\140\137row9/col9\231\154\132\231\137\169\231\144\134\228\184\139\230\160\135\232\175\175\230\152\190\231\164\186")
  end
  if not Match3EdgePlayfield.IsActive(Exterior, Exterior.edgeObstacles["9,10:9,9"]) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

function Match3DigEdgeTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigEdgeDemo")
  for _, Policy in ipairs({
    false,
    "ActiveEdgesV1",
    1
  }) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.digMode.edgePolicy = Policy or nil
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\232\190\185\231\188\152\231\173\150\231\149\165\228\184\141\232\131\189\231\156\129\231\149\165\230\136\150\231\140\156\230\181\139")
    end
  end
  local UnsupportedCatalog = setmetatable({}, {__index = Catalog})
  local UnsupportedRule = Match3Util.Copy(Catalog.Get("Entities", "Icicle"))
  UnsupportedRule.digEdgePolicy = nil
  
  function UnsupportedCatalog.Get(Category, Id)
    if "Entities" == Category and "Icicle" == Id then
      return UnsupportedRule
    end
    return Catalog.Get(Category, Id)
  end
  
  if Match3Failure.Try(Match3Session.New, Level, UnsupportedCatalog) then
    return Match3Failure.Reject("\230\150\176\229\162\158\232\190\185\232\167\132\229\136\153\229\191\133\233\161\187\230\152\190\229\188\143\229\163\176\230\152\142\229\144\136\229\144\140")
  end
  local Session = Match3Session.New(Level, Catalog)
  CheckHoleAndExteriorLevels(Level, Catalog)
  local Config = Match3ConfigLoader.Load()
  local Initial = Session:Snapshot()
  if 7 ~= #Match3EdgeObstacleResolver.States(Initial) or 5 ~= #Match3EdgeObstacleResolver.States(Initial, true) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HiddenId = Initial.edgeObstacles["11,6:11,7"].entity.id
  local BottomId = Initial.edgeObstacles["17,1:18,1"].entity.id
  local FrontierId = Initial.edgeObstacles["10,2:9,2"].entity.id
  local Snapshot = Match3PresentationPlan.Build(Initial, nil, nil, Config, "DigEdge", 0)
  if 0 ~= #Nodes(Snapshot, HiddenId) or 0 ~= #Nodes(Snapshot, BottomId) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Nodes(Snapshot, FrontierId) then
    return Match3Failure.Reject("\228\184\173\231\130\185row9.5\229\156\168\232\167\134\231\170\151\229\164\150\228\187\141\233\161\187\231\187\152\229\136\182\230\142\165\232\167\166row9\231\154\132\232\190\185")
  end
  local Authority = Match3Util.Encode(Initial)
  local Rejected = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 11,
    c = 6
  })
  if Rejected.ok or Rejected.trace or Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Direct = Match3Util.Copy(Initial)
  Match3EdgeObstacleResolver.HitCell(Direct, Catalog, Match3Context.New(Direct, Catalog), Cell(Direct, 11, 6), {attack = 1, source = "item"}, Match3DamageResolver.NewRuntime())
  if Match3Util.Encode(Direct) ~= Authority then
    return Match3Failure.Reject("\231\155\180\230\142\165\230\143\144\228\186\164\229\153\168\228\185\159\228\184\141\229\143\175\232\182\138\231\170\151\229\137\138\229\177\130\230\136\150\230\182\136\232\128\151\233\154\143\230\156\186")
  end
  local Positions = {
    {9, 9},
    {1, 5},
    {3, 3},
    {3, 3},
    {5, 7},
    {9, 2},
    {9, 2},
    {11, 6},
    {11, 6},
    {13, 9},
    {9, 8},
    {17, 1},
    {17, 5},
    {17, 5},
    {17, 5}
  }
  local BeforeSnapshots, Results, Packets = {}, {}, {}
  local Commands = {}
  for Index, Position in ipairs(Positions) do
    local Command = {
      kind = "item",
      item = "Hammer",
      r = Position[1],
      c = Position[2]
    }
    Commands[#Commands + 1] = Command
    local Before = Session:Snapshot()
    BeforeSnapshots[Index] = Before
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    Results[Index] = Result
    local Bytes = Match3Util.Encode(Session.board)
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "DigEdge", Index)
    Packets[Index] = Packet
    if Bytes ~= Match3Util.Encode(Session.board) then
      return Match3Failure.Reject("\232\161\168\231\142\176\228\184\141\229\190\151\230\155\180\230\148\185\230\157\131\229\168\129/\233\154\143\230\156\186")
    end
    if Session.board.digState.topRow ~= (Index < 4 and 1 or Index < 10 and 5 or 9) then
      return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 == Index then
      local Blocker = Match3EdgePlayfield.FindRetirementBlocker(Session.board, 5)
      if Blocker.key ~= "0,5:1,5" or 0 ~= #Packet.cameraTracks then
        return Match3Failure.Reject("\229\164\150\232\190\185\231\149\140\231\155\174\230\160\135\228\184\141\232\131\189\232\135\170\229\138\168\233\128\128\228\188\145")
      end
      if not require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Session.board, 1, 5, Catalog):find("\229\173\152\230\180\187\232\190\185\231\188\152\231\155\174\230\160\135", 1, true) then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == Index then
      if 1 ~= #Effects(Packet, "IcicleHit") or 0 ~= #Effects(Packet, "IcicleClear") then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 4 == Index then
      if 1 ~= #Packet.cameraTracks or Session.board.edgeObstacles["11,6:11,7"].entity.id ~= HiddenId then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= #Nodes(Packet, HiddenId) or 0 ~= #Nodes(Packet, BottomId) then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= Session.board.edgeObstacles["4,7:5,7"].entity.hp then
        return Match3Failure.Reject("\233\128\128\229\156\186\228\184\128\231\171\175\228\184\141\230\182\136\233\153\164\228\187\141\229\143\175\229\145\189\228\184\173\231\154\132\232\190\185")
      end
      if 2 ~= Session.board.goals[1].progress or 3 ~= Session.board.goals[2].progress then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      CheckBoundaryQueries(Session:Snapshot(), Catalog)
      CheckMotionAndEmptyTargets(Session:Snapshot(), Catalog)
    elseif 5 == Index then
      if 1 ~= #Effects(Packet, "IcicleClear") or not not Session.board.edgeObstacles["4,7:5,7"] then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 6 == Index then
      if 1 ~= Session.board.edgeObstacles["10,2:9,2"].entity.hp then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local OldAndNew = Nodes(Packet, FrontierId)
      if 2 ~= #OldAndNew or OldAndNew[1].label == OldAndNew[2].label then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 10 == Index then
      if 1 ~= #Packet.cameraTracks or 1 ~= #Nodes(Packet, BottomId) then
        return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Session.board.edgeObstacles["8,8:9,8"] then
        return Match3Failure.Reject("\230\156\128\229\144\142\231\171\175\231\130\185row9\228\187\141\230\156\137\230\149\136\239\188\140\229\133\129\232\174\184\228\191\157\231\149\153\232\190\185\230\187\154\232\135\179top9")
      end
    end
  end
  if Session.board.status ~= "won" or 7 ~= Session.board.goals[1].progress or 10 ~= Session.board.goals[2].progress or 1 ~= Session.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if next(Session.board.edgeObstacles) or Session.board.items.Hammer ~= Level.items.Hammer - 15 then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Unrecorded = Match3Session.New(Level, Catalog)
  for _, Command in ipairs(Commands) do
    local Board, Result = Match3CommandExecutor.Execute(Unrecorded.board, Command, Catalog, false)
    if not Result.ok or not not Result.trace then
      return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Unrecorded.board = Board
  end
  if not Match3Util.Equal(Unrecorded:Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("\229\133\179Trace\228\184\141\232\131\189\230\148\185\229\143\152\232\190\185\230\136\150\233\154\143\230\156\186")
  end
  CheckRollback(Catalog, BeforeSnapshots[3], Commands[3], "damaged")
  CheckRollback(Catalog, BeforeSnapshots[4], Commands[4], "digAdvanced")
  local Corrupt = Match3Util.Copy(Initial)
  Corrupt.digState.stage, Corrupt.digState.topRow, Corrupt.digState.revealedBottomRow = 2, 5, 13
  if Match3Failure.Try(Match3DigModeResolver.Check, Corrupt, Catalog) then
    return Match3Failure.Reject("\230\143\144\228\186\164\230\163\128\230\159\165\229\191\133\233\161\187\230\139\146\231\187\157\229\188\186\232\161\140\233\128\128\229\156\186\231\154\132\230\180\187\232\190\185")
  end
  local Overrides = {
    Effects = {
      IcicleHit = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.6,
        ImpactNormalizedTime = 0.5
      }
    }
  }
  local ReplacedConfig = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  local Replaced = Match3PresentationPlan.Build(BeforeSnapshots[4], BeforeSnapshots[3], Results[3].trace, ReplacedConfig, "DigEdgeReplace", 3)
  local HitEffects = Effects(Replaced, "IcicleHit")
  if 1 ~= #HitEffects or "Match3.Effect.ColumnClear" ~= HitEffects[1].resource or 0.6 ~= HitEffects[1].duration or 0.5 ~= HitEffects[1].impact then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(BeforeSnapshots[4], BeforeSnapshots[3], Results[3].trace, Disabled, "DigEdgeBasic", 3)
  if 0 ~= #Basic.effects or 2 ~= #Nodes(Basic, Initial.edgeObstacles["3,3:3,4"].entity.id) then
    return Match3Failure.Reject("Tests/Match3DigEdgeTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigEdgeTests)
