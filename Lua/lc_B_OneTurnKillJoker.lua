local lc_B_OneTurnKillJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_OneTurnKillJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.GrowthMult = self.Params[2] or 0
  self.MultMultiplier = self.Params[3] or 1.0
  self.MoneyValue = self.Params[4] or 0
  self._handsPlayed = 0
  self._triggered = false
end

function lc_B_OneTurnKillJoker:OnRoundStart(gameManager)
  self._handsPlayed = 0
  self._triggered = false
  self.bAddMoney = false
end

function lc_B_OneTurnKillJoker:OnBeforeScore(cards)
  self._handsPlayed = self._handsPlayed + 1
  return cards
end

function lc_B_OneTurnKillJoker:OnRoundEnd(gameManager)
  if self._triggered then
    return
  end
  self._triggered = true
  local won = (gameManager._lastScoreAchieved or 0) >= (gameManager.TargetScore or 0)
  if won and self._handsPlayed <= self.TriggerCount then
    self.MultMultiplier = self.MultMultiplier + self.GrowthMult
  else
    self.AddMoney = true
  end
end

function lc_B_OneTurnKillJoker:OnBlindSettle(gameManager, opts)
  if self.AddMoney then
    return self.MoneyValue
  end
  return 0
end

function lc_B_OneTurnKillJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_OneTurnKillJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

function lc_B_OneTurnKillJoker:SerializeCustomState()
  return {
    {
      key = "MultMultiplier",
      value = math.floor(self.MultMultiplier * 1000)
    }
  }
end

function lc_B_OneTurnKillJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "MultMultiplier" then
      self.MultMultiplier = (kv.value or 1000) / 1000
    end
  end
end

function lc_B_OneTurnKillJoker:_GetJokerDescParams(gameManager)
  return {
    self.TriggerCount or 0,
    self.GrowthMult or 0,
    self.MoneyValue or 0,
    self.MultMultiplier or 1.0
  }
end

return lc_B_OneTurnKillJoker
