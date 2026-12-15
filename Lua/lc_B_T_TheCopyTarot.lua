local lc_B_T_TheCopyTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheCopyTarot:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TheCopyTarot:Use(selectedCards, gameManager)
  for _, card in ipairs(selectedCards) do
    gameManager:CopyPokerToDeck(card)
  end
  return true
end

return lc_B_T_TheCopyTarot
