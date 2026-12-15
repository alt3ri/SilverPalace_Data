local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3RouteQueueLifecycleTests = {}

local function ProductionLevel()
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailProductionDemoLevel"))
  return Level
end

local function CheckRollback(Catalog, Kind, Before, Command)
  local GoalRule = Catalog.Get("Goals", "ExitCollect")
  local FailingGoal = Match3Util.Copy(GoalRule)
  local bObserved = false
  
  function FailingGoal.Count(Goal, Event)
    if Event.kind == Kind then
      bObserved = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\174\158\233\153\133" .. Kind .. "\229\144\142\229\155\158\230\187\154")
    end
    return GoalRule.Count(Goal, Event)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "ExitCollect" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Original = Match3Util.Encode(Before)
  local Board, Result = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObserved or Result.ok or Result.trace or Board ~= Before then
    return Match3Failure.Reject("\230\149\133\233\154\156\229\191\133\233\161\187\229\143\145\231\148\159\229\156\168\231\156\159\229\174\158" .. Kind .. "\229\144\142")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), Original)
end

function Match3RouteQueueLifecycleTests.Run(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailDemoLevel"))
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 5,
    c = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if Session.board.cells[22].content.type ~= "Snail" or 2 ~= Session.board.cells[22].content.nodeIndex then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.moves ~= Before.moves or 0 ~= Session.board.routeStates["Snail.A"].producer.elapsedSwaps then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not Unrecorded.ok or not not Unrecorded.trace then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "snail", 1)
  local bLight, bMove, bMoveEffect, bLightEffect = false, false, false, false
  local SnailId, NodeId = Before.cells[21].content.id
  local MoveTrackCount = 0
  for _, Node in ipairs(Plan.nodes) do
    if Node.entityId == SnailId then
      NodeId = Node.id
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    bLight = bLight or Record.Kind == "pathLight"
    if Record.Kind == "routeQueueMove" then
      local bAnimalMoved = false
      for _, Change in ipairs(Record.Changes) do
        if Change.Before and Change.After and Change.Before.Entity.type == "Animal" then
          if Change.Before.Entity.id ~= Change.After.Entity.id then
            return Match3Failure.Reject("\232\162\171\230\141\162\228\189\141\229\138\168\231\137\169\229\191\133\233\161\187\228\191\157\231\149\153\232\186\171\228\187\189")
          end
          bAnimalMoved = true
        end
      end
      if not bAnimalMoved then
        return Match3Failure.Reject("\233\135\141\229\138\155\232\161\165\229\133\165\231\155\174\230\160\135\230\160\188\231\154\132\229\138\168\231\137\169\229\186\148\230\141\162\229\155\158\229\142\159\230\160\188\239\188\140\232\128\140\228\184\141\230\152\175\232\162\171\229\144\158\230\142\137")
      end
      bMove = true
    end
  end
  for _, Track in ipairs(Plan.tracks) do
    if Track.id == NodeId and Track.channel == "position" and Track.duration == Config.Actions.RouteQueueStepDurationSeconds then
      if Track.path[2].point[1] ~= Track.path[1].point[1] + 1 then
        return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      MoveTrackCount = MoveTrackCount + 1
    end
  end
  for _, Effect in ipairs(Plan.effects) do
    bMoveEffect = bMoveEffect or Effect.effectId == "SnailMove"
    bLightEffect = bLightEffect or Effect.effectId == "SnailPathLight"
  end
  if not (bLight and bMove and bMoveEffect and bLightEffect) or 1 ~= MoveTrackCount then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Description = require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Session.board, 5, 2, Catalog)
  if not Description:find("ConsumeLightQueueV1", 1, true) or not Description:find("elapsedSwaps", 1, true) then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(Catalog, "routeLit", Before, Command)
  CheckRollback(Catalog, "routeAdvanced", Before, Command)
  local Invalid = Match3Session.New(Level, Catalog)
  local InvalidBefore = Invalid:Snapshot()
  if Invalid:Command({
    kind = "item",
    item = "Hammer",
    r = 5,
    c = 1
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Invalid:Command({
    kind = "swap",
    r = 5,
    c = 1,
    tr = 5,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Invalid:Command({
    kind = "item",
    item = "ForceSwap",
    r = 5,
    c = 1,
    tr = 5,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Invalid:Snapshot(), InvalidBefore)
  local Continuous = Match3Util.Copy(Level)
  Continuous.routes[1].initialLights = {3, 4}
  Continuous.goals[1].count = 1
  Continuous.moves = 1
  local FullSession = Match3Session.New(Continuous, Catalog)
  local FullBefore = FullSession:Snapshot()
  local FullResult = FullSession:Command(Command)
  if not FullResult.ok then
    return Match3Failure.Reject(FullResult.reason)
  end
  local FullPlan = Match3PresentationPlan.Build(FullSession.board, FullBefore, FullResult.trace, Config, "continuous", 1)
  local Moves, Collects, LastEnd, PositionTrackCount = 0, 0, 0, 0
  for _, Record in ipairs(FullResult.trace.Records) do
    Moves = Moves + (Record.Kind == "routeQueueMove" and 1 or 0)
    Collects = Collects + (Record.Kind == "collect" and 1 or 0)
  end
  for _, Track in ipairs(FullPlan.tracks) do
    if Track.channel == "position" and Track.id == NodeId then
      if not (LastEnd <= Track.delay) then
        return Match3Failure.Reject("\229\144\140\228\184\128\232\156\151\231\137\155\233\128\144\230\173\165/\230\148\182\233\155\134\232\189\168\233\129\147\228\184\141\229\190\151\228\186\146\231\155\184\232\166\134\231\155\150")
      end
      LastEnd = Track.delay + Track.duration
      PositionTrackCount = PositionTrackCount + 1
    end
  end
  if 3 ~= Moves or 1 ~= Collects or 3 ~= PositionTrackCount or 1 ~= FullSession.board.goals[1].progress or FullSession.board.status ~= "won" then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local GoalFlights = 0
  for _, Effect in ipairs(FullPlan.effects) do
    if Effect.targetAnchor == "HUD.Goal.1" then
      GoalFlights = GoalFlights + 1
      if not (Effect.delay >= LastEnd - 1.0E-6) then
        return Match3Failure.Reject("\232\156\151\231\137\155\229\191\133\233\161\187\232\181\176\229\174\140\230\156\128\229\144\142\228\184\128\230\174\181\229\134\141\233\163\158\229\144\145\231\156\159\229\174\158HUD")
      end
    end
  end
  if 1 ~= GoalFlights then
    return Match3Failure.Reject("\229\143\170\228\184\186\231\156\159\229\174\158\229\135\186\229\143\163\230\148\182\233\155\134\229\136\155\229\187\186\228\184\128\230\172\161\229\164\150\233\131\168\231\155\174\230\160\135\233\163\158\232\161\140")
  end
  local FinalLevel = ProductionLevel()
  FinalLevel.moves, FinalLevel.goals[1].count = 1, 1
  FinalLevel.routes[1].producer = nil
  FinalLevel.routes[1].nodes = {
    {r = 1, c = 1},
    {r = 1, c = 2},
    {r = 1, c = 3},
    {r = 1, c = 4}
  }
  FinalLevel.cells[1].content = {
    type = "Snail",
    routeId = "Snail.A",
    nodeIndex = 1
  }
  local FinalSession = Match3Session.New(FinalLevel, Catalog)
  local FinalResult = FinalSession:Command({
    kind = "swap",
    r = 1,
    c = 3,
    tr = 2,
    tc = 3
  })
  if not FinalResult.ok then
    return Match3Failure.Reject(FinalResult.reason)
  end
  if 0 ~= FinalSession.board.moves or FinalSession.board.status ~= "won" or 1 ~= FinalSession.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SharedLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailSharedQueueDemoLevel"))
  local Shared = Match3Session.New(SharedLevel, Catalog)
  if not Shared:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Shared.board.cells[13].content.routeId ~= "A" or not Shared.board.routeStates.B.nodes[2].lit then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Shared:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 4
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Shared.board.cells[13].content.routeId ~= "B" then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Shared:Command({
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Shared.board.status ~= "won" or 2 ~= Shared.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Shared.board), Catalog):Snapshot(), Shared:Snapshot())
  local Production = ProductionLevel()
  local ProductionSession = Match3Session.New(Production, Catalog)
  local ProductionBefore = ProductionSession:Snapshot()
  local Swap = {
    kind = "swap",
    r = 1,
    c = 3,
    tr = 2,
    tc = 3
  }
  local SpawnResult = ProductionSession:Command(Swap)
  if not SpawnResult.ok then
    return Match3Failure.Reject(SpawnResult.reason)
  end
  local Producer = ProductionSession.board.routeStates["Snail.A"].producer
  if 1 ~= Producer.produced or 0 ~= Producer.elapsedSwaps or 0 ~= Producer.pending then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if ProductionSession.board.cells[21].content.type ~= "Snail" or ProductionSession.board.moves ~= Production.moves - 1 then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SpawnPlan = Match3PresentationPlan.Build(ProductionSession.board, ProductionBefore, SpawnResult.trace, Config, "spawn", 1)
  local bSpawnEffect = false
  for _, Effect in ipairs(SpawnPlan.effects) do
    bSpawnEffect = bSpawnEffect or Effect.effectId == "CustomProducerSpawn"
  end
  if not bSpawnEffect then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(Catalog, "spawned", ProductionBefore, Swap)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(ProductionSession.board), Catalog):Snapshot(), ProductionSession:Snapshot())
  local ItemSession = Match3Session.New(Production, Catalog)
  if not ItemSession:Command({
    kind = "item",
    item = "ForceSwap",
    r = 1,
    c = 3,
    tr = 2,
    tc = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= ItemSession.board.routeStates["Snail.A"].producer.produced then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Refill = Match3Util.Copy(Production)
  Refill.refill, Refill.allowDeadlock = true, true
  local Refilled = Match3Session.New(Refill, Catalog)
  if Refilled.board.cells[21].content then
    return Match3Failure.Reject("\230\153\174\233\128\154\229\136\157\229\167\139\233\154\143\230\156\186\228\184\141\232\131\189\229\161\171\228\184\147\229\177\158\231\169\186\229\133\165\229\143\163")
  end
  local Tuned = Match3ConfigLoader.Load({
    LevelOverrides = {
      Actions = {RouteQueueStepDurationSeconds = 0.63, RouteQueueStepCurve = "Linear"},
      Effects = {
        SnailMove = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.32
        }
      }
    }
  })
  local TunedPlan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Tuned, "tuned", 1)
  local bTunedTrack, bRebound = false, false
  for _, Track in ipairs(TunedPlan.tracks) do
    bTunedTrack = bTunedTrack or Track.channel == "position" and Track.duration == 0.63 and "Linear" == Track.curve
  end
  for _, Effect in ipairs(TunedPlan.effects) do
    bRebound = bRebound or Effect.effectId == "SnailMove" and "Match3.Effect.ColumnClear" == Effect.resource and Effect.duration == 0.32
  end
  if not bTunedTrack or not bRebound then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Session.board)
  local DemoConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skinned = Match3Util.Copy(Config)
    local Source = "UMG" == Renderer and DemoConfig.GemStyles["Gem.Blue"] or "Material" == Renderer and DemoConfig.GemStyles["Gem.Green"] or Config.ObstacleStyles["Obstacle.Snail"]
    for _, StyleId in ipairs({
      "Obstacle.Snail",
      "Obstacle.SnailPath.Off",
      "Obstacle.SnailPath.On",
      "Obstacle.CustomProducer"
    }) do
      local Style = Skinned.ObstacleStyles[StyleId]
      Style.Renderer, Style.ResourceId = Renderer, Source.ResourceId
      Style.Widget, Style.Material = Match3Util.Copy(Source.Widget), Match3Util.Copy(Source.Material)
    end
    Skinned.DecorationDensity = 0
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Skinned, "skin", 1)
    if 0 ~= #Packet.effects or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == SnailId and Node.renderer ~= Renderer then
        return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Actions = {RouteQueueStepCurve = "Unknown"}
    }
  }) then
    return Match3Failure.Reject("Tests/Match3RouteQueueLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3RouteQueueLifecycleTests)
