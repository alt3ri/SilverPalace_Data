local lc_B_LuckyTriggerJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_LuckyTriggerJoker:InitializeByType()
  self.LuckyTriggerCount = 0
  self.GrowthMult = self.Params[1] or 0.25
  self.BaseMult = self.Params[2] or 1
  self.MultMultiplier = 1.0
end

function lc_B_LuckyTriggerJoker:OnJokerMultMul(ctx)
  if ctx.luckyTriggerCount and ctx.luckyTriggerCount > 0 then
    self.LuckyTriggerCount = self.LuckyTriggerCount + (ctx.luckyTriggerCount or 0)
    if self.LuckyTriggerCount > 0 then
      self.MultMultiplier = self.BaseMult + self.GrowthMult * self.LuckyTriggerCount
      return self.MultMultiplier
    end
  end
  self.MultMultiplier = self.BaseMult + self.GrowthMult * self.LuckyTriggerCount
  return self.MultMultiplier
end

function lc_B_LuckyTriggerJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

function lc_B_LuckyTriggerJoker:SerializeCustomState()
  return {
    {
      key = "LuckyTriggerCount",
      value = self.LuckyTriggerCount
    }
  }
end

function lc_B_LuckyTriggerJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "LuckyTriggerCount" then
      self.LuckyTriggerCount = kv.value or 0
    end
  end
end

function lc_B_LuckyTriggerJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 0
  }
end

function lc_B_LuckyTriggerJoker:_BuildTipDescEntries(gameManager, TipKey)
  local MultMultiplier = self.LuckyTriggerCount > 0 and self.BaseMult + self.GrowthMult * self.LuckyTriggerCount or 1.0
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = MultMultiplier
    }
  }
end

return lc_B_LuckyTriggerJoker
