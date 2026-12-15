local lc_B_JQKMultJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")

function lc_B_JQKMultJoker:InitializeByType()
  self.MultValue = self.Params[1] or 0
end

function lc_B_JQKMultJoker:OnCardMult(ctx)
  if HandRecognizer.IsCardConsideredFace(ctx.card, ctx.gameManager.JokerSlots) then
    return self.MultValue
  end
  return 0
end

return lc_B_JQKMultJoker
