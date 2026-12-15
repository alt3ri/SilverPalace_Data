local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3NodeBuilder = require(Match3ModulePath .. "Presentation/Match3MechanismNodeBuilder")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AttackRestrictionMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.AttackRestriction"
  }
}

function Match3AttackRestrictionMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for _, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.restrictions)) do
    local Flags = Board.level.restrictions[Key]
    if Flags.prohibitAttack and Flags.prohibitAttack.Line then
      local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.AttackRestriction", RowIndex, ColumnIndex)
    end
  end
end

function Match3AttackRestrictionMechanismPresentation.AppendFeedback(Packet, Record, Config, StartSeconds)
  local Binding = Config.Bindings.MechanismFeedbackEffectBindings.AttackRestriction
  local Details = Record.Details
  local Duration = Binding.PulseDurationSeconds
  local Node = Match3NodeBuilder.Append(Packet.nodes, Config, "Mechanism.AttackRestriction", Details.Row, Details.Column)
  Node.birth, Node.death, Node.layer = StartSeconds, StartSeconds + Duration, 7
  for SegmentIndex = 1, 2 do
    local FromScale = 1 == SegmentIndex and 1 or Binding.PulseScale
    local ToScale = 1 == SegmentIndex and Binding.PulseScale or 1
    Packet.tracks[#Packet.tracks + 1] = {
      id = Node.id,
      channel = "scale",
      curve = "SmoothStep",
      delay = StartSeconds + (SegmentIndex - 1) * Duration * 0.5,
      duration = Duration * 0.5,
      from = {FromScale, FromScale},
      to = {ToScale, ToScale}
    }
  end
  local EndSeconds = StartSeconds + Duration
  local Effect = Config.Effects[Binding.ActivateEffectId]
  if Effect and Effect.bEnabled and #Packet.effects < math.floor(Config.MaxEffectInstances * Config.DecorationDensity) then
    Packet.effects[#Packet.effects + 1] = {
      resource = Effect.WidgetResourceId,
      animation = Effect.AnimationName,
      delay = StartSeconds,
      duration = Effect.DurationSeconds,
      position = {
        Details.Column - 0.5,
        Details.Row - 0.5
      },
      size = {
        Effect.DecorativeScale,
        Effect.DecorativeScale
      },
      pivot = Match3Util.Copy(Effect.Pivot),
      referenceSize = Match3Util.Copy(Effect.ReferenceSize),
      layer = Effect.Layer,
      rotation = 0,
      animationStart = Effect.AnimationStartNormalized,
      animationEnd = Effect.AnimationEndNormalized,
      maxConcurrent = Effect.MaxConcurrent,
      impact = Effect.ImpactNormalizedTime,
      effectId = Binding.ActivateEffectId
    }
    EndSeconds = math.max(EndSeconds, StartSeconds + Effect.DurationSeconds)
  end
  return EndSeconds
end

return Match3Failure.Expose(Match3AttackRestrictionMechanismPresentation)
