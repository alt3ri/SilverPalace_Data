local lc_B_FacelessJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_FacelessJoker:InitializeByType()
  self.MinFaceCards = self.Params[1] or 3
  self.MoneyReward = self.Params[2] or 5
end

function lc_B_FacelessJoker:OnDiscard(discardedCards, gameManager)
  if not discardedCards then
    return
  end
  local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
  local jokers = gameManager and gameManager.JokerSlots or nil
  local faceCardCount = 0
  for _, card in ipairs(discardedCards) do
    if HandRecognizer.IsCardConsideredFace(card, jokers) then
      faceCardCount = faceCardCount + 1
    end
  end
  if faceCardCount >= self.MinFaceCards then
    gameManager.CurrentMoney = gameManager.CurrentMoney + self.MoneyReward
  end
end

return lc_B_FacelessJoker
