local lc_B_ArgosPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")

function lc_B_ArgosPlayerEffect:InitializePlayerEffect()
  self.IncreaseHandLimitCount = self.Params[1] or 2
  self.DecreaseJokerSlotCount = -(self.Params[2] or 1)
end

function lc_B_ArgosPlayerEffect:GetJokerSlotLimitModifier()
  return self.DecreaseJokerSlotCount
end

function lc_B_ArgosPlayerEffect:GetHandLimitModifier()
  return self.IncreaseHandLimitCount
end

return lc_B_ArgosPlayerEffect
