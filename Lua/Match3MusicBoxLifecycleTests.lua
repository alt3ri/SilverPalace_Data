local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3MusicBoxLifecycleTests = {}

function Match3MusicBoxLifecycleTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("MusicBoxDemo")
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if Session.board.moves ~= Before.moves or Session.board.items.Hammer ~= Before.items.Hammer - 1 then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Description = require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Session.board, 3, 2, Catalog)
  if not Description:find("Music.A", 1, true) or not Description:find("OneSegmentPerAttackV1", 1, true) then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local TailId = Before.cells[19].content.id
  local bRealExit = false
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "retractRoute" then
      if 3 ~= Record.Details.ExitTarget.r or 4 ~= Record.Details.ExitTarget.c then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= #Record.Changes or Record.Changes[1].Id ~= TailId or not not Record.Changes[1].After then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bRealExit = true
    end
  end
  if not bRealExit then
    return Match3Failure.Reject("\231\156\159\229\174\158\229\176\190\232\138\130\230\143\144\228\186\164\229\191\133\233\161\187\230\156\137\230\152\142\231\161\174\229\137\141\233\169\177\239\188\140\228\184\141\232\131\189\229\143\170\230\175\148\232\190\131\230\156\128\231\187\136\231\155\152\233\157\162")
  end
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "music", 1)
  local TailNodeId, bRetractTrack, bRetractEffect
  for _, Node in ipairs(Plan.nodes) do
    if Node.entityId == TailId then
      TailNodeId = Node.id
      if Node.styleSource ~= "Obstacle.MusicBox.Paper" then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, Track in ipairs(Plan.tracks) do
    if Track.id == TailNodeId and Track.channel == "position" then
      if Track.duration ~= Config.Actions.RouteRetractDurationSeconds then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local From, To = Track.path[1].point, Track.path[2].point
      if From[1] ~= To[1] or To[2] ~= From[2] - 1 then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bRetractTrack = true
    end
  end
  for _, Effect in ipairs(Plan.effects) do
    bRetractEffect = bRetractEffect or Effect.effectId == "MusicBoxRetract"
    if Effect.effectId == "MusicBoxCollect" then
      return Match3Failure.Reject("\231\186\184\229\184\166\228\184\141\230\146\173\230\149\180\231\155\146\230\148\182\233\155\134")
    end
  end
  if not bRetractTrack or not bRetractEffect then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Unrecorded, WithoutTrace = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not WithoutTrace.ok or not not WithoutTrace.trace then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local StableState = Match3Util.Encode(Session.board)
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skinned = Match3Util.Copy(Config)
    local Demo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    for _, StyleId in ipairs({
      "Obstacle.MusicBox.Head",
      "Obstacle.MusicBox.Paper"
    }) do
      local Style = Skinned.ObstacleStyles[StyleId]
      local Source = "UMG" == Renderer and Demo.GemStyles["Gem.Blue"] or "Material" == Renderer and Demo.GemStyles["Gem.Green"] or Style
      Style.Renderer, Style.ResourceId = Renderer, Source.ResourceId
      Style.Widget, Style.Material = Match3Util.Copy(Source.Widget), Match3Util.Copy(Source.Material)
    end
    Skinned.Effects.MusicBoxRetract.bEnabled = false
    Skinned.DecorationDensity = 0
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Skinned, "skin", 1)
    if 0 ~= #Packet.effects or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == TailId and Node.renderer ~= Renderer then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), StableState)
  local Tuned = Match3ConfigLoader.Load({
    LevelOverrides = {
      Actions = {RouteRetractDurationSeconds = 0.61, RouteRetractCurve = "Linear"}
    }
  })
  local TunedPlan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Tuned, "tuned", 1)
  local bTuned = false
  for _, Track in ipairs(TunedPlan.tracks) do
    bTuned = bTuned or Track.channel == "position" and Track.duration == 0.61 and "Linear" == Track.curve
  end
  if not bTuned then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Rebound = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        MusicBoxRetract = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.37
        }
      }
    }
  })
  local ReboundPlan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Rebound, "rebind", 1)
  local bRebound = false
  for _, Effect in ipairs(ReboundPlan.effects) do
    if Effect.effectId == "MusicBoxRetract" then
      if "Match3.Effect.ColumnClear" ~= Effect.resource or Effect.duration ~= 0.37 then
        return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bRebound = true
    end
  end
  if not bRebound then
    return Match3Failure.Reject("\229\143\170\230\148\185\231\139\172\231\171\139\230\149\136\230\158\156\233\133\141\231\189\174\229\191\133\233\161\187\229\174\158\233\153\133\230\148\185\229\143\152\232\181\132\230\186\144\229\146\140\230\151\182\233\149\191")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Actions = {RouteRetractCurve = "Unknown"}
    }
  }) then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local GoalRule = Catalog.Get("Goals", "EntityClear")
  local FailingGoalRule = Match3Util.Copy(GoalRule)
  local bObservedRetracted = false
  
  function FailingGoalRule.Count(Goal, Event)
    if Event.kind == "routeRetracted" then
      bObservedRetracted = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\176\190\231\171\175\230\148\182\231\188\169\228\185\139\229\144\142\230\149\133\230\132\143\229\164\177\232\180\165")
    end
    return GoalRule.Count(Goal, Event)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingGoalRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalState = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bObservedRetracted or Failed.ok or Failed.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), OriginalState)
  for Iteration = 2, 4 do
    local Previous = Session:Snapshot()
    local Step = Session:Command(Command)
    if not Step.ok then
      return Match3Failure.Reject(Step.reason)
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Previous, Step.trace, Config, "final", Iteration)
    local bCollect = false
    for _, Effect in ipairs(Packet.effects) do
      bCollect = bCollect or Effect.effectId == "MusicBoxCollect"
    end
    if bCollect ~= (4 == Iteration) then
      return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 4 == Iteration then
      local HeadNodeId
      for _, Node in ipairs(Packet.nodes) do
        if Node.entityId == Previous.cells[12].content.id then
          HeadNodeId = Node.id
        end
      end
      local bHUDFly = false
      for _, Effect in ipairs(Packet.effects) do
        if Effect.targetAnchor == "HUD.Goal.1" then
          if Effect.effectId ~= "GoalCollect" or Effect.layer ~= "ScreenEffects" then
            return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          if Effect.duration ~= Config.HUD.GoalFlyDurationSeconds then
            return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          bHUDFly = true
        end
      end
      if not HeadNodeId or not bHUDFly then
        return Match3Failure.Reject("\231\156\159\229\174\158\230\148\182\233\155\134\228\186\139\228\187\182\229\191\133\233\161\187\233\163\158\229\144\145\229\164\150\233\131\168\231\155\174\230\160\135\230\167\189\239\188\140\228\184\141\229\134\141\228\188\170\233\128\160\230\163\139\231\155\152\229\134\133\232\144\189\231\130\185")
      end
    end
  end
  if 1 ~= Session.board.goals[1].progress or Session.board.status ~= "won" then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local InvalidSession = Match3Session.New(Level, Catalog)
  local InvalidBefore = InvalidSession:Snapshot()
  if InvalidSession:Command({
    kind = "swap",
    r = 3,
    c = 2,
    tr = 3,
    tc = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if InvalidSession:Command({
    kind = "item",
    item = "ForceSwap",
    r = 3,
    c = 2,
    tr = 3,
    tc = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(InvalidBefore, InvalidSession:Snapshot())
  local MultiBoard = Match3BoardModel.New(Level)
  local MultiBefore = Match3Util.Copy(MultiBoard)
  Match3ResolveTrace.Begin(MultiBoard, {
    kind = "technicalMultiAttack"
  })
  Match3DamageResolver.Apply(MultiBoard, Catalog, Match3Context.New(MultiBoard, Catalog), {
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 2,
      source = "special"
    },
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 3,
      source = "special"
    }
  }, Match3DamageResolver.NewRuntime())
  local MultiTrace = Match3ResolveTrace.Finish(MultiBoard, true)
  local MultiPlan = Match3PresentationPlan.Build(MultiBoard, MultiBefore, MultiTrace, Config, "multi", 1)
  local TailTracks = {}
  for _, Track in ipairs(MultiPlan.tracks) do
    if Track.channel == "position" and Track.duration == Config.Actions.RouteRetractDurationSeconds then
      TailTracks[#TailTracks + 1] = Track
    end
  end
  if 3 ~= #TailTracks then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Index = 2, #TailTracks do
    if not (TailTracks[Index].delay >= TailTracks[Index - 1].delay + TailTracks[Index - 1].duration) then
      return Match3Failure.Reject("\229\144\140\232\183\175\231\186\191\232\183\168\232\186\171\228\187\189\230\148\182\231\188\169\229\191\133\233\161\187\228\184\178\232\161\140\239\188\155\228\184\141\229\144\140\232\183\175\231\186\191\228\187\141\229\143\175\229\185\182\232\161\140")
    end
  end
  local FinalLevel = Match3Util.Copy(Level)
  FinalLevel.moves = 1
  FinalLevel.routes[1].nodes = {
    {r = 2, c = 1}
  }
  for _, CellIndex in ipairs({
    12,
    13,
    14,
    19
  }) do
    FinalLevel.cells[CellIndex].content = {
      type = "Animal",
      color = CellIndex % 6 + 1
    }
  end
  FinalLevel.cells[6].content = {
    type = "MusicBox",
    routeId = "Music.A",
    nodeIndex = 1
  }
  FinalLevel.cells[1].content.color = 1
  FinalLevel.cells[2].content.color = 2
  FinalLevel.cells[3].content.color = 1
  FinalLevel.cells[7].content.color = 1
  local FinalSession = Match3Session.New(FinalLevel, Catalog)
  local FinalResult = FinalSession:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not FinalResult.ok then
    return Match3Failure.Reject(FinalResult.reason)
  end
  if 0 ~= FinalSession.board.moves or FinalSession.board.status ~= "won" or 1 ~= FinalSession.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3MusicBoxLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3MusicBoxLifecycleTests)
