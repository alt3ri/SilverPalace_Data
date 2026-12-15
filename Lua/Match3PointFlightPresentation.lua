local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3PointFlightPresentation = {}

function Match3PointFlightPresentation.Append(Packet, Origin, Targets, Effect, Config, StartTime)
  if not Effect or not Effect.bEnabled then
    return StartTime
  end
  local Budget = math.floor(Config.MaxEffectInstances * Config.DecorationDensity)
  local SeenTargets, CreatedCount = {}, 0
  for _, Target in ipairs(Targets) do
    local Key = Target.r .. "," .. Target.c
    if not SeenTargets[Key] and Budget > #Packet.effects then
      SeenTargets[Key] = true
      Packet.effects[#Packet.effects + 1] = {
        resource = Effect.WidgetResourceId,
        animation = Effect.AnimationName,
        delay = StartTime,
        duration = Effect.DurationSeconds,
        position = {
          Origin.c - 0.5,
          Origin.r - 0.5
        },
        targetPosition = {
          Target.c - 0.5,
          Target.r - 0.5
        },
        size = {
          Effect.DecorativeScale,
          Effect.DecorativeScale
        },
        pivot = Match3Util.Copy(Effect.Pivot),
        referenceSize = Match3Util.Copy(Effect.ReferenceSize),
        layer = Effect.Layer,
        animationStart = Effect.AnimationStartNormalized,
        animationEnd = Effect.AnimationEndNormalized,
        maxConcurrent = Effect.MaxConcurrent,
        arcHeightCells = Effect.FlightArcHeightCells,
        travelCurve = Effect.FlightCurve,
        tint = Match3Util.Copy(Effect.FlightTint),
        effectId = Effect.EffectId,
        impact = 1
      }
      CreatedCount = CreatedCount + 1
    end
  end
  return StartTime + (CreatedCount > 0 and Effect.DurationSeconds or 0)
end

return Match3Failure.Expose(Match3PointFlightPresentation)
