local lc_B_HandLevelChipsJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandLevelChipsJoker:InitializeByType()
  self.Coefficient = self.Params[1] or 1
  self.ChipsPerLevel = self.Params[2] or 0
end

function lc_B_HandLevelChipsJoker:OnJokerChips(ctx)
  local gm = ctx.gameManager
  if not (gm and gm.HandLevels and ctx.allHandTypes) or 0 == #ctx.allHandTypes then
    return 0
  end
  local mainHandType = ctx.allHandTypes[1]
  local level = gm.HandLevels[mainHandType] or 1
  local coeff = self.Coefficient > 0 and self.Coefficient or 1
  self.ChipsValue = math.floor(level / coeff) * self.ChipsPerLevel
  return self.ChipsValue
end

function lc_B_HandLevelChipsJoker:_GetJokerDescParams(gameManager)
  return {
    self.ChipsPerLevel or 0,
    self.ChipsValue or 0
  }
end

return lc_B_HandLevelChipsJoker
