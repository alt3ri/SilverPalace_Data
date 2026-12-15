local lc_B_T_TheTowerTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheTowerTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheTowerTarot:Use(selectedCards, gameManager)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  for _, card in ipairs(selectedCards) do
    card:ApplyBuff(EBalatroPorkerBuff.StoneCard)
  end
  return true
end

return lc_B_T_TheTowerTarot
