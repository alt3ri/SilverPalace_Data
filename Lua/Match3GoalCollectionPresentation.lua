local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalCollectionPresentation = {}

function Match3GoalCollectionPresentation.Preparation(Config)
  local Effect = Config.Effects[Config.HUD.GoalCollectEffectId]
  local Templates = {}
  if Effect and Effect.bEnabled then
    Templates[1] = {
      resource = Effect.WidgetResourceId,
      labelWidgetName = Config.HUD.GoalFlyLabelWidgetName
    }
  end
  return Templates
end

function Match3GoalCollectionPresentation.Append(Packet, Record, Board, Config, EarliestTime, EntityImpactTimes)
  local EndTime = EarliestTime
  local Settings = Config.HUD
  local Effect = Config.Effects[Settings.GoalCollectEffectId]
  local Budget = math.floor(Config.MaxEffectInstances * Config.DecorationDensity)
  for _, Progress in ipairs(Record.GoalProgress or {}) do
    local Goal = Board.goals[Progress.GoalIndex]
    if not Goal then
      return Match3Failure.Reject("\231\155\174\230\160\135\230\157\165\230\186\144\229\188\149\231\148\168\228\184\141\229\173\152\229\156\168\231\154\132\231\155\174\230\160\135\230\167\189")
    end
    local Before = math.min(Progress.BeforeProgress, Goal.definition.count)
    local After = math.min(Progress.AfterProgress, Goal.definition.count)
    if Before ~= After then
      local Source = Progress.SourceState
      local StartTime = math.max(EarliestTime, EntityImpactTimes[Progress.Event.id] or 0)
      local bHasSource = nil ~= Source and Progress.Event.kind ~= "score"
      local ArrivalTime = StartTime + (bHasSource and Settings.GoalFlyDurationSeconds or 0)
      if bHasSource and Effect and Effect.bEnabled and Budget > #Packet.effects then
        local SourceNode = Match3StyleResolver.Build(Source, Config, 1)
        Packet.effects[#Packet.effects + 1] = {
          resource = Effect.WidgetResourceId,
          animation = Effect.AnimationName,
          delay = StartTime,
          duration = Settings.GoalFlyDurationSeconds,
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
          targetAnchor = "HUD.Goal." .. Progress.GoalIndex,
          arcHeightCells = Settings.GoalFlyArcHeightCells,
          endScale = Settings.GoalFlyEndScale,
          tint = Match3Util.Copy(SourceNode.color),
          label = SourceNode.label or "",
          labelWidgetName = Settings.GoalFlyLabelWidgetName,
          effectId = Effect.EffectId
        }
      end
      Packet.markers[#Packet.markers + 1] = {
        time = ArrivalTime,
        sequence = Record.Sequence,
        goalProgress = {
          index = Progress.GoalIndex,
          value = After,
          delta = After - Before,
          eventOrder = Progress.Event.order
        }
      }
      EndTime = math.max(EndTime, ArrivalTime)
    end
  end
  return EndTime
end

return Match3Failure.Expose(Match3GoalCollectionPresentation)
