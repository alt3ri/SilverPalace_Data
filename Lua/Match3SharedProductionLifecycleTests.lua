local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3SharedProductionResolver = require(Match3ModulePath .. "Core/Match3SharedProductionResolver")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3SharedProductionLifecycleTests = {}

local function Level()
  return Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SharedProductionDemoLevel"))
end

local function CheckSharedBudgets(Catalog)
  local Configuration = Level()
  Configuration.sharedProduction.rules.CoinQuota.minimumSwaps = 0
  Configuration.sharedProduction.rules.SugarJarQuota.minimumSwaps = 0
  local Board = Match3Session.New(Configuration, Catalog):Snapshot()
  if 0 ~= #Board.sharedProductionState.births or not not Match3SharedProductionResolver.Choose(Board, "Main") then
    return Match3Failure.Reject("\229\136\157\231\155\152\228\184\141\230\138\149\230\148\190\229\133\177\228\186\171\233\133\141\230\150\185")
  end
  Match3SharedProductionResolver.BeginCommand(Board, false)
  local Before = Match3Util.Encode(Board)
  for _ = 1, 5 do
    if "CoinQuota" ~= Match3SharedProductionResolver.Choose(Board, "Main") then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Util.Encode(Board) ~= Before then
    return Match3Failure.Reject("\231\186\175\230\159\165\232\175\162\228\184\141\232\131\189\229\141\160\233\162\157\229\186\166/\230\138\189\232\137\178/\229\136\134\233\133\141ID")
  end
  Board.cells[1].content, Board.cells[5].content = nil, nil
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content.type ~= "Coin" or Board.cells[5].content.type ~= "SugarJar" then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= #Board.sharedProductionState.births then
    return Match3Failure.Reject("\229\144\140\231\187\132\228\184\164\228\184\170\229\143\163\228\184\141\232\131\189\229\144\132\232\135\170\232\142\183\229\190\151\230\149\180\228\187\189\229\133\177\228\186\171\233\162\132\231\174\151")
  end
  Board.cells[1].content, Board.cells[5].content = nil, nil
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content.type ~= "Animal" or Board.cells[5].content.type ~= "Animal" or 2 ~= #Board.sharedProductionState.births then
    return Match3Failure.Reject("\229\144\140\229\145\189\228\187\164\229\134\141\231\168\179\229\174\154\228\184\141\232\131\189\229\136\183\230\150\176\233\133\141\233\162\157")
  end
  Match3SharedProductionResolver.BeginCommand(Board, false)
  Board.cells[1].content, Board.cells[5].content = nil, nil
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content.type ~= "Coin" or Board.cells[5].content.type ~= "Animal" then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3SharedProductionResolver.BeginCommand(Board, false)
  Board.cells[1].content, Board.cells[5].content = nil, nil
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content.type ~= "Animal" or 3 ~= #Board.sharedProductionState.births then
    return Match3Failure.Reject("\229\183\178\230\184\133\233\153\164/\231\166\187\229\156\186\228\187\141\230\182\136\232\128\151\229\133\177\228\186\171\230\128\187\233\135\143\239\188\140\228\184\141\232\131\189\230\140\137\231\142\176\229\173\152\230\149\176\233\135\143\233\135\141\231\189\174")
  end
end

local function CheckFinitePrefix(Catalog)
  local Configuration = Level()
  Configuration.sharedProduction.rules.CoinQuota.minimumSwaps = 0
  Configuration.sharedProduction.rules.SugarJarQuota.minimumSwaps = 0
  Configuration.producers["1,5"] = {
    sharedGroup = "Main",
    queuePolicy = "FiniteSequenceV1",
    cycleTimes = 1,
    queue = {
      {
        entity = {type = "Animal", color = 5},
        aliveMax = 0
      }
    }
  }
  local Session = Match3Session.New(Configuration, Catalog)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 5
  }
  if not Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #Session.board.sharedProductionState.births or 1 ~= Session.board.production["1,5"].cursor then
    return Match3Failure.Reject("\230\156\137\233\153\144\229\186\143\229\136\151\229\143\151\233\153\144\229\143\170\230\153\174\233\128\154\229\155\158\233\128\128\239\188\140\228\184\141\232\182\138\232\191\135\229\137\141\231\188\128")
  end
  Configuration.producers["1,5"].queue[1].aliveMax = nil
  Session = Match3Session.New(Configuration, Catalog)
  if not Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 5 ~= Session.board.cells[5].content.color or 0 ~= #Session.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[5].content.type ~= "Coin" or 1 ~= #Session.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
end

local function CheckHiddenSelectors(Catalog)
  local Configuration = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
  Configuration.sharedProduction = Level().sharedProduction
  Configuration.producers = {
    ["1,9"] = {sharedGroup = "Main"},
    ["10,9"] = {sharedGroup = "Main"}
  }
  Configuration.cells[90].content = {type = "Coin"}
  local Board = Match3Session.New(Configuration, Catalog):Snapshot()
  local Rule = Board.level.sharedProduction.rules.CoinQuota
  if 1 ~= Match3SharedProductionResolver.CountAlive(Board, Rule) then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Rule.aliveScope = "Active"
  if 0 ~= Match3SharedProductionResolver.CountAlive(Board, Rule) then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.cells[1].content = Match3BoardModel.Entity(Board, {
    type = "Animal",
    color = 2,
    special = "LineV"
  })
  Board.cells[1].cover = Match3BoardModel.Entity(Board, {type = "Cage", hp = 1})
  local AnimalRule = {
    aliveScope = "Active",
    aliveSelector = {
      type = "Animal",
      color = 2,
      special = "LineV"
    }
  }
  if 1 ~= Match3SharedProductionResolver.CountAlive(Board, AnimalRule) then
    return Match3Failure.Reject("\231\172\188\229\134\133\231\137\185\230\174\138\228\185\159\229\141\160\231\156\159\229\174\158\229\173\152\233\135\143")
  end
  AnimalRule.aliveSelector.special = false
  local NormalCount = Match3SharedProductionResolver.CountAlive(Board, AnimalRule)
  AnimalRule.aliveSelector.special = nil
  if Match3SharedProductionResolver.CountAlive(Board, AnimalRule) ~= NormalCount + 1 then
    return Match3Failure.Reject("special=false\229\143\170\232\174\161\230\153\174\233\128\154\229\138\168\231\137\169\239\188\140\228\184\141\231\173\137\228\186\142\230\178\161\230\156\137special\231\173\155\233\128\137")
  end
  local HiddenId = Board.cells[90].content.id
  local Fresh = Match3Session.New(Configuration, Catalog)
  local HiddenBefore = Match3Util.Copy(Fresh.board.cells[90])
  if not Fresh:Command({
    kind = "item",
    item = "RocketH",
    r = 1,
    c = 1
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Fresh.board.cells[90], HiddenBefore)
  if 0 ~= Fresh.board.sharedProductionState.rules.CoinQuota.produced or HiddenId ~= HiddenBefore.content.id then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Configuration.sharedProduction.rules.CoinQuota.minimumSwaps = 0
  Configuration.sharedProduction.rules.SugarJarQuota.totalMax = 0
  Fresh = Match3Session.New(Configuration, Catalog)
  if not Fresh:Command({
    kind = "item",
    item = "Hammer",
    r = 9,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Fresh:Command({
    kind = "item",
    item = "Hammer",
    r = 9,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 5 ~= Fresh.board.digState.topRow or 0 ~= #Fresh.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalCoin
  for _, Cell in ipairs(Fresh.board.cells) do
    if Cell.content and Cell.content.id == HiddenBefore.content.id then
      OriginalCoin = Cell
    end
  end
  if not (OriginalCoin and OriginalCoin.r >= 5) or not (OriginalCoin.r <= 13) then
    return Match3Failure.Reject("\230\143\173\231\164\186\228\191\157\231\149\153\229\183\178\230\156\137\233\147\182\229\184\129\232\186\171\228\187\189\229\146\140\231\167\187\229\138\168\233\147\190")
  end
  if not Fresh:Command({
    kind = "item",
    item = "Hammer",
    r = OriginalCoin.r,
    c = OriginalCoin.c
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #Fresh.board.sharedProductionState.births then
    return Match3Failure.Reject("\228\184\138\230\184\184\229\138\168\231\137\169\229\183\178\231\156\159\229\174\158\232\144\189\229\133\165\229\134\133\233\131\168\229\143\163\230\151\182\228\184\141\232\131\189\232\166\134\231\155\150\229\174\131\230\138\149\230\148\190\229\133\177\228\186\171\231\137\169")
  end
  if not Fresh:Command({
    kind = "item",
    item = "RocketV",
    r = 5,
    c = 9
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Fresh.board.sharedProductionState.births or "10,9" ~= Fresh.board.sharedProductionState.births[1].producerKey then
    return Match3Failure.Reject("\230\143\173\231\164\186\229\143\163\229\143\150\229\190\151\229\133\177\228\186\171\233\162\132\231\174\151\239\188\140\233\128\128\228\188\145\229\143\163\228\191\157\230\140\129\229\134\187\231\187\147")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Fresh.board), Catalog):Snapshot(), Fresh:Snapshot())
end

local function CheckRollback(Catalog)
  local OriginalGoal = Catalog.Get("Goals", "EntityClear")
  local FailureGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailureGoal.Count(Definition, Event)
    if Event.kind == "spawned" and Event.productionRuleId then
      bObserved = true
      return Match3Failure.Reject("ExpectedSharedProductionWriteFailure")
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailureGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Fresh = Match3Session.New(Level(), Catalog):Snapshot()
  local Before = Match3Util.Encode(Fresh)
  local Returned, Result = Match3CommandExecutor.Execute(Fresh, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, FailureCatalog)
  if not bObserved or Returned ~= Fresh or Result.ok or 0 ~= #Result.events or not not Result.trace then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedSharedProductionWriteFailure", 1, true) or Match3Util.Encode(Fresh) ~= Before then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DynamicLevel = Level()
  DynamicLevel.sharedProduction.rules.CoinQuota.recipe = {
    entity = {type = "Animal", special = "Bomb"},
    useLevelColors = true
  }
  local Coin = DynamicLevel.sharedProduction.rules.CoinQuota
  Coin.aliveMax, Coin.aliveScope, Coin.aliveSelector = nil, nil, nil
  Fresh = Match3Session.New(DynamicLevel, Catalog):Snapshot()
  Before, bObserved = Match3Util.Encode(Fresh), false
  Returned, Result = Match3CommandExecutor.Execute(Fresh, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, FailureCatalog)
  if not bObserved or Result.ok or Returned ~= Fresh or Match3Util.Encode(Fresh) ~= Before then
    return Match3Failure.Reject("\229\138\168\230\128\129\229\133\177\228\186\171\233\128\137\232\137\178\229\146\140\232\186\171\228\187\189\229\183\178\229\134\153\229\133\165\229\144\142\230\149\133\233\154\156\228\185\159\229\191\133\233\161\187\229\174\140\230\149\180\229\155\158\230\187\154")
  end
end

local function CheckSwapIntervals(Catalog)
  local Configuration = Level()
  Configuration.sharedProduction.groups.Main = {"CoinQuota"}
  Configuration.sharedProduction.rules.SugarJarQuota = nil
  local Coin = Configuration.sharedProduction.rules.CoinQuota
  Coin.intervalSwaps, Coin.totalMax, Coin.aliveMax, Coin.aliveScope, Coin.aliveSelector = 2, 5, nil, nil, nil
  local Session = Match3Session.New(Configuration, Catalog)
  if not Session:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Session.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Session:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Session.board.sharedProductionState.births or 1 ~= Session.board.sharedProductionState.elapsedSwaps then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for ExpectedSwapCount = 2, 3 do
    local Command = Match3CommandExecutor.LegalMoves(Session.board, Catalog)[1]
    if not Command then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Session:Command(Command).ok then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Session:Command({
      kind = "item",
      item = "RocketH",
      r = 1,
      c = 1
    }).ok then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.sharedProductionState.elapsedSwaps ~= ExpectedSwapCount then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if #Session.board.sharedProductionState.births ~= (2 == ExpectedSwapCount and 1 or 2) then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
end

local function CheckSharedRandom(Catalog)
  local Configuration = Level()
  Configuration.sharedProduction.groups.Main = {"CoinQuota"}
  Configuration.sharedProduction.rules.SugarJarQuota = nil
  Configuration.sharedProduction.rules.CoinQuota = {
    recipe = {
      entity = {type = "Animal", special = "Bomb"},
      colorWeights = {
        0,
        1,
        0,
        0,
        2,
        0
      }
    },
    totalMax = 1,
    perCommandMax = 1
  }
  local Board = Match3Session.New(Configuration, Catalog):Snapshot()
  Match3SharedProductionResolver.BeginCommand(Board, false)
  Board.cells[1].content = nil
  local ExpectedRandom = Match3Util.Copy(Board.rng)
  local Pick = require(Match3ModulePath .. "Core/Match3Random").Index(ExpectedRandom, 3)
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if "Bomb" ~= Board.cells[1].content.special or Board.cells[1].content.color ~= (1 == Pick and 2 or 5) then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.rng, ExpectedRandom, "\229\133\177\228\186\171\229\138\168\230\128\129\233\133\141\230\150\185\229\143\170\230\138\189\228\184\128\230\172\161\233\128\137\232\137\178")
  local Ordinary = Match3Util.Copy(Board)
  Ordinary.level.producers = {}
  Board.cells[1].content, Ordinary.cells[1].content = nil, nil
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  Match3GravityResolver.Resolve(Ordinary, Catalog, Match3Harness.Context(Ordinary, Catalog))
  Match3Harness.Eq(Board.cells, Ordinary.cells, "\229\133\177\228\186\171\230\128\187\233\135\143\232\128\151\229\176\189\228\187\133\230\153\174\233\128\154\232\161\165\230\163\139")
  Match3Harness.Eq(Board.rng, Ordinary.rng, "\229\143\151\233\153\144\229\133\177\228\186\171\232\167\132\229\136\153\228\184\141\229\190\151\229\129\183\230\138\189\229\128\153\233\128\137\233\162\156\232\137\178")
end

function Match3SharedProductionLifecycleTests.Run(Catalog)
  CheckSharedBudgets(Catalog)
  CheckFinitePrefix(Catalog)
  CheckHiddenSelectors(Catalog)
  CheckRollback(Catalog)
  CheckSwapIntervals(Catalog)
  CheckSharedRandom(Catalog)
  local Configuration = Level()
  local Session = Match3Session.New(Configuration, Catalog)
  local Authority = Match3Util.Encode(Session.board)
  if Session:Command({
    kind = "swap",
    r = 1,
    c = 1,
    tr = 5,
    tc = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session:Command({
    kind = "swap",
    r = 5,
    c = 4,
    tr = 5,
    tc = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("\231\155\184\233\130\187\228\189\134\230\151\160\229\140\185\233\133\141\228\185\159\228\184\141\230\142\168\232\191\155\229\133\177\228\186\171\233\151\168\230\167\155/\229\145\189\228\187\164\233\162\132\231\174\151")
  end
  local BeforeItem = Match3Session.New(Configuration, Catalog)
  if not BeforeItem:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= BeforeItem.board.sharedProductionState.elapsedSwaps or 0 ~= #BeforeItem.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Commands = {
    {
      kind = "swap",
      r = 1,
      c = 2,
      tr = 2,
      tc = 2
    },
    {
      kind = "item",
      item = "RocketH",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 5
    }
  }
  local Config = Match3ConfigLoader.Load()
  for CommandIndex, Command in ipairs(Commands) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not Unrecorded.ok or not not Unrecorded.trace then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(WithoutTrace, Session.board, "\229\133\177\228\186\171\231\148\159\228\186\167\228\184\141\232\131\189\228\190\157\232\181\150Trace\229\188\128\229\133\179")
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "SharedProductionTest", CommandIndex)
    if not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 == CommandIndex or 2 == CommandIndex then
      for _, Event in ipairs(Result.events) do
        if Event.productionRuleId then
          local bFound = false
          for _, Node in ipairs(Packet.nodes) do
            bFound = bFound or Node.entityId == Event.id and Node.birth ~= nil
          end
          if not bFound then
            return Match3Failure.Reject("\229\133\177\228\186\171\231\156\159\229\174\158\229\135\186\231\148\159\229\191\133\233\161\187\232\191\155\229\133\165\230\151\162\230\156\137\232\138\130\231\130\185\231\148\159\229\145\189\229\145\168\230\156\159")
          end
        end
      end
    end
    if not Match3BoardModel.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Session.board.status ~= "won" or 0 ~= Session.board.moves or 6 ~= #Session.board.commands then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Session.board.goals[1].progress or 1 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local State = Session.board.sharedProductionState
  if 1 ~= State.elapsedSwaps or 3 ~= #State.births or 2 ~= State.rules.CoinQuota.produced or 1 ~= State.rules.SugarJarQuota.produced then
    return Match3Failure.Reject("\229\137\169\228\189\153\230\173\165\230\149\176\229\165\150\229\138\177\228\184\141\230\142\168\232\191\155\228\186\164\230\141\162\233\151\168\230\167\155\239\188\140\228\184\141\233\135\141\231\189\174\233\162\157\229\186\166")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  for _, Field in ipairs({
    "produced",
    "commandProduced",
    "lastSpawnSwap"
  }) do
    local Invalid = Session:Snapshot()
    Invalid.sharedProductionState.rules.CoinQuota[Field] = 99
    if Match3Failure.Try(Match3BoardModel.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\231\175\161\230\148\185\229\133\177\228\186\171\232\167\132\229\136\153\232\174\161\230\149\176\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  for _, Field in ipairs({
    "ruleId",
    "producerKey",
    "entityId",
    "commandIndex",
    "elapsedSwaps"
  }) do
    local Invalid = Session:Snapshot()
    Invalid.sharedProductionState.births[1][Field] = ("ruleId" == Field or "producerKey" == Field) and "Missing" or 99
    if Match3Failure.Try(Match3BoardModel.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\231\175\161\230\148\185\229\135\186\231\148\159\232\180\166\230\156\172\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local Invalid = Session:Snapshot()
  Invalid.sharedProductionState.elapsedSwaps = 99
  if Match3Failure.Try(Match3BoardModel.Check, Invalid, Catalog) then
    return Match3Failure.Reject("Tests/Match3SharedProductionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Invalid = Session:Snapshot()
  Invalid.sharedProductionState.births.hidden = Match3Util.Copy(State.births[1])
  if Match3Failure.Try(Match3BoardModel.Check, Invalid, Catalog) then
    return Match3Failure.Reject("\232\180\166\230\156\172\228\184\141\232\131\189\232\151\143\233\157\158\230\149\176\231\187\132\232\174\176\229\189\149")
  end
end

return Match3Failure.Expose(Match3SharedProductionLifecycleTests)
