local lc_B_T_TheJusticeTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheJusticeTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheJusticeTarot:Use(selectedCards, gameManager)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  for _, card in ipairs(selectedCards) do
    card:ApplyBuff(EBalatroPorkerBuff.GlassCard)
  end
  return true
end

return lc_B_T_TheJusticeTarot
