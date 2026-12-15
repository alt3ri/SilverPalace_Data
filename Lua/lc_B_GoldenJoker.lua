local lc_B_GoldenJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_GoldenJoker:InitializeByType()
  self.MoneyPerRound = self.Params[1] or 4
end

function lc_B_GoldenJoker:OnBlindSettle(gameManager, opts)
  return self.MoneyPerRound
end

return lc_B_GoldenJoker
