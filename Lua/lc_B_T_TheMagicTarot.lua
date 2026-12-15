local lc_B_T_TheMagicTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheMagicTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheMagicTarot:Use(selectedCards, gameManager)
  local targetBuff = self.Config and self.Config.Param or 1
  for _, card in ipairs(selectedCards) do
    card:ApplyBuff(targetBuff)
  end
  return true
end

return lc_B_T_TheMagicTarot
