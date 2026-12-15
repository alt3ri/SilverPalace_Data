local lc_B_HorrorFaceJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HorrorFaceJoker:InitializeByType()
  self.ChipsBonus = self.Params[1] or 30
end

function lc_B_HorrorFaceJoker:OnCardChips(ctx)
  local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
  local jokers = ctx.gameManager and ctx.gameManager.JokerSlots or nil
  if HandRecognizer.IsCardConsideredFace(ctx.card, jokers) then
    return ctx.currentChips + self.ChipsBonus
  end
  return ctx.currentChips
end

return lc_B_HorrorFaceJoker
