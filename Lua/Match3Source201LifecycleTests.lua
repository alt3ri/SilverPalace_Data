local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Source201Scenario = require(Match3ModulePath .. "Tests/Match3Source201Scenario")
local Match3Source201LifecycleTests = {}

local function CheckRollback(Before, Command, Catalog, FailureKind)
  local OriginalGoal = Catalog.Get("Goals", "ExitCollect")
  local FailureGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailureGoal.Count(Definition, Event)
    if "Route" == FailureKind and Event.kind == "routeRetracted" or "Shared" == FailureKind and Event.kind == "spawned" and Event.productionRuleId then
      bObserved = true
      return Match3Failure.Reject("ExpectedSource201" .. FailureKind .. "WriteFailure")
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "ExitCollect" == Id then
      return Match3Failure.Expose(FailureGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Original = Match3Util.Encode(Before)
  local Returned, Result = Match3CommandExecutor.Execute(Before, Command, FailureCatalog)
  if not bObserved or Result.ok or Returned ~= Before or Result.trace or 0 ~= #Result.events then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Original then
    return Match3Failure.Reject("\232\183\175\231\186\191\239\188\143\229\133\177\228\186\171\229\135\186\231\148\159\229\144\142\230\149\133\233\154\156\229\191\133\233\161\187\229\155\158\230\187\154\230\149\180\228\184\170\228\186\139\229\138\161")
  end
end

local function CheckPresentation(Board, Before, Result)
  local Original = Match3Util.Encode(Board)
  local ExitPositions, ExitCount = {}, 0
  for _, Event in ipairs(Result.events) do
    if Event.kind == "routeRetracted" then
      ExitPositions[Event.r .. "," .. Event.c] = true
      ExitCount = ExitCount + 1
    end
  end
  local Configurations = {
    Match3ConfigLoader.Load(),
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          MusicBoxRetract = {
            WidgetResourceId = "Match3.Effect.ColumnClear",
            DurationSeconds = 0.6,
            ImpactNormalizedTime = 0.5
          }
        }
      }
    }),
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          MusicBoxRetract = {bEnabled = false}
        }
      }
    })
  }
  for ConfigIndex, Configuration in ipairs(Configurations) do
    local Packet = Match3PresentationPlan.Build(Board, Before, Result.trace, Configuration, "Source201Config", 1)
    local RetractEffects = 0
    for _, Effect in ipairs(Packet.effects) do
      if "MusicBoxRetract" == Effect.effectId then
        RetractEffects = RetractEffects + 1
        local ExitKey = math.floor(Effect.position[2] + 0.5) .. "," .. math.floor(Effect.position[1] + 0.5)
        if not ExitPositions[ExitKey] then
          return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if Effect.size[1] ~= 0.55 or Effect.size[2] ~= 0.55 then
          return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 2 == ConfigIndex and ("Match3.Effect.ColumnClear" ~= Effect.resource or 0.6 ~= Effect.duration or 0.5 ~= Effect.impact) then
          return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
    if RetractEffects ~= (3 == ConfigIndex and 0 or ExitCount) or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Board) ~= Original then
      return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

function Match3Source201LifecycleTests.Run(Level, Catalog)
  if Level.id ~= "Source201" or 81 ~= #Level.cells or 6 ~= #Level.routes or 1 ~= #Level.goals then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Level.goals[1].kind ~= "ExitCollect" or 25 ~= Level.goals[1].count or 23 ~= Level.moves then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalLevel = Match3Util.Encode(Level)
  local Initial = Match3Session.New(Level, Catalog)
  if 0 ~= #Initial.board.sharedProductionState.births then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InitialState = Match3Util.Encode(Initial.board)
  if Initial:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }).ok then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Initial:Command({
    kind = "swap",
    r = 1,
    c = 4,
    tr = 1,
    tc = 6
  }).ok then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if InitialState ~= Match3Util.Encode(Initial.board) then
    return Match3Failure.Reject("\231\169\186\230\180\158\239\188\143\233\157\158\231\155\184\233\130\187\230\139\146\231\187\157\228\184\141\232\131\189\230\137\163\229\186\147\229\173\152\230\136\150\230\142\168\232\191\155\233\151\168\230\167\155")
  end
  local Game = Match3Source201Scenario.New(Level, Catalog)
  local RemovedPaper, RemovedBoxes, CollectedPods, PrefixPods, SharedPods, SharedLines, Rewards = 0, 0, 0, 0, 0, 0, 0
  local bRouteChecked, bSharedChecked, bPodPlanChecked = false, false, false
  while Game.board.status == "playing" do
    if not (#Game.board.commands < 100) then
      return Match3Failure.Reject("\230\157\165\230\186\144201\232\175\138\230\150\173\232\183\175\229\190\132\230\156\170\230\148\182\230\149\155")
    end
    local Command = Match3Source201Scenario.NextCommand(Game, Catalog)
    local Before = Game:Snapshot()
    local Result = Game:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local bSharedThisCommand, bRetractThisCommand, bPodThisCommand = false, false, false
    local PodBirthsThisCommand, LineBirthsThisCommand = 0, 0
    for _, Event in ipairs(Result.events) do
      RemovedPaper = RemovedPaper + (Event.kind == "routeRetracted" and Event.type == "MusicBox" and 1 or 0)
      RemovedBoxes = RemovedBoxes + (Event.kind == "removed" and Event.type == "MusicBox" and 1 or 0)
      CollectedPods = CollectedPods + (Event.kind == "collected" and Event.type == "Pod" and 1 or 0)
      if Event.kind == "spawned" and Event.type == "Pod" then
        if Event.productionRuleId then
          if Event.productionRuleId ~= "PodQuota" then
            return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          SharedPods, PodBirthsThisCommand = SharedPods + 1, PodBirthsThisCommand + 1
          bPodThisCommand = true
        else
          PrefixPods = PrefixPods + 1
        end
      elseif Event.kind == "spawned" and Event.productionRuleId == "LineVQuota" then
        SharedLines, LineBirthsThisCommand = SharedLines + 1, LineBirthsThisCommand + 1
      end
      bSharedThisCommand = bSharedThisCommand or Event.kind == "spawned" and Event.productionRuleId ~= nil
      bRetractThisCommand = bRetractThisCommand or Event.kind == "routeRetracted"
    end
    for _, Record in ipairs(Result.trace.Records) do
      if Record.Kind == "reward" then
        Rewards = Rewards + 1
      end
      if Record.Kind == "retractRoute" and (not Record.Details.ExitTarget or 1 ~= #Record.Changes or not not Record.Changes[1].After) then
        return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    if not (PodBirthsThisCommand <= 3) or not (LineBirthsThisCommand <= 1) then
      return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Game.board.sharedProductionState.elapsedSwaps ~= math.min(#Game.board.commands, 3) then
      return Match3Failure.Reject("\231\129\171\231\174\173\228\184\142\229\165\150\229\138\177\228\184\141\230\142\168\232\191\155\228\186\164\230\141\162\233\151\168\230\167\155")
    end
    if #Game.board.commands <= 3 and 0 ~= Game.board.sharedProductionState.rules.LineVQuota.produced then
      return Match3Failure.Reject("\230\151\160\231\169\186\230\167\189\229\176\177\228\184\141\232\131\189\230\143\144\229\137\141\229\141\160\233\162\157\229\186\166")
    end
    if bRetractThisCommand and not bRouteChecked then
      CheckPresentation(Game.board, Before, Result)
      CheckRollback(Before, Command, Catalog, "Route")
      local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
      if not Unrecorded.ok or Unrecorded.trace or Match3Util.Encode(WithoutTrace) ~= Match3Util.Encode(Game.board) then
        return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bRouteChecked = true
    end
    if bSharedThisCommand and not bSharedChecked then
      CheckRollback(Before, Command, Catalog, "Shared")
      bSharedChecked = true
    end
    if bPodThisCommand and not bPodPlanChecked then
      local Packet = Match3PresentationPlan.Build(Game.board, Before, Result.trace, Match3ConfigLoader.Load(), "Source201Pod", 1)
      if not (#Packet.tracks > 0) or Packet.toRevision ~= Game.board.revision then
        return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      bPodPlanChecked = true
    end
  end
  if Game.board.status ~= "won" or 25 ~= Game.board.goals[1].progress or 25 ~= CollectedPods then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 40 ~= RemovedPaper or 6 ~= RemovedBoxes then
    return Match3Failure.Reject("46\232\138\130\229\191\133\233\161\187\231\148\17740\231\186\184\229\184\166\233\128\128\229\135\186\229\146\1406\231\155\146\228\189\147\231\167\187\233\153\164\230\158\132\230\136\144")
  end
  if 15 ~= PrefixPods or 5 ~= SharedPods or 2 ~= SharedLines then
    return Match3Failure.Reject("\229\174\158\233\153\133\229\135\186\229\143\163\231\155\174\230\160\135\230\157\165\232\135\170\229\136\157\229\167\1395\239\188\139\230\156\137\233\153\14415\239\188\139\229\133\177\228\186\1715")
  end
  if 5 ~= Game.board.sharedProductionState.rules.PodQuota.produced or 2 ~= Game.board.sharedProductionState.rules.LineVQuota.produced then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (0 == Game.board.moves and Game.board.score >= 2000) or not (Rewards > 0) then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (bRouteChecked and bSharedChecked) or not bPodPlanChecked then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Game.board), Catalog):Snapshot()) ~= Match3Util.Encode(Game:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Level) ~= OriginalLevel then
    return Match3Failure.Reject("Tests/Match3Source201LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Report = {
    commands = #Game.board.commands,
    paperSegments = RemovedPaper,
    boxes = RemovedBoxes,
    collectedPods = CollectedPods,
    finitePods = PrefixPods,
    sharedPods = SharedPods,
    sharedLines = SharedLines,
    rewardRecords = Rewards,
    status = Game.board.status,
    diagnosticRocketStock = 200,
    actualPackage = false
  }
  return Report
end

return Match3Failure.Expose(Match3Source201LifecycleTests)
