local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3RoostDemoLevel = require(Match3ModulePath .. "Data/Match3RoostDemoLevel")
local Match3RoostPresentationTests = {}

local function WithRoostRule(Catalog, RoostRule)
  local TestCatalog = setmetatable({}, {__index = Catalog})
  
  function TestCatalog.Get(Category, FeatureId)
    if "Entities" == Category and "Roost" == FeatureId then
      return RoostRule
    end
    return Catalog.Get(Category, FeatureId)
  end
  
  return Match3Failure.Expose(TestCatalog)
end

local function EffectsOf(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3RoostPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3RoostDemoLevel, Catalog)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  local SourceId = Session.board.cells[25].content.id
  local Packet, Previous, Result
  for HitIndex = 1, 3 do
    Previous = Session:Snapshot()
    Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    Packet = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Config, "roost", HitIndex)
    if 1 ~= #EffectsOf(Packet, "RoostCharge") then
      return Match3Failure.Reject("\230\175\143\228\184\170\231\139\172\231\171\139\230\156\137\230\149\136\230\148\187\229\135\187\230\129\176\229\165\189\228\184\128\228\184\170\232\147\132\231\167\175\229\143\141\233\166\136")
    end
    if HitIndex < 3 then
      if 0 ~= #EffectsOf(Packet, "RoostHatch") or 0 ~= #EffectsOf(Packet, "RoostConvert") then
        return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Session.board.cells[25].content.hp ~= 3 - HitIndex then
        return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local Authority = Match3Util.Encode(Session.board)
  local Hatches, Conversions = EffectsOf(Packet, "RoostHatch"), EffectsOf(Packet, "RoostConvert")
  if 1 ~= #Hatches or 3 ~= #Conversions then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= Session.board.cells[25].content.hp or not not Session.board.cells[25].content.ready then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ExpectedPositions = {
    "0.5,0.5",
    "2.5,1.5",
    "4.5,2.5"
  }
  local SourceReadyTime = 0
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == SourceId then
      for _, Track in ipairs(Packet.tracks) do
        if Track.id == Node.id then
          SourceReadyTime = math.max(SourceReadyTime, Track.delay + Track.duration)
        end
      end
    end
  end
  SourceReadyTime = math.max(SourceReadyTime, Hatches[1].delay + Hatches[1].duration)
  for TargetIndex, Effect in ipairs(Conversions) do
    if Effect.position[1] .. "," .. Effect.position[2] ~= ExpectedPositions[TargetIndex] then
      return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 ~= Effect.size[1] or 1 ~= Effect.size[2] then
      return Match3Failure.Reject("\231\166\187\230\149\163\231\155\174\230\160\135\228\184\141\232\131\189\231\148\187\229\164\167\231\159\169\229\189\162\232\166\134\231\155\150\228\184\173\233\151\180\233\155\170\229\157\151")
    end
    if not (SourceReadyTime <= Effect.delay + 1.0E-6) then
      return Match3Failure.Reject("\231\155\174\230\160\135\229\191\133\233\161\187\231\173\137\229\190\133\230\157\165\230\186\144\229\173\181\229\140\150\228\184\142\229\164\141\228\189\141\232\189\168\233\129\147\230\148\182\230\157\159")
    end
  end
  if 6 ~= Session.board.cells[7].content.color then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[14].content.special ~= "Bomb" or 2 ~= Session.board.cells[14].content.color then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= Session.board.cells[21].content.color or Session.board.cells[21].cover.type ~= "Cage" then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot()) ~= Authority then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        RoostConvert = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.8,
          ImpactNormalizedTime = 0.7
        }
      }
    }
  })
  local ReplacedPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Replacement, "replace", 1)
  for _, Effect in ipairs(EffectsOf(ReplacedPacket, "RoostConvert")) do
    if "Match3.Effect.ColumnClear" ~= Effect.resource or Effect.duration ~= 0.8 or 0.7 ~= Effect.impact then
      return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local DisabledEffectsConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        RoostCharge = {bEnabled = false},
        RoostHatch = {bEnabled = false},
        RoostConvert = {bEnabled = false},
        RoostFlight = {bEnabled = false}
      }
    }
  })
  local ZeroBudgetConfig, ZeroDensityConfig = Match3Util.Copy(Config), Match3Util.Copy(Config)
  ZeroBudgetConfig.MaxEffectInstances, ZeroDensityConfig.DecorationDensity = 0, 0
  for _, DisabledConfig in ipairs({
    DisabledEffectsConfig,
    ZeroBudgetConfig,
    ZeroDensityConfig
  }) do
    local DisabledPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, DisabledConfig, "off", 1)
    if 0 ~= #EffectsOf(DisabledPacket, "RoostCharge") or 0 ~= #EffectsOf(DisabledPacket, "RoostHatch") or 0 ~= #EffectsOf(DisabledPacket, "RoostConvert") then
      return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (#DisabledPacket.tracks > 0) or not (DisabledPacket.duration > 0) then
      return Match3Failure.Reject("\229\133\179\233\151\173\232\163\133\233\165\176\228\187\141\230\156\137\229\159\186\231\161\128\231\138\182\230\128\129\229\136\135\230\141\162")
    end
    if Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Placement in ipairs({
    "AttackTraceArea",
    "AttackTraceCells",
    "EntityFootprint"
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {
        Effects = {
          RoostConvert = {Placement = Placement}
        }
      }
    }) then
      return Match3Failure.Reject("\233\184\161\231\170\157\230\159\147\233\187\132\231\187\145\229\174\154\229\191\133\233\161\187\230\139\146\231\187\157\233\157\158ActionTraceCells\229\174\154\228\189\141")
    end
  end
  local LegacyRule = Match3Util.Copy(Catalog.Get("Entities", "Roost"))
  
  function LegacyRule.Stable(RuleContext, Entity, Cell)
    local Requests = {}
    if Entity.ready then
      Requests = require(Match3ModulePath .. "Rules/Abilities/Match3ThrowAbilityRule").Build(RuleContext, Entity.throwCount or 3, 6)
      Requests[#Requests + 1] = {
        kind = "reset",
        r = Cell.r,
        c = Cell.c,
        hp = 3,
        ready = false
      }
    end
    return Requests
  end
  
  local LegacyCatalog = WithRoostRule(Catalog, LegacyRule)
  local NoTargetLevel = Match3Util.Copy(Match3RoostDemoLevel)
  for _, CellIndex in ipairs({
    1,
    10,
    19
  }) do
    NoTargetLevel.cells[CellIndex].content = {type = "Snow", hp = 5}
  end
  NoTargetLevel.cells[25].content.hp = 1
  local PartialLevel = Match3Util.Copy(NoTargetLevel)
  PartialLevel.cells[1].content = {type = "Animal", color = 1}
  local PairLevel = Match3Util.Copy(Match3RoostDemoLevel)
  PairLevel.cells[25].content.hp = 1
  PairLevel.cells[32].content = {
    type = "Roost",
    hp = 1,
    throwCount = 3
  }
  for _, Level in ipairs({
    Match3RoostDemoLevel,
    NoTargetLevel,
    PartialLevel,
    PairLevel
  }) do
    local Current = Match3Session.New(Level, Catalog)
    local Legacy = Match3Session.New(Level, LegacyCatalog)
    local TestCommand = Level == PairLevel and {
      kind = "item",
      item = "RocketV",
      r = 1,
      c = 4
    } or Command
    for CommandIndex = 1, 3 do
      local Before = Current:Snapshot()
      local CurrentResult = Current:Command(TestCommand)
      local LegacyResult = Legacy:Command(TestCommand)
      if not CurrentResult.ok or not LegacyResult.ok then
        return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Match3Util.Encode(Current:Snapshot()) ~= Match3Util.Encode(Legacy:Snapshot()) then
        return Match3Failure.Reject("\230\157\165\230\186\144\229\164\141\228\189\141\233\135\141\230\142\146\228\184\141\232\131\189\230\148\185\229\143\152\229\183\178\230\156\137\230\157\131\229\168\129\231\187\147\230\158\156/\228\186\139\228\187\182\233\161\186\229\186\143")
      end
      if 1 == CommandIndex and (Level == NoTargetLevel or Level == PartialLevel) then
        local TestPacket = Match3PresentationPlan.Build(Current.board, Before, CurrentResult.trace, Config, "few", 1)
        if 1 ~= #EffectsOf(TestPacket, "RoostHatch") then
          return Match3Failure.Reject("\233\155\182/\229\176\145\231\155\174\230\160\135\228\187\141\230\156\137\231\156\159\229\174\158\229\173\181\229\140\150")
        end
        if #EffectsOf(TestPacket, "RoostConvert") ~= (Level == PartialLevel and 1 or 0) then
          return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  local WithoutTrace = Match3Session.New(Match3RoostDemoLevel, Catalog)
  for HitIndex = 1, 3 do
    local TraceBoard, TraceResult = Match3CommandExecutor.Execute(WithoutTrace.board, Command, Catalog, false)
    if not TraceResult.ok or not not TraceResult.trace then
      return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    WithoutTrace.board = TraceBoard
  end
  if Match3Util.Encode(WithoutTrace.board) ~= Authority then
    return Match3Failure.Reject("\229\133\179Trace\228\184\141\229\189\177\229\147\141\233\184\161\231\170\157\233\128\137\231\130\185/\229\164\141\228\189\141/\233\154\143\230\156\186")
  end
  local FaultyRule = Match3Util.Copy(Catalog.Get("Entities", "Roost"))
  
  function FaultyRule.Stable(RuleContext, Entity, Cell)
    local Requests = Catalog.Get("Entities", "Roost").Stable(RuleContext, Entity, Cell)
    if Requests[2] then
      Requests[2].r = 0
    end
    return Requests
  end
  
  local BeforeFailure = Match3Session.New(PartialLevel, Catalog):Snapshot()
  local FailureBytes = Match3Util.Encode(BeforeFailure)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(BeforeFailure, Command, WithRoostRule(Catalog, FaultyRule))
  if Failed.ok or Failed.trace or FailedBoard ~= BeforeFailure then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(BeforeFailure) ~= FailureBytes then
    return Match3Failure.Reject("Tests/Match3RoostPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3RoostPresentationTests)
