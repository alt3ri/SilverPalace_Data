local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3InventoryPresentation = {}

function Match3InventoryPresentation.Preparation(Config)
  local Templates = {}
  local RegisteredResources = {}
  for _, Binding in ipairs(Config.Inventory.ItemBindings) do
    local Effect = Config.Effects[Binding.RewardEffectId or Config.Inventory.RewardEffectId]
    if Effect and Effect.bEnabled and not RegisteredResources[Effect.WidgetResourceId] then
      Templates[#Templates + 1] = {
        resource = Effect.WidgetResourceId,
        labelWidgetName = Config.Inventory.LabelWidgetName
      }
      RegisteredResources[Effect.WidgetResourceId] = true
    end
  end
  return Templates
end

function Match3InventoryPresentation.Append(Packet, Record, Board, Config, StartTime, SourceState, PreviousItems)
  local Settings = Config.Inventory
  local EndTime = StartTime
  if not Record.HUD then
    return EndTime
  end
  local VisibleSlots = {}
  for _, ItemId in ipairs(Board.level.itemSlots or {}) do
    VisibleSlots[ItemId] = true
  end
  for _, Binding in ipairs(Settings.ItemBindings) do
    local ItemId = Binding.ItemId
    local Effect = Config.Effects[Binding.RewardEffectId or Settings.RewardEffectId]
    local Count = (Record.HUD.Items or {})[ItemId] or 0
    local Delta = Count - (PreviousItems[ItemId] or 0)
    PreviousItems[ItemId] = Count
    if 0 ~= Delta then
      local bFly = Record.Kind == "grantItems" and Delta > 0 and nil ~= SourceState and (Board.level.itemSlots == nil or true == VisibleSlots[ItemId])
      local ArrivalTime = StartTime + (bFly and Settings.FlightDurationSeconds or 0)
      if bFly and Effect and Effect.bEnabled and #Packet.effects < math.floor(Config.MaxEffectInstances * Config.DecorationDensity) then
        local SourceNode = Match3StyleResolver.Build(SourceState, Config, 1)
        Packet.effects[#Packet.effects + 1] = {
          resource = Effect.WidgetResourceId,
          animation = Effect.AnimationName,
          delay = StartTime,
          duration = Settings.FlightDurationSeconds,
          position = {
            SourceNode.position[1] + SourceNode.size[1] * 0.5,
            SourceNode.position[2] + SourceNode.size[2] * 0.5
          },
          size = {
            Effect.DecorativeScale,
            Effect.DecorativeScale
          },
          pivot = Match3Util.Copy(Effect.Pivot),
          referenceSize = Match3Util.Copy(Effect.ReferenceSize),
          layer = "ScreenEffects",
          animationStart = Effect.AnimationStartNormalized,
          animationEnd = Effect.AnimationEndNormalized,
          maxConcurrent = Effect.MaxConcurrent,
          targetAnchor = "HUD.Item." .. ItemId,
          arcHeightCells = Settings.FlightArcHeightCells,
          endScale = Settings.FlightEndScale,
          tint = Match3Util.Copy(Binding.Tint),
          label = Binding.Label .. "+" .. Delta,
          labelWidgetName = Settings.LabelWidgetName,
          effectId = Effect.EffectId
        }
      end
      Packet.markers[#Packet.markers + 1] = {
        time = ArrivalTime,
        sequence = Record.Sequence,
        inventoryProgress = {item = ItemId, delta = Delta}
      }
      EndTime = math.max(EndTime, ArrivalTime)
    end
  end
  return EndTime
end

return Match3Failure.Expose(Match3InventoryPresentation)
