local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3RewardProductionTests = {}

function Match3RewardProductionTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("RewardProductionDemo")
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "RocketH",
    r = 3,
    c = 1
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  Match3Harness.Eq(Session.board.moves, 30)
  Match3Harness.Eq(Session.board.items.Hammer, 22)
  Match3Harness.Eq(Session.board.items.RocketH, 20, "\230\136\144\230\156\172-1\229\146\140\231\164\188\231\155\146+1\229\177\158\228\186\142\228\184\128\230\172\161\228\186\139\229\138\161")
  local Produced, bReward = {}, false
  for _, Event in ipairs(Result.events) do
    if Event.kind == "spawned" then
      Produced[Event.id] = Event
    end
    bReward = bReward or Event.kind == "itemGranted"
  end
  if not bReward then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SpawnCount = 0
  for _ in pairs(Produced) do
    SpawnCount = SpawnCount + 1
  end
  Match3Harness.Eq(SpawnCount, 4, "\229\138\168\231\137\169\231\155\1461\228\184\170\229\134\133\229\174\185\231\137\169\229\143\138\232\156\130\232\156\1563\228\184\170\232\166\134\231\155\150\231\137\169")
  local Config = Match3ConfigLoader.Load()
  local Authoritative = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "reward-production", 1)
  local EffectCounts, SourceDeaths, Births = {}, {}, {}
  for _, Effect in ipairs(Plan.effects) do
    EffectCounts[Effect.effectId] = (EffectCounts[Effect.effectId] or 0) + 1
  end
  Match3Harness.Eq(EffectCounts.GiftOpen, 1)
  Match3Harness.Eq(EffectCounts.SpecialBoxOpen, 1)
  Match3Harness.Eq(EffectCounts.HoneyBottleBreak, 1)
  Match3Harness.Eq(EffectCounts.HoneySpawn, 3)
  for _, Node in ipairs(Plan.nodes) do
    if Node.death and not Produced[Node.entityId] then
      SourceDeaths[Node.entityId] = Node.death
    end
    if Produced[Node.entityId] and not Births[Node.entityId] then
      local Event = Produced[Node.entityId]
      if math.floor(Node.position[1]) ~= Event.c - 1 then
        return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if math.floor(Node.position[2]) ~= Event.r - 1 then
        return Match3Failure.Reject("\231\148\159\228\186\167\228\184\141\232\131\189\229\129\135\232\163\133\228\187\142\228\184\138\230\150\185\230\142\137\229\133\165")
      end
      Births[Node.entityId] = Node.birth
    end
  end
  for Id, Event in pairs(Produced) do
    if not Births[Id] or not (Births[Id] >= SourceDeaths[Event.sourceEntityId]) then
      return Match3Failure.Reject("\230\157\165\230\186\144\233\128\128\229\135\186\229\144\142\230\137\141\229\135\186\231\142\176\228\186\167\231\137\169")
    end
  end
  local bRewardMarker = false
  for _, Marker in ipairs(Plan.markers) do
    if Marker.hud and 22 == Marker.hud.Items.Hammer then
      if not (Marker.time >= SourceDeaths[Before.cells[12].content.id]) then
        return Match3Failure.Reject("\229\143\145\229\165\150\230\152\190\231\164\186\228\184\141\232\131\189\230\151\169\228\186\142\231\164\188\231\155\146\229\188\128\231\155\146")
      end
      bRewardMarker = true
    end
  end
  if not bRewardMarker then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "basic-only", 1)
  if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authoritative, "Plan/\230\141\162\232\130\164\228\184\141\232\131\189\233\135\141\230\150\176\230\138\189\229\143\150\230\136\150\229\143\145\229\165\150")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board, "\231\148\159\228\186\167\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\229\189\177\229\147\141\232\167\132\229\136\153/\233\154\143\230\156\186/\229\186\147\229\173\152")
  local bScattered = false
  local OriginalScatter = Catalog.Get("Abilities", "CoverScatter")
  local ObservedScatter = Match3Util.Copy(OriginalScatter)
  
  function ObservedScatter.Build(RuleContext, Entity, Cell, Parameters)
    bScattered = true
    return OriginalScatter.Build(RuleContext, Entity, Cell, Parameters)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Abilities" == Category and "CoverScatter" == Id then
      return Match3Failure.Expose(ObservedScatter)
    end
    if "Mechanisms" == Category and "Collector" == Id and bScattered then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\148\159\228\186\167\229\144\142\233\135\141\229\138\155\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local PreviousState = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bScattered or Failed.ok or Failed.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), PreviousState)
  for Color = 1, 6 do
    local Style = Match3StyleResolver.Build({
      Entity = {
        id = 1,
        type = "Gift",
        color = Color
      },
      Row = 1,
      Column = 1,
      Slot = "content"
    }, Config, 1)
    if Style.label ~= "\231\164\188" or not Style.styleSource:find("Obstacle.Gift.", 1, true) then
      return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Honey = {SpawnEffectId = "Missing"}
        }
      }
    }
  }) then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InvalidLevel = Match3Util.Copy(Level)
  InvalidLevel.producers = {
    ["1,1"] = {
      queue = {
        {
          entity = {
            type = "SpecialBox",
            hp = 1,
            itemBuilders = {
              {
                weight = 1,
                entity = {type = "Unknown"}
              }
            }
          }
        }
      }
    }
  }
  if Match3Failure.Try(Match3LevelValidator.Check, InvalidLevel, Catalog) then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Chain = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {
        type = "SpecialBox",
        hp = 1,
        itemBuilders = {
          {
            weight = 1,
            entity = Match3Harness.Animal(1)
          }
        }
      }
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  local ChainBefore = Match3Util.Copy(Chain)
  Match3ResolveTrace.Begin(Chain, {kind = "test-chain"})
  local RuleContext = Match3Harness.Context(Chain, Catalog)
  Match3ResolvePipeline.Run(Chain, Catalog, RuleContext, RuleContext:Attack({
    RuleContext:Get(1, 2)
  }, "item"), nil, false)
  local ChainTrace = Match3ResolveTrace.Finish(Chain, true)
  local ChainPlan = Match3PresentationPlan.Build(Chain, ChainBefore, ChainTrace, Config, "birth-clear", 1)
  local BornId
  for _, Event in ipairs(Chain.events) do
    if Event.kind == "spawned" then
      BornId = Event.id
    end
  end
  local bLifetime = false
  for _, Node in ipairs(ChainPlan.nodes) do
    if Node.entityId == BornId then
      if not (Node.birth > 0 and Node.death > Node.birth) or not (Node.death < ChainPlan.duration + 0.001) then
        return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bLifetime = true
    end
  end
  if not (BornId and bLifetime) or not not Chain.cells[2].content then
    return Match3Failure.Reject("Tests/Match3RewardProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3RewardProductionTests)
