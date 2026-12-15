local lc_B_T_HermitTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")
local HermitMoneyBonusLimit = 20

function lc_B_T_HermitTarot:Use(selectedCards, gameManager)
  gameManager.CurrentMoney = math.min(gameManager.CurrentMoney, HermitMoneyBonusLimit) + gameManager.CurrentMoney
  return true
end

function lc_B_T_HermitTarot:MinumSelectedCardIndices()
  return 0
end

function lc_B_T_HermitTarot:MaximumSelectedCardIndices()
  return self.Config.UseCount or 0
end

return lc_B_T_HermitTarot
