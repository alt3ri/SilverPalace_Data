local lc_B_HandGrowJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandGrowJoker:InitializeByType()
  self.TargetHandType = self.Params[1] or 0
  self.GrowthMult = self.Params[2] or 0
  self.Mult = self.Params[3] or 0
  self._accumulated = false
end

function lc_B_HandGrowJoker:OnBeforeScore(cards)
  self._accumulated = false
  return cards
end

function lc_B_HandGrowJoker:OnJokerMult(ctx)
  if not self._accumulated and ctx.allHandTypes then
    self._accumulated = true
    for i, handType in ipairs(ctx.allHandTypes) do
      if handType == self.TargetHandType then
        self.Mult = self.Mult + self.GrowthMult
        break
      end
    end
  end
  return self.Mult
end

function lc_B_HandGrowJoker:GetTrackedScoringAttributes()
  return {"Mult"}
end

function lc_B_HandGrowJoker:SerializeCustomState()
  return {
    {
      key = "Mult",
      value = math.floor(self.Mult * 1000)
    }
  }
end

function lc_B_HandGrowJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Mult" then
      self.Mult = (kv.value or 0) / 1000
    end
  end
end

function lc_B_HandGrowJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 0,
    self.Mult or 0
  }
end

return lc_B_HandGrowJoker
