local lc_B_AlfPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")

function lc_B_AlfPlayerEffect:InitializePlayerEffect()
  self.IncreaseJokerSlotCount = self.Params[1] or 1
  self.DecreaseHandsCountCount = -(self.Params[2] or 1)
end

function lc_B_AlfPlayerEffect:GetJokerSlotLimitModifier()
  return self.IncreaseJokerSlotCount
end

function lc_B_AlfPlayerEffect:GetHandsPerRoundModifier()
  return self.DecreaseHandsCountCount
end

return lc_B_AlfPlayerEffect
