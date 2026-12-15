local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3TargetAttackPresentationTests = {}

function Match3TargetAttackPresentationTests.Run(Catalog)
  local Board = Match3Harness.Board(1, 7, {
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Octopus"}
    },
    {hole = true},
    {
      content = {
        type = "Missile",
        hp = 1,
        attackCount = 3
      }
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Octopus"}
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  local Final, Result = Match3CommandExecutor.Execute(Board, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 4
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Attack
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" then
      if Attack then
        return Match3Failure.Reject("\228\184\128\228\184\170\233\135\138\230\148\190\230\186\144\229\143\170\231\148\159\230\136\144\228\184\128\228\184\170\229\174\158\233\153\133\230\148\187\229\135\187\231\187\132")
      end
      Attack = Record
    end
  end
  if not Attack or "Missile" ~= Attack.Details.BindingId then
    return Match3Failure.Reject("Tests/Match3TargetAttackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Attack.Details.EntityId, Board.cells[4].content.id)
  Match3Harness.Eq(Attack.Details.Origin, {r = 1, c = 4})
  Match3Harness.Eq(Attack.Details.Cells, {
    {r = 1, c = 1},
    {r = 1, c = 5},
    {r = 1, c = 7}
  })
  local Config = Match3ConfigLoader.Load()
  local BeforePresentation = Match3Util.Encode(Final)
  local Plan = Match3PresentationPlan.Build(Final, Board, Result.trace, Config, "target-attack", 1)
  local Targets = {}
  local FirstEffect
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "MissileRelease" then
      Targets[#Targets + 1] = Effect.position
      Match3Harness.Eq(Effect.size, {1, 1}, "\231\166\187\230\149\163\231\155\174\230\160\135\228\184\141\231\148\187\229\140\133\229\155\180\231\159\169\229\189\162")
      Match3Harness.Eq(Effect.duration, Config.Effects.MissileRelease.DurationSeconds)
      FirstEffect = FirstEffect or Effect
    end
  end
  Match3Harness.Eq(Targets, {
    {0.5, 0.5},
    {4.5, 0.5},
    {6.5, 0.5}
  })
  local MutableConfig = Match3Util.Copy(Config)
  MutableConfig.Audio.bEnabled = true
  MutableConfig.Audio.Bindings["entity.Missile"] = {AudioID = 1001}
  local AudioPlan = Match3PresentationPlan.Build(Final, Board, Result.trace, MutableConfig, "target-attack", 1)
  local SoundCount = 0
  for _, Marker in ipairs(AudioPlan.markers) do
    if 1001 == Marker.audioId then
      SoundCount = SoundCount + 1
      local ImpactTime = FirstEffect.delay + FirstEffect.duration * FirstEffect.impact
      if not (math.abs(Marker.time - ImpactTime) < 1.0E-6) then
        return Match3Failure.Reject("\229\174\158\228\189\147\233\159\179\230\149\136\229\191\133\233\161\187\232\183\159\233\154\143\229\145\189\228\184\173\231\130\185\232\128\140\233\157\158\230\155\180\230\151\169attack\232\174\176\229\189\149")
      end
    end
  end
  Match3Harness.Eq(SoundCount, 1, "\230\175\143\231\187\132\233\135\138\230\148\190\229\143\170\232\176\131\229\186\166\228\184\128\230\172\161\229\174\158\228\189\147\229\163\176\233\159\179")
  MutableConfig.Effects.MissileRelease.bEnabled = false
  local WithoutDecoration = Match3PresentationPlan.Build(Final, Board, Result.trace, MutableConfig, "target-attack", 1)
  for _, Effect in ipairs(WithoutDecoration.effects) do
    if Effect.effectId == "MissileRelease" then
      return Match3Failure.Reject("Tests/Match3TargetAttackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if not (#WithoutDecoration.tracks > 0) then
    return Match3Failure.Reject("\229\133\179\232\163\133\233\165\176\228\187\141\228\191\157\231\149\153\231\156\159\229\174\158\229\135\143\229\177\130\229\146\140\233\128\128\229\135\186")
  end
  MutableConfig.Effects.MissileRelease.bEnabled = true
  MutableConfig.Bindings.EntityEffectBindings.Missile.ActivateEffectId = "GlowFlowerRelease"
  local Rebound = Match3PresentationPlan.Build(Final, Board, Result.trace, MutableConfig, "target-attack", 1)
  local ReboundCount = 0
  for _, Effect in ipairs(Rebound.effects) do
    if Effect.effectId == "GlowFlowerRelease" then
      ReboundCount = ReboundCount + 1
    end
  end
  Match3Harness.Eq(ReboundCount, 3, "\229\143\170\230\148\185\231\187\145\229\174\154\229\141\179\229\143\175\229\136\135\230\141\162\229\183\178\230\156\137\230\168\161\230\157\191\233\133\141\231\189\174")
  MutableConfig.MaxEffectInstances = 1
  local BudgetPlan = Match3PresentationPlan.Build(Final, Board, Result.trace, MutableConfig, "target-attack", 1)
  if not (#BudgetPlan.effects <= 1) or not (#BudgetPlan.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3TargetAttackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Final), BeforePresentation, "\230\141\162\230\149\136\230\158\156/\229\163\176\233\159\179/\233\162\132\231\174\151\229\157\135\228\184\141\230\148\185\229\143\152\231\142\169\230\179\149\231\138\182\230\128\129")
  local EmptyBoard = Match3Harness.Board(1, 1, {
    {
      content = {
        type = "GlowFlower",
        hp = 1,
        attackCount = 16
      }
    }
  })
  local EmptyFinal, EmptyResult = Match3CommandExecutor.Execute(EmptyBoard, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if not EmptyResult.ok then
    return Match3Failure.Reject(EmptyResult.reason)
  end
  local EmptyPlan = Match3PresentationPlan.Build(EmptyFinal, EmptyBoard, EmptyResult.trace, Config, "empty", 1)
  for _, Effect in ipairs(EmptyPlan.effects) do
    if Effect.effectId == "GlowFlowerRelease" then
      return Match3Failure.Reject("\230\178\161\230\156\137\231\156\159\229\174\158\230\148\187\229\135\187\228\184\141\232\131\189\231\148\187\232\153\154\229\129\135\231\155\174\230\160\135")
    end
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityEffectBindings = {
          Missile = {
            ActivateEffectId = "UnknownEffect"
          }
        }
      }
    }
  }) then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\139\146\231\187\157\231\188\186\229\164\177\230\149\136\230\158\156\229\188\149\231\148\168")
  end
  if Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Bindings = {
        EntityEffectBindings = {
          UnknownEntity = {
            ActivateEffectId = "MissileRelease"
          }
        }
      }
    }
  }) then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\139\146\231\187\157\230\156\170\231\159\165\229\174\158\228\189\147\231\187\145\229\174\154")
  end
end

return Match3Failure.Expose(Match3TargetAttackPresentationTests)
