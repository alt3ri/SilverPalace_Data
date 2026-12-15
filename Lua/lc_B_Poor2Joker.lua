local lc_B_Poor2Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_Poor2Joker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.GrowthMult = self.Params[2] or 0
  self.Mult = self.Params[3] or 0
  self._pendingNonScoring = 0
  if self.TriggerCount <= 0 then
    self.TriggerCount = 1
  end
end

function lc_B_Poor2Joker:OnJokerMult(ctx)
  local playedCount = ctx.playCards and #ctx.playCards or 0
  local scoringCount = ctx.cards and #ctx.cards or 0
  local nonScoring = math.max(0, playedCount - scoringCount)
  if nonScoring > 0 then
    self._pendingNonScoring = self._pendingNonScoring + nonScoring
    local times = math.floor(self._pendingNonScoring / self.TriggerCount)
    if times > 0 then
      self.Mult = self.Mult + times * self.GrowthMult
      self._pendingNonScoring = self._pendingNonScoring % self.TriggerCount
    end
  end
  return self.Mult
end

function lc_B_Poor2Joker:GetTrackedScoringAttributes()
  return {"Mult"}
end

function lc_B_Poor2Joker:SerializeCustomState()
  return {
    {
      key = "Mult",
      value = math.floor(self.Mult * 1000)
    },
    {
      key = "Pending",
      value = self._pendingNonScoring or 0
    }
  }
end

function lc_B_Poor2Joker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Mult" then
      self.Mult = (kv.value or 0) / 1000
    elseif kv.key == "Pending" then
      self._pendingNonScoring = kv.value or 0
    end
  end
end

return lc_B_Poor2Joker
