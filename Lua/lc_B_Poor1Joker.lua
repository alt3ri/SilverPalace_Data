local lc_B_Poor1Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_Poor1Joker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.GrowthChips = self.Params[2] or 0
  self.Chips = self.Params[3] or 0
  self._pendingNonScoring = 0
  if self.TriggerCount <= 0 then
    self.TriggerCount = 1
  end
end

function lc_B_Poor1Joker:OnJokerChips(ctx)
  local gm = ctx.gameManager
  local playedCount = gm and gm.PlayedCards and #gm.PlayedCards or 0
  local scoringCount = ctx.cards and #ctx.cards or 0
  local nonScoring = math.max(0, playedCount - scoringCount)
  if nonScoring > 0 then
    self._pendingNonScoring = self._pendingNonScoring + nonScoring
    local times = math.floor(self._pendingNonScoring / self.TriggerCount)
    if times > 0 then
      self.Chips = self.Chips + times * self.GrowthChips
      self._pendingNonScoring = self._pendingNonScoring % self.TriggerCount
    end
  end
  return self.Chips
end

function lc_B_Poor1Joker:GetTrackedScoringAttributes()
  return {"Chips"}
end

function lc_B_Poor1Joker:SerializeCustomState()
  return {
    {
      key = "Chips",
      value = self.Chips or 0
    },
    {
      key = "Pending",
      value = self._pendingNonScoring or 0
    }
  }
end

function lc_B_Poor1Joker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Chips" then
      self.Chips = kv.value or 0
    elseif kv.key == "Pending" then
      self._pendingNonScoring = kv.value or 0
    end
  end
end

function lc_B_Poor1Joker:_GetJokerDescParams(gameManager)
  return {
    self.TriggerCount or 0,
    self.GrowthChips or 0,
    self.Chips or 0
  }
end

return lc_B_Poor1Joker
