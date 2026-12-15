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
local Match3RouteMotionLifecycleTests = {}

function Match3RouteMotionLifecycleTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("TransmissionDemo")
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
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
  if Session.board.moves ~= Before.moves - 1 then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[21].ground.id ~= Before.cells[21].ground.id or 2 ~= Session.board.cells[21].ground.hp then
    return Match3Failure.Reject("\229\186\149\229\177\130\229\134\176\228\191\157\231\149\153\229\142\159\230\160\188\227\128\129\232\186\171\228\187\189\228\184\142\229\177\130\230\149\176\239\188\140\228\184\141\232\131\189\232\183\159\228\188\160\233\128\129\229\184\166\231\154\132\229\138\168\231\137\169\232\189\174\232\189\172")
  end
  local Seen, MovementCount = {}, 0
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "routeMove" then
      if Seen[Record.Details.RouteId] or Record.Details.MechanismId ~= "Transmission" then
        return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Seen[Record.Details.RouteId] = true
      MovementCount = MovementCount + #Record.Changes
    end
  end
  if not (Seen["Belt.Loop"] and Seen["Belt.Wrap"]) or 9 ~= MovementCount then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "belt", 1)
  local bMove, bHiddenWrap, bFloor = false, false, false
  local NodeIds = {}
  for _, Node in ipairs(Plan.nodes) do
    if NodeIds[Node.id] then
      return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    NodeIds[Node.id] = true
    if Node.styleSource == "Mechanism.Transmission" then
      bFloor = true
      if not Node.bCellFeedback or Node.bDraggable or 0 ~= Node.entityId then
        return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, Track in ipairs(Plan.tracks) do
    bMove = bMove or Track.channel == "position" and Track.duration == Config.Actions.RouteMoveDurationSeconds
    bHiddenWrap = bHiddenWrap or Track.channel == "position" and Track.duration == Config.Actions.PortalHiddenTravelSeconds
  end
  if not (bMove and bHiddenWrap) or not bFloor then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local EffectCount = 0
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "TransmissionStep" then
      if 1 ~= Effect.size[1] or 1 ~= Effect.size[2] then
        return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      EffectCount = EffectCount + 1
    end
  end
  if 9 ~= EffectCount then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SemanticState = Match3Util.Encode(Session.board)
  for _, bEnabled in ipairs({false, true}) do
    local Minimal = Match3Util.Copy(Config)
    Minimal.Effects.TransmissionStep.bEnabled = bEnabled
    Minimal.DecorationDensity = 0
    local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Minimal, "basic", 1)
    if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skinned = Match3Util.Copy(Config)
    local Style = Skinned.ObstacleStyles["Mechanism.Transmission"]
    local Source = "UMG" == Renderer and StyleDemo.GemStyles["Gem.Blue"] or "Material" == Renderer and StyleDemo.GemStyles["Gem.Green"] or Style
    Style.Renderer, Style.ResourceId = Renderer, Source.ResourceId
    Style.Widget, Style.Material = Match3Util.Copy(Source.Widget), Match3Util.Copy(Source.Material)
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Skinned, "skin", 1)
    local Floors = 0
    for _, Node in ipairs(Packet.nodes) do
      if Node.styleSource == "Mechanism.Transmission" then
        if Node.renderer ~= Renderer then
          return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Floors = Floors + 1
      end
    end
    if 9 ~= Floors then
      return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), SemanticState)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Unrecorded, WithoutTrace = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not WithoutTrace.ok or not not WithoutTrace.trace then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board)
  local ItemSession = Match3Session.New(Level, Catalog)
  local ItemResult = ItemSession:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  })
  if not ItemResult.ok then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Record in ipairs(ItemResult.trace.Records) do
    if Record.Kind == "routeMove" then
      return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Invalid = Match3Session.New(Level, Catalog)
  local InvalidBefore = Invalid:Snapshot()
  if Invalid:Command({
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Invalid:Snapshot(), InvalidBefore)
  local RollbackLevel = Match3LevelRepository.Load("TransmissionDemo")
  RollbackLevel.cells[25].content = {type = "Pod"}
  local RollbackBefore = Match3Session.New(RollbackLevel, Catalog):Snapshot()
  local OriginalState = Match3Util.Encode(RollbackBefore)
  local Collector = Catalog.Get("Mechanisms", "Collector")
  local FailingCollector = Match3Util.Copy(Collector)
  local bObservedActualMove = false
  
  function FailingCollector.Accepts(CheckedLevel, Cell, Entity)
    if Entity.type == "Pod" and 5 == Cell.r and 1 == Cell.c then
      bObservedActualMove = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\233\151\173\231\142\175\230\143\144\228\186\164\229\144\142\230\148\182\233\155\134\230\163\128\230\159\165\229\164\177\232\180\165")
    end
    return Collector.Accepts(CheckedLevel, Cell, Entity)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Mechanisms" == Category and "Collector" == Id then
      return Match3Failure.Expose(FailingCollector)
    end
    return Catalog.Get(Category, Id)
  end
  
  local FailedBoard, Failed = Match3CommandExecutor.Execute(RollbackBefore, Command, FailingCatalog)
  if not bObservedActualMove or Failed.ok or Failed.trace or FailedBoard ~= RollbackBefore then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(RollbackBefore), OriginalState)
  local FinalLevel = Match3LevelRepository.Load("TransmissionDemo")
  FinalLevel.moves = 1
  FinalLevel.goals = {
    {
      kind = "LayerClear",
      type = "Ice",
      count = 1
    }
  }
  FinalLevel.cells[21].ground.hp = 1
  for Index, Color in ipairs({
    1,
    1,
    2,
    3,
    1
  }) do
    FinalLevel.cells[20 + Index].content.color = Color
  end
  local FinalSession = Match3Session.New(FinalLevel, Catalog)
  local FinalResult = FinalSession:Command(Command)
  if not FinalResult.ok or FinalSession.board.status ~= "won" or 0 ~= FinalSession.board.moves then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= FinalSession.board.goals[1].progress or not not FinalSession.board.cells[21].ground then
    return Match3Failure.Reject("Tests/Match3RouteMotionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RouteRecords = 0
  for _, Record in ipairs(FinalResult.trace.Records) do
    if Record.Kind == "routeMove" then
      RouteRecords = RouteRecords + 1
    end
  end
  if 2 ~= RouteRecords then
    return Match3Failure.Reject("\229\144\142\231\187\173\229\140\185\233\133\141\227\128\129\232\131\156\229\136\169\230\148\182\230\157\159\228\184\141\229\134\141\230\172\161\230\142\168\232\191\155\228\188\160\233\128\129\229\184\166")
  end
  local InvalidOverrides = {
    {
      Bindings = {
        SpecialEffectBindings = {
          LineV = {
            ActivateEffectId = "TransmissionStep"
          }
        }
      }
    },
    {
      Bindings = {
        MechanismEffectBindings = {
          Transmission = {
            ActivateEffectId = "ColumnClear"
          }
        }
      }
    },
    {
      Bindings = {
        MechanismEffectBindings = {
          Rope = {
            ActivateEffectId = "TransmissionStep"
          }
        }
      }
    },
    {
      Bindings = {
        MechanismEffectBindings = {
          Transmission = {ActivateEffectId = "Missing"}
        }
      }
    },
    {
      Actions = {RouteMoveDurationSeconds = -1}
    },
    {
      Actions = {
        RouteMoveCurve = "MissingCurve"
      }
    },
    {
      Effects = {
        TransmissionStep = {
          Placement = "AttackTraceCells"
        }
      }
    }
  }
  for _, Override in ipairs(InvalidOverrides) do
    local bOk, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Override})
    if bOk or type(Reason) ~= "string" or not (#Reason > 0) then
      return Match3Failure.Reject("\233\148\153\232\175\175\231\186\191\232\183\175\233\133\141\231\189\174\228\184\141\232\131\189\233\157\153\233\187\152\229\191\189\231\149\165")
    end
  end
  local Tuned = Match3ConfigLoader.Load({
    LevelOverrides = {
      Actions = {RouteMoveDurationSeconds = 0.7}
    }
  })
  local TunedPlan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Tuned, "tuned", 1)
  local bTunedMotion = false
  for _, Track in ipairs(TunedPlan.tracks) do
    bTunedMotion = bTunedMotion or Track.channel == "position" and Track.duration == 0.7
  end
  if not bTunedMotion then
    return Match3Failure.Reject("\229\144\136\230\179\149\229\133\179\229\141\161\232\166\134\231\155\150\229\191\133\233\161\187\229\174\158\233\153\133\230\148\185\229\143\152\228\189\141\231\167\187\230\151\182\233\151\180\231\186\191")
  end
end

return Match3Failure.Expose(Match3RouteMotionLifecycleTests)
