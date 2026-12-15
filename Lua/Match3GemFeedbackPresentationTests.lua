local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3AnimalEntityPresentation = require(Match3ModulePath .. "Presentation/Entities/Match3AnimalEntityPresentation")
local Match3GemFeedbackDemoLevel = require(Match3ModulePath .. "Data/Match3GemFeedbackDemoLevel")
local Match3SpecialCreationDemoLevel = require(Match3ModulePath .. "Data/Match3SpecialCreationDemoLevel")
local Match3GemFeedbackPresentationTests = {}

local function EffectsOf(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3GemFeedbackPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3GemFeedbackDemoLevel, Catalog)
  if 0 ~= #Match3PresentationPlan.Build(Session.board, nil, nil, Config, "initial", 0).effects then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Previous = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Config, "six", 1)
  local ColorNames = {
    "Blue",
    "Green",
    "Brown",
    "Purple",
    "Red",
    "Yellow"
  }
  for ColorId, Name in ipairs(ColorNames) do
    local Effects = EffectsOf(Packet, Name .. "GemClear")
    if 1 ~= #Effects then
      return Match3Failure.Reject("\229\133\173\231\167\141\231\156\159\229\174\158\233\162\156\232\137\178\229\136\134\229\136\171\228\189\191\231\148\168\232\135\170\229\183\177\231\154\132\230\184\133\233\153\164\233\133\141\231\189\174\239\188\154" .. Name)
    end
    if Effects[1].position[1] ~= 0.5 or Effects[1].position[2] ~= ColorId - 0.5 then
      return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Authority = Match3Util.Encode(Session.board)
  local Replayed = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
  if Match3Util.Encode(Replayed.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace, WithoutTraceResult = Match3CommandExecutor.Execute(Previous, Command, Catalog, false)
  if not WithoutTraceResult.ok or WithoutTraceResult.trace or Match3Util.Encode(WithoutTrace) ~= Authority then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        BlueGemClear = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.7,
          ImpactNormalizedTime = 0.5
        }
      }
    }
  })
  local Replaced = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Replacement, "replace", 1)
  local ReplacedBlue = EffectsOf(Replaced, "BlueGemClear")[1]
  if "Match3.Effect.ColumnClear" ~= ReplacedBlue.resource or 0.7 ~= ReplacedBlue.duration or 0.5 ~= ReplacedBlue.impact then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Node in ipairs(Replaced.nodes) do
    if Node.entityId == Previous.cells[1].content.id and not (Node.death >= ReplacedBlue.delay + 0.35) then
      return Match3Failure.Reject("\233\128\128\229\135\186\229\159\186\231\161\128\232\189\168\233\129\147\228\184\141\232\131\189\230\151\169\228\186\142\230\155\191\230\141\162\230\149\136\230\158\156\231\154\132\229\145\189\228\184\173")
    end
  end
  local Disabled = Match3ConfigLoader.Load({
    LevelOverrides = {
      GemFeedback = {
        Colors = {
          ["1"] = {ClearEffectId = ""}
        }
      }
    }
  })
  local DisabledPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Disabled, "off", 1)
  if 0 ~= #EffectsOf(DisabledPacket, "BlueGemClear") or 1 ~= #EffectsOf(DisabledPacket, "GreenGemClear") then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DisabledEffectConfig = Match3Util.Copy(Config)
  DisabledEffectConfig.Effects.BlueGemClear.bEnabled = false
  local DisabledEffectPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, DisabledEffectConfig, "disabledEffect", 1)
  if 0 ~= #EffectsOf(DisabledEffectPacket, "BlueGemClear") or 1 ~= #EffectsOf(DisabledEffectPacket, "GreenGemClear") then
    return Match3Failure.Reject("\230\149\136\230\158\156\229\188\128\229\133\179\229\143\170\229\133\179\233\151\173\230\137\128\233\128\137\233\162\156\232\137\178")
  end
  local BudgetConfig = Match3Util.Copy(Config)
  BudgetConfig.MaxEffectInstances = 1
  local BudgetPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, BudgetConfig, "budget", 1)
  if 1 ~= #BudgetPacket.effects or BudgetPacket.effects[1].effectId ~= "ColumnClear" then
    return Match3Failure.Reject("\228\189\142\228\188\152\229\133\136\229\174\157\231\159\179\232\163\133\233\165\176\228\184\141\232\131\189\230\138\162\230\142\137\231\156\159\229\174\158\231\129\171\231\174\173\230\148\187\229\135\187")
  end
  BudgetConfig.MaxEffectInstances = 0
  local ZeroPacket = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, BudgetConfig, "zero", 1)
  if not (0 == #ZeroPacket.effects and #ZeroPacket.tracks > 0) or not (ZeroPacket.duration > 0) then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      GemFeedback = {
        Colors = {
          ["7"] = {
            ClearEffectId = "BlueGemClear"
          }
        }
      }
    },
    {
      GemFeedback = {
        Colors = {
          ["01"] = {
            ClearEffectId = "BlueGemClear"
          }
        }
      }
    },
    {
      GemFeedback = {
        Specials = {
          Missing = {CreateEffectId = "", ClearEffectId = ""}
        }
      }
    },
    {
      GemFeedback = {
        Specials = {
          Bomb = {CreateEffectId = "Missing"}
        }
      }
    },
    {
      Effects = {
        BlueGemClear = {
          Placement = "AttackTraceArea"
        }
      }
    },
    {
      GemFeedback = {
        Colors = {
          ["1"] = {
            ClearEffetcId = "BlueGemClear"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\233\148\153\232\175\175\229\174\157\231\159\179\231\187\145\229\174\154\229\191\133\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157")
    end
  end
  local CreationSession = Match3Session.New(Match3SpecialCreationDemoLevel, Catalog)
  if 0 ~= #Match3MatchResolver.Find(CreationSession.board, Catalog) then
    return Match3Failure.Reject("\230\149\153\231\168\139\228\184\141\232\131\189\233\162\132\231\189\174\228\184\137\232\191\158\229\134\146\229\133\133\228\186\164\230\141\162\231\148\159\230\136\144")
  end
  local Commands = {
    {
      kind = "swap",
      r = 1,
      c = 3,
      tr = 2,
      tc = 3
    },
    {
      kind = "swap",
      r = 3,
      c = 7,
      tr = 3,
      tc = 8
    },
    {
      kind = "swap",
      r = 5,
      c = 1,
      tr = 6,
      tc = 1
    },
    {
      kind = "swap",
      r = 7,
      c = 7,
      tr = 8,
      tc = 7
    }
  }
  local SpecialIds = {
    "LineH",
    "LineV",
    "Bomb",
    "Bird"
  }
  for CommandIndex, CreationCommand in ipairs(Commands) do
    local Before = CreationSession:Snapshot()
    local Created = CreationSession:Command(CreationCommand)
    if not Created.ok then
      return Match3Failure.Reject(Created.reason)
    end
    local CreatedPacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, Config, "create", CommandIndex)
    local Effect = EffectsOf(CreatedPacket, SpecialIds[CommandIndex] .. "Create")
    if 1 ~= #Effect then
      return Match3Failure.Reject("\230\175\143\230\172\161\231\156\159\229\174\158\229\140\185\233\133\141\230\129\176\229\165\189\228\184\128\228\184\170\231\139\172\231\171\139\231\148\159\230\136\144\230\149\136\230\158\156")
    end
    local SourceId, SourceState
    for _, Record in ipairs(Created.trace.Records) do
      for _, Change in ipairs(Record.Changes or {}) do
        if Change.After and Change.After.Entity.special == SpecialIds[CommandIndex] and (not Change.Before or Change.Before.Entity.special ~= SpecialIds[CommandIndex]) then
          if SourceId then
            return Match3Failure.Reject("\228\184\141\232\131\189\228\188\170\233\128\160\229\164\154\228\184\170\231\148\159\230\136\144\230\157\165\230\186\144")
          end
          SourceId, SourceState = Change.Id, Change.After
        end
      end
    end
    if not SourceState or Effect[1].position[1] ~= SourceState.Column - 0.5 or Effect[1].position[2] ~= SourceState.Row - 0.5 then
      return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local GeneratedNode
    for _, Node in ipairs(CreatedPacket.nodes) do
      if Node.entityId == SourceId and Node.birth > 0 and not GeneratedNode then
        GeneratedNode = Node
      end
    end
    if not GeneratedNode or not (GeneratedNode.birth >= Effect[1].delay + Effect[1].duration * Effect[1].impact - 1.0E-6) then
      return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for _, Cell in ipairs(CreationSession.board.cells) do
      if Cell.content and Cell.content.id == SourceId and Cell.content.special ~= SpecialIds[CommandIndex] then
        return Match3Failure.Reject("\231\148\159\230\136\144\232\163\133\233\165\176\228\184\141\232\131\189\231\171\139\229\141\179\230\191\128\230\180\187/\233\148\128\230\175\129\231\137\185\230\174\138\230\163\139\229\173\144")
      end
    end
    local NoTrace, NoTraceResult = Match3CommandExecutor.Execute(Before, CreationCommand, Catalog, false)
    if not NoTraceResult.ok or Match3Util.Encode(NoTrace) ~= Match3Util.Encode(CreationSession.board) then
      return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local RejectedConfig = Match3Util.Copy(Config)
    RejectedConfig.MaxEffectInstances = 1
    for _, Binding in pairs(RejectedConfig.GemFeedback.Colors) do
      RejectedConfig.Effects[Binding.ClearEffectId].DurationSeconds = 3
      RejectedConfig.Effects[Binding.ClearEffectId].ImpactNormalizedTime = 0.8
    end
    for _, Binding in pairs(RejectedConfig.GemFeedback.Specials) do
      RejectedConfig.Effects[Binding.CreateEffectId].DurationSeconds = 3
      RejectedConfig.Effects[Binding.CreateEffectId].ImpactNormalizedTime = 0.8
    end
    local RejectedPacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, RejectedConfig, "rejected", CommandIndex)
    if 1 ~= #RejectedPacket.effects or RejectedPacket.effects[1].effectId ~= "ObstacleHit" then
      return Match3Failure.Reject("\230\156\172\231\155\152\230\156\137\233\153\144\233\162\132\231\174\151\229\191\133\233\161\187\229\133\136\228\191\157\231\149\153\231\156\159\229\174\158\233\155\170\229\157\151\229\143\151\229\135\187\232\128\140\233\157\158\229\174\157\231\159\179\232\163\133\233\165\176")
    end
    local DisabledConfig = Match3Util.Copy(RejectedConfig)
    for _, Binding in pairs(DisabledConfig.GemFeedback.Colors) do
      Binding.ClearEffectId = ""
    end
    for _, Binding in pairs(DisabledConfig.GemFeedback.Specials) do
      Binding.CreateEffectId, Binding.ClearEffectId = "", ""
    end
    local DisabledCreationPacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, DisabledConfig, "rejected", CommandIndex)
    if Match3Util.Encode(RejectedPacket) ~= Match3Util.Encode(DisabledCreationPacket) then
      return Match3Failure.Reject("\230\156\170\229\136\134\233\133\141\231\154\132\232\163\133\233\165\176\228\184\141\232\131\189\229\189\177\229\147\141\232\138\130\231\130\185\229\145\189\228\184\173/\229\175\191\229\145\189\227\128\129HUD\227\128\129\233\159\179\230\149\136\230\136\150\230\149\180\230\173\165\230\151\182\233\149\191\239\188\140\229\186\148\228\184\142\230\152\190\229\188\143\229\133\179\233\151\173\229\174\140\229\133\168\228\184\128\232\135\180")
    end
    local DisabledCreateConfig = Match3Util.Copy(Config)
    DisabledCreateConfig.Effects[SpecialIds[CommandIndex] .. "Create"].bEnabled = false
    local DisabledCreatePacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, DisabledCreateConfig, "disabledCreate", CommandIndex)
    if 0 ~= #EffectsOf(DisabledCreatePacket, SpecialIds[CommandIndex] .. "Create") then
      return Match3Failure.Reject("\231\148\159\230\136\144\230\149\136\230\158\156\229\188\128\229\133\179\229\133\179\233\151\173\230\151\182\228\187\141\230\143\144\228\186\164\229\144\140\228\184\128\228\184\170\231\156\159\229\174\158\231\137\185\230\174\138\239\188\140\228\184\141\232\131\189\229\155\160\229\138\168\231\148\187\229\133\179\233\151\173\229\155\158\233\128\128\232\167\132\229\136\153")
    end
    local GemEffectIds, HighPriorityCount = {}, 0
    for _, Binding in pairs(Config.GemFeedback.Colors) do
      GemEffectIds[Binding.ClearEffectId] = true
    end
    for _, Binding in pairs(Config.GemFeedback.Specials) do
      GemEffectIds[Binding.CreateEffectId] = true
    end
    for _, EffectInstance in ipairs(CreatedPacket.effects) do
      if not GemEffectIds[EffectInstance.effectId] then
        HighPriorityCount = HighPriorityCount + 1
      end
    end
    local PartialConfig = Match3Util.Copy(RejectedConfig)
    PartialConfig.MaxEffectInstances = HighPriorityCount + 1
    local PartialPacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, PartialConfig, "partial", CommandIndex)
    local AcceptedGemEffectId, AcceptedGemCount = nil, 0
    for _, EffectInstance in ipairs(PartialPacket.effects) do
      if GemEffectIds[EffectInstance.effectId] then
        AcceptedGemEffectId = EffectInstance.effectId
        AcceptedGemCount = AcceptedGemCount + 1
        if 3 ~= EffectInstance.duration then
          return Match3Failure.Reject("\229\183\178\232\142\183\233\133\141\232\163\133\233\165\176\229\191\133\233\161\187\228\191\157\231\149\153\229\133\182\231\156\159\229\174\158\233\133\141\231\189\174\230\151\182\233\149\191")
        end
      end
    end
    if 1 ~= AcceptedGemCount then
      return Match3Failure.Reject("\230\156\172\231\155\152\233\162\132\231\174\151\229\186\148\228\191\157\231\149\153\228\184\128\228\184\170\232\128\140\233\157\158\229\133\168\233\131\168\228\184\162\229\188\131\229\174\157\231\159\179\229\143\141\233\166\136")
    end
    local ChangedRejectedConfig = Match3Util.Copy(PartialConfig)
    for EffectId in pairs(GemEffectIds) do
      if EffectId ~= AcceptedGemEffectId then
        ChangedRejectedConfig.Effects[EffectId].DurationSeconds = 10
        ChangedRejectedConfig.Effects[EffectId].ImpactNormalizedTime = 0.9
      end
    end
    local ChangedRejectedPacket = Match3PresentationPlan.Build(CreationSession.board, Before, Created.trace, ChangedRejectedConfig, "partial", CommandIndex)
    if Match3Util.Encode(PartialPacket) ~= Match3Util.Encode(ChangedRejectedPacket) then
      return Match3Failure.Reject("\233\131\168\229\136\134\232\142\183\233\133\141\230\151\182\239\188\140\229\133\182\228\187\150\232\162\171\228\184\162\229\188\131\229\128\153\233\128\137\231\154\132\230\151\182\233\149\191/\229\145\189\228\184\173\229\143\152\229\140\150\228\184\141\229\190\151\230\179\132\230\188\143\232\191\155\230\156\128\231\187\136\232\161\168\231\142\176\232\174\161\229\136\146")
    end
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(CreationSession.board), Catalog).board) ~= Match3Util.Encode(CreationSession.board) then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3AnimalEntityPresentation.GetAppearanceFeedbackKind({color = 1}, {color = 6}) ~= nil then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3AnimalEntityPresentation.GetAppearanceFeedbackKind({special = "Bomb"}, {special = "Bomb"}) ~= nil then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3AnimalEntityPresentation.GetAppearanceFeedbackKind(nil, {color = 1}) ~= nil then
    return Match3Failure.Reject("Tests/Match3GemFeedbackPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "" ~= Match3AnimalEntityPresentation.GetFeedbackEffectId(Config, {color = 1, special = "Bomb"}, "Clear") then
    return Match3Failure.Reject("\231\137\185\230\174\138\230\152\142\231\161\174\229\133\179\233\151\173\228\184\141\232\131\189\229\155\158\233\128\128\232\147\157\232\137\178\230\184\133\233\153\164\232\163\133\233\165\176")
  end
end

return Match3Failure.Expose(Match3GemFeedbackPresentationTests)
