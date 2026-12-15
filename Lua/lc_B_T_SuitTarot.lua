local lc_B_T_SuitTarot = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TarotBase")

function lc_B_T_SuitTarot:MinumSelectedCardIndices()
  return 1
end

local TypeToSuitMap = {
  [_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheStar] = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit.Diamonds,
  [_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheMoon] = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit.Clubs,
  [_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheSun] = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit.Hearts,
  [_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheWorld] = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit.Spades
}

function lc_B_T_SuitTarot:Use(selectedCards, gameManager)
  local targetSuit = TypeToSuitMap[self.TarotType]
  if not targetSuit then
    return false
  end
  for _, card in ipairs(selectedCards) do
    card.Suit = targetSuit or card.Suit
  end
  gameManager:SortHandCards()
  return true
end

return lc_B_T_SuitTarot
