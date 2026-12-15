local Match3RoostFlightEffectConfig = {
  Renderer = "UMG",
  Placement = "ActionTraceFlights",
  AnimationStartNormalized = 0,
  ReferenceSize = {128, 128},
  AnimationEndNormalized = 1,
  EffectId = "RoostFlight",
  MaxConcurrent = 32,
  AnimationName = "Anim_Play",
  Pivot = {0.5, 0.5},
  PoolPrewarm = 3,
  Layer = "BoardEffects"
}
return Match3RoostFlightEffectConfig
