local lc_B_LevelEffectBase = {}

function lc_B_LevelEffectBase:OnConstruct(effectType, gameManager)
  self.EffectType = effectType or 0
end

function lc_B_LevelEffectBase:GetDiscardsModifier()
  return 0
end

function lc_B_LevelEffectBase:GetHandsModifier()
  return 0
end

function lc_B_LevelEffectBase:GetHandLimitModifier()
  return 0
end

return _SP.LuaClass(lc_B_LevelEffectBase)
