local lc_B_T_EmpressTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")
local EmpressMultBonus = 4

function lc_B_T_EmpressTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_EmpressTarot:Use(selectedCards, gameManager)
  for _, card in ipairs(selectedCards) do
    card.BuffType = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.MultCard
    card.BuffValue = EmpressMultBonus
  end
  return true
end

return lc_B_T_EmpressTarot
