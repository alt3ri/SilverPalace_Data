local lc_B_HologramJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HologramJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 1
  self.GrowthMult = self.Params[2] or 0.25
  self.MultMultiplier = self.Params[3] or 1.0
  self.CardsAdded = 0
end

function lc_B_HologramJoker:OnCardAddedToDeck()
  self.CardsAdded = self.CardsAdded + 1
  local times = math.floor(self.CardsAdded / self.TriggerCount)
  self.MultMultiplier = (self.Params[3] or 1.0) + times * self.GrowthMult
end

function lc_B_HologramJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_HologramJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

function lc_B_HologramJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = self.MultMultiplier or 1.0
    }
  }
end

function lc_B_HologramJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 0,
    self.MultMultiplier or 1.0
  }
end

return lc_B_HologramJoker
