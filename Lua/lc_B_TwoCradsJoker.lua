local lc_B_TwoCradsJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_TwoCradsJoker:InitializeByType()
  self.ScoreCount = self.Params[1] or 2
  self.Mult = self.Params[2] or 0
end

function lc_B_TwoCradsJoker:OnJokerMult(ctx)
  local count = ctx.cards and #ctx.cards or 0
  if count == self.ScoreCount then
    return self.Mult
  end
  return 0
end

function lc_B_TwoCradsJoker:_GetJokerDescParams(gameManager)
  return {
    self.ScoreCount or 0,
    self.Mult or 0
  }
end

return lc_B_TwoCradsJoker
