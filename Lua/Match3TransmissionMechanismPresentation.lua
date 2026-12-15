local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3TransmissionMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.Transmission"
  },
  RequiredLayerCount = 6
}

function Match3TransmissionMechanismPresentation.DecorateCells(Board, Nodes, Config)
  local Positions = {}
  for _, Route in ipairs(Board.level.routes or {}) do
    if Route.kind == "Transmission" then
      for Index, Position in ipairs(Route.nodes) do
        local Target = Route.nodes[Index + 1] or Route.bLoop and Route.nodes[1] or nil
        local Layer = 5
        if Target then
          local DeltaRow, DeltaColumn = Target.r - Position.r, Target.c - Position.c
          Layer = 1 ~= math.abs(DeltaRow) + math.abs(DeltaColumn) and 6 or 1 == DeltaColumn and 1 or 1 == DeltaRow and 2 or -1 == DeltaColumn and 3 or 4
        end
        Positions[(Position.r - 1) * Board.cols + Position.c] = Layer
      end
    end
  end
  for _, Node in ipairs(Nodes) do
    local Index = Node.cell and Node.cell[2] * Board.cols + Node.cell[1] + 1
    if Node.bCellFeedback and Positions[Index] then
      local Base = Config.ObstacleStyles["Mechanism.Transmission"]
      if not Base then
        return Match3Failure.Reject("\231\188\186\229\176\145\228\188\160\233\128\129\229\184\166\230\160\183\229\188\143")
      end
      local Style = require(Match3ModulePath .. "Presentation/Match3StyleResolver").ResolveLayer(Base, Positions[Index])
      Node.position = {
        Node.cell[1] + Style.OffsetCells[1],
        Node.cell[2] + Style.OffsetCells[2]
      }
      Node.size, Node.color, Node.pivot = Match3Util.Copy(Style.SizeCells), Match3Util.Copy(Style.Tint), Match3Util.Copy(Style.Pivot)
      Node.resource, Node.renderer, Node.label, Node.styleSource = Style.ResourceId, Style.Renderer, Style.Label, Style.StyleId
      Node.stateAnimations = Match3Util.Copy(Style.StateAnimations or {})
      for StateName, StateId in pairs(Style.VisualStates or {}) do
        Node.visualStates[StateName] = StateId
      end
      Node.material = Match3Util.Copy(Style.Material)
      if Style.Renderer == "UMG" then
        local Widget = Style.Widget or {}
        Node.widget = {
          referenceSize = Match3Util.Copy(Widget.ReferenceSize or {128, 128}),
          animation = Widget.AnimationName or "",
          duration = Widget.DurationSeconds or 0.2,
          maxConcurrent = Widget.MaxConcurrent or 128
        }
      end
    end
  end
end

function Match3TransmissionMechanismPresentation.AppendMotion(Packet, Record, Config, StartTime)
  local Binding = Config.Bindings.MechanismEffectBindings.Transmission
  local Effect = Binding and Config.Effects[Binding.ActivateEffectId]
  if not Effect or not Effect.bEnabled then
    return StartTime, StartTime
  end
  if Effect.Placement ~= "RouteTraceCells" then
    return Match3Failure.Reject("Transmission\230\149\136\230\158\156\229\191\133\233\161\187\228\184\186RouteTraceCells")
  end
  local Seen = {}
  for _, Change in ipairs(Record.Changes or {}) do
    local Before = Change.Before
    if Before then
      local Key = Before.Row .. "," .. Before.Column
      if not Seen[Key] and #Packet.effects < math.floor(Config.MaxEffectInstances * Config.DecorationDensity) then
        Seen[Key] = true
        Packet.effects[#Packet.effects + 1] = {
          resource = Effect.WidgetResourceId,
          animation = Effect.AnimationName,
          delay = StartTime,
          duration = Effect.DurationSeconds,
          position = {
            Before.Column - 0.5,
            Before.Row - 0.5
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
          effectId = Effect.EffectId
        }
      end
    end
  end
  return StartTime + Effect.DurationSeconds * Effect.ImpactNormalizedTime, StartTime + Effect.DurationSeconds
end

return Match3Failure.Expose(Match3TransmissionMechanismPresentation)
