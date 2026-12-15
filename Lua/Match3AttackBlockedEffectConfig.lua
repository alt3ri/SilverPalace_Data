local Match3AttackBlockedEffectConfig = {
  MaxConcurrent = 32,
  PoolPrewarm = 1,
  Renderer = "UMG",
  AnimationEndNormalized = 1,
  Pivot = {0.5, 0.5},
  EffectId = "AttackBlocked",
  Placement = "AttackTraceCells",
  AnimationName = "Anim_Play",
  Layer = "BoardEffects",
  AnimationStartNormalized = 0,
  ReferenceSize = {128, 128}
}
return Match3AttackBlockedEffectConfig
