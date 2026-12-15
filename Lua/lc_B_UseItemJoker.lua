local lc_B_UseItemJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_UseItemJoker:InitializeByType()
  self.ItemTypeID = self.Params[1] or 0
  self.TriggerCount = self.Params[2] or 1
  self.GrowthMult = self.Params[3] or 0
  self.MultMultiplier = self.Params[4] or 1.0
  self._useCount = 0
  if self.TriggerCount <= 0 then
    self.TriggerCount = 1
  end
end

function lc_B_UseItemJoker:OnItemUsed(itemType, gameManager, data, selectedCards)
  if 0 ~= self.ItemTypeID and itemType ~= self.ItemTypeID then
    return
  end
  self._useCount = self._useCount + 1
  local times = math.floor(self._useCount / self.TriggerCount)
  self.MultMultiplier = (self.Params[4] or 1.0) + times * self.GrowthMult
end

function lc_B_UseItemJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_UseItemJoker:GetTrackedScoringAttributes()
  return {
    "MultMultiplier"
  }
end

function lc_B_UseItemJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = self.MultMultiplier or 1.0
    }
  }
end

function lc_B_UseItemJoker:_GetJokerDescParams(gameManager)
  return {
    self.TriggerCount or 1,
    self.GrowthMult or 0
  }
end

function lc_B_UseItemJoker:SerializeCustomState()
  return {
    {
      key = "UseCount",
      value = self._useCount or 0
    }
  }
end

function lc_B_UseItemJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "UseCount" then
      self._useCount = kv.value or 0
      local times = math.floor(self._useCount / self.TriggerCount)
      self.MultMultiplier = (self.Params[4] or 1.0) + times * self.GrowthMult
    end
  end
end

return lc_B_UseItemJoker
