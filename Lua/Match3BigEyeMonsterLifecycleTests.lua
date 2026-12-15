local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3StableAbilityResolver = require(Match3ModulePath .. "Core/Match3StableAbilityResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3BigEyeMonsterLifecycleTests = {}

local function EventCount(Board, Kind)
  local Count = 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == Kind then
      Count = Count + 1
    end
  end
  return Count
end

local function ReplacedCatalog(Catalog, Category, Id, Replacement)
  local Proxy = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function Proxy.Get(RequestCategory, RequestId)
    if RequestCategory == Category and RequestId == Id then
      return Replacement
    end
    return Catalog.Get(RequestCategory, RequestId)
  end
  
  return Match3Failure.Expose(Proxy)
end

local function CheckInsufficientTargets(Catalog)
  for _, Policy in ipairs({
    "KeepAndRechargeV1",
    "RemoveOnReleaseV1"
  }) do
    for TargetCount = 0, 2 do
      local Level = Match3Fixtures.Level(1, 1, Policy)
      for TargetIndex, CellIndex in ipairs({
        1,
        10,
        19,
        29
      }) do
        if TargetCount < TargetIndex then
          Level.cells[CellIndex].content = {type = "Snow", hp = 5}
        end
      end
      local Session = Match3Session.New(Level, Catalog)
      local SourceId = Session.board.cells[25].content.id
      local Result = Session:Command({
        kind = "item",
        item = "Hammer",
        r = 4,
        c = 4
      })
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
      if EventCount(Session.board, "transformed") ~= TargetCount then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if EventCount(Session.board, "activated") ~= TargetCount then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= EventCount(Session.board, "reacted") then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local SourceDamageCount = 0
      for _, Event in ipairs(Session.board.events) do
        if Event.kind == "damaged" and Event.id == SourceId then
          SourceDamageCount = SourceDamageCount + 1
        end
      end
      if 1 ~= SourceDamageCount then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if "KeepAndRechargeV1" == Policy then
        if 4 ~= Session.board.cells[25].content.hp or not not Session.board.cells[25].content.ready then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      elseif Session.board.cells[25].content ~= nil then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 20 ~= Session.board.moves or 98 ~= Session.board.items.Hammer then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
    end
  end
end

local function CheckCommandReleaseBudget(Catalog)
  local Level = Match3Fixtures.Level(1)
  for _, CellIndex in ipairs({
    1,
    10,
    19,
    29
  }) do
    Level.cells[CellIndex].content = {type = "Snow", hp = 5}
  end
  for _, CellIndex in ipairs({
    4,
    18,
    39
  }) do
    Level.cells[CellIndex].content = {type = "Animal", color = 1}
  end
  Level.cells[46].content = {
    type = "Animal",
    color = 2,
    special = "LineV"
  }
  Level.cells[25].content.lineSpecials = {"LineV"}
  local Session = Match3Session.New(Level, Catalog)
  local SourceId = Session.board.cells[25].content.id
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 1 ~= EventCount(Session.board, "reacted") or 4 ~= EventCount(Session.board, "activated") then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[25].content.id ~= SourceId or not Session.board.cells[25].content.ready then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      ObstacleStyles = {
        ["Obstacle.BigEyeMonster.Blue"] = {
          ReadyLabel = "\232\147\157\229\183\178\229\176\177\231\187\170"
        }
      }
    }
  })
  local ReadyNode = Match3StyleResolver.Build({
    Entity = Session.board.cells[25].content,
    Row = 4,
    Column = 4,
    Slot = "content"
  }, Config, 1)
  if "\232\147\157\229\183\178\229\176\177\231\187\170" ~= ReadyNode.label then
    return Match3Failure.Reject("\229\176\177\231\187\170\230\160\135\231\173\190\229\191\133\233\161\187\230\182\136\232\180\185\230\160\183\229\188\143\233\133\141\231\189\174\232\128\140\228\184\141\230\152\175\232\161\168\231\142\176\231\161\172\231\188\150\231\160\129")
  end
  local QuietBoard, QuietResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not QuietResult.ok or not not QuietResult.trace then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(QuietBoard, Session.board, "\232\135\170\229\133\133\232\131\189\233\162\132\231\174\151\228\184\141\232\131\189\228\190\157\232\181\150Trace")
  local NextResult = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  })
  if not NextResult.ok then
    return Match3Failure.Reject(NextResult.reason)
  end
  if 1 ~= EventCount(Session.board, "reacted") or 0 ~= EventCount(Session.board, "transformed") then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 4 ~= Session.board.cells[25].content.hp or not not Session.board.cells[25].content.ready then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
end

function Match3BigEyeMonsterLifecycleTests.Run(Catalog)
  CheckInsufficientTargets(Catalog)
  CheckCommandReleaseBudget(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  for _, Policy in ipairs({
    "KeepAndRechargeV1",
    "RemoveOnReleaseV1"
  }) do
    local Session = Match3Session.New(Match3Fixtures.Level(4, 1, Policy), Catalog)
    local SourceId = Session.board.cells[25].content.id
    for Step = 1, 4 do
      local Before = Session:Snapshot()
      local Result = Session:Command(Command)
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "big-eye", Step)
      local ChargeCount, ReleaseCount, ReleaseEnd = 0, 0, 0
      for _, Effect in ipairs(Packet.effects) do
        if Effect.effectId == "BigEyeMonsterCharge" then
          ChargeCount = ChargeCount + 1
        end
        if Effect.effectId == "BigEyeMonsterRelease" then
          ReleaseCount = ReleaseCount + 1
          ReleaseEnd = Effect.delay + Effect.duration
        end
      end
      if 1 ~= ChargeCount then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Step < 4 then
        if Session.board.cells[25].content.hp ~= 4 - Step or 0 ~= ReleaseCount then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 0 ~= EventCount(Session.board, "transformed") or 0 ~= EventCount(Session.board, "reacted") then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      else
        if 1 ~= ReleaseCount or 3 ~= EventCount(Session.board, "transformed") then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 3 ~= EventCount(Session.board, "activated") or 1 ~= EventCount(Session.board, "reacted") then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        local TransformCount = 0
        for _, Record in ipairs(Result.trace.Records) do
          if Record.Kind == "transform" and Record.Details.SourceEntityId == SourceId then
            TransformCount = TransformCount + 1
          elseif Record.Kind == "activate" and Record.Details.SourceEntityId and 3 ~= TransformCount then
            return Match3Failure.Reject("\228\184\137\228\184\170\231\155\174\230\160\135\229\133\168\233\131\168\229\143\152\232\186\171\229\144\142\230\137\141\232\131\189\230\191\128\230\180\187\239\188\140\228\184\141\232\131\189\229\133\136\231\130\184\230\142\137\230\156\170\232\189\172\230\141\162\232\128\133")
          end
        end
        if 3 ~= TransformCount then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        for _, Node in ipairs(Packet.nodes) do
          if Node.special and not (Node.birth >= ReleaseEnd - 1.0E-6) then
            return Match3Failure.Reject("\229\143\152\232\186\171\228\184\141\229\190\151\230\138\162\229\156\168\230\157\165\230\186\144\230\148\190\230\139\155\233\151\170\229\133\137\229\174\140\230\136\144\228\185\139\229\137\141")
          end
        end
        for _, Effect in ipairs(Packet.effects) do
          if Effect.effectId == "ColumnClear" and not (Effect.delay >= ReleaseEnd + Config.Actions.TransformDurationSeconds - 1.0E-6) then
            return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        end
        if "KeepAndRechargeV1" == Policy then
          if Session.board.cells[25].content.id ~= SourceId or 4 ~= Session.board.cells[25].content.hp then
            return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        elseif Session.board.cells[25].content ~= nil then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        local QuietBoard, QuietResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
        if not QuietResult.ok or not not QuietResult.trace then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Match3Harness.Eq(QuietBoard, Session.board, "Trace\229\188\128\229\133\179\228\184\141\230\148\185\229\143\152\231\168\179\229\174\154\233\162\132\231\174\151/\230\157\165\230\186\144/\233\154\143\230\156\186")
        local SilentConfig = Match3Util.Copy(Config)
        SilentConfig.DecorationDensity = 0
        local Silent = Match3PresentationPlan.Build(Session.board, Before, Result.trace, SilentConfig, "big-eye", Step)
        if 0 ~= #Silent.effects or not (#Silent.tracks > 0) then
          return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
      if 20 ~= Session.board.moves or Session.board.items.Hammer ~= 99 - Step then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  end
  local MatchLevel = Match3Fixtures.Level(4)
  MatchLevel.cells[24].content = {type = "Animal", color = 1}
  MatchLevel.cells[26].content = {type = "Animal", color = 2}
  MatchLevel.cells[19].content = {type = "Animal", color = 1}
  local Matched = Match3Session.New(MatchLevel, Catalog)
  local MatchResult = Matched:Command({
    kind = "swap",
    r = 3,
    c = 5,
    tr = 4,
    tc = 5
  })
  if not MatchResult.ok then
    return Match3Failure.Reject(MatchResult.reason)
  end
  if 3 ~= Matched.board.cells[25].content.hp or 19 ~= Matched.board.moves then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local CagedLevel = Match3Util.Copy(MatchLevel)
  CagedLevel.cells[25].cover = {type = "Cage", hp = 1}
  local CagedMatch = Match3Session.New(CagedLevel, Catalog)
  if not CagedMatch:Command({
    kind = "swap",
    r = 3,
    c = 5,
    tr = 4,
    tc = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if nil ~= CagedMatch.board.cells[25].cover or 3 ~= CagedMatch.board.cells[25].content.hp then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local CagedHit = Match3Session.New(CagedLevel, Catalog)
  if not CagedHit:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if nil ~= CagedHit.board.cells[25].cover or 4 ~= CagedHit.board.cells[25].content.hp then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FallingLevel = Match3Fixtures.Level(1)
  FallingLevel.cells[32].content = nil
  local Falling = Match3Session.New(FallingLevel, Catalog)
  local FallingSourceId = Falling.board.cells[25].content.id
  local FallingResult = Falling:Command(Command)
  if not FallingResult.ok then
    return Match3Failure.Reject(FallingResult.reason)
  end
  if Falling.board.cells[32].content.id ~= FallingSourceId or 4 ~= Falling.board.cells[32].content.hp then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bReleasedAfterFall = false
  for _, Event in ipairs(Falling.board.events) do
    if Event.kind == "reacted" and Event.id == FallingSourceId then
      if 5 ~= Event.r or 4 ~= Event.c then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bReleasedAfterFall = true
    end
  end
  if not bReleasedAfterFall then
    return Match3Failure.Reject("\229\191\133\233\161\187\229\156\168\230\150\176\230\160\188\231\168\179\229\174\154\233\135\138\230\148\190\239\188\140\228\184\141\232\131\189\228\184\162\229\164\177\229\183\178\231\167\187\229\138\168\230\157\165\230\186\144")
  end
  local SwapLevel = Match3Fixtures.Level(4)
  SwapLevel.cells[26].content = {type = "Animal", color = 2}
  local Swapped = Match3Session.New(SwapLevel, Catalog)
  local OriginalId = Swapped.board.cells[25].content.id
  if not Swapped:Command({
    kind = "item",
    item = "ForceSwap",
    r = 4,
    c = 4,
    tr = 4,
    tc = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Swapped.board.cells[26].content.id ~= OriginalId or 4 ~= Swapped.board.cells[26].content.hp then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local PairLevel = Match3Fixtures.Level(1)
  PairLevel.cells[33].content = Match3Fixtures.Entity(1)
  for _, Index in ipairs({
    1,
    3,
    5,
    15,
    17,
    19
  }) do
    PairLevel.cells[Index].content = {type = "Animal", color = 1}
  end
  local Pair = Match3BoardModel.New(PairLevel)
  local PairContext = Match3Harness.Context(Pair, Catalog)
  Pair.cells[25].content.ready, Pair.cells[33].content.ready = true, true
  local Pending = Catalog.Get("Entities", "BigEyeMonster").Stable(PairContext, Pair.cells[25].content, Pair.cells[25])
  local Other = Catalog.Get("Entities", "BigEyeMonster").Stable(PairContext, Pair.cells[33].content, Pair.cells[33])
  Pending[#Pending + 1] = Other[1]
  Match3DamageResolver.Apply(Pair, Catalog, PairContext, Pending, Match3DamageResolver.NewRuntime())
  if 6 ~= EventCount(Pair, "transformed") or 6 ~= EventCount(Pair, "activated") then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SeenTargets = {}
  for _, Event in ipairs(Pair.events) do
    if Event.kind == "transformed" then
      if SeenTargets[Event.id] then
        return Match3Failure.Reject("\228\184\141\232\131\189\233\135\141\229\164\141\232\166\134\231\155\150\229\144\140\228\184\128\230\153\174\233\128\154\229\138\168\231\137\169")
      end
      SeenTargets[Event.id] = true
    end
  end
  local FormalPairLevel = Match3Util.Copy(PairLevel)
  FormalPairLevel.cells[33].content = {type = "Snow", hp = 5}
  FormalPairLevel.cells[32].content = Match3Fixtures.Entity(1)
  FormalPairLevel.cells[17].content = {type = "Snow", hp = 5}
  FormalPairLevel.cells[35].content = {type = "Animal", color = 1}
  local FormalPair = Match3Session.New(FormalPairLevel, Catalog)
  local FormalPairResult = FormalPair:Command({
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 4
  })
  if not FormalPairResult.ok then
    return Match3Failure.Reject(FormalPairResult.reason)
  end
  if 6 ~= EventCount(FormalPair.board, "transformed") or 6 ~= EventCount(FormalPair.board, "activated") then
    return Match3Failure.Reject(string.format("\230\173\163\229\188\143\229\143\140\230\157\165\230\186\144\232\189\172\230\141\162=%d \230\191\128\230\180\187=%d \233\135\138\230\148\190=%d", EventCount(FormalPair.board, "transformed"), EventCount(FormalPair.board, "activated"), EventCount(FormalPair.board, "reacted")))
  end
  if 2 ~= EventCount(FormalPair.board, "reacted") then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FormalTargets = {}
  for _, Event in ipairs(FormalPair.board.events) do
    if Event.kind == "transformed" then
      if FormalTargets[Event.id] then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      FormalTargets[Event.id] = true
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(FormalPair.board), Catalog):Snapshot(), FormalPair:Snapshot())
  local StableRule = Catalog.Get("Entities", "BigEyeMonster")
  if 0 ~= #StableRule.Stable(PairContext, Pair.cells[25].content, Pair.cells[25]) then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local StaleBoard = Match3BoardModel.New(Match3Fixtures.Level(1))
  local StaleContext = Match3Harness.Context(StaleBoard, Catalog)
  StaleBoard.cells[25].content.ready = true
  local StaleRequest = StableRule.Stable(StaleContext, StaleBoard.cells[25].content, StaleBoard.cells[25])[1]
  StaleBoard.cells[25].content = Match3BoardModel.Entity(StaleBoard, {type = "Animal", color = 1})
  local StaleBefore = Match3Util.Copy(StaleBoard)
  if 0 ~= #Match3StableAbilityResolver.Apply(StaleBoard, Catalog, StaleContext, StaleRequest) then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(StaleBoard, StaleBefore, "\230\151\167\230\157\165\230\186\144\228\184\141\232\131\189\230\147\141\228\189\156\229\144\140\230\160\188\230\155\191\228\187\163\232\128\133")
  Match3DamageResolver.Apply(StaleBoard, Catalog, StaleContext, {
    {
      kind = "transform",
      id = 999999,
      r = 4,
      c = 4,
      special = "LineV",
      activate = true
    }
  }, Match3DamageResolver.NewRuntime())
  Match3Harness.Eq(StaleBoard, StaleBefore, "\230\151\167\232\189\172\230\141\162\231\155\174\230\160\135\228\184\141\232\131\189\228\191\174\230\148\185\230\155\191\228\187\163\232\128\133\230\136\150\228\188\170\233\128\160\228\186\139\228\187\182")
  local FailingLine = Match3Util.Copy(Catalog.Get("Specials", "LineH"))
  local bObservedRelease = false
  
  function FailingLine.Activate(RuleContext, Entity, Cell)
    bObservedRelease = RuleContext:HasEntityEvent("reacted", 25)
    return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\174\140\230\136\144\230\157\165\230\186\144\229\164\141\228\189\141/\231\155\174\230\160\135\232\189\172\230\141\162\229\144\142\231\155\180\231\186\191\230\191\128\230\180\187\230\149\133\233\154\156")
  end
  
  local Before = Match3Session.New(Match3Fixtures.Level(1), Catalog):Snapshot()
  if 25 ~= Before.cells[25].content.id then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeBytes = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, ReplacedCatalog(Catalog, "Specials", "LineH", FailingLine))
  if not bObservedRelease or Failed.ok or FailedBoard ~= Before or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), BeforeBytes)
  for _, BadPatch in ipairs({
    {id = 777},
    {hp = 0, ready = false},
    {hp = 4, ready = true}
  }) do
    local InvalidRule = Match3Util.Copy(StableRule)
    
    function InvalidRule.Stable(RuleContext, Entity, Cell)
      local Requests = StableRule.Stable(RuleContext, Entity, Cell)
      if Requests[1] then
        Requests[1].resetPatch = BadPatch
      end
      return Requests
    end
    
    local InvalidBoard, Invalid = Match3CommandExecutor.Execute(Before, Command, ReplacedCatalog(Catalog, "Entities", "BigEyeMonster", InvalidRule))
    if Invalid.ok or InvalidBoard ~= Before or not not Invalid.trace then
      return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Before), BeforeBytes)
  end
  local Prepared = Match3StyleResolver.BuildPreparationStyles(Config)
  for _, ColorName in ipairs({
    "Blue",
    "Green",
    "Brown",
    "Purple",
    "Red",
    "Yellow"
  }) do
    for LayerIndex = 1, 4 do
      if not Prepared["Obstacle.BigEyeMonster." .. ColorName .. ".Layer" .. LayerIndex] then
        return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local Demo = Match3Session.New(Match3LevelRepository.Load("BigEyeMonsterDemo"), Catalog)
  if not Demo:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3BigEyeMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3BigEyeMonsterLifecycleTests)
