local lc_B_BenthamPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")

function lc_B_BenthamPlayerEffect:InitializePlayerEffect()
  self.HandsRemainingMultiMoney = self.Params[1] or 0
  self.DiscardsRemainingMultiMoney = self.Params[2] or 0
end

function lc_B_BenthamPlayerEffect:OnBlindSettle(gameManager)
  if not gameManager then
    return 0
  end
  local HandsRemainingMoney = gameManager.HandsRemaining * self.HandsRemainingMultiMoney
  local DiscardsRemainingMoney = gameManager.DiscardsRemaining * self.DiscardsRemainingMultiMoney
  _SP.Logger.LogFormat("lc_B_BenthamPlayerEffect:OnBlindSettle HandsRemaining: %s, DiscardsRemaining: %s, HandsRemainingMoney: %s, DiscardsRemainingMoney: %s", tostring(gameManager.HandsRemaining), tostring(gameManager.DiscardsRemaining), tostring(HandsRemainingMoney), tostring(DiscardsRemainingMoney))
  return HandsRemainingMoney + DiscardsRemainingMoney
end

function lc_B_BenthamPlayerEffect:OnBlindAwardCalcMoneyProfit()
  return false
end

return lc_B_BenthamPlayerEffect
