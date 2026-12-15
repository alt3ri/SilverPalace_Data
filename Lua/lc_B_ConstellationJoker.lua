local lc_B_ConstellationJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_ConstellationJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 1
  self.GrowthMult = self.Params[2] or 0.1
  self.MultMultiplier = self.Params[3] or 1.0
  self.PlanetsUsed = 0
end

function lc_B_ConstellationJoker:OnPlanetUsed()
  self.PlanetsUsed = self.PlanetsUsed + 1
end

function lc_B_ConstellationJoker:OnJokerMultMul(ctx)
  local times = math.floor(self.PlanetsUsed / self.TriggerCount)
  return self.MultMultiplier + times * self.GrowthMult
end

function lc_B_ConstellationJoker:SerializeCustomState()
  return {
    {
      key = "PlanetsUsed",
      value = self.PlanetsUsed or 0
    }
  }
end

function lc_B_ConstellationJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "PlanetsUsed" then
      self.PlanetsUsed = kv.value or 0
    end
  end
end

function lc_B_ConstellationJoker:_BuildTipDescEntries(gameManager, TipKey)
  local times = math.floor((self.PlanetsUsed or 0) / self.TriggerCount)
  local val = (self.MultMultiplier or 1.0) + times * (self.GrowthMult or 0)
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = val
    }
  }
end

function lc_B_ConstellationJoker:_GetJokerDescParams(gameManager)
  local times = math.floor((self.PlanetsUsed or 0) / self.TriggerCount)
  local val = (self.MultMultiplier or 1.0) + times * (self.GrowthMult or 0)
  return {
    self.TriggerCount or 1,
    self.GrowthMult or 0,
    val
  }
end

return lc_B_ConstellationJoker
