local lc_B_ComedyAndTragedyJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_ComedyAndTragedyJoker:InitializeByType()
  self.RetriggerCount = self.Params[1] or 1
end

function lc_B_ComedyAndTragedyJoker:GetCardRetriggerCount(card, jokers)
  local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
  if HandRecognizer.IsCardConsideredFace(card, jokers) then
    return self.RetriggerCount
  end
  return 0
end

return lc_B_ComedyAndTragedyJoker
