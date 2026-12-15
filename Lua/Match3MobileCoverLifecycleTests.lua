local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3MobileCoverLifecycleTests = {}

function Match3MobileCoverLifecycleTests.Run(Catalog)
  local Session = Match3Session.New(Match3LevelRepository.Load("MobileCoverDemo"), Catalog)
  local Before = Session:Snapshot()
  local GreyId, HostId = Before.cells[22].cover.id, Before.cells[22].content.id
  local InvalidBoard, Invalid = Match3CommandExecutor.Execute(Before, {
    kind = "swap",
    r = 5,
    c = 2,
    tr = 5,
    tc = 3
  }, Catalog)
  if Invalid.ok or Invalid.trace or InvalidBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 29 ~= Session.board.moves or Session.board.cells[22].content.id ~= HostId then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HopCount = 0
  for _, Event in ipairs(Result.events) do
    HopCount = HopCount + (Event.kind == "coverMoved" and Event.id == GreyId and 1 or 0)
  end
  if 1 ~= HopCount or not not Session.board.cells[22].cover then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local Encoded = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "mobile-cover", 1)
  local NodeById, bPath, bEffect = {}, false, false
  for _, Node in ipairs(Plan.nodes) do
    NodeById[Node.id] = Node
  end
  for _, Track in ipairs(Plan.tracks) do
    if NodeById[Track.id].entityId == GreyId and Track.channel == "position" and 3 == #Track.path then
      if Track.duration ~= Config.Actions.CoverHopDurationSeconds then
        return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local From, Middle, To = Track.path[1].point, Track.path[2].point, Track.path[3].point
      if not (math.abs(Middle[2] - ((From[2] + To[2]) * 0.5 - Config.Actions.CoverHopHeightCells)) < 1.0E-6) then
        return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bPath = true
    end
  end
  for _, Effect in ipairs(Plan.effects) do
    bEffect = bEffect or Effect.effectId == "GreyCuteBallHop"
  end
  if not bPath or not bEffect then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Cell in ipairs(Session.board.cells) do
    if Cell.cover then
      local Cover, Content
      for _, Node in ipairs(Plan.finalNodes) do
        if Node.entityId == Cell.cover.id then
          Cover = Node
        end
        if Node.entityId == Cell.content.id then
          Content = Node
        end
      end
      if not Cover.bPointerTarget or not not Cover.bVisualLocked then
        return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not (not Content.bPointerTarget and Content.bVisualLocked) or not not Content.bDraggable then
        return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Encoded)
  local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board, "\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\229\190\151\230\148\185\229\143\152\231\167\187\229\138\168/\233\154\143\230\156\186")
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "basic", 1)
  if 0 ~= #Basic.effects or #Basic.tracks ~= #Plan.tracks then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          GreyCuteBall = {MoveEffectId = "Unknown"}
        }
      }
    }
  }) then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ItemBefore = Session:Snapshot()
  local ItemResult = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 5,
    c = 4
  })
  if not ItemResult.ok then
    return Match3Failure.Reject(ItemResult.reason)
  end
  local Spawned = {}
  for _, Event in ipairs(ItemResult.events) do
    if Event.kind == "coverMoved" then
      return Match3Failure.Reject("\233\129\147\229\133\183\228\184\141\230\142\168\232\191\155\231\129\176\231\144\131\229\155\158\229\144\136")
    end
    if Event.kind == "spawned" and "GreyCuteBall" == Event.type then
      Spawned[Event.id] = true
    end
  end
  local SplitPlan = Match3PresentationPlan.Build(Session.board, ItemBefore, ItemResult.trace, Config, "split", 1)
  local Counts, SourceDeath = {}
  local BrownId = ItemBefore.cells[24].cover.id
  for _, Node in ipairs(SplitPlan.nodes) do
    if Node.entityId == BrownId and Node.death then
      SourceDeath = Node.death
    end
  end
  if not SourceDeath then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Node in ipairs(SplitPlan.nodes) do
    if Spawned[Node.entityId] and not (SourceDeath <= Node.birth) then
      return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Effect in ipairs(SplitPlan.effects) do
    Counts[Effect.effectId] = (Counts[Effect.effectId] or 0) + 1
  end
  if 1 ~= Counts.BrownCuteBallSplit or 2 ~= Counts.GreyCuteBallSpawn then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local bRequestedHop, bMovedBeforeFailure = false, false
  local ObservedContext
  local OriginalGrey = Catalog.Get("Entities", "GreyCuteBall")
  local ObservedGrey = Match3Util.Copy(OriginalGrey)
  
  function ObservedGrey.Turn(RuleContext, Entity, Cell)
    bRequestedHop = true
    ObservedContext = RuleContext
    return OriginalGrey.Turn(RuleContext, Entity, Cell)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "GreyCuteBall" == Id then
      return Match3Failure.Expose(ObservedGrey)
    end
    if "Mechanisms" == Category and "Collector" == Id and bRequestedHop then
      local Origin = ObservedContext:Get(5, 2)
      bMovedBeforeFailure = 1 == ObservedContext:CountEntityEvents("coverMoved", GreyId) and Origin.cover == nil and Origin.content.id == HostId
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\232\183\179\232\183\131\229\144\142\233\135\141\229\138\155\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local PreviousState = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not (bRequestedHop and bMovedBeforeFailure) or Failed.ok or Failed.trace or FailedBoard ~= Before or not tostring(Failed.reason):find("\230\181\139\232\175\149\239\188\154\232\183\179\232\183\131\229\144\142\233\135\141\229\138\155\229\164\177\232\180\165", 1, true) then
    return Match3Failure.Reject("\229\191\133\233\161\187\229\156\168\231\156\159\229\174\158coverMoved\229\144\142\231\148\177\230\140\135\229\174\154\230\149\133\233\154\156\230\139\146\231\187\157\239\188\140\229\134\141\233\170\140\232\175\129\230\149\180\230\173\165\229\155\158\230\187\154")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), PreviousState)
  local Colored = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(2),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {
      content = Match3Harness.Animal(2),
      cover = {
        type = "SingleTurnTile",
        state = 1
      }
    }
  })
  Match3Harness.Hit(Colored, Catalog, function(RuleContext)
    return Catalog.Get("Abilities", "ColorAttack").Build(RuleContext, 2)
  end)
  if Colored.cells[1].cover or not Colored.cells[1].content then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Colored.cells[2].cover or not Colored.cells[2].content then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Majority = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(2),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {
      content = Match3Harness.Animal(2),
      cover = {
        type = "BrownCuteBall"
      }
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  if 2 ~= Match3Harness.Context(Majority, Catalog):MostColor() then
    return Match3Failure.Reject("\233\173\148\229\138\155\233\184\159\233\187\152\232\174\164\233\128\137\232\137\178\228\184\142\233\162\156\232\137\178\230\148\187\229\135\187\228\189\191\231\148\168\231\155\184\229\144\140\232\181\132\230\160\188")
  end
  for _, EntityType in ipairs({"Gift", "Balloon"}) do
    local BadHost = Match3LevelRepository.Load("MobileCoverDemo")
    BadHost.cells[22].content = {type = EntityType, color = 1}
    if "Gift" == EntityType then
      BadHost.cells[22].content.propList = {
        {item = "Hammer", count = 1}
      }
    else
      BadHost.cells[22].content.countDownVal = 3
    end
    local bValidHost, HostReason = Match3Failure.Try(Match3LevelValidator.Check, BadHost, Catalog)
    if bValidHost or not tostring(HostReason):find("\232\166\134\231\155\150\229\177\130\229\174\191\228\184\187\228\184\141\230\148\175\230\140\129", 1, true) then
      return Match3Failure.Reject("\233\161\187\229\155\160\229\174\191\228\184\187\232\181\132\230\160\188\230\139\146\231\187\157\239\188\140\228\184\141\232\131\189\232\162\171\230\151\160\229\133\179\231\154\132\231\188\186\229\164\177\229\173\151\230\174\181\230\181\139\232\175\149\230\142\169\231\155\150")
    end
  end
  local Chain = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "BrownCuteBall",
        ready = true
      }
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local ChainBefore = Match3Util.Copy(Chain)
  local RuleContext = Match3Harness.Context(Chain, Catalog)
  Match3ResolveTrace.Begin(Chain, {
    kind = "test-cover-chain"
  })
  local Runtime = Match3DamageResolver.NewRuntime()
  Match3DamageResolver.Apply(Chain, Catalog, RuleContext, Catalog.Get("Entities", "BrownCuteBall").Stable(RuleContext, Chain.cells[1].cover, Chain.cells[1]), Runtime)
  local BornId = Chain.cells[1].cover.id
  Match3DamageResolver.Apply(Chain, Catalog, RuleContext, RuleContext:Attack({
    RuleContext:Get(1, 1)
  }, "special"), Runtime)
  local ChainTrace = Match3ResolveTrace.Finish(Chain, true)
  local ChainPlan = Match3PresentationPlan.Build(Chain, ChainBefore, ChainTrace, Config, "born-clear", 1)
  local bLifetime = false
  for _, Node in ipairs(ChainPlan.nodes) do
    if Node.entityId == BornId then
      if not (Node.birth > 0) or not (Node.death > Node.birth) then
        return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bLifetime = true
    end
  end
  if not bLifetime or Chain.cells[1].cover or not Chain.cells[1].content then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Falling = Match3Harness.Board(3, 2, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {hole = true},
    {hole = true},
    {},
    {hole = true},
    {}
  })
  Falling.level.portals = {
    ["1,1"] = {r = 2, c = 2}
  }
  local FallingBefore = Match3Util.Copy(Falling)
  Match3ResolveTrace.Begin(Falling, {
    kind = "test-following-portal"
  })
  Match3GravityResolver.Resolve(Falling, Catalog, Match3Harness.Context(Falling, Catalog))
  local FallingTrace = Match3ResolveTrace.Finish(Falling, true)
  local FallingPlan = Match3PresentationPlan.Build(Falling, FallingBefore, FallingTrace, Config, "following", 1)
  local Positions = {}
  for _, Track in ipairs(FallingPlan.tracks) do
    if Track.channel == "position" then
      Positions[Track.id] = Positions[Track.id] or {}
      Positions[Track.id][#Positions[Track.id] + 1] = Track
    end
  end
  local HostTracks, CoverTracks = Positions[1], Positions[2]
  if not (HostTracks and CoverTracks) or 2 ~= #HostTracks or 2 ~= #CoverTracks then
    return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Index, HostTrack in ipairs(HostTracks) do
    local CoverTrack = CoverTracks[Index]
    if HostTrack.delay ~= CoverTrack.delay or HostTrack.duration ~= CoverTrack.duration then
      return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local HostFrom, HostTo = HostTrack.path[1].point, HostTrack.path[#HostTrack.path].point
    local CoverFrom, CoverTo = CoverTrack.path[1].point, CoverTrack.path[#CoverTrack.path].point
    if not (math.abs(HostTo[1] - HostFrom[1] - (CoverTo[1] - CoverFrom[1])) < 1.0E-6) then
      return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (math.abs(HostTo[2] - HostFrom[2] - (CoverTo[2] - CoverFrom[2])) < 1.0E-6) then
      return Match3Failure.Reject("Tests/Match3MobileCoverLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3MobileCoverLifecycleTests)
