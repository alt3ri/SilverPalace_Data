local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3InitializationResolver = require(Match3ModulePath .. "Core/Match3InitializationResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3DigInitializationTests = {}
local Positions = {
  {9, 9},
  {4, 1},
  {10, 3},
  {13, 9},
  {13, 1},
  {17, 6}
}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Hammer(Position)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = Position[1],
    c = Position[2]
  }
  return Command
end

local function NodeCount(Packet, EntityId)
  local Count = 0
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == EntityId then
      Count = Count + 1
    end
  end
  return Count
end

local function CheckRollback(Before, Command, Catalog, EventKind)
  local GoalRule = Catalog.Get("Goals", "Rescue")
  local FailingGoalRule = Match3Util.Copy(GoalRule)
  local bObserved = false
  
  function FailingGoalRule.Count(Definition, Event)
    if Event.kind == EventKind then
      bObserved = true
      return Match3Failure.Reject("ExpectedDigInitializationRollback:" .. EventKind)
    end
    return GoalRule.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "Rescue" == Id then
      return Match3Failure.Expose(FailingGoalRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Authority = Match3Util.Encode(Before)
  local RolledBack, Result = Match3CommandExecutor.Execute(Before, Command, FailureCatalog)
  if not bObserved or Result.ok or Result.trace or 0 ~= #Result.events or RolledBack ~= Before then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Result.reason:find("ExpectedDigInitializationRollback:" .. EventKind, 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Authority then
    return Match3Failure.Reject("\230\181\183\230\180\139\229\136\157\229\167\139\229\140\150\232\186\171\228\187\189/\233\154\143\230\156\186/\229\142\134\229\143\178/\229\186\147\229\173\152\229\146\140\233\149\156\229\164\180\229\191\133\233\161\187\230\149\180\228\189\147\229\155\158\230\187\154")
  end
end

local function Unreachable(Level)
  local UnreachableLevel = Match3Util.Copy(Level)
  UnreachableLevel.rows = 18
  for ColumnIndex = 1, 9 do
    UnreachableLevel.cells[153 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = ColumnIndex % 6 + 1
      }
    }
  end
  UnreachableLevel.digMode.stages = {
    {
      topRow = 1,
      gates = {
        {
          r = 9,
          c = 9,
          slot = "content"
        }
      }
    },
    {
      topRow = 10,
      gates = {}
    }
  }
  return UnreachableLevel
end

function Match3DigInitializationTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigSeaFlagDemo")
  local Original = Match3Util.Encode(Level)
  local DefinitionRule = Catalog.Get("Mechanisms", "DigWindow")
  DefinitionRule.Validate(Level, Catalog)
  for _, Policy in ipairs({
    false,
    "PerWindow",
    ""
  }) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.digMode.initializationPolicy = Policy or nil
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\230\156\170\233\128\137\230\139\169/\233\148\153\232\175\175\229\136\157\229\167\139\229\140\150\231\173\150\231\149\165\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local NoFootprint = Match3Util.Copy(Level)
  NoFootprint.digMode.footprintPolicy = nil
  if Match3Failure.Try(Match3Session.New, NoFootprint, Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local UndeclaredRule = Match3Util.Copy(Catalog.Get("Mechanisms", "SeaFlag"))
  UndeclaredRule.digInitializationPolicy = nil
  local UndeclaredCatalog = setmetatable({}, {__index = Catalog})
  
  function UndeclaredCatalog.Get(Category, Id)
    if "Mechanisms" == Category and "SeaFlag" == Id then
      return UndeclaredRule
    end
    return Catalog.Get(Category, Id)
  end
  
  if Match3Failure.Try(Match3Session.New, Level, UndeclaredCatalog) then
    return Match3Failure.Reject("\228\184\141\233\187\152\232\174\164\230\142\136\230\157\131\228\187\187\228\189\149\230\150\176\229\136\157\229\167\139\229\140\150\230\156\186\229\136\182\232\183\168\231\170\151")
  end
  local UnreachableLevel = Unreachable(Level)
  DefinitionRule.Validate(UnreachableLevel, Catalog)
  if Match3Footprint.CanFullyReveal(UnreachableLevel, 9, {rows = 2}) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Raw = Match3BoardModel.New(UnreachableLevel)
  local RawAuthority = Match3Util.Encode(Raw)
  local bApplied, Reason = Match3Failure.Try(Match3InitializationResolver.Apply, Raw, Catalog)
  if bApplied or not Reason:find("\229\174\140\230\149\180\229\144\136\230\179\149\229\128\153\233\128\137\228\184\141\232\182\179", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Raw) ~= RawAuthority then
    return Match3Failure.Reject("\228\184\141\229\143\175\232\190\190\229\128\153\233\128\137\229\164\177\232\180\165\228\184\141\232\131\189\230\142\168\232\191\155\232\176\131\231\148\168\232\128\133\232\186\171\228\187\189/\233\154\143\230\156\186/\229\136\157\229\167\139\229\140\150\229\142\134\229\143\178")
  end
  local PartialPacking = Match3Util.Copy(UnreachableLevel)
  PartialPacking.initializers[1].groups[1].count = 1
  local Packed = Match3InitializationResolver.Apply(Match3BoardModel.New(PartialPacking), Catalog)
  for _, Head in ipairs(Packed.initializationResults[1].heads) do
    if Head.type == "SeaPenguin" and 9 == Head.r then
      return Match3Failure.Reject("\229\173\152\229\156\168\229\143\175\232\190\190\229\128\153\233\128\137\230\151\182\229\191\133\233\161\187\232\191\135\230\187\164\228\184\141\229\143\175\232\190\190\229\128\153\233\128\137\232\128\140\233\157\158\228\184\128\229\190\139\230\139\146\231\187\157")
    end
  end
  local BypassRule = Match3Util.Copy(Catalog.Get("Mechanisms", "SeaFlag"))
  local bPlannerCalled = false
  
  function BypassRule.BuildInitialization(Layout, Definition, LocalCatalog, RandomState)
    bPlannerCalled = true
    Match3Random.Index(RandomState, 100)
    local Requests = {
      {
        r = 3,
        c = 1,
        entity = {type = "SeaPenguin"}
      },
      {
        r = 9,
        c = 3,
        entity = {type = "SeaPenguin"}
      }
    }
    return Requests
  end
  
  local BypassCatalog = setmetatable({}, {__index = Catalog})
  
  function BypassCatalog.Get(Category, Id)
    if "Mechanisms" == Category and "SeaFlag" == Id then
      return Match3Failure.Expose(BypassRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  bApplied, Reason = Match3Failure.Try(Match3InitializationResolver.Apply, Raw, BypassCatalog)
  if not bPlannerCalled or bApplied or not Reason:find("\230\137\128\230\156\137\233\152\182\230\174\181\229\157\135\230\151\160\230\179\149\229\174\140\230\149\180\230\152\190\233\156\178", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Raw) ~= RawAuthority then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Session = Match3Session.New(Level, Catalog)
  local Start = Session:Snapshot()
  if Match3Util.Encode(Level) ~= Original or not Match3Util.Equal(Start, Match3Session.New(Level, Catalog):Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local History = Match3Util.Encode(Start.initializationResults)
  if 4 ~= Start.initializationResults[1].count or Start.moves ~= Level.moves or 0 ~= Start.revision then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Start.score or 0 ~= #Start.commands or 0 ~= Start.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Footprint.Check(Start, Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local PartialId = Cell(Start, 9, 3).underlay.id
  local SealId = Cell(Start, 12, 1).underlay.id
  local BearId = Cell(Start, 15, 6).underlay.id
  local HiddenBear = Match3Util.Encode(Cell(Start, 15, 6).underlay)
  if Match3Footprint.IsFullyActive(Start, 9, 3, "underlay", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local InitialPacket = Match3PresentationPlan.Build(Start, nil, nil, Config, "DigInitialization", 0)
  if 1 ~= NodeCount(InitialPacket, PartialId) or 0 ~= NodeCount(InitialPacket, SealId) or 0 ~= NodeCount(InitialPacket, BearId) then
    return Match3Failure.Reject("\229\141\138\233\156\178\229\164\180\229\143\175\230\152\190\231\164\186\239\188\155\233\154\144\232\151\143\230\181\183\232\177\185/\230\181\183\231\134\138\228\184\141\229\190\151\230\143\144\229\137\141\233\128\160\232\138\130\231\130\185")
  end
  if Session:Command(Hammer({10, 3})).ok or not Match3Util.Equal(Session:Snapshot(), Start) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeRescue
  for CommandIndex, Position in ipairs(Positions) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Hammer(Position))
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if Match3Util.Encode(Session.board.initializationResults) ~= History then
      return Match3Failure.Reject("\230\187\154\229\177\143\228\184\141\233\135\141\232\183\145\229\136\157\229\167\139\229\140\150/\230\148\185\229\142\134\229\143\178")
    end
    if Session.board.items.Hammer ~= Level.items.Hammer - CommandIndex then
      return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.moves ~= (Session.board.status == "won" and 0 or Level.moves) then
      return Match3Failure.Reject("\233\129\147\229\133\183\228\184\141\230\137\163\230\173\165\239\188\140\232\131\156\229\136\169\229\144\142\229\137\169\228\189\153\230\173\165\230\149\176\228\187\141\230\140\137\230\151\162\230\156\137\229\165\150\229\138\177\230\181\129\231\168\139\232\189\172\230\141\162")
    end
    if not Match3Footprint.Check(Session.board, Catalog) then
      return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Hammer(Position), Catalog, false)
    if not UnrecordedResult.ok or UnrecordedResult.trace or not Match3Util.Equal(Unrecorded, Session.board) then
      return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "DigInitialization", CommandIndex)
    if 1 == CommandIndex then
      if 1 ~= Session.board.digState.topRow or not not Cell(Session.board, 9, 9).content.type:find("Snow") then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 3 ~= Match3Footprint.FindRetirementBlocker(Session.board, Catalog, 5).r then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      BeforeRescue = Session:Snapshot()
    elseif 2 == CommandIndex then
      if 5 ~= Session.board.digState.topRow or 1 ~= Session.board.goals[1].progress then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Cell(Session.board, 9, 3).underlay.id ~= PartialId or Cell(Session.board, 12, 1).underlay.id ~= SealId then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Match3Util.Encode(Cell(Session.board, 15, 6).underlay) ~= HiddenBear then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 0 ~= NodeCount(Packet, BearId) or 1 ~= NodeCount(Packet, SealId) then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= #Packet.cameraTracks then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == CommandIndex then
      if 2 ~= Session.board.goals[1].progress or not not Cell(Session.board, 9, 3).underlay then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local RescueCount = 0
      for _, Effect in ipairs(Packet.effects) do
        if Effect.effectId == "SeaPenguinRescue" then
          RescueCount = RescueCount + 1
          if 1 ~= Effect.size[1] or 2 ~= Effect.size[2] then
            return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        end
      end
      if 1 ~= RescueCount then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 4 == CommandIndex then
      if 9 ~= Session.board.digState.topRow or Cell(Session.board, 15, 6).underlay.id ~= BearId then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= NodeCount(Packet, BearId) or 1 ~= #Packet.cameraTracks then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if Session.board.status ~= "won" or 2 ~= Session.board.goals[1].progress or 1 ~= Session.board.goals[2].progress or 1 ~= Session.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckRollback(BeforeRescue, Hammer(Positions[2]), Catalog, "rescued")
  CheckRollback(BeforeRescue, Hammer(Positions[2]), Catalog, "digAdvanced")
  local NoIce = Match3Util.Copy(Level)
  for _, Position in ipairs({
    {4, 1},
    {10, 3},
    {17, 6}
  }) do
    Cell(NoIce, Position[1], Position[2]).ground = nil
  end
  local NoIceSession = Match3Session.New(NoIce, Catalog)
  if 1 ~= NoIceSession.board.goals[1].progress or 0 ~= NoIceSession.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Cell(NoIceSession.board, 9, 3).underlay or not Cell(NoIceSession.board, 15, 6).underlay then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeReveal = NoIceSession:Snapshot()
  local RevealResult = NoIceSession:Command(Hammer(Positions[1]))
  if not RevealResult.ok or 5 ~= NoIceSession.board.digState.topRow or 2 ~= NoIceSession.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RevealPlan = Match3PresentationPlan.Build(NoIceSession.board, BeforeReveal, RevealResult.trace, Config, "RevealRescue", 1)
  local RevealEffects = 0
  for _, Effect in ipairs(RevealPlan.effects) do
    if Effect.effectId == "SeaPenguinRescue" then
      RevealEffects = RevealEffects + 1
      if not (Effect.delay >= RevealPlan.cameraTracks[1].delay) then
        return Match3Failure.Reject("\230\149\145\230\143\180\228\184\141\229\190\151\230\151\169\228\186\142\229\174\158\233\153\133\230\152\190\233\156\178")
      end
    end
  end
  if 1 ~= RevealEffects or 0 ~= NoIceSession.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not NoIceSession:Command(Hammer(Positions[4])).ok or 1 ~= NoIceSession.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not NoIceSession:Command(Hammer(Positions[5])).ok or NoIceSession.board.status ~= "won" then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(NoIceSession.board), Catalog):Snapshot(), NoIceSession:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ReplacementConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        SeaPenguinRescue = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.6,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local Before = BeforeRescue
  local After, Result = Match3CommandExecutor.Execute(Before, Hammer(Positions[2]), Catalog)
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(After)
  local Replaced = Match3PresentationPlan.Build(After, Before, Result.trace, ReplacementConfig, "ReplacedRescue", 1)
  local Replacements = 0
  for _, Effect in ipairs(Replaced.effects) do
    if Effect.effectId == "SeaPenguinRescue" then
      Replacements = Replacements + 1
      if "Match3.Effect.ColumnClear" ~= Effect.resource or 0.6 ~= Effect.duration or 0.5 ~= Effect.impact then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= Effect.size[1] or 2 ~= Effect.size[2] then
        return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if 1 ~= Replacements or Match3Util.Encode(After) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local NoDecoration = {
    Effects = {}
  }
  for EffectId in pairs(Config.Effects) do
    NoDecoration.Effects[EffectId] = {bEnabled = false}
  end
  local BasePlan = Match3PresentationPlan.Build(After, Before, Result.trace, Match3ConfigLoader.Load({LevelOverrides = NoDecoration}), "BaseRescue", 1)
  if not (0 == #BasePlan.effects and #BasePlan.tracks > 0) or 1 ~= #BasePlan.cameraTracks then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(After) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigInitializationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3DigInitializationTests)
