local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3MimosaLifecycleTests = {}

function Match3MimosaLifecycleTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("MimosaDemo")
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  if 0 ~= Match3Fixtures.Count(Before) then
    return Match3Failure.Reject("\229\188\128\229\177\128\228\184\141\232\131\189\230\140\137\230\150\185\229\144\145\232\161\165\231\148\187\232\151\164\232\148\147")
  end
  local Invalid = Session:Command({
    kind = "swap",
    r = 4,
    c = 2,
    tr = 4,
    tc = 3
  })
  if Invalid.ok or Invalid.trace or 0 ~= Match3Fixtures.Count(Session.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local First = Session:Command(Command)
  if not First.ok then
    return Match3Failure.Reject(First.reason)
  end
  if 2 ~= Match3Fixtures.Count(Session.board) or 29 ~= Session.board.moves then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Session.board, Before, First.trace, Config, "mimosa", 1)
  local SpawnCount = 0
  for _, Effect in ipairs(Plan.effects) do
    SpawnCount = SpawnCount + (Effect.effectId == "MimosaVineSpawn" and 1 or 0)
  end
  if 2 ~= SpawnCount or not (#Plan.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, CellIndex in ipairs({23, 24}) do
    local VineNode, HostNode
    for _, Node in ipairs(Plan.finalNodes) do
      if Node.entityId == Session.board.cells[CellIndex].cover.id then
        VineNode = Node
      end
      if Node.entityId == Session.board.cells[CellIndex].content.id then
        HostNode = Node
      end
    end
    if not VineNode.bPointerTarget or not not VineNode.bVisualLocked then
      return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (not HostNode.bPointerTarget and HostNode.bVisualLocked) or not not HostNode.bDraggable then
      return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok or not not UnrecordedResult.trace then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board, "\229\133\179\233\151\173\232\191\135\231\168\139\232\174\176\229\189\149\228\184\141\232\131\189\230\148\185\229\143\152\231\148\159\233\149\191/\232\186\171\228\187\189/\233\154\143\230\156\186")
  local Second = Session:Command({
    kind = "swap",
    r = 6,
    c = 2,
    tr = 7,
    tc = 2
  })
  if not Second.ok then
    return Match3Failure.Reject(Second.reason)
  end
  if 4 ~= Match3Fixtures.Count(Session.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Third = Session:Command({
    kind = "swap",
    r = 1,
    c = 6,
    tr = 2,
    tc = 6
  })
  if not Third.ok then
    return Match3Failure.Reject(Third.reason)
  end
  if 6 ~= Match3Fixtures.Count(Session.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Grown = Session:Snapshot()
  local HostId = Grown.cells[24].content.id
  local Retract = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 3
  })
  if not Retract.ok then
    return Match3Failure.Reject(Retract.reason)
  end
  if 0 ~= Match3Fixtures.Count(Session.board) or Session.board.cells[24].content.id ~= HostId or 27 ~= Session.board.moves then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ExitPlan = Match3PresentationPlan.Build(Session.board, Grown, Retract.trace, Config, "mimosa", 4)
  local ExitCount = 0
  local HammerImpact = Config.Effects.BombExplosion.DurationSeconds * Config.Effects.BombExplosion.ImpactNormalizedTime
  for _, Effect in ipairs(ExitPlan.effects) do
    ExitCount = ExitCount + (Effect.effectId == "MimosaVineRetract" and 1 or 0)
    if Effect.effectId == "MimosaVineRetract" and not (HammerImpact <= Effect.delay) then
      return Match3Failure.Reject("\230\148\182\229\155\158\229\143\141\233\166\136\228\184\141\232\131\189\230\151\169\228\186\142\229\174\158\233\153\133\233\148\164\229\173\144\229\145\189\228\184\173\230\160\135\232\174\176")
    end
  end
  if 6 ~= ExitCount then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, Grown, Retract.trace, Disabled, "basic", 1)
  if 0 ~= #Basic.effects or #Basic.tracks ~= #ExitPlan.tracks then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Styles = Match3StyleResolver.BuildPreparationStyles(Config)
  for _, Direction in ipairs({
    "Up",
    "Right",
    "Down",
    "Left"
  }) do
    if not Styles["Obstacle.Mimosa" .. Direction] or not Styles["Obstacle.MimosaVine" .. Direction] then
      return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          MimosaVine = {
            SpawnEffectId = "MissingEffect"
          }
        }
      }
    }
  }) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ItemSession = Match3Session.New(Level, Catalog)
  if not ItemSession:Command({
    kind = "item",
    item = "ForceSwap",
    r = 4,
    c = 2,
    tr = 4,
    tc = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Match3Fixtures.Count(ItemSession.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ItemSession:Command({
    kind = "item",
    item = "Wand",
    r = 4,
    c = 6,
    direction = "LineH"
  }).ok then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Match3Fixtures.Count(ItemSession.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not ItemSession:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LockedBefore = ItemSession:Snapshot()
  local LockedSwap = ItemSession:Command({
    kind = "item",
    item = "ForceSwap",
    r = 4,
    c = 2,
    tr = 4,
    tc = 3
  })
  if LockedSwap.ok or not not LockedSwap.trace then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(ItemSession:Snapshot(), LockedBefore)
  local AttackedLevel = Match3Util.Copy(Level)
  for _, Position in ipairs({
    {
      3,
      1,
      2
    },
    {
      3,
      2,
      3
    },
    {
      3,
      3,
      2
    },
    {
      2,
      2,
      2
    }
  }) do
    AttackedLevel.cells[(Position[1] - 1) * 7 + Position[2]].content = {
      type = "Animal",
      color = Position[3]
    }
  end
  local Attacked = Match3Session.New(AttackedLevel, Catalog)
  if not Attacked:Command({
    kind = "swap",
    r = 6,
    c = 2,
    tr = 7,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Match3Fixtures.Count(Attacked.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local AttackTurn = Attacked:Command({
    kind = "swap",
    r = 3,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not AttackTurn.ok then
    return Match3Failure.Reject(AttackTurn.reason)
  end
  if 0 ~= Match3Fixtures.Count(Attacked.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Attacked:Command({
    kind = "swap",
    r = 1,
    c = 6,
    tr = 2,
    tc = 6
  }).ok then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Match3Fixtures.Count(Attacked.board) then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalGravity = Match3GravityResolver.Resolve
  local bSawActualGrowth = false
  
  function Match3GravityResolver.Resolve(Board, ...)
    if Match3Fixtures.Count(Board) > 0 then
      bSawActualGrowth = true
      return Match3Failure.Reject("Mimosa\229\156\168\231\156\159\229\174\158\231\148\159\233\149\191\228\185\139\229\144\142\230\179\168\229\133\165\229\164\177\232\180\165")
    end
    return OriginalGravity(Board, ...)
  end
  
  local bRan, RolledBack, Failure = Match3Failure.Try(Match3CommandExecutor.Execute, Before, Command, Catalog)
  Match3GravityResolver.Resolve = OriginalGravity
  if not (bRan and bSawActualGrowth) or Failure.ok or Failure.trace or RolledBack ~= Before then
    return Match3Failure.Reject("Tests/Match3MimosaLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Before, Match3Session.New(Level, Catalog):Snapshot(), "\229\164\177\232\180\165\228\184\141\232\131\189\230\179\132\230\188\143\232\151\164\232\148\147/ID/\233\154\143\230\156\186/\229\186\147\229\173\152")
end

return Match3Failure.Expose(Match3MimosaLifecycleTests)
