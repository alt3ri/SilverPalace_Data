local lc_B_YorickJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_YorickJoker:InitializeByType()
  self.TotalDiscarded = 0
  self.DiscardThreshold = self.Params[1] or 23
  self.GrowthMult = self.Params[2] or 1
  self.MultMultiplier = self.Params[3] or 1.0
end

function lc_B_YorickJoker:OnDiscard(discardedCards, gameManager)
  self.TotalDiscarded = self.TotalDiscarded + #discardedCards
  local times = math.floor(self.TotalDiscarded / self.DiscardThreshold)
  self.MultMultiplier = (self.Params[3] or 1.0) + times * self.GrowthMult
end

function lc_B_YorickJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_YorickJoker:SerializeCustomState()
  return {
    {
      key = "TotalDiscarded",
      value = self.TotalDiscarded or 0
    }
  }
end

function lc_B_YorickJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "TotalDiscarded" then
      self.TotalDiscarded = kv.value or 0
    end
  end
  local times = math.floor(self.TotalDiscarded / self.DiscardThreshold)
  self.MultMultiplier = (self.Params[3] or 1.0) + times * self.GrowthMult
end

function lc_B_YorickJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

return lc_B_YorickJoker
