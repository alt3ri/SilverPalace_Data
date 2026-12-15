local Match3BombExplosionEffectConfig = {
  MaxConcurrent = 12,
  PoolPrewarm = 2,
  Renderer = "UMG",
  AnimationEndNormalized = 1,
  Pivot = {0.5, 0.5},
  EffectId = "BombExplosion",
  Placement = "AttackTraceArea",
  AnimationName = "Anim_Play",
  Layer = "BoardEffects",
  AnimationStartNormalized = 0,
  ReferenceSize = {128, 128}
}
return Match3BombExplosionEffectConfig
