local Match3ObstacleCollectEffectConfig = {
  MaxConcurrent = 12,
  PoolPrewarm = 1,
  Renderer = "UMG",
  AnimationEndNormalized = 1,
  Pivot = {0.5, 0.5},
  EffectId = "ObstacleCollect",
  Placement = "AttackTraceCells",
  AnimationName = "Anim_Play",
  Layer = "BoardEffects",
  AnimationStartNormalized = 0,
  ReferenceSize = {128, 128}
}
return Match3ObstacleCollectEffectConfig
