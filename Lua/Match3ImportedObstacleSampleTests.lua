local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3ImportedObstacleSampleTests = {}

local function CountContents(Board, EntityType)
  local Count = 0
  for _, Cell in ipairs(Board.cells) do
    Count = Count + (Cell.content and Cell.content.type == EntityType and 1 or 0)
  end
  return Count
end

local function VerifyCommand(Session, Catalog, Command, ExpectedEffect)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Config = Match3ConfigLoader.Load()
  local Authority = Match3Util.Encode(Session.board)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "source-sample", 1)
  local bFound = false
  for _, Effect in ipairs(Packet.effects) do
    bFound = bFound or Effect.effectId == ExpectedEffect
  end
  if not bFound then
    return Match3Failure.Reject("\231\156\159\229\174\158\230\157\165\230\186\144\229\145\189\228\187\164\229\191\133\233\161\187\230\182\136\232\180\185\229\183\178\231\187\145\229\174\154\230\149\136\230\158\156\239\188\154" .. ExpectedEffect)
  end
  Config = Match3Util.Copy(Config)
  Config.DecorationDensity = 0
  local BasicPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "source-basic", 1)
  if 0 ~= #BasicPacket.effects or not (#BasicPacket.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local UnrecordedBoard, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not Unrecorded.ok or not not Unrecorded.trace then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(UnrecordedBoard, Session.board, "\229\175\188\229\133\165\229\133\179\229\141\161Trace\229\188\128\229\133\179\228\184\141\232\131\189\230\148\185\229\143\152\232\167\132\229\136\153/\233\154\143\230\156\186")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  return Result
end

local function VerifyRollback(Before, Catalog, EntityType, Command)
  local bHit = false
  local OriginalRule = Catalog.Get("Entities", EntityType)
  local ObservedRule = Match3Util.Copy(OriginalRule)
  
  function ObservedRule.Hit(...)
    local Outcome = OriginalRule.Hit(...)
    bHit = true
    return Outcome
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and Id == EntityType then
      return Match3Failure.Expose(ObservedRule)
    end
    if "Mechanisms" == Category and "Collector" == Id and bHit then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\156\159\229\174\158\230\157\165\230\186\144\233\154\156\231\162\141\229\145\189\228\184\173\229\144\142\231\154\132\233\135\141\229\138\155\230\149\133\233\154\156")
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalState = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bHit or Failed.ok or FailedBoard ~= Before or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= OriginalState then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function VerifyGoalClosure(Level, Catalog, EntityType, GoalKind, GoalCount)
  local DiagnosticLevel = Match3Util.Copy(Level)
  DiagnosticLevel.items.Hammer = 99
  local Game = Match3Session.New(DiagnosticLevel, Catalog)
  local TargetGoal
  for _, Goal in ipairs(Game.board.goals) do
    if Goal.definition.type == EntityType then
      if Goal.definition.kind ~= GoalKind or Goal.definition.count ~= GoalCount then
        return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      TargetGoal = Goal
    end
  end
  if not TargetGoal then
    return Match3Failure.Reject("\230\157\165\230\186\144\233\154\156\231\162\141\231\155\174\230\160\135\229\191\133\233\161\187\229\173\152\229\156\168")
  end
  local Commands, ExplosionCount, Removed, Damaged = 0, 0, 0, 0
  while Game.board.status == "playing" do
    local Target
    for _, Cell in ipairs(Game.board.cells) do
      if Cell.content and Cell.content.type == EntityType then
        Target = Cell
        break
      end
    end
    if not Target then
      break
    end
    Commands = Commands + 1
    if not (Commands <= 40) then
      return Match3Failure.Reject("\230\157\165\230\186\144\233\154\156\231\162\141\231\155\174\230\160\135\230\156\170\229\156\168\229\174\158\233\153\133\229\177\130\230\149\176\233\162\132\231\174\151\229\134\133\230\148\182\230\149\155")
    end
    local Result = Game:Command({
      kind = "item",
      item = "Hammer",
      r = Target.r,
      c = Target.c
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    for _, Event in ipairs(Result.events) do
      if Event.type == EntityType then
        Removed = Removed + (Event.kind == "removed" and 1 or 0)
        Damaged = Damaged + (Event.kind == "damaged" and Event.amount or 0)
      end
    end
    for _, Record in ipairs(Result.trace.Records) do
      if Record.Kind == "attack" and Record.Details.BindingId == "SunFlask" then
        ExplosionCount = ExplosionCount + 1
      end
    end
  end
  local ActualProgress = 0
  for _, Goal in ipairs(Game.board.goals) do
    if Goal.definition.type == EntityType then
      ActualProgress = Goal.progress
    end
  end
  if ActualProgress ~= GoalCount or 0 ~= CountContents(Game.board, EntityType) then
    return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "Cupboard" == EntityType then
    if 4 ~= Removed or 28 ~= Damaged or 0 ~= CountContents(Game.board, "Body") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Game.board.status ~= "won" then
      return Match3Failure.Reject("28\228\187\189\233\165\188\229\185\178\229\191\133\233\161\187\232\182\179\228\187\165\230\187\161\232\182\179\229\148\175\228\184\128\231\155\174\230\160\135\239\188\140\232\128\140\228\184\141\230\152\175\232\191\152\233\156\128\230\184\13328\228\184\170\231\155\146\228\189\147")
    end
  elseif 9 ~= Removed or 18 ~= Damaged or 9 ~= ExplosionCount then
    return Match3Failure.Reject("9\231\147\182\228\187\1339\230\172\161\231\139\172\231\171\139\231\136\134\231\130\184\239\188\140\228\184\141\228\185\152\229\177\130\230\149\176")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Game.board), Catalog):Snapshot(), Game:Snapshot())
end

function Match3ImportedObstacleSampleTests.Run(Level, Catalog)
  local OriginalLevel = Match3Util.Encode(Level)
  local Game = Match3Session.New(Level, Catalog)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  if Level.id == "Source011" then
    if 4 ~= #Level.source.entityAudit or 4 ~= CountContents(Game.board, "Cupboard") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 12 ~= CountContents(Game.board, "Body") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Game.board.goals[1].definition.kind ~= "LayerClear" or 28 ~= Game.board.goals[1].definition.count then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local HeadId = Game.board.cells[21].content.id
    local Before = Game:Snapshot()
    VerifyCommand(Game, Catalog, Command, "CupboardOpen")
    if Game.board.cells[21].content.id ~= HeadId or 0 ~= Game.board.cells[21].content.state then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 7 ~= Game.board.cells[21].content.hp or 0 ~= Game.board.goals[1].progress or 0 ~= Game.board.score then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    VerifyRollback(Before, Catalog, "Cupboard", Command)
    VerifyCommand(Game, Catalog, {
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 4
    }, "CupboardHit")
    if 6 ~= Game.board.cells[21].content.hp or 1 ~= Game.board.goals[1].progress then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    VerifyGoalClosure(Level, Catalog, "Cupboard", "LayerClear", 28)
  elseif Level.id == "Source013" then
    if 8 ~= #Level.source.entityAudit or 8 ~= CountContents(Game.board, "Cupboard") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 24 ~= CountContents(Game.board, "Body") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 3 ~= Game.board.collectionQuotas.CupboardDog.remaining or 2 ~= #Game.board.goals then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Game.board.goals[2].definition.kind ~= "LayerClear" or 34 ~= Game.board.goals[2].definition.count then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Heads = {}
    for _, Cell in ipairs(Game.board.cells) do
      if Cell.content and "Cupboard" == Cell.content.type then
        Heads[#Heads + 1] = {
          kind = "item",
          item = "Hammer",
          r = Cell.r,
          c = Cell.c
        }
      end
    end
    VerifyCommand(Game, Catalog, Heads[1], "CupboardOpen")
    VerifyCommand(Game, Catalog, Heads[2], "CupboardOpen")
    if 0 ~= Game.board.collectionQuotas.CupboardDog.collected then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local BeforeCollect = Game:Snapshot()
    VerifyCommand(Game, Catalog, Heads[1], "CupboardDogCollect")
    VerifyRollback(BeforeCollect, Catalog, "Cupboard", Heads[1])
    VerifyCommand(Game, Catalog, Heads[2], "CupboardDogCollect")
    VerifyCommand(Game, Catalog, Heads[1], "CupboardDogCollect")
    if 3 ~= Game.board.goals[2].progress or 3 ~= Game.board.collectionQuotas.CupboardDog.collected then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 0 ~= Game.board.collectionQuotas.CupboardDog.remaining or 0 ~= Game.board.items.Hammer then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  elseif Level.id == "Source046" then
    if 9 ~= #Level.source.entityAudit or 9 ~= CountContents(Game.board, "SunFlask") then
      return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local HpCounts = {
      0,
      0,
      0
    }
    for _, Cell in ipairs(Game.board.cells) do
      if Cell.content and Cell.content.type == "SunFlask" then
        if Cell.content.movementPolicy ~= "Fixed" or Cell.content.collectCount ~= nil then
          return Match3Failure.Reject("Tests/Match3ImportedObstacleSampleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        HpCounts[Cell.content.hp] = HpCounts[Cell.content.hp] + 1
      end
    end
    Match3Harness.Eq(HpCounts, {
      3,
      3,
      3
    })
    local Before = Game:Snapshot()
    VerifyCommand(Game, Catalog, Command, "SunFlaskExplosion")
    VerifyRollback(Before, Catalog, "SunFlask", Command)
    VerifyGoalClosure(Level, Catalog, "SunFlask", "EntityClear", 9)
  else
    return Match3Failure.Reject("\230\157\165\230\186\144\233\154\156\231\162\141\228\184\147\233\161\185\229\143\170\230\142\165\229\143\151\231\156\159\229\174\158Source011/Source013/Source046")
  end
  if Match3Util.Encode(Level) ~= OriginalLevel then
    return Match3Failure.Reject("\228\184\147\233\161\185\228\184\141\232\131\189\230\148\185\229\134\153\229\133\177\228\186\171\230\157\165\230\186\144\230\149\176\230\141\174\230\136\150\229\174\161\232\174\161")
  end
end

return Match3Failure.Expose(Match3ImportedObstacleSampleTests)
