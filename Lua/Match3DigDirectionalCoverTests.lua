local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3DirectionalCoverResolver = require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3MimosaFixtures = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
local Match3DigDirectionalCoverTests = {}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Grow(Board, Catalog, RowIndex, ColumnIndex)
  local RuleContext = Match3Context.New(Board, Catalog)
  local Source = RuleContext:Get(RowIndex, ColumnIndex)
  local Requests = Catalog.Get("Abilities", "DirectionalCover").Build(RuleContext, Source.content, Source, "grow")
  if not Match3DirectionalCoverResolver.Apply(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckRollback(Before, Command, Catalog, EventKind, EntityType)
  local GoalRule = Catalog.Get("Goals", "EntityClear")
  local FailureRule = Match3Util.Copy(GoalRule)
  local bObserved = false
  
  function FailureRule.Count(Definition, Event)
    if Event.kind == EventKind and (not EntityType or Event.type == EntityType) then
      bObserved = true
      return Match3Failure.Reject("ExpectedDigDirectionalCoverRollback:" .. EventKind)
    end
    return GoalRule.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailureRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local RolledBack, Result = Match3CommandExecutor.Execute(Before, Command, FailureCatalog)
  if not bObserved or Result.ok or RolledBack ~= Before or Result.trace or 0 ~= #Result.events then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedDigDirectionalCoverRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("\229\164\177\232\180\165\228\184\141\232\131\189\230\177\161\230\159\147\232\151\164\232\148\147/\229\174\191\228\184\187/\233\151\168\230\167\155/\232\186\171\228\187\189/\233\154\143\230\156\186/\230\173\165\230\149\176/\229\186\147\229\173\152/\229\155\158\230\148\190")
  end
end

function Match3DigDirectionalCoverTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigMimosaDemo")
  local Original = Match3Util.Encode(Level)
  for _, Policy in ipairs({
    false,
    "",
    "FreezeAll"
  }) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.digMode.directionalCoverPolicy = Policy or nil
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\231\188\186\229\164\177/\230\156\170\231\159\165\232\191\158\231\187\173\232\166\134\231\155\150\231\173\150\231\149\165\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  for _, TypeId in ipairs({"Mimosa", "MimosaVine"}) do
    local Rule = Match3Util.Copy(Catalog.Get("Entities", TypeId))
    Rule.digDirectionalCoverPolicy = nil
    local UndeclaredCatalog = setmetatable({}, {__index = Catalog})
    
    function UndeclaredCatalog.Get(Category, Id)
      if "Entities" == Category and Id == TypeId then
        return Rule
      end
      return Catalog.Get(Category, Id)
    end
    
    if Match3Failure.Try(Match3Session.New, Level, UndeclaredCatalog) then
      return Match3Failure.Reject("\229\164\180\233\131\168/\229\138\168\230\128\129\233\131\168\228\187\182\233\131\189\229\191\133\233\161\187\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129")
    end
  end
  local PermanentGate = Match3Util.Copy(Level)
  PermanentGate.digMode.stages[1].gates = {
    {
      r = 3,
      c = 7,
      slot = "content"
    }
  }
  local bGateAccepted, GateReason = Match3Failure.Try(Match3Session.New, PermanentGate, Catalog)
  if bGateAccepted or not GateReason:find("\228\184\141\230\148\175\230\140\129\230\184\133\233\153\164\233\151\168\230\167\155", 1, true) then
    return Match3Failure.Reject("\230\176\184\228\185\133\229\164\180\228\184\141\229\143\175\230\136\144\228\184\186\230\176\184\232\191\156\230\151\160\230\179\149\229\174\140\230\136\144\231\154\132\230\184\133\233\153\164\233\151\168\230\167\155")
  end
  local Session = Match3Session.New(Level, Catalog)
  local Start = Session:Snapshot()
  local FirstId, BoundaryId, HiddenId = Cell(Start, 3, 7).content.id, Cell(Start, 8, 9).content.id, Cell(Start, 10, 8).content.id
  local Hidden = Match3Util.Encode(Cell(Start, 10, 8).content)
  if Match3Util.Encode(Level) ~= Original or 0 ~= Match3MimosaFixtures.Count(Start) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session:Command({
    kind = "item",
    item = "Hammer",
    r = 10,
    c = 8
  }).ok then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Session:Snapshot(), Start) then
    return Match3Failure.Reject("\230\156\170\230\143\173\231\164\186\229\164\180\228\184\141\229\143\175\229\143\151\229\135\187\239\188\140\228\184\141\230\137\163\229\186\147\229\173\152")
  end
  for _, Operation in ipairs({"grow", "retract"}) do
    local Request = {
      operation = Operation,
      r = 10,
      c = 8,
      id = HiddenId,
      sourceRow = 10,
      sourceColumn = 8,
      sourceSlot = "content",
      sourceEntityId = HiddenId,
      fromIndex = 1
    }
    if Match3DirectionalCoverResolver.Apply(Start, Catalog, Request) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Request.r, Request.c, Request.id = 3, 7, FirstId
    if Match3DirectionalCoverResolver.Apply(Start, Catalog, Request) then
      return Match3Failure.Reject("\230\180\187\229\164\180\228\185\159\228\184\141\232\131\189\229\128\159\233\154\144\232\151\143\230\157\165\230\186\144\230\143\144\228\186\164")
    end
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
      item = "Hammer",
      r = 9,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 4,
      c = 7
    },
    {
      kind = "swap",
      r = 5,
      c = 2,
      tr = 6,
      tc = 2
    },
    {
      kind = "item",
      item = "Hammer",
      r = 13,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 9,
      c = 9
    },
    {
      kind = "swap",
      r = 9,
      c = 2,
      tr = 10,
      tc = 2
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    },
    {
      kind = "item",
      item = "Hammer",
      r = 17,
      c = 5
    }
  }
  local Config = Match3ConfigLoader.Load()
  local Snapshots, Plans = {}, {}
  for CommandIndex, Command in ipairs(Commands) do
    local Before = Session:Snapshot()
    Snapshots[CommandIndex] = Before
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if not Match3BoardModel.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not Unrecorded.ok or Unrecorded.trace or not Match3Util.Equal(WithoutTrace, Session.board) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Plans[CommandIndex] = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "DigDirectionalCover", CommandIndex)
    if 1 == CommandIndex then
      if 2 ~= Match3MimosaFixtures.Count(Session.board, FirstId) or 1 ~= Match3MimosaFixtures.Count(Session.board, BoundaryId) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Cell(Session.board, 10, 9).cover or Match3Util.Encode(Cell(Session.board, 10, 8).content) ~= Hidden then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 2 == CommandIndex then
      if 1 ~= Session.board.digState.topRow or 0 ~= Session.board.goals[2].progress then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Blocker = Match3DirectionalCoverResolver.FindRetirementBlocker(Session.board, Catalog, 5)
      if Blocker.id ~= FirstId or 2 ~= Blocker.length then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Match3Inspector.Describe(Session.board, 3, 7, Catalog):find("\233\161\187\229\133\136\230\148\182\229\155\158\230\180\187\229\174\154\229\144\145\232\166\134\231\155\150\233\147\190", 1, true) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == CommandIndex then
      if 5 ~= Session.board.digState.topRow or Cell(Session.board, 3, 7).content.id ~= FirstId then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 0 ~= Match3MimosaFixtures.Count(Session.board, FirstId) or 1 ~= Match3MimosaFixtures.Count(Session.board, BoundaryId) or 0 ~= Match3MimosaFixtures.Count(Session.board, HiddenId) then
        return Match3Failure.Reject("\230\152\190\233\156\178\228\184\141\232\161\165\229\143\145\231\148\159\233\149\191\229\155\158\229\144\136")
      end
    elseif 4 == CommandIndex then
      if 0 ~= Match3MimosaFixtures.Count(Session.board, FirstId) or 3 ~= Match3MimosaFixtures.Count(Session.board, BoundaryId) or 2 ~= Match3MimosaFixtures.Count(Session.board, HiddenId) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 5 == CommandIndex then
      if 5 ~= Session.board.digState.topRow then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Match3DirectionalCoverResolver.FindRetirementBlocker(Session.board, Catalog, 9).id ~= BoundaryId then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 6 == CommandIndex then
      if 9 ~= Session.board.digState.topRow or Cell(Session.board, 8, 9).content.id ~= BoundaryId then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 0 ~= Match3MimosaFixtures.Count(Session.board, BoundaryId) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[1].progress or 8 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(Snapshots[1], Commands[1], Catalog, "spawned", "MimosaVine")
  CheckRollback(Snapshots[3], Commands[3], Catalog, "removed", "MimosaVine")
  CheckRollback(Snapshots[3], Commands[3], Catalog, "digAdvanced")
  local Retired = Snapshots[4]
  local RetiredAuthority = Match3Util.Encode(Retired)
  if Match3DirectionalCoverResolver.Apply(Retired, Catalog, {
    operation = "grow",
    r = 3,
    c = 7,
    id = FirstId,
    sourceRow = 3,
    sourceColumn = 7,
    sourceSlot = "content",
    sourceEntityId = FirstId
  }) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Retired) ~= RetiredAuthority then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Broken = Match3Util.Copy(Snapshots[3])
  Broken.digState.topRow = 5
  if Match3Failure.Try(Match3DirectionalCoverResolver.Check, Broken, Catalog) then
    return Match3Failure.Reject("\228\184\141\232\131\189\230\138\138\230\180\187\233\147\190\232\151\143\229\136\176\231\137\169\231\144\134\230\149\176\230\141\174\228\184\173\231\187\149\232\191\135\233\170\140\232\175\129")
  end
  for _, State in ipairs({
    0,
    10,
    20,
    30
  }) do
    local DirectionLevel = Match3Util.Copy(Level)
    for _, Position in ipairs({
      {3, 7},
      {8, 9},
      {10, 8}
    }) do
      Cell(DirectionLevel, Position[1], Position[2]).content = {type = "Animal", color = 6}
    end
    Cell(DirectionLevel, 5, 7).content = {
      type = "Mimosa",
      state = State,
      growthPolicy = "ValidSwapEndV1"
    }
    local DirectionBoard = Match3Session.New(DirectionLevel, Catalog):Snapshot()
    Grow(DirectionBoard, Catalog, 5, 7)
    local OwnerId = Cell(DirectionBoard, 5, 7).content.id
    if 2 ~= Match3MimosaFixtures.Count(DirectionBoard, OwnerId) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3BoardModel.Check(DirectionBoard, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if nil ~= Match3DirectionalCoverResolver.FindRetirementBlocker(DirectionBoard, Catalog, 5) ~= (0 == State) then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3DirectionalCoverResolver.FindRetirementBlocker(DirectionBoard, Catalog, 6).id ~= OwnerId then
      return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 0 == State then
      local RuleContext = Match3Context.New(DirectionBoard, Catalog)
      Match3DamageResolver.Apply(DirectionBoard, Catalog, RuleContext, RuleContext:Attack({
        {r = 3, c = 7}
      }, "match"), Match3DamageResolver.NewRuntime())
      if 1 ~= Match3MimosaFixtures.Count(DirectionBoard, OwnerId) or not not Cell(DirectionBoard, 3, 7).content then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Match3DirectionalCoverResolver.FindRetirementBlocker(DirectionBoard, Catalog, 5) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3DamageResolver.Apply(DirectionBoard, Catalog, RuleContext, RuleContext:Attack({
        {r = 4, c = 7}
      }, "item"), Match3DamageResolver.NewRuntime())
      if Match3DirectionalCoverResolver.FindRetirementBlocker(DirectionBoard, Catalog, 5) then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, Barrier in ipairs({
    "hole",
    "snow",
    "cover",
    "rope",
    "edge"
  }) do
    local BarrierBoard = Match3Util.Copy(Start)
    if "hole" == Barrier then
      Cell(BarrierBoard, 5, 7).hole, Cell(BarrierBoard, 5, 7).content = true, nil
    elseif "snow" == Barrier then
      Cell(BarrierBoard, 5, 7).content = Match3BoardModel.Entity(BarrierBoard, {type = "Snow", hp = 1})
    elseif "cover" == Barrier then
      Cell(BarrierBoard, 5, 7).cover = Match3BoardModel.Entity(BarrierBoard, {type = "Cage", hp = 1})
    elseif "rope" == Barrier then
      BarrierBoard.level.ropes = {
        [Match3BoardModel.Edge(4, 7, 5, 7)] = true
      }
    else
      BarrierBoard.edgeObstacles = {
        [Match3BoardModel.Edge(4, 7, 5, 7)] = {
          a = {r = 4, c = 7},
          b = {r = 5, c = 7},
          entity = Match3BoardModel.Entity(BarrierBoard, {type = "Icicle", hp = 1})
        }
      }
    end
    Grow(BarrierBoard, Catalog, 3, 7)
    if 1 ~= Match3MimosaFixtures.Count(BarrierBoard, FirstId) or not not Cell(BarrierBoard, 6, 7).cover then
      return Match3Failure.Reject(Barrier)
    end
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        MimosaVineRetract = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.6,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local After, Result = Match3CommandExecutor.Execute(Snapshots[3], Commands[3], Catalog)
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(After)
  local Replaced = Match3PresentationPlan.Build(After, Snapshots[3], Result.trace, Replacement, "ReplacedVines", 1)
  local Count = 0
  for _, Effect in ipairs(Replaced.effects) do
    if "MimosaVineRetract" == Effect.effectId then
      Count = Count + 1
      if "Match3.Effect.ColumnClear" ~= Effect.resource or 0.6 ~= Effect.duration or 0.5 ~= Effect.impact then
        return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Effect.size[1] ~= Replacement.Effects.MimosaVineRetract.DecorativeScale or Effect.size[2] ~= Replacement.Effects.MimosaVineRetract.DecorativeScale then
        return Match3Failure.Reject("\230\175\143\232\138\130\232\163\133\233\165\176\229\176\186\229\175\184=\228\184\128\230\160\188\195\151\231\190\142\230\156\175\229\128\141\231\142\135\239\188\140\228\184\141\230\138\138\229\141\149\232\138\130\230\148\185\230\136\144\230\149\180\229\136\151\233\128\187\232\190\145\232\140\131\229\155\180")
      end
    end
  end
  if 2 ~= Count or 1 ~= #Replaced.cameraTracks then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = {
    Effects = {}
  }
  for EffectId in pairs(Config.Effects) do
    Disabled.Effects[EffectId] = {bEnabled = false}
  end
  local Basic = Match3PresentationPlan.Build(After, Snapshots[3], Result.trace, Match3ConfigLoader.Load({LevelOverrides = Disabled}), "BaseVines", 1)
  if not (0 == #Basic.effects and #Basic.tracks > 0) or 1 ~= #Basic.cameraTracks or not (#Plans[1].effects > 0) then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(After) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigDirectionalCoverTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigDirectionalCoverTests)
