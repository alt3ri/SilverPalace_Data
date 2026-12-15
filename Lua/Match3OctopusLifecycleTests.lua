local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3OctopusLifecycleTests = {}

local function FindEffects(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3OctopusLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3LevelRepository.Load("OctopusFreezeDemo"), Catalog)
  local Initial = Session:Snapshot()
  local OctopusId = Initial.cells[40].content.id
  local FreezeCommand = {
    kind = "item",
    item = "Hammer",
    r = 5,
    c = 9
  }
  local FirstSwap = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local SecondSwap = {
    kind = "swap",
    r = 1,
    c = 6,
    tr = 2,
    tc = 6
  }
  local ThirdSwap = {
    kind = "swap",
    r = 3,
    c = 2,
    tr = 4,
    tc = 2
  }
  local CrushSwap = {
    kind = "swap",
    r = 7,
    c = 7,
    tr = 7,
    tc = 8
  }
  local Commands = {
    FreezeCommand,
    FirstSwap,
    SecondSwap,
    ThirdSwap,
    CrushSwap
  }
  local ExpectedEffects = {
    "OctopusFreeze",
    nil,
    "OctopusThaw",
    "OctopusSpreadFlight",
    "OctopusCrush"
  }
  local AuthorityWithoutTrace = Initial
  local Plans = {}
  local FreezeBefore, FreezeTrace
  for CommandIndex, Command in ipairs(Commands) do
    local Before = Session:Snapshot()
    if 2 == CommandIndex then
      local Invalid = Session:Command({
        kind = "swap",
        r = 1,
        c = 1,
        tr = 1,
        tc = 2
      })
      if Invalid.ok or not not Invalid.trace then
        return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Session:Pause(true)
      if Session:Command(Command).ok then
        return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Session:Pause(false)
      Match3Harness.Eq(Session:Snapshot(), Before, "\230\151\160\230\149\136\228\186\164\230\141\162/\230\154\130\229\129\156\228\184\141\230\137\163\229\134\187\231\187\147\230\156\159\233\153\144/\230\173\165\230\149\176/\229\186\147\229\173\152")
    end
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject("OctopusFreezeDemo\229\145\189\228\187\164" .. CommandIndex .. "\239\188\154" .. tostring(Result.reason))
    end
    local Unrecorded
    AuthorityWithoutTrace, Unrecorded = Match3CommandExecutor.Execute(AuthorityWithoutTrace, Command, Catalog, false)
    if not Unrecorded.ok or not not Unrecorded.trace then
      return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(AuthorityWithoutTrace, Session:Snapshot(), "\229\133\179\233\151\173Trace\228\184\141\230\148\185\229\143\152\229\134\187\231\187\147/\228\186\167\230\175\146/\231\162\190\229\142\139\231\187\147\230\158\156")
    local AuthoritativeAfter = Match3Util.Encode(Session.board)
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "OctopusLifecycle", CommandIndex)
    Plans[CommandIndex] = Packet
    if ExpectedEffects[CommandIndex] then
      Match3Harness.Eq(#FindEffects(Packet, ExpectedEffects[CommandIndex]), 1, "\229\145\189\228\187\164" .. CommandIndex .. "\229\186\148\231\148\159\230\136\144\228\184\128\228\187\189" .. ExpectedEffects[CommandIndex])
    end
    Match3Harness.Eq(Match3Util.Encode(Session.board), AuthoritativeAfter, "\231\188\150\230\142\146\228\184\141\229\190\151\230\148\185\233\154\143\230\156\186\230\136\150\232\167\132\229\136\153\231\138\182\230\128\129")
    local Octopus = Session.board.cells[40].content
    if 1 == CommandIndex then
      if not Octopus.frozen or 2 ~= Octopus.freezeTurnsRemaining then
        return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(Session.board.moves, Initial.moves, "\230\191\128\230\180\187\229\138\168\231\137\169\231\155\180\231\186\191\231\154\132\233\148\164\229\173\144\228\184\141\230\182\136\232\128\151\230\173\165\230\149\176/\229\134\187\231\187\147\230\156\159\233\153\144")
      FreezeBefore, FreezeTrace = Before, Result.trace
    elseif 2 == CommandIndex then
      if not Octopus.frozen or 1 ~= Octopus.freezeTurnsRemaining then
        return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif 3 == CommandIndex then
      if Octopus.frozen or 0 ~= Octopus.freezeTurnsRemaining then
        return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Session.board.cells[49].content.type ~= "Animal" then
        return Match3Failure.Reject("\229\136\176\230\156\159\229\189\147\229\155\158\229\144\136\228\187\141\228\184\141\232\131\189\228\186\167\230\175\146")
      end
      Match3Harness.Eq(#FindEffects(Packet, "OctopusSpreadFlight"), 0)
      local ThawFeedbackCount = 0
      for _, Record in ipairs(Result.trace.Records) do
        if Record.Kind == "entityFeedback" and Record.Details.State.Entity.id == OctopusId then
          if Record.Details.FeedbackKind ~= "StateChange" or Record.Details.AttackId ~= nil then
            return Match3Failure.Reject("\229\136\176\230\156\159\229\143\141\233\166\136\230\157\165\232\135\170\231\156\159\229\174\158\229\155\158\229\144\136\232\161\165\228\184\129\239\188\140\228\184\141\228\188\170\233\128\160\230\148\187\229\135\187ID")
          end
          ThawFeedbackCount = ThawFeedbackCount + 1
        end
      end
      Match3Harness.Eq(ThawFeedbackCount, 1)
    elseif 4 == CommandIndex then
      if Session.board.cells[49].content.type ~= "Venom" then
        return Match3Failure.Reject("\228\184\139\228\184\128\230\156\137\230\149\136\228\186\164\230\141\162\230\137\141\230\129\162\229\164\141\230\138\149\230\175\146")
      end
    elseif 5 == CommandIndex then
      if Octopus then
        return Match3Failure.Reject("\230\152\142\231\161\174\230\142\165\230\148\182SpecialCrushV1\231\154\132\231\171\160\233\177\188\232\162\171\229\143\140\233\184\159\231\167\187\233\153\164")
      end
      local Removed = 0
      for _, Event in ipairs(Result.events) do
        if Event.kind == "removed" and Event.id == OctopusId then
          Removed = Removed + 1
        end
      end
      Match3Harness.Eq(Removed, 1, "\228\184\128\230\172\161\231\162\190\229\142\139\229\143\170\232\174\161\228\184\128\230\172\161\231\156\159\229\174\158\231\171\160\233\177\188\231\167\187\233\153\164")
    end
    if CommandIndex <= 3 then
      for _, Event in ipairs(Result.events) do
        if Event.id == OctopusId and (Event.kind == "damaged" or Event.kind == "removed") then
          return Match3Failure.Reject("\229\134\187\231\187\147/\232\167\163\229\134\187\228\184\141\228\188\170\233\128\160\230\141\159\229\177\130/\230\184\133\233\153\164\231\155\174\230\160\135\230\136\150\229\190\151\229\136\134")
        end
      end
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot(), "\229\134\187\231\187\147/\229\155\158\229\144\136/\233\154\143\230\156\186\232\148\147\229\187\182/\231\162\190\229\142\139\229\133\168\233\147\190\229\143\175\229\155\158\230\148\190")
  local BeforeCancel = Session:Snapshot()
  Session:Cancel()
  if Session:Command(FreezeCommand).ok then
    return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session:Snapshot(), BeforeCancel)
  local DisabledConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        OctopusFreeze = {bEnabled = false},
        OctopusThaw = {bEnabled = false},
        OctopusCrush = {bEnabled = false}
      }
    }
  })
  local FrozenBoard = Match3CommandExecutor.Execute(FreezeBefore, FreezeCommand, Catalog)
  local BasicPacket = Match3PresentationPlan.Build(FrozenBoard, FreezeBefore, FreezeTrace, DisabledConfig, "OctopusNoDecoration", 1)
  Match3Harness.Eq(#FindEffects(BasicPacket, "OctopusFreeze"), 0)
  local bFrozenAppearance = false
  for _, Node in ipairs(BasicPacket.finalNodes) do
    if Node.entityId == OctopusId then
      bFrozenAppearance = Node.styleSource == "Obstacle.Octopus.Frozen"
    end
  end
  if not bFrozenAppearance or not (#BasicPacket.tracks > 0) then
    return Match3Failure.Reject("\232\163\133\233\165\176\229\133\179\233\151\173\228\187\141\228\191\157\231\149\153\229\134\187\231\187\147\229\159\186\231\161\128\229\167\191\230\128\129")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        OctopusFreeze = {
          WidgetResourceId = "Match3.Effect.BombExplosion",
          DurationSeconds = 0.6,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local ReplacementPacket = Match3PresentationPlan.Build(FrozenBoard, FreezeBefore, FreezeTrace, Replacement, "OctopusReplace", 1)
  local Replaced = FindEffects(ReplacementPacket, "OctopusFreeze")[1]
  if "Match3.Effect.BombExplosion" ~= Replaced.resource or 0.6 ~= Replaced.duration or 0.5 ~= Replaced.impact then
    return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Suppressed = Match3ConfigLoader.Load({
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Octopus = {
            Appearances = {
              Normal = {StateChangeEffectId = ""}
            }
          }
        }
      }
    }
  })
  local SuppressedPacket = Match3PresentationPlan.Build(FrozenBoard, FreezeBefore, FreezeTrace, Suppressed, "OctopusSuppress", 1)
  Match3Harness.Eq(#FindEffects(SuppressedPacket, "OctopusFreeze"), 0, "\229\167\191\230\128\129\231\169\186\229\173\151\231\172\166\228\184\178\229\133\179\233\151\173\239\188\140\228\184\141\232\131\189\233\148\153\232\175\175\231\187\167\230\137\191\229\159\186\231\161\128\233\161\185")
  for _, InvalidBinding in ipairs({
    {
      Appearances = {
        Frozne = {
          StateChangeEffectId = "OctopusThaw"
        }
      }
    },
    {
      Appearances = {
        Frozen = {StateChangeEffectId = "Missing"}
      }
    },
    {
      Appearances = {
        Frozen = {
          StateChangeEffectId = "BombExplosion"
        }
      }
    },
    {
      Appearances = {
        Frozen = {
          MisspelledEffectId = "OctopusThaw"
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {
        Bindings = {
          EntityFeedbackEffectBindings = {Octopus = InvalidBinding}
        }
      }
    }) then
      return Match3Failure.Reject("\230\156\170\231\159\165\229\167\191\230\128\129/\229\173\151\230\174\181/\229\188\149\231\148\168/\233\157\158\229\141\149\230\160\188\229\174\154\228\189\141\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local DemoConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local OverrideStyles = {}
    local SourceStyle = DemoConfig.GemStyles["Material" == Renderer and "Gem.Green" or "Gem.Blue"]
    if "Sprite" ~= Renderer then
      for _, StyleId in ipairs({
        "Obstacle.Octopus",
        "Obstacle.Octopus.Frozen"
      }) do
        OverrideStyles[StyleId] = {
          Renderer = Renderer,
          ResourceId = SourceStyle.ResourceId,
          Material = Match3Util.Copy(SourceStyle.Material),
          Widget = Match3Util.Copy(SourceStyle.Widget)
        }
      end
    end
    local RendererConfig = Match3ConfigLoader.Load({
      LevelOverrides = {ObstacleStyles = OverrideStyles}
    })
    local Rendered = Match3StyleResolver.Build({
      Entity = FrozenBoard.cells[40].content,
      Row = 5,
      Column = 4,
      Slot = "content"
    }, RendererConfig, 1)
    if Rendered.renderer ~= Renderer or Rendered.styleSource ~= "Obstacle.Octopus.Frozen" then
      return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local OriginalCapture = Match3ResolveTrace.Capture
  local bReachedCommittedFreeze = false
  
  function Match3ResolveTrace.Capture(Board, Kind, Metadata)
    if "hit" == Kind and Board.cells[40].content and Board.cells[40].content.frozen then
      bReachedCommittedFreeze = true
      return Match3Failure.Reject("OctopusFreezeAfterCommitFailure")
    end
    return OriginalCapture(Board, Kind, Metadata)
  end
  
  local BeforeRollback = Match3Util.Encode(Initial)
  local bCallSucceeded, RolledBack, Failed = Match3Failure.Try(Match3CommandExecutor.Execute, Initial, FreezeCommand, Catalog)
  Match3ResolveTrace.Capture = OriginalCapture
  if not (bCallSucceeded and bReachedCommittedFreeze) or Failed.ok or Failed.trace or RolledBack ~= Initial then
    return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Initial), BeforeRollback, "\229\183\178\229\134\153\229\133\165\229\144\142\229\164\177\232\180\165\228\187\141\228\184\141\230\137\163\229\186\147\229\173\152/\230\156\159\233\153\144/\233\154\143\230\156\186")
  local CrushBoard = Match3Harness.Board(1, 3, {
    {
      content = {
        type = "Octopus",
        crushPolicy = "SpecialCrushV1"
      }
    },
    {
      content = {type = "Octopus"}
    },
    {
      content = {type = "Octopus", frozen = true}
    }
  })
  Match3Harness.Hit(CrushBoard, Catalog, function(RuleContext)
    return Catalog.Get("Combos", "BirdBird").Build(RuleContext)
  end)
  if not (not CrushBoard.cells[1].content and CrushBoard.cells[2].content) or not CrushBoard.cells[3].content then
    return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(CrushBoard.score, 10)
  local SwapLevel = Match3LevelRepository.Load("OctopusFreezeDemo")
  SwapLevel.cells[1].content.special = "LineH"
  SwapLevel.cells[8].content = Match3Util.Copy(SwapLevel.cells[40].content)
  SwapLevel.cells[40].content = {type = "Snow", hp = 5}
  local SwapSession = Match3Session.New(SwapLevel, Catalog)
  local SwapResult = SwapSession:Command(FirstSwap)
  if not SwapResult.ok then
    return Match3Failure.Reject(SwapResult.reason)
  end
  if not SwapSession.board.cells[8].content.frozen or 2 ~= SwapSession.board.cells[8].content.freezeTurnsRemaining then
    return Match3Failure.Reject("\230\153\174\233\128\154\228\186\164\230\141\162\229\134\133\231\154\132\229\140\185\233\133\141\232\167\166\229\143\145\231\155\180\231\186\191\239\188\140\233\166\150\230\172\161\229\134\187\231\187\147\228\187\141\228\191\157\231\149\153\229\174\140\230\149\1802\229\155\158\229\144\136")
  end
  local MultiSourceLevel = Match3LevelRepository.Load("OctopusFreezeDemo")
  MultiSourceLevel.cells[40].content.frozen = true
  MultiSourceLevel.cells[40].content.freezeTurnsRemaining = 2
  MultiSourceLevel.cells[43].content = {type = "Octopus"}
  MultiSourceLevel.cells[52].content = {type = "Animal", color = 2}
  local MultiSourceSession = Match3Session.New(MultiSourceLevel, Catalog)
  local MultiSourceResult = MultiSourceSession:Command(FirstSwap)
  if not MultiSourceResult.ok then
    return Match3Failure.Reject(MultiSourceResult.reason)
  end
  if "Animal" ~= MultiSourceSession.board.cells[49].content.type or "Venom" ~= MultiSourceSession.board.cells[52].content.type then
    return Match3Failure.Reject("Tests/Match3OctopusLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SpreadCount = 0
  for _, Event in ipairs(MultiSourceResult.events) do
    if Event.kind == "spread" then
      SpreadCount = SpreadCount + 1
    end
  end
  Match3Harness.Eq(SpreadCount, 1)
  local RocketLevel = Match3LevelRepository.Load("OctopusFreezeDemo")
  RocketLevel.cells[45].content.special = nil
  local RocketSession = Match3Session.New(RocketLevel, Catalog)
  local RocketResult = RocketSession:Command({
    kind = "item",
    item = "RocketH",
    r = 5,
    c = 1
  })
  if not RocketResult.ok then
    return Match3Failure.Reject(RocketResult.reason)
  end
  if RocketSession.board.cells[40].content.frozen or nil ~= RocketSession.board.cells[40].content.freezeTurnsRemaining then
    return Match3Failure.Reject("\231\129\171\231\174\173\228\184\141\232\131\189\229\128\159\231\148\168\229\138\168\231\137\169\231\155\180\231\186\191\229\136\134\231\177\187\229\134\187\231\187\147\231\171\160\233\177\188")
  end
  local GoalLevel = Match3LevelRepository.Load("OctopusFreezeDemo")
  GoalLevel.goals = {
    {
      kind = "EntityClear",
      type = "Octopus",
      count = 1
    }
  }
  local GoalSession = Match3Session.New(GoalLevel, Catalog)
  local GoalResult = GoalSession:Command(CrushSwap)
  if not GoalResult.ok then
    return Match3Failure.Reject(GoalResult.reason)
  end
  if GoalSession.board.status ~= "won" or 1 ~= GoalSession.board.goals[1].progress then
    return Match3Failure.Reject("\231\162\190\229\142\139\232\181\176\231\156\159\229\174\158removed\228\186\139\228\187\182\229\174\140\230\136\144\231\155\174\230\160\135\239\188\140\228\184\141\232\131\189\228\187\133\229\156\168\232\161\168\231\142\176\228\184\173\233\154\144\232\151\143\231\171\160\233\177\188")
  end
end

return Match3Failure.Expose(Match3OctopusLifecycleTests)
