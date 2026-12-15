local lc_B_SparePairJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_SparePairJoker:InitializeByType()
  self.UnScoreCount = self.Params[1] or 2
  self.GrowthMult = self.Params[2] or 0
  self.Mult = self.Params[3] or 0
end

function lc_B_SparePairJoker:OnJokerMult(ctx)
  local playedCount = ctx.playCards and #ctx.playCards or 0
  local scoringCount = ctx.cards and #ctx.cards or 0
  local unnScoringCount = math.max(0, playedCount - scoringCount)
  if unnScoringCount == self.UnScoreCount then
    self.Mult = self.Mult + self.GrowthMult
  end
  return self.Mult
end

function lc_B_SparePairJoker:GetTrackedScoringAttributes()
  return {"Mult"}
end

function lc_B_SparePairJoker:SerializeCustomState()
  return {
    {
      key = "Mult",
      value = self.Mult
    }
  }
end

function lc_B_SparePairJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Mult" then
      self.Mult = kv.value or 0
    end
  end
end

function lc_B_SparePairJoker:_GetJokerDescParams(gameManager)
  return {
    self.UnScoreCount or 0,
    self.GrowthMult or 0
  }
end

function lc_B_SparePairJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = self.Mult
    }
  }
end

return lc_B_SparePairJoker
