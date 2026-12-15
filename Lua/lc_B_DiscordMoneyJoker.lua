local lc_B_DiscordMoneyJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_DiscordMoneyJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 1
  self.MoneyValue = self.Params[2] or 0
end

function lc_B_DiscordMoneyJoker:OnDiscard(discardedCards, gameManager)
  if not discardedCards then
    return
  end
  local count = 0
  for _, card in ipairs(discardedCards) do
    if card.BuffType and card.BuffType > 0 then
      count = count + 1
    end
  end
  if count >= self.TriggerCount then
    gameManager.CurrentMoney = gameManager.CurrentMoney + self.MoneyValue
  end
end

return lc_B_DiscordMoneyJoker
