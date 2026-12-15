local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Source239LifecycleTests = {}

local function CountExplosions(Trace)
  local Count = 0
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" and Record.Details.BindingId == "SunFlask" then
      if not (Record.Details.ParentAttackId and Record.Details.EntityId) or not Record.Details.Origin then
        return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Count = Count + 1
    end
  end
  return Count
end

function Match3Source239LifecycleTests.Run(Level, Catalog)
  if Level.id ~= "Source239" or 81 ~= #Level.cells or 1 ~= #Level.goals then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalData = Match3Util.Encode(Level)
  local Game = Match3Session.New(Level, Catalog)
  local Counts, TotalBottleHp, IceCount, IceLayers = {}, 0, 0, 0
  for _, Cell in ipairs(Game.board.cells) do
    if Cell.content then
      Counts[Cell.content.type] = (Counts[Cell.content.type] or 0) + 1
      if Cell.content.type == "SunFlask" then
        if Cell.content.movementPolicy ~= "Fixed" or Cell.content.collectCount ~= nil then
          return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        TotalBottleHp = TotalBottleHp + Cell.content.hp
      end
    end
    if Cell.ground then
      if Cell.ground.type ~= "Ice" or 3 ~= Cell.ground.hp then
        return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      IceCount, IceLayers = IceCount + 1, IceLayers + Cell.ground.hp
    end
  end
  if 12 ~= Counts.SunFlask or 4 ~= Counts.Cupboard or 12 ~= Counts.Body or 8 ~= Counts.Snow then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 34 ~= TotalBottleHp or 66 ~= IceCount or 198 ~= IceLayers then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Level.goals[1].kind ~= "LayerClear" or Level.goals[1].type ~= "Ice" or 198 ~= Level.goals[1].count then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local MissingAudits = 0
  for _, Audit in ipairs(Level.source.entityAudit) do
    if "SunFlask" == Audit.sourceType then
      if Audit.policy ~= "MissingSingleFixedV1" or nil ~= Audit.raw.collectCount then
        return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 1 ~= Audit.goalUnits or nil ~= Audit.normalized.collectCount then
        return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      MissingAudits = MissingAudits + 1
    end
  end
  if 12 ~= MissingAudits then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InitialState = Match3Util.Encode(Game.board)
  if Game:Command({
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 9
  }).ok then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Game.board) ~= InitialState then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Hammer = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }
  local Hit = Game:Command(Hammer)
  if not Hit.ok or 0 ~= CountExplosions(Hit.trace) then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Game.board.cells[1].content.hp or 2 ~= Game.board.cells[1].ground.hp then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Game.board.goals[1].progress or 20 ~= Game.board.score then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeExplosion = Game:Snapshot()
  local Explosion = Game:Command(Hammer)
  if not Explosion.ok or 1 ~= CountExplosions(Explosion.trace) then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Game.board.moves ~= Level.moves or Game.board.items.Hammer ~= Level.items.Hammer - 2 then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Game.board.cells[1].ground or 6 ~= Game.board.goals[1].progress or 110 ~= Game.board.score then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SemanticState = Match3Util.Encode(Game.board)
  local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(BeforeExplosion, Hammer, Catalog, false)
  if not Unrecorded.ok or Unrecorded.trace or Match3Util.Encode(WithoutTrace) ~= SemanticState then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Configurations = {
    Match3ConfigLoader.Load(),
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          SunFlaskExplosion = {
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
          SunFlaskExplosion = {bEnabled = false}
        }
      }
    })
  }
  for ConfigIndex, Configuration in ipairs(Configurations) do
    local Packet = Match3PresentationPlan.Build(Game.board, BeforeExplosion, Explosion.trace, Configuration, "source239", 1)
    local Effects = 0
    for _, Effect in ipairs(Packet.effects) do
      if "SunFlaskExplosion" == Effect.effectId then
        Effects = Effects + 1
        if not (math.abs(Effect.size[1] - 2.16) < 1.0E-6) or not (math.abs(Effect.size[2] - 2.16) < 1.0E-6) then
          return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 1 ~= Effect.position[1] or 1 ~= Effect.position[2] then
          return Match3Failure.Reject("2\195\1512\229\140\186\229\159\159\228\184\173\229\191\131\228\184\141\230\152\175\230\157\165\230\186\144\229\141\149\230\160\188\228\184\173\229\191\131")
        end
        if 2 == ConfigIndex and (0.6 ~= Effect.duration or 0.5 ~= Effect.impact) then
          return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
    if Effects ~= (3 == ConfigIndex and 0 or 1) or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Game.board) ~= SemanticState then
      return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local bExploded = false
  local OriginalRule = Catalog.Get("Entities", "SunFlask")
  local ObservedRule = Match3Util.Copy(OriginalRule)
  
  function ObservedRule.Hit(RuleContext, Entity, Cell, HitRequest)
    local Outcome = OriginalRule.Hit(RuleContext, Entity, Cell, HitRequest)
    bExploded = bExploded or Outcome.remove
    return Outcome
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "SunFlask" == Id then
      return Match3Failure.Expose(ObservedRule)
    end
    if "Mechanisms" == Category and "Collector" == Id and bExploded then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\230\157\165\230\186\144239\231\136\134\231\130\184\229\144\142\233\135\141\229\138\155\230\149\133\233\154\156")
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalBefore = Match3Util.Encode(BeforeExplosion)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(BeforeExplosion, Hammer, FailingCatalog)
  if not bExploded or Failed.ok or Failed.trace or FailedBoard ~= BeforeExplosion then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(BeforeExplosion) ~= OriginalBefore then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Game.board), Catalog):Snapshot()) ~= Match3Util.Encode(Game:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DiagnosticLevel = Match3Util.Copy(Level)
  DiagnosticLevel.items.Hammer = 250
  local Closure = Match3Session.New(DiagnosticLevel, Catalog)
  local Commands, DamageLayers, RemovedIce, BottleExplosions, RemovedBottles = 0, 0, 0, 0, 0
  while Closure.board.status == "playing" do
    local Target
    for _, Cell in ipairs(Closure.board.cells) do
      if Cell.ground and Cell.ground.type == "Ice" then
        Target = Cell
        break
      end
    end
    if not Target then
      return Match3Failure.Reject("\231\156\159\229\174\158\229\134\176\229\177\130\229\133\168\233\131\168\233\128\128\229\135\186\229\144\142\229\191\133\233\161\187\230\187\161\232\182\179\229\148\175\228\184\128\231\155\174\230\160\135")
    end
    Commands = Commands + 1
    if not (Commands <= 198) then
      return Match3Failure.Reject("\233\128\144\230\160\188\233\148\164\229\135\187\230\156\170\230\140\137\229\174\158\233\153\133\229\177\130\230\149\176\230\148\182\230\149\155")
    end
    local Result = Closure:Command({
      kind = "item",
      item = "Hammer",
      r = Target.r,
      c = Target.c
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    BottleExplosions = BottleExplosions + CountExplosions(Result.trace)
    for _, Event in ipairs(Result.events) do
      if Event.type == "Ice" then
        DamageLayers = DamageLayers + (Event.kind == "damaged" and Event.amount or 0)
        RemovedIce = RemovedIce + (Event.kind == "removed" and 1 or 0)
      elseif Event.type == "SunFlask" and Event.kind == "removed" then
        RemovedBottles = RemovedBottles + 1
      end
    end
  end
  if Closure.board.status ~= "won" or 198 ~= Closure.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 198 ~= DamageLayers or 66 ~= RemovedIce or 12 ~= RemovedBottles or 12 ~= BottleExplosions then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Closure.board), Catalog):Snapshot()) ~= Match3Util.Encode(Closure:Snapshot()) then
    return Match3Failure.Reject("Tests/Match3Source239LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Level) ~= OriginalData then
    return Match3Failure.Reject("\232\175\138\230\150\173\228\184\141\232\131\189\230\148\185\229\134\153\230\157\165\230\186\144\230\149\176\230\141\174/\229\174\161\232\174\161\230\136\150\230\173\163\229\188\143\229\186\147\229\173\152")
  end
  local Report = {
    commands = Commands,
    iceLayers = DamageLayers,
    iceTiles = RemovedIce,
    bottles = RemovedBottles,
    explosions = BottleExplosions,
    status = Closure.board.status
  }
  return Report
end

return Match3Failure.Expose(Match3Source239LifecycleTests)
