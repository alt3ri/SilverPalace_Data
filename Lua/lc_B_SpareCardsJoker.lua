local lc_B_SpareCardsJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_SpareCardsJoker:InitializeByType()
  self.Addchip = self.Params[1] or 0
  self.Chips = 0
end

function lc_B_SpareCardsJoker:OnJokerChips(ctx)
  local playedCount = ctx.playCards and #ctx.playCards or 0
  local scoringCount = ctx.cards and #ctx.cards or 0
  local unnScoringCount = math.max(0, playedCount - scoringCount)
  self.Chips = unnScoringCount > 0 and unnScoringCount * self.Addchip or 0
  return self.Chips
end

function lc_B_SpareCardsJoker:_GetJokerDescParams(gameManager)
  return {
    self.Addchip or 0
  }
end

return lc_B_SpareCardsJoker
