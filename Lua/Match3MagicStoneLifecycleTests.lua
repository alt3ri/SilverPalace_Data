local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MagicStoneFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3MagicStoneLifecycleTests = {}

local function EffectCount(Packet, EffectId)
  local Count = 0
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Count = Count + 1
    end
  end
  return Count
end

function Match3MagicStoneLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  for _, Direction in ipairs({
    0,
    10,
    20,
    30
  }) do
    local Session = Match3Session.New(Match3Fixtures.Level(3, Direction), Catalog)
    local HeadId = Session.board.cells[25].content.id
    for Step = 1, 3 do
      local Before = Session:Snapshot()
      local Result = Session:Command(Command)
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "magic-stone", Step)
      if Session.board.cells[25].content.hp ~= math.max(1, 3 - Step) then
        return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 10 ~= Session.board.moves or Session.board.items.Hammer ~= 99 - Step then
        return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Step <= 2 then
        if 1 ~= EffectCount(Packet, "MagicStoneCharge") or 0 ~= EffectCount(Packet, "MagicStoneRelease") then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if Session.board.score ~= Step * 10 then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      else
        if 9 ~= EffectCount(Packet, "MagicStoneRelease") or 0 ~= EffectCount(Packet, "MagicStoneCharge") then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        local FarIndex = ({
          [0] = 11,
          [10] = 27,
          [20] = 39,
          [30] = 23
        })[Direction]
        if 4 ~= Session.board.cells[FarIndex].content.hp or 100 ~= Session.board.score then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        local ParentImpact = 0
        for _, Effect in ipairs(Packet.effects) do
          if Effect.effectId == "BombExplosion" then
            ParentImpact = Effect.delay + Effect.duration * 0.3
          end
        end
        for _, Effect in ipairs(Packet.effects) do
          if "MagicStoneRelease" == Effect.effectId and not (Effect.delay >= ParentImpact - 1.0E-6) then
            return Match3Failure.Reject("\229\173\144\230\148\187\229\135\187\228\184\141\232\131\189\230\138\162\229\156\168\230\157\165\230\186\144\233\148\164\229\173\144\229\145\189\228\184\173\228\185\139\229\137\141")
          end
        end
        local QuietBoard, QuietResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
        if not QuietResult.ok or not not QuietResult.trace then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Match3Harness.Eq(QuietBoard, Session.board, "Trace\229\188\128\229\133\179\228\184\141\232\131\189\230\148\185\229\143\152\229\143\141\229\186\148\228\184\138\233\153\144/\228\188\164\229\174\179/\233\154\143\230\156\186")
        local Disabled = Match3Util.Copy(Config)
        Disabled.DecorationDensity = 0
        local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "magic-stone", Step)
        if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
    local Next = Session:Command(Command)
    if not Next.ok then
      return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Reactions = 0
    for _, Event in ipairs(Session.board.events) do
      if Event.kind == "reacted" and Event.id == HeadId then
        Reactions = Reactions + 1
      end
    end
    if 1 ~= Reactions or 1 ~= Session.board.cells[25].content.hp then
      return Match3Failure.Reject("\228\184\139\228\184\128\229\145\189\228\187\164\233\135\141\230\150\176\232\142\183\229\190\151\233\162\132\231\174\151\239\188\140\230\191\128\230\180\187\231\138\182\230\128\129\228\184\141\229\164\141\228\189\141")
    end
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
    local Snapshot = Match3PresentationPlan.Build(Session.board, nil, nil, Config, "magic-stone", 0)
    local bFound = false
    for _, Node in ipairs(Snapshot.nodes) do
      if Node.entityId == HeadId then
        bFound = true
        if not Node.bPointerTarget or Node.bDraggable or not not Node.bVisualLocked then
          return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
    if not bFound then
      return Match3Failure.Reject("\230\191\128\230\180\187\229\144\142\233\173\148\230\179\149\231\159\179\229\191\133\233\161\187\228\191\157\231\149\153\231\156\159\229\174\158\230\152\190\231\164\186\232\138\130\231\130\185")
    end
  end
  local Prepared = Match3StyleResolver.BuildPreparationStyles(Config)
  for _, DirectionName in ipairs({
    "Up",
    "Right",
    "Down",
    "Left"
  }) do
    local StyleId = "Obstacle.MagicStone" .. DirectionName
    if not Prepared[StyleId] then
      return Match3Failure.Reject("\230\137\128\230\156\137\230\150\185\229\144\145\231\154\174\232\130\164\229\191\133\233\161\187\229\143\130\228\184\142\231\156\159\229\174\158\232\181\132\230\186\144\229\135\134\229\164\135\239\188\154" .. StyleId)
    end
    for LayerIndex = 1, 3 do
      if not Prepared[StyleId .. ".Layer" .. LayerIndex] then
        return Match3Failure.Reject("\228\184\141\232\131\189\229\143\170\229\135\134\229\164\135\229\189\147\229\137\141\229\143\175\232\167\129\229\177\130\239\188\154" .. StyleId)
      end
    end
  end
  local PairLevel = Match3Fixtures.Level(1, 10)
  PairLevel.cells[27].content = Match3Fixtures.Entity(1, 30)
  local PairSession = Match3Session.New(PairLevel, Catalog)
  for _ = 1, 2 do
    if not PairSession:Command(Command).ok then
      return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, CellIndex in ipairs({25, 27}) do
      local ReactionCount = 0
      local EntityId = PairSession.board.cells[CellIndex].content.id
      for _, Event in ipairs(PairSession.board.events) do
        if Event.kind == "reacted" and Event.id == EntityId then
          ReactionCount = ReactionCount + 1
        end
      end
      if 3 ~= ReactionCount then
        return Match3Failure.Reject("\230\173\163\229\188\143\229\145\189\228\187\164\229\134\133\228\186\146\231\155\184\232\167\166\229\143\145\228\187\141\229\144\132\232\135\170\230\156\128\229\164\154\228\184\137\230\172\161\239\188\140\228\184\139\228\184\128\229\145\189\228\187\164\230\137\141\233\135\141\231\189\174")
      end
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(PairSession.board), Catalog):Snapshot(), PairSession:Snapshot())
  local Demo = Match3Session.New(Match3LevelRepository.Load("MagicStoneDemo"), Catalog)
  if not Demo:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Before = Match3Session.New(Match3Fixtures.Level(1, 0), Catalog):Snapshot()
  local OriginalSnow = Catalog.Get("Entities", "Snow")
  local ObservedSnow = Match3Util.Copy(OriginalSnow)
  local bObservedReaction = false
  
  function ObservedSnow.Hit(RuleContext, Entity)
    local Outcome = OriginalSnow.Hit(RuleContext, Entity)
    if RuleContext:CountEntityEvents("reacted", Before.cells[25].content.id) > 0 then
      bObservedReaction = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\230\150\185\229\144\145\229\143\141\229\186\148\230\143\144\228\186\164\229\144\142\231\155\174\230\160\135\229\143\151\229\135\187\230\149\133\233\154\156")
    end
    return Outcome
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "Snow" == Id then
      return Match3Failure.Expose(ObservedSnow)
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalBytes = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObservedReaction or Failed.ok or FailedBoard ~= Before or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), OriginalBytes)
  local InvalidRule = Match3Util.Copy(Catalog.Get("Entities", "MagicStone"))
  
  function InvalidRule.Hit()
    local InvalidOutcome = {reaction = false}
    return InvalidOutcome
  end
  
  local InvalidCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function InvalidCatalog.Get(Category, Id)
    if "Entities" == Category and "MagicStone" == Id then
      return Match3Failure.Expose(InvalidRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local RejectedBoard, Rejected = Match3CommandExecutor.Execute(Before, Command, InvalidCatalog)
  if Rejected.ok or RejectedBoard ~= Before or not not Rejected.trace then
    return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Rejected.reason:find("\229\143\151\229\135\187\229\143\141\229\186\148\229\191\133\233\161\187\230\156\137\231\168\179\229\174\154\232\131\189\229\138\155ID", 1, true) then
    return Match3Failure.Reject("Tests/Match3MagicStoneLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), OriginalBytes)
end

return Match3Failure.Expose(Match3MagicStoneLifecycleTests)
