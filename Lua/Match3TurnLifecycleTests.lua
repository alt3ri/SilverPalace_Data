local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3TurnLifecycleTests = {}

local function FindEffects(Plan, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3TurnLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3LevelRepository.Load("TurnLifecycleDemo"), Catalog)
  local Before = Session:Snapshot()
  local ExpiringId = Before.cells[21].content.id
  local Rejected = Session:Command({
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  })
  if Rejected.ok or not not Rejected.trace then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session:Snapshot(), Before, "\230\151\160\230\149\136\228\186\164\230\141\162\228\184\141\232\131\189\230\142\168\232\191\155\228\187\187\230\132\143\230\156\159\233\153\144")
  local Result = Session:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  for _, Cell in ipairs(Session.board.cells) do
    if Cell.content and Cell.content.id == ExpiringId then
      return Match3Failure.Reject("\232\191\135\230\156\159\229\174\158\228\189\147\233\128\128\229\135\186\229\144\142\228\184\138\230\150\185\229\134\133\229\174\185\229\143\175\228\187\165\230\173\163\229\184\184\228\184\139\232\144\189\232\161\165\228\189\141")
    end
  end
  if 2 ~= Session.board.cells[22].content.countDownVal then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Session.board.cells[19].cover.state or 3 ~= Session.board.cells[19].cover.countDownVal then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Session.board.cells[20].cover.state or 3 ~= Session.board.cells[20].cover.countDownVal then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session.board.moves, 29, "\232\191\135\230\156\159\228\184\141\230\152\175\230\184\133\233\153\164\239\188\140\228\184\141\232\131\189\229\165\150\229\138\1775\230\173\165")
  local ExpiredCount, NonAttackFeedbackCount = 0, 0
  for _, Event in ipairs(Result.events) do
    if Event.id == ExpiringId then
      if Event.kind == "removed" or Event.kind == "collected" or Event.kind == "movesGranted" then
        return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Event.kind == "expired" then
        ExpiredCount = ExpiredCount + 1
      end
    end
  end
  Match3Harness.Eq(ExpiredCount, 1)
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and Record.Details.FeedbackKind == "StateChange" then
      if Record.Details.AttackId ~= nil then
        return Match3Failure.Reject("\231\191\187\233\157\162\228\184\141\229\190\151\228\188\170\233\128\160\230\148\187\229\135\187")
      end
      NonAttackFeedbackCount = NonAttackFeedbackCount + 1
    end
  end
  Match3Harness.Eq(NonAttackFeedbackCount, 2)
  local AuthoritativeAfter = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "turn-lifecycle", 1)
  Match3Harness.Eq(#FindEffects(Plan, "SingleTurnTileFlip"), 2)
  Match3Harness.Eq(#FindEffects(Plan, "BalloonExpire"), 1)
  if 0 ~= #FindEffects(Plan, "BalloonBurst") then
    return Match3Failure.Reject("\232\191\135\230\156\159\228\184\141\230\146\173\230\148\190\230\184\133\233\153\164\231\160\180\232\163\130")
  end
  local ExpireFlightCount = 0
  for _, Node in ipairs(Plan.nodes) do
    if Node.entityId == ExpiringId then
      for _, Track in ipairs(Plan.tracks) do
        if Track.id == Node.id and Track.channel == "position" then
          if not (Track.path[2].point[2] < Track.path[1].point[2]) then
            return Match3Failure.Reject("\232\191\135\230\156\159\229\159\186\231\161\128\232\189\168\233\129\147\228\184\138\230\181\174\239\188\140\228\184\141\233\163\158\229\133\165\231\155\174\230\160\135\230\160\143")
          end
          Match3Harness.Eq(Track.duration, Config.Actions.ExpireDurationSeconds)
          ExpireFlightCount = ExpireFlightCount + 1
        end
      end
    end
  end
  Match3Harness.Eq(ExpireFlightCount, 1)
  local FinalLabels = {}
  for _, Node in ipairs(Plan.finalNodes) do
    FinalLabels[Node.entityId] = Node.label
  end
  Match3Harness.Eq(FinalLabels[Before.cells[22].content.id], "\230\176\1482", "\229\128\146\232\174\161\230\151\182\229\174\158\233\153\133\230\155\180\230\150\176\230\152\190\231\164\186\229\174\158\228\190\139")
  Match3Harness.Eq(FinalLabels[Before.cells[19].cover.id], "\229\188\1283")
  for _, Flip in ipairs(FindEffects(Plan, "SingleTurnTileFlip")) do
    local bJoined = false
    for _, Track in ipairs(Plan.tracks) do
      bJoined = bJoined or Track.channel == "scale" and math.abs(Track.delay - Flip.delay - Flip.duration * Flip.impact) < 1.0E-6
    end
    if not bJoined then
      return Match3Failure.Reject("\230\151\160\230\148\187\229\135\187\229\143\141\233\166\136\233\161\187\228\187\165Sequence\229\133\179\232\129\148\231\156\159\229\174\158\229\164\150\232\167\130\229\143\152\229\140\150\230\151\182\229\136\187")
    end
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local BasicPlan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "no-decoration", 1)
  if 0 ~= #BasicPlan.effects or not (#BasicPlan.tracks > 0) then
    return Match3Failure.Reject("\232\163\133\233\165\176\231\166\129\231\148\168\228\184\141\232\131\189\228\184\162\229\164\177\230\156\159\233\153\144/\231\191\187\233\157\162/\228\184\138\230\181\174\229\159\186\231\161\128\232\161\168\231\142\176")
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), AuthoritativeAfter, "\232\161\168\231\142\176\228\184\141\232\131\189\228\191\174\230\148\185\230\156\159\233\153\144\227\128\129\233\154\143\230\156\186\230\136\150\233\128\187\232\190\145\231\137\136\230\156\172")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot(), "\230\156\159\233\153\144\228\186\139\228\187\182\229\191\133\233\161\187\229\143\175\231\161\174\229\174\154\230\128\167\229\155\158\230\148\190")
  local BeforeItem = Session:Snapshot()
  local ItemResult = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 5
  })
  if not ItemResult.ok then
    return Match3Failure.Reject(ItemResult.reason)
  end
  Match3Harness.Eq(Session.board.cells[22].content.countDownVal, 2)
  Match3Harness.Eq(Session.board.cells[20].cover.countDownVal, 3, "\229\133\141\231\150\171\233\129\147\229\133\183\228\184\141\230\142\168\232\191\155\231\191\187\230\157\191")
  local ItemPlan = Match3PresentationPlan.Build(Session.board, BeforeItem, ItemResult.trace, Config, "immune-tile", 1)
  Match3Harness.Eq(#FindEffects(ItemPlan, "ObstacleImmune"), 1)
  local BirthBoard = Match3Harness.Board(2, 3, {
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
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(4)
    }
  })
  BirthBoard.level.refill = true
  BirthBoard.level.producers = {
    ["1,1"] = {
      queue = {
        {
          entity = {
            type = "Balloon",
            color = 6,
            countDownVal = 3
          },
          totalMax = 1
        }
      }
    }
  }
  local BornBoard, BirthResult = Match3CommandExecutor.Execute(BirthBoard, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog)
  if not BirthResult.ok then
    return Match3Failure.Reject(BirthResult.reason)
  end
  if BornBoard.cells[1].content.type ~= "Balloon" or 3 ~= BornBoard.cells[1].content.countDownVal then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  BornBoard.events = {}
  Match3ResolvePipeline.Run(BornBoard, Catalog, Match3Harness.Context(BornBoard, Catalog), nil, nil, true)
  Match3Harness.Eq(BornBoard.cells[1].content.countDownVal, 2, "\228\184\139\228\184\128\230\156\137\230\149\136\229\155\158\229\144\136\230\137\141\229\188\128\229\167\139\233\128\146\229\135\143")
  local IdentityBoard = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "Balloon",
        color = 1,
        countDownVal = 1
      }
    }
  })
  local OldId = IdentityBoard.cells[1].content.id
  IdentityBoard.cells[1].content = Match3BoardModel.Entity(IdentityBoard, Match3Harness.Animal(2))
  local IdentityBefore = Match3Util.Encode(IdentityBoard)
  Match3Harness.Hit(IdentityBoard, Catalog, function()
    local Requests = {
      {
        kind = "patchEntity",
        id = OldId,
        slot = "content",
        r = 1,
        c = 1,
        patch = {countDownVal = 2}
      },
      {
        kind = "retire",
        id = OldId,
        slot = "content",
        r = 1,
        c = 1
      }
    }
    return Requests
  end)
  Match3Harness.Eq(Match3Util.Encode(IdentityBoard), IdentityBefore)
  local OriginalTile = Catalog.Get("Entities", "SingleTurnTile")
  local ObservedTile = Match3Util.Copy(OriginalTile)
  local bCountdownReached = false
  
  function ObservedTile.Turn(RuleContext, Entity, Cell)
    bCountdownReached = true
    return OriginalTile.Turn(RuleContext, Entity, Cell)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "SingleTurnTile" == Id then
      return Match3Failure.Expose(ObservedTile)
    end
    if "Mechanisms" == Category and "Collector" == Id and bCountdownReached then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\156\159\229\174\158\229\155\158\229\144\136\232\161\165\228\184\129\228\185\139\229\144\142\231\168\179\229\174\154\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local RollbackBefore = Match3Util.Encode(Before)
  local RolledBack, Failed = Match3CommandExecutor.Execute(Before, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, FailingCatalog)
  if not bCountdownReached or Failed.ok or RolledBack ~= Before or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), RollbackBefore, "\229\155\158\230\187\154\230\156\159\233\153\144/\231\191\187\233\157\162/\232\191\135\230\156\159/\230\173\165\230\149\176/\233\154\143\230\156\186")
  local NoTrace, Unrecorded = Match3CommandExecutor.Execute(Before, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog, false)
  local Traced, Recorded = Match3CommandExecutor.Execute(Before, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog, true)
  if not Unrecorded.ok or not Recorded.ok then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(NoTrace, Traced, "\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\232\131\189\230\148\185\229\143\152\228\187\187\228\189\149\230\157\131\229\168\129\229\173\151\230\174\181")
  for ColorIndex = 1, 6 do
    local Style = Match3StyleResolver.Build({
      Entity = {
        id = 1,
        type = "Balloon",
        color = ColorIndex,
        countDownVal = 20
      },
      Row = 1,
      Column = 1,
      Slot = "content"
    }, Config, 1)
    if Style.label ~= "\230\176\14820" or not Style.styleSource:find("Obstacle.Balloon.", 1, true) then
      return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Balloon = {ExpireEffectId = "Missing"}
        }
      }
    }
  }) then
    return Match3Failure.Reject("Tests/Match3TurnLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          SingleTurnTile = {
            StateChangeEffectId = "BombExplosion"
          }
        }
      }
    }
  }) then
    return Match3Failure.Reject("\231\191\187\233\157\162\229\143\170\232\131\189\231\148\168\231\156\159\229\174\158\229\141\149\230\160\188\230\149\136\230\158\156\239\188\140\228\184\141\229\133\129\232\174\184\232\175\175\231\174\151\232\140\131\229\155\180")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      ObstacleStyles = {
        ["Obstacle.SingleTurnTile.Closed"] = {EntityType = "Balloon"}
      }
    }
  }) then
    return Match3Failure.Reject("\228\184\128\229\174\158\228\189\147\229\164\154\229\167\191\230\128\129\230\160\183\229\188\143\228\190\157\232\181\150\229\156\168\229\135\134\229\164\135\229\137\141\230\163\128\230\159\165\239\188\140\228\184\141\232\131\189\231\173\137\231\191\187\233\157\162\230\137\141\229\143\145\231\142\176\232\175\175\231\187\145\229\174\154")
  end
end

return Match3Failure.Expose(Match3TurnLifecycleTests)
