local lc_B_SuitJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_SuitJoker:InitializeByType()
  local EBalatroPorkerSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
  local EBalatroJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  if self.JokerType == EBalatroJokerType.GreedJoker then
    self.TargetSuit = EBalatroPorkerSuit.Diamonds
  elseif self.JokerType == EBalatroJokerType.LustJoker then
    self.TargetSuit = EBalatroPorkerSuit.Hearts
  elseif self.JokerType == EBalatroJokerType.WrathJoker then
    self.TargetSuit = EBalatroPorkerSuit.Spades
  elseif self.JokerType == EBalatroJokerType.GluttonyJoker then
    self.TargetSuit = EBalatroPorkerSuit.Clubs
  end
  self.MultBonus = self.Params[1] or 3
end

function lc_B_SuitJoker:OnCardMult(ctx)
  if ctx.card.SuitDismissed and ctx.card:SuitDismissed() then
    return self.MultBonus
  end
  if ctx.card.Suit == self.TargetSuit then
    return self.MultBonus
  end
  local jokers = ctx.gameManager and ctx.gameManager.JokerSlots or {}
  for _, joker in ipairs(jokers) do
    if joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.BlurredJoker then
      local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
      local cardIsRed = ctx.card.Suit == eSuit.Hearts or ctx.card.Suit == eSuit.Spades
      local targetIsRed = self.TargetSuit == eSuit.Hearts or self.TargetSuit == eSuit.Spades
      if cardIsRed == targetIsRed then
        return self.MultBonus
      end
      break
    end
  end
  return 0
end

function lc_B_SuitJoker:GetCustomDebugFields()
  return {
    {
      key = "TargetSuit",
      value = self.TargetSuit
    }
  }
end

return lc_B_SuitJoker
