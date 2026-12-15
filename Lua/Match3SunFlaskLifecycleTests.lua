local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3SunFlaskLifecycleTests = {}

function Match3SunFlaskLifecycleTests.Run(Catalog)
  local Session = Match3Session.New(Match3LevelRepository.Load("SunFlaskDemo"), Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  local Result = Session:Command(Command)
  if not Result.ok or not Result.trace then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.moves ~= Before.moves or Session.board.items.Hammer ~= Before.items.Hammer - 1 then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Explosions = 0
  local AttackIds = {}
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" and Record.Details.BindingId == "SunFlask" then
      if AttackIds[Record.Details.AttackId] then
        return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Record.Details.ParentAttackId or not (Record.Details.ParentAttackId < Record.Details.AttackId) then
        return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Record.Details.EntityId or not Record.Details.Origin then
        return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      AttackIds[Record.Details.AttackId] = true
      Explosions = Explosions + 1
      if 9 ~= #Record.Details.Cells then
        return Match3Failure.Reject("\228\184\173\229\191\131\231\147\182\229\143\170\228\186\167\231\148\159\231\156\159\229\174\1583\195\1513\230\148\187\229\135\187")
      end
    end
  end
  if 2 ~= Explosions then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local SemanticState = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "sun-flask", 1)
  local ExplosionEffects = 0
  local PreviousImpact = 0
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "BombExplosion" then
      PreviousImpact = Effect.delay + Effect.duration * Effect.impact
    end
    if Effect.effectId == "SunFlaskExplosion" then
      ExplosionEffects = ExplosionEffects + 1
      if Effect.size[1] ~= 3.24 or Effect.size[2] ~= 3.24 then
        return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not (PreviousImpact <= Effect.delay) then
        return Match3Failure.Reject("\232\191\158\233\148\129\231\136\134\231\130\184\228\184\141\232\131\189\230\151\169\228\186\142\232\167\166\229\143\145\230\148\187\229\135\187\231\154\132\229\145\189\228\184\173\231\130\185")
      end
      PreviousImpact = Effect.delay + Effect.duration * Effect.impact
    end
  end
  if 2 ~= ExplosionEffects then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "basic", 1)
  if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local StyleConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skin = Match3Util.Copy(Config)
    local Style = Skin.ObstacleStyles["Obstacle.SunFlask"]
    local Template = "UMG" == Renderer and StyleConfig.GemStyles["Gem.Blue"] or "Material" == Renderer and StyleConfig.GemStyles["Gem.Green"] or Style
    Style.Renderer = Renderer
    Style.ResourceId = Template.ResourceId
    Style.Widget = Match3Util.Copy(Template.Widget)
    Style.Material = Match3Util.Copy(Template.Material)
    local Skinned = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Skin, "skin", 1)
    local Found = 0
    for _, Node in ipairs(Skinned.nodes) do
      if "Obstacle.SunFlask" == Node.styleSource then
        if Node.renderer ~= Renderer then
          return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Found = Found + 1
      end
    end
    if not (Found >= 3) then
      return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), SemanticState)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not Unrecorded.ok or not not Unrecorded.trace then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board)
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
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\136\134\231\130\184\229\144\142\233\135\141\229\138\155\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalState = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bExploded or Failed.ok or Failed.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), OriginalState)
  local Invalid = Match3Session.New(Match3LevelRepository.Load("SunFlaskDemo"), Catalog)
  local InvalidBefore = Invalid:Snapshot()
  if Invalid:Command({
    kind = "swap",
    r = 5,
    c = 3,
    tr = 5,
    tc = 2
  }).ok then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Invalid:Snapshot(), InvalidBefore)
  local SwapLevel = Match3Harness.Board(2, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {
        type = "SunFlask",
        hp = 3,
        movementPolicy = "FallAndSwap"
      }
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(4)
    }
  }).level
  local Swapping = Match3Session.New(SwapLevel, Catalog)
  local Swapped = Swapping:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not Swapped.ok or Swapping.board.moves ~= SwapLevel.moves - 1 then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "SunFlask" ~= Swapping.board.cells[5].content.type or 2 ~= Swapping.board.cells[5].content.hp then
    return Match3Failure.Reject("Tests/Match3SunFlaskLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3SunFlaskLifecycleTests)
