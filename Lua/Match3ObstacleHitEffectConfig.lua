local Match3ObstacleHitEffectConfig = {
  MaxConcurrent = 12,
  PoolPrewarm = 1,
  Renderer = "UMG",
  AnimationEndNormalized = 1,
  Pivot = {0.5, 0.5},
  EffectId = "ObstacleHit",
  Placement = "AttackTraceCells",
  AnimationName = "Anim_Play",
  Layer = "BoardEffects",
  AnimationStartNormalized = 0,
  ReferenceSize = {128, 128}
}
return Match3ObstacleHitEffectConfig
