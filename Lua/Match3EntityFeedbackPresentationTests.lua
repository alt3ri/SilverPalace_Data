local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3EntityFeedbackPresentationTests = {}

local function Effects(Plan, EffectId)
  local Instances = {}
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == EffectId then
      Instances[#Instances + 1] = Effect
    end
  end
  return Instances
end

local function ApplyHits(Board, Catalog, Requests, Config)
  local Before = Match3Util.Copy(Board)
  Match3ResolveTrace.Begin(Board, {
    kind = "test-hit-sequence"
  })
  Match3Harness.Hit(Board, Catalog, function()
    return Requests
  end)
  local Trace = Match3ResolveTrace.Finish(Board, true)
  return Match3PresentationPlan.Build(Board, Before, Trace, Config, "entity-feedback", 1), Trace
end

function Match3EntityFeedbackPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 3}
    }
  })
  local Plan, Trace = ApplyHits(Board, Catalog, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 2,
      source = "special"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 3,
      source = "special"
    }
  }, Config)
  Match3Harness.Eq(#Effects(Plan, "ObstacleHit"), 2, "\229\144\140\230\148\187\229\135\187\229\143\170\229\143\141\233\166\136\228\184\128\230\172\161\239\188\140\231\139\172\231\171\139\230\148\187\229\135\187\229\133\129\232\174\184\229\134\141\230\172\161\229\143\151\229\135\187")
  Match3Harness.Eq(#Effects(Plan, "ObstacleClear"), 1, "\230\156\128\229\144\142\228\184\128\229\177\130\229\143\170\230\146\173\230\148\190Clear\239\188\140\228\184\141\229\143\160\230\146\173Hit")
  local Feedbacks = {}
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "entityFeedback" then
      Feedbacks[#Feedbacks + 1] = Record
    end
  end
  Match3Harness.Eq(#Feedbacks, 3)
  Match3Harness.Eq(Feedbacks[1].Details.State.Entity.hp, 3, "\229\135\143\229\177\130\229\144\142\228\184\141\230\177\161\230\159\147\230\151\167\229\191\171\231\133\167")
  Match3Harness.Eq(Feedbacks[3].Details.State.Entity.hp, 1)
  Match3Harness.Eq(Feedbacks[3].Details.FeedbackKind, "Clear")
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Match3EntityFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local First, Second = Effects(Plan, "ObstacleHit")[1], Effects(Plan, "ObstacleHit")[2]
  if not (Second.delay >= First.delay + First.duration) then
    return Match3Failure.Reject("\229\133\177\228\186\171\229\174\158\228\189\147\231\154\132\228\184\139\228\184\128\230\172\161\229\143\141\233\166\136\229\191\133\233\161\187\231\173\137\229\190\133\229\137\141\228\184\128\230\174\181\229\176\190\233\131\168")
  end
  Match3Harness.Eq(First.position, {0.5, 0.5})
  local bFoundImpactTrack = false
  for _, Track in ipairs(Plan.tracks) do
    if Track.delay == First.delay + First.duration * First.impact then
      if Track.channel ~= "scale" then
        return Match3Failure.Reject("\229\143\151\229\135\187\230\152\190\231\164\186\230\140\137\233\133\141\231\189\174\229\145\189\228\184\173\231\130\185\230\142\165\231\187\173")
      end
      bFoundImpactTrack = true
    end
  end
  if not bFoundImpactTrack then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\137\190\229\136\176\231\156\159\229\174\158\229\145\189\228\184\173\231\130\185\230\142\165\231\187\173\231\154\132\232\189\168\233\129\147\239\188\140\228\184\141\232\131\189\231\169\186\229\190\170\231\142\175\233\128\154\232\191\135")
  end
  local Covered = Match3Harness.Board(1, 1, {
    {
      cover = {type = "Cage"},
      content = Match3Harness.Animal(2),
      ground = {type = "Ice", hp = 2}
    }
  })
  local AnimalId = Covered.cells[1].content.id
  local CoveredPlan, CoveredTrace = ApplyHits(Covered, Catalog, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    }
  }, Config)
  Match3Harness.Eq(#Effects(CoveredPlan, "ObstacleClear"), 1)
  Match3Harness.Eq(Covered.cells[1].content.id, AnimalId, "\233\135\141\229\164\141\232\140\131\229\155\180\228\184\141\232\131\189\231\169\191\233\128\143\229\183\178\231\187\143\231\167\187\233\153\164\231\154\132\232\166\134\231\155\150\231\137\169")
  Match3Harness.Eq(Covered.cells[1].ground.hp, 2)
  for _, Record in ipairs(CoveredTrace.Records) do
    if Record.Kind == "entityFeedback" then
      Match3Harness.Eq(Record.Details.State.Slot, "cover")
    end
  end
  local ImmuneBoard = Match3Harness.Board(1, 1, {
    {
      content = {type = "Pod"}
    }
  })
  local ImmuneBefore = Match3Util.Encode(ImmuneBoard)
  local ImmunePlan, ImmuneTrace = ApplyHits(ImmuneBoard, Catalog, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "adjacent"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 2,
      source = "special"
    }
  }, Config)
  Match3Harness.Eq(Match3Util.Encode(ImmuneBoard), ImmuneBefore, "\229\133\141\231\150\171\229\143\141\233\166\136\228\184\141\232\174\161\229\136\134\227\128\129\228\184\141\230\137\163\230\173\165\227\128\129\228\184\141\230\182\136\232\180\185\233\154\143\230\156\186")
  Match3Harness.Eq(#Effects(ImmunePlan, "ObstacleImmune"), 2)
  Match3Harness.Eq(#ImmunePlan.tracks, 4, "\228\184\164\230\172\161\231\139\172\231\171\139\229\133\141\231\150\171\229\144\132\230\156\137\229\159\186\231\161\128\231\188\169\230\148\190\232\132\137\229\134\178")
  local NoDecoration = Match3Util.Copy(Config)
  NoDecoration.DecorationDensity = 0
  local BudgetPlan = Match3PresentationPlan.Build(ImmuneBoard, Match3Util.Copy(ImmuneBoard), ImmuneTrace, NoDecoration, "budget", 1)
  Match3Harness.Eq(#BudgetPlan.effects, 0)
  Match3Harness.Eq(#BudgetPlan.tracks, 4, "\232\182\133\233\162\132\231\174\151\228\184\141\228\184\162\229\164\177\229\159\186\231\161\128\229\143\141\233\166\136")
  NoDecoration = Match3Util.Copy(Config)
  NoDecoration.Effects.ObstacleImmune.bEnabled = false
  local DisabledPlan = Match3PresentationPlan.Build(ImmuneBoard, Match3Util.Copy(ImmuneBoard), ImmuneTrace, NoDecoration, "disabled", 1)
  Match3Harness.Eq(#Effects(DisabledPlan, "ObstacleImmune"), 0)
  if 4 ~= #DisabledPlan.tracks or not (DisabledPlan.duration > 0) then
    return Match3Failure.Reject("Tests/Match3EntityFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local IgnoredBoard = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage"}
    }
  })
  local IgnoredPlan = ApplyHits(IgnoredBoard, Catalog, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "adjacent"
    }
  }, Config)
  if 0 ~= #IgnoredPlan.effects or 0 ~= #IgnoredPlan.tracks then
    return Match3Failure.Reject("\228\184\141\230\142\165\229\143\151\230\151\129\230\182\136\228\184\141\230\152\175\229\133\141\231\150\171\229\143\141\233\166\136")
  end
  local LayerConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Snow = {
            Layers = {
              ["3"] = {
                HitEffectId = "ObstacleImmune"
              },
              ["2"] = {HitEffectId = ""}
            }
          }
        }
      }
    }
  })
  local LayerPlan = Match3PresentationPlan.Build(Board, Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 3}
    }
  }), Trace, LayerConfig, "layers", 1)
  Match3Harness.Eq(#Effects(LayerPlan, "ObstacleHit"), 0)
  Match3Harness.Eq(#Effects(LayerPlan, "ObstacleImmune"), 1, "\230\140\137\230\151\167hp\233\128\137\230\139\169\239\188\140\228\184\141\230\152\175\229\135\143\229\177\130\229\144\142\231\154\132hp")
  Match3Harness.Eq(#Effects(LayerPlan, "ObstacleClear"), 1, "\230\156\170\232\166\134\231\155\150\229\173\151\230\174\181\231\187\167\230\137\191\229\174\158\228\189\147\229\159\186\231\161\128\231\187\145\229\174\154")
  local StyleConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, RendererName in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local RendererConfig = Match3Util.Copy(Config)
    local Style = RendererConfig.ObstacleStyles["Obstacle.Snow"]
    Style.Renderer = RendererName
    if "Sprite" ~= RendererName then
      local Template = StyleConfig.GemsByColor["UMG" == RendererName and 1 or 2]
      Style.ResourceId = Template.ResourceId
      Style.Widget = Match3Util.Copy(Template.Widget)
      Style.Material = Match3Util.Copy(Template.Material)
    end
    local RendererPlan = Match3PresentationPlan.Build(Board, Match3Harness.Board(1, 1, {
      {
        content = {type = "Snow", hp = 3}
      }
    }), Trace, RendererConfig, "renderer-" .. RendererName, 1)
    Match3Harness.Eq(RendererPlan.effects, Plan.effects, "\228\184\137\228\184\170\229\184\184\233\169\187\230\184\178\230\159\147\229\153\168\229\133\177\231\148\168\231\155\184\229\144\140\229\143\151\229\135\187\230\149\136\230\158\156\229\146\140\230\151\182\233\151\180")
  end
  local AudioConfig = Match3Util.Copy(Config)
  AudioConfig.Audio.bEnabled = true
  AudioConfig.Audio.MergeWindowSeconds = 0
  AudioConfig.Audio.Bindings.entityFeedback = {AudioID = 1002}
  local AudioPlan = Match3PresentationPlan.Build(Board, Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 3}
    }
  }), Trace, AudioConfig, "audio", 1)
  local SoundTimes, ExpectedTimes = {}, {}
  for _, Marker in ipairs(AudioPlan.markers) do
    if 1002 == Marker.audioId then
      SoundTimes[#SoundTimes + 1] = Marker.time
    end
  end
  for _, Effect in ipairs(AudioPlan.effects) do
    ExpectedTimes[#ExpectedTimes + 1] = Effect.delay + Effect.duration * Effect.impact
  end
  Match3Harness.Eq(SoundTimes, ExpectedTimes, "\229\143\141\233\166\136\229\163\176\233\159\179\232\183\159\233\154\143\232\135\170\232\186\171Impact\239\188\140\228\184\141\230\143\144\229\137\141\229\156\168attack\232\174\176\229\189\149\229\147\141")
  local CollectBoard = Match3Harness.Board(1, 1, {
    {
      content = {type = "Coin"}
    }
  })
  local CollectPlan = ApplyHits(CollectBoard, Catalog, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    }
  }, Config)
  Match3Harness.Eq(#Effects(CollectPlan, "ObstacleCollect"), 1)
  Match3Harness.Eq(#Effects(CollectPlan, "ObstacleClear"), 0)
  local HasFlight = false
  for _, Track in ipairs(CollectPlan.tracks) do
    HasFlight = HasFlight or "position" == Track.channel
  end
  if HasFlight then
    return Match3Failure.Reject("\233\157\158\231\155\174\230\160\135\233\147\182\229\184\129\228\187\133\229\142\159\229\156\176\230\148\182\233\155\134\239\188\140\228\184\141\229\134\141\233\163\158\229\190\128\230\163\139\231\155\152\229\134\133\229\129\135HUD\232\144\189\231\130\185")
  end
  local ExitBoard = Match3Harness.Board(1, 1, {
    {
      content = {type = "Pod"}
    }
  })
  ExitBoard.level.collectors = {
    ["1,1"] = {"Pod"}
  }
  local ExitFinal, ExitResult = Match3CommandExecutor.Execute(ExitBoard, {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }, Catalog)
  if not ExitResult.ok then
    return Match3Failure.Reject(ExitResult.reason)
  end
  local ExitPlan = Match3PresentationPlan.Build(ExitFinal, ExitBoard, ExitResult.trace, Config, "exit", 1)
  Match3Harness.Eq(#Effects(ExitPlan, "ObstacleCollect"), 1, "\229\135\186\229\143\163\230\178\161\230\156\137\230\156\137\230\149\136hit\228\187\141\230\156\137\231\156\159\229\174\158\230\148\182\233\155\134\229\143\141\233\166\136")
  local WithTrace, Recorded = Match3CommandExecutor.Execute(ImmuneBoard, {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }, Catalog, true)
  local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(ImmuneBoard, {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }, Catalog, false)
  if not Recorded.ok or not Unrecorded.ok then
    return Match3Failure.Reject("Tests/Match3EntityFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(WithTrace), Match3Util.Encode(WithoutTrace))
  local FailedBoard, FailedResult = Match3CommandExecutor.Execute(ImmuneBoard, {
    kind = "item",
    item = "Hammer",
    r = 2,
    c = 1
  }, Catalog)
  if FailedBoard ~= ImmuneBoard or FailedResult.ok or not not FailedResult.trace then
    return Match3Failure.Reject("Tests/Match3EntityFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RollbackBoard = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 2}
    }
  })
  local RollbackBefore = Match3Util.Encode(RollbackBoard)
  local OriginalSnowRule = Catalog.Get("Entities", "Snow")
  local ObservedSnowRule = Match3Util.Copy(OriginalSnowRule)
  local bReachedDamage = false
  
  function ObservedSnowRule.Hit(RuleContext, Entity, Cell, HitRequest)
    bReachedDamage = true
    return OriginalSnowRule.Hit(RuleContext, Entity, Cell, HitRequest)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, FeatureId)
    if "Entities" == Category and "Snow" == FeatureId then
      return Match3Failure.Expose(ObservedSnowRule)
    end
    if "Mechanisms" == Category and "Collector" == FeatureId and bReachedDamage then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\156\159\229\174\158\229\135\143\229\177\130\229\146\140\229\143\141\233\166\136\232\174\176\229\189\149\228\185\139\229\144\142\230\142\137\232\144\189\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, FeatureId)
  end
  
  local RolledBack, RollbackResult = Match3CommandExecutor.Execute(RollbackBoard, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, FailingCatalog)
  if not bReachedDamage or RollbackResult.ok or RolledBack ~= RollbackBoard or not not RollbackResult.trace then
    return Match3Failure.Reject("Tests/Match3EntityFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(RollbackBoard), RollbackBefore, "\228\184\173\233\128\148\229\164\177\232\180\165\228\184\162\229\188\131\229\143\141\233\166\136\229\185\182\229\155\158\230\187\154\232\128\144\228\185\133/\229\186\147\229\173\152/\229\136\134\230\149\176/\233\154\143\230\156\186")
  for _, Invalid in ipairs({
    {
      Snow = {HitEffectId = "Missing"}
    },
    {
      Snow = {
        HitEffectId = "BombExplosion"
      }
    },
    {
      Snow = {
        Layers = {
          ["6"] = {HitEffectId = ""}
        }
      }
    },
    {
      Snow = {
        Layers = {
          ["01"] = {HitEffectId = ""}
        }
      }
    },
    {
      Snow = {
        Layers = {
          ["2"] = {HitEfectId = ""}
        }
      }
    },
    {
      UnknownEntity = {
        HitEffectId = "",
        ClearEffectId = "",
        ImmuneEffectId = "",
        CollectEffectId = ""
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {
        Bindings = {EntityFeedbackEffectBindings = Invalid}
      }
    }) then
      return Match3Failure.Reject("\233\148\153\232\175\175\229\173\151\230\174\181\227\128\129\229\177\130\233\148\174\227\128\129\232\181\132\230\186\144\230\136\150\230\156\170\231\159\165\229\174\158\228\189\147\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3Failure.Expose(Match3EntityFeedbackPresentationTests)
