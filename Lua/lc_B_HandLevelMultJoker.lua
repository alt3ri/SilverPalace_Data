local lc_B_HandLevelMultJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandLevelMultJoker:InitializeByType()
  self.Coefficient = self.Params[1] or 0
end

return lc_B_HandLevelMultJoker
