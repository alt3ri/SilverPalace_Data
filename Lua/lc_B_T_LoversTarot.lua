local lc_B_T_LoversTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_LoversTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_LoversTarot:Use(selectedCards, gameManager)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local card = selectedCards[1]
  card:ApplyBuff(EBalatroPorkerBuff.WildCard)
  return true
end

return lc_B_T_LoversTarot
