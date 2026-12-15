local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ActionEffectPresentation = require(Match3ModulePath .. "Presentation/Match3ActionEffectPresentation")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ActionEffectPresentationTests = {}

local function CheckCase(Catalog, Case)
  local Level = Match3LevelRepository.Load(Case.LevelId)
  if Case.BindingKind == "special" then
    for Index, Cell in ipairs(Level.cells) do
      if 5 ~= Index then
        Cell.content.special = nil
      end
    end
  end
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Case.Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Encoding = Match3Util.Encode(Session.board)
  local WithoutTrace, PlainResult = Match3CommandExecutor.Execute(Before, Case.Command, Catalog, false)
  if not PlainResult.ok or nil ~= PlainResult.trace then
    return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board, "\232\161\168\231\142\176\229\133\131\230\149\176\230\141\174\228\184\141\229\190\151\230\148\185\229\143\152\230\157\131\229\168\129\231\138\182\230\128\129")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog).board, Session.board)
  local Config = Match3Util.Copy(Match3ConfigLoader.Load())
  Config.MaxEffectInstances = 128
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "action-test", 1)
  local Effects = {}
  local ActualCells = {}
  local ActionEntityIds = {}
  for _, Record in ipairs(Result.trace.Records) do
    local bSameBinding = Record.Details.BindingKind == Case.BindingKind and Record.Details.BindingId == Case.BindingId
    local bSharedBirdEffect = Case.EffectId == "BirdColorAttack" and "special" == Record.Details.BindingKind and Record.Details.BindingId == "Bird"
    if Record.Kind == Case.RecordKind and (bSameBinding or bSharedBirdEffect) then
      local Cells = Case.RecordKind == "attack" and Record.Details.Cells or Match3ActionEffectPresentation.BuildCells(Record)
      for _, Cell in ipairs(Cells) do
        ActualCells[Cell.r .. "," .. Cell.c] = true
      end
      for _, Change in ipairs(Record.Changes or {}) do
        ActionEntityIds[Change.Id] = true
      end
    end
  end
  if not next(ActualCells) then
    return Match3Failure.Reject("\229\191\133\233\161\187\229\173\152\229\156\168\231\156\159\229\174\158\229\138\168\228\189\156/\230\148\187\229\135\187\231\155\174\230\160\135\239\188\140\228\184\141\232\131\189\231\148\168\231\169\186\230\161\136\228\190\139\233\128\154\232\191\135")
  end
  local EarliestImpact = math.huge
  local VisualCells = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == Case.EffectId then
      Effects[#Effects + 1] = Effect
      local DecorationScale = Config.Effects[Case.EffectId].DecorativeScale
      local Width, Height = Effect.size[1] / DecorationScale, Effect.size[2] / DecorationScale
      if not (Width >= 1 and Height >= 1) or 0 ~= Width % 1 or 0 ~= Height % 1 then
        return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for RowOffset = 1, Height do
        for ColumnOffset = 1, Width do
          local CellKey = string.format("%d,%d", Effect.position[2] - Height * 0.5 + RowOffset, Effect.position[1] - Width * 0.5 + ColumnOffset)
          if not ActualCells[CellKey] then
            return Match3Failure.Reject("\233\157\158\229\143\130\228\184\142\230\160\188\228\184\141\232\131\189\231\148\159\230\136\144\229\138\168\228\189\156\232\163\133\233\165\176\239\188\154" .. CellKey)
          end
          VisualCells[CellKey] = true
        end
      end
      EarliestImpact = math.min(EarliestImpact, Effect.delay + Effect.duration * Effect.impact)
      if Case.BindingKind == "combo" then
        if Effect.duration ~= Config.Sequences["Combo." .. Case.BindingId].DurationSeconds then
          return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not (Effect.delay >= Config.Actions.SwapDurationSeconds) then
          return Match3Failure.Reject("\231\187\132\229\144\136\228\184\141\232\131\189\229\133\136\228\186\142\230\186\144\228\186\164\230\141\162\229\188\128\229\167\139")
        end
      end
    end
  end
  if not (#Effects > 0) then
    return Match3Failure.Reject("\233\133\141\231\189\174\230\156\170\232\162\171\230\182\136\232\180\185\239\188\154" .. Case.EffectId)
  end
  Match3Harness.Eq(VisualCells, ActualCells, "\229\136\134\230\174\181/\229\141\149\230\160\188\232\163\133\233\165\176\229\191\133\233\161\187\229\174\140\230\149\180\228\184\148\229\143\170\232\166\134\231\155\150\231\156\159\229\174\158\229\138\168\228\189\156/\230\148\187\229\135\187\230\160\188")
  if Case.RecordKind ~= "attack" then
    local ExpectedCount = 0
    for _ in pairs(ActualCells) do
      ExpectedCount = ExpectedCount + 1
    end
    if #Effects ~= ExpectedCount then
      return Match3Failure.Reject("\229\138\168\228\189\156\232\163\133\233\165\176\229\191\133\233\161\187\230\140\137\229\174\158\233\153\133\229\143\152\229\140\150\230\160\188\229\142\187\233\135\141")
    end
    local ActionNodeIds = {}
    for _, Node in ipairs(Packet.nodes) do
      if ActionEntityIds[Node.entityId] then
        ActionNodeIds[Node.id] = true
      end
    end
    for _, Track in ipairs(Packet.tracks) do
      if ActionNodeIds[Track.id] and (Case.RecordKind == "transform" and Track.channel == "scale" or Case.RecordKind ~= "transform" and "position" == Track.channel) and not (EarliestImpact <= Track.delay) then
        return Match3Failure.Reject(Case.EffectId .. "\229\138\168\228\189\156\232\189\168\233\129\147\228\184\141\232\131\189\229\133\136\228\186\142\232\163\133\233\165\176\229\145\189\228\184\173\239\188\154" .. Track.delay .. "/" .. EarliestImpact)
      end
    end
  end
  local AudioConfig = Match3Util.Copy(Config)
  AudioConfig.Audio.bEnabled = true
  AudioConfig.Audio.MergeWindowSeconds = 0
  local SoundKey = Case.BindingKind == "special" and "activate." .. Case.BindingId or Case.BindingKind .. "." .. Case.BindingId
  AudioConfig.Audio.Bindings[SoundKey] = {AudioID = 1001}
  local ExpectedActivationSounds = {}
  for _, Record in ipairs(Result.trace.Records) do
    local SpecialId = Record.Details.SpecialId
    if Record.Kind == "activate" and Record.Details.EntityId and SpecialId and SoundKey ~= "activate." .. SpecialId then
      local AudioID = ({
        LineH = 1101,
        LineV = 1102,
        Bomb = 1103,
        Bird = 1104
      })[SpecialId]
      if not AudioID then
        return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      ExpectedActivationSounds[AudioID] = (ExpectedActivationSounds[AudioID] or 0) + 1
      AudioConfig.Audio.Bindings["activate." .. SpecialId] = {AudioID = AudioID}
    end
  end
  local AudioPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, AudioConfig, "sound", 1)
  local SoundCount = 0
  local ActualActivationSounds = {}
  local PreviousMarkerTime = 0
  for _, Marker in ipairs(AudioPacket.markers) do
    if not (PreviousMarkerTime <= Marker.time) then
      return Match3Failure.Reject("\230\156\128\231\187\136\230\160\135\232\174\176\229\191\133\233\161\187\230\140\137\230\152\190\231\164\186\230\151\182\233\151\180\230\142\146\229\186\143")
    end
    PreviousMarkerTime = Marker.time
    if ExpectedActivationSounds[Marker.audioId] then
      ActualActivationSounds[Marker.audioId] = (ActualActivationSounds[Marker.audioId] or 0) + 1
    end
    if 1001 == Marker.audioId then
      SoundCount = SoundCount + 1
      if Marker.time ~= EarliestImpact then
        return Match3Failure.Reject("\229\138\168\228\189\156/\231\137\185\230\174\138\230\191\128\230\180\187\229\163\176\233\159\179\229\191\133\233\161\187\232\183\159\233\133\141\231\189\174\229\145\189\228\184\173\231\130\185\228\184\128\232\135\180")
      end
    end
  end
  if 1 ~= SoundCount then
    return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(ActualActivationSounds, ExpectedActivationSounds, "\229\144\136\229\185\182\231\170\151\229\143\163\228\184\186\233\155\182\230\151\182\230\175\143\230\172\161\231\156\159\229\174\158\230\191\128\230\180\187\233\131\189\228\191\157\231\149\153\239\188\140\228\184\141\232\131\189\229\155\160\232\174\176\229\189\149\233\161\186\229\186\143\228\184\142\230\188\148\229\135\186\230\151\182\233\151\180\228\184\141\229\144\140\232\128\140\228\184\162\229\163\176")
  for _, Mode in ipairs({"Disabled", "Budget"}) do
    local Minimal = Match3Util.Copy(Config)
    if "Disabled" == Mode then
      for _, Effect in pairs(Minimal.Effects) do
        Effect.bEnabled = false
      end
    else
      Minimal.DecorationDensity = 0
    end
    local MinimalPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Minimal, "basic", 1)
    if 0 ~= #MinimalPacket.effects or not (#MinimalPacket.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Encoding, "\231\188\150\230\142\146\228\184\141\229\190\151\229\134\153\230\157\131\229\168\129\230\163\139\231\155\152")
end

function Match3ActionEffectPresentationTests.Run(Catalog)
  local Cases = {
    {
      LevelId = "ActionItemsDemo",
      Command = {
        kind = "item",
        item = "Wand",
        r = 3,
        c = 3,
        direction = "LineV"
      },
      EffectId = "Wand",
      BindingKind = "item",
      BindingId = "Wand",
      RecordKind = "transform"
    },
    {
      LevelId = "ActionItemsDemo",
      Command = {
        kind = "item",
        item = "ForceSwap",
        r = 1,
        c = 1,
        tr = 1,
        tc = 2
      },
      EffectId = "ForceSwap",
      BindingKind = "item",
      BindingId = "ForceSwap",
      RecordKind = "swap"
    },
    {
      LevelId = "ActionItemsDemo",
      Command = {kind = "item", item = "Shuffle"},
      EffectId = "Shuffle",
      BindingKind = "item",
      BindingId = "Shuffle",
      RecordKind = "shuffle"
    },
    {
      LevelId = "BirdCombosDemo",
      Command = {
        kind = "swap",
        r = 2,
        c = 2,
        tr = 2,
        tc = 3
      },
      EffectId = "BirdLineConvert",
      BindingKind = "combo",
      BindingId = "BirdLine",
      RecordKind = "transform"
    },
    {
      LevelId = "BirdCombosDemo",
      Command = {
        kind = "swap",
        r = 4,
        c = 2,
        tr = 4,
        tc = 3
      },
      EffectId = "BirdBombConvert",
      BindingKind = "combo",
      BindingId = "BirdBomb",
      RecordKind = "transform"
    },
    {
      LevelId = "BirdCombosDemo",
      Command = {
        kind = "swap",
        r = 6,
        c = 2,
        tr = 6,
        tc = 3
      },
      EffectId = "BirdBirdClear",
      BindingKind = "combo",
      BindingId = "BirdBird",
      RecordKind = "attack"
    },
    {
      LevelId = "BirdCombosDemo",
      Command = {
        kind = "swap",
        r = 1,
        c = 5,
        tr = 1,
        tc = 6
      },
      EffectId = "BirdColorAttack",
      BindingKind = "combo",
      BindingId = "BirdAnimal",
      RecordKind = "attack"
    },
    {
      LevelId = "BirdCombosDemo",
      Command = {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = 5
      },
      EffectId = "BirdColorAttack",
      BindingKind = "special",
      BindingId = "Bird",
      RecordKind = "attack"
    }
  }
  for _, Case in ipairs(Cases) do
    CheckCase(Catalog, Case)
  end
  local Session = Match3Session.New(Match3LevelRepository.Load("ActionItemsDemo"), Catalog)
  local Before = Match3Util.Encode(Session.board)
  for _, Command in ipairs({
    {
      kind = "item",
      item = "ForceSwap",
      r = 1,
      c = 1,
      tr = 3,
      tc = 3
    },
    {
      kind = "item",
      item = "Wand",
      r = 3,
      c = 3,
      direction = "Invalid"
    }
  }) do
    local Result = Session:Command(Command)
    if Result.ok or Result.trace ~= nil then
      return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Session.board), Before, "\230\151\160\230\149\136\229\138\168\228\189\156\228\184\141\232\131\189\230\137\163\233\129\147\229\133\183/\228\186\167\231\148\159\230\136\144\229\138\159\230\188\148\229\135\186")
  end
  local OriginalCapture = Match3ResolveTrace.Capture
  
  function Match3ResolveTrace.Capture(Board, Kind, Details)
    OriginalCapture(Board, Kind, Details)
    if "transform" == Kind then
      return Match3Failure.Reject("ActionEffectTest\239\188\154\232\189\172\230\141\162\229\134\153\229\133\165\229\144\142\230\149\133\233\154\156")
    end
  end
  
  local bExecuted, FailedBoard, FailedResult = Match3Failure.Try(Match3CommandExecutor.Execute, Session.board, {
    kind = "item",
    item = "Wand",
    r = 3,
    c = 3,
    direction = "LineV"
  }, Catalog)
  Match3ResolveTrace.Capture = OriginalCapture
  if not bExecuted or FailedResult.ok or FailedResult.trace ~= nil then
    return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(FailedBoard, Session.board, "\229\134\153\229\133\165\229\144\142\233\148\153\232\175\175\229\191\133\233\161\187\232\191\148\229\155\158\229\142\159\231\155\152\239\188\140\228\184\141\230\137\163\229\186\147\229\173\152/\228\191\157\231\149\153\229\141\138\232\189\172\230\141\162")
  Match3Harness.Eq(Match3Util.Encode(Session.board), Before)
  local EmptyTargetBoard = Match3Harness.Board(2, 2, {
    {
      content = Match3Harness.Animal(2, "Bird")
    },
    {
      content = Match3Harness.Animal(1, "LineV")
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(4)
    }
  })
  local EmptyFinal, EmptyResult = Match3CommandExecutor.Execute(EmptyTargetBoard, {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  }, Catalog)
  if not EmptyResult.ok then
    return Match3Failure.Reject(EmptyResult.reason)
  end
  local EmptyConfig = Match3Util.Copy(Match3ConfigLoader.Load())
  EmptyConfig.Audio.bEnabled = true
  EmptyConfig.Audio.Bindings["combo.BirdLine"] = {AudioID = 1002}
  local EmptyPacket = Match3PresentationPlan.Build(EmptyFinal, EmptyTargetBoard, EmptyResult.trace, EmptyConfig, "no-target", 1)
  for _, Effect in ipairs(EmptyPacket.effects) do
    if "BirdLineConvert" == Effect.effectId then
      return Match3Failure.Reject("\230\151\160\231\156\159\229\174\158\232\189\172\230\141\162\231\155\174\230\160\135\228\184\141\232\131\189\228\188\170\233\128\160\231\187\132\229\144\136\232\163\133\233\165\176")
    end
  end
  local EmptySoundCount = 0
  for _, Marker in ipairs(EmptyPacket.markers) do
    if 1002 == Marker.audioId then
      EmptySoundCount = EmptySoundCount + 1
      if Marker.time ~= EmptyPacket.duration then
        return Match3Failure.Reject("\230\151\160\231\155\174\230\160\135\229\163\176\233\159\179\229\143\170\229\156\168\231\156\159\229\174\158\230\148\182\230\157\159\230\151\182\229\143\145\228\184\128\230\172\161")
      end
    end
  end
  if 1 ~= EmptySoundCount then
    return Match3Failure.Reject("Tests/Match3ActionEffectPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Bindings = {
        ItemEffectBindings = {
          Wand = {
            ActivateEffectId = "BombExplosion"
          }
        }
      }
    },
    {
      Bindings = {
        SpecialEffectBindings = {
          Bomb = {ActivateEffectId = "Wand"}
        }
      }
    },
    {
      Sequences = {
        ["Combo.BirdLine"] = {
          ActivateEffectId = "BombExplosion"
        }
      }
    },
    {
      Sequences = {
        ["Combo.BirdAnimal"] = {ActivateEffectId = "Wand"}
      }
    },
    {
      Sequences = {
        ["Combo.Unknown"] = {
          SequenceId = "Combo.Unknown",
          ActivateEffectId = "",
          DurationSeconds = 0.5,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\228\184\141\230\148\175\230\140\129\231\154\132\229\174\154\228\189\141/\229\186\143\229\136\151\229\191\133\233\161\187\230\138\165\233\148\153")
    end
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Bindings = {
        ItemEffectBindings = {
          Wand = {
            ActivateEffectId = "BirdBombConvert"
          }
        }
      },
      Audio = {
        Bindings = {
          ["combo.BirdAnimal"] = {AudioID = 1003}
        }
      }
    }
  })
  local Initial = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "Wand",
    r = 3,
    c = 3,
    direction = "LineH"
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Initial, Result.trace, Replacement, "replace", 1)
  if 2 ~= #Packet.effects or "BirdBombConvert" ~= Packet.effects[1].effectId or Packet.effects[2].effectId ~= "LineHCreate" then
    return Match3Failure.Reject("\233\129\147\229\133\183\230\141\162\231\187\145\228\184\142\231\156\159\229\174\158\231\137\185\230\174\138\231\148\159\230\136\144\229\191\133\233\161\187\229\136\134\229\136\171\231\148\159\230\149\136")
  end
  if not (Packet.effects[2].delay >= Packet.effects[1].delay + Packet.effects[1].duration * Packet.effects[1].impact) then
    return Match3Failure.Reject("\231\148\159\230\136\144\228\184\141\232\131\189\230\151\169\228\186\142\233\173\148\230\179\149\230\163\146\229\145\189\228\184\173")
  end
end

return Match3Failure.Expose(Match3ActionEffectPresentationTests)
