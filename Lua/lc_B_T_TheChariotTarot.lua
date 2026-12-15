local lc_B_T_TheChariotTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheChariotTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheChariotTarot:Use(selectedCards, gameManager)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  for _, card in ipairs(selectedCards) do
    card:ApplyBuff(EBalatroPorkerBuff.SteelCard)
  end
  return true
end

return lc_B_T_TheChariotTarot
