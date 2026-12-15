local lc_B_T_HierophantTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_HierophantTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_HierophantTarot:Use(selectedCards, gameManager)
  local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  for _, card in ipairs(selectedCards) do
    card:ApplyBuff(eBuff.BonusCard)
  end
  return true
end

return lc_B_T_HierophantTarot
