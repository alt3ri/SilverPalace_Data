local lc_B_PhotographJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_PhotographJoker:InitializeByType()
  self.FaceMultiplier = self.Params[1] or 2.0
  self._triggeredThisScore = false
  self._triggeredCardIndex = nil
end

function lc_B_PhotographJoker:OnBeforeScore(cards)
  self._triggeredThisScore = false
  self._triggeredCardIndex = nil
  return cards
end

function lc_B_PhotographJoker:OnCardMultMul(ctx)
  local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
  if self._triggeredCardIndex and ctx.cardIndex == self._triggeredCardIndex then
    return self.FaceMultiplier
  end
  local jokers = ctx.gameManager and ctx.gameManager.JokerSlots or nil
  if not self._triggeredThisScore and HandRecognizer.IsCardConsideredFace(ctx.card, jokers) then
    self._triggeredThisScore = true
    self._triggeredCardIndex = ctx.cardIndex
    return self.FaceMultiplier
  end
  return 1.0
end

return lc_B_PhotographJoker
