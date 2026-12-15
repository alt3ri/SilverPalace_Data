local lc_B_RosyPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")

function lc_B_RosyPlayerEffect:InitializePlayerEffect()
  self.IncreaseMoney = self.Params[1] or 10
  self.bRoundStartIncrease = false
end

function lc_B_RosyPlayerEffect:OnRoundStart(gameManager)
end

return lc_B_RosyPlayerEffect
