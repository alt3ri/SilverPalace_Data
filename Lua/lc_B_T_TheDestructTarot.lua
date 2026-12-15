local lc_B_T_TheDestructTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_TheDestructTarot:Use(selectedCards, gameManager)
  if not gameManager then
    return false
  end
  local selectCount = #selectedCards
  if selectCount > self:MaximumSelectedCardIndices() or selectCount < self:MinumSelectedCardIndices() then
    return false
  end
  local result = gameManager:DestroySpecifyHandCards(selectedCards)
  return result
end

return lc_B_T_TheDestructTarot
