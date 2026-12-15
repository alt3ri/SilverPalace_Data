local lc_B_DiscordGrowJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_DiscordGrowJoker:InitializeByType()
  self.MinDiscards = self.Params[1] or 0
  self.GrowthMult = self.Params[2] or 0
  self.MultMultiplier = self.Params[3] or 1.0
end

function lc_B_DiscordGrowJoker:OnRoundEnd(gameManager)
  if gameManager and gameManager.DiscardsRemaining >= self.MinDiscards then
    self.MultMultiplier = self.MultMultiplier + self.GrowthMult
  end
end

function lc_B_DiscordGrowJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_DiscordGrowJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

function lc_B_DiscordGrowJoker:SerializeCustomState()
  return {
    {
      key = "MultMultiplier",
      value = math.floor(self.MultMultiplier * 1000)
    }
  }
end

function lc_B_DiscordGrowJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "MultMultiplier" then
      self.MultMultiplier = (kv.value or 1000) / 1000
    end
  end
end

function lc_B_DiscordGrowJoker:_GetJokerDescParams(gameManager)
  return {
    self.MinDiscards or 0,
    self.GrowthMult or 0,
    self.MultMultiplier or 1.0
  }
end

return lc_B_DiscordGrowJoker
