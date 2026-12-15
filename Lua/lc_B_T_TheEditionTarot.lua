local lc_B_T_TheEditionTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheEditionTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheEditionTarot:Use(selectedCards, gameManager)
  local targetEdition = self.Config and self.Config.Param or 2
  for _, card in ipairs(selectedCards) do
    card.Edition = targetEdition
  end
  return true
end

return lc_B_T_TheEditionTarot
