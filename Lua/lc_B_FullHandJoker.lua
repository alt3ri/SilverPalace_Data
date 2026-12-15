local lc_B_FullHandJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_FullHandJoker:InitializeByType()
  self.ScoreCount = self.Params[1] or 5
  self.GrowthMult = self.Params[2] or 0
  self.Mult = self.Params[3] or 0
end

function lc_B_FullHandJoker:OnJokerMult(ctx)
  local count = ctx.cards and #ctx.cards or 0
  if count == self.ScoreCount then
    self.Mult = self.Mult + self.GrowthMult
  end
  return self.Mult
end

function lc_B_FullHandJoker:GetTrackedScoringAttributes()
  return {"Mult"}
end

function lc_B_FullHandJoker:SerializeCustomState()
  return {
    {
      key = "Mult",
      value = self.Mult
    }
  }
end

function lc_B_FullHandJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Mult" then
      self.Mult = kv.value or 0
    end
  end
end

function lc_B_FullHandJoker:_GetJokerDescParams(gameManager)
  return {
    self.ScoreCount or 0,
    self.GrowthMult or 0
  }
end

function lc_B_FullHandJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = self.Mult
    }
  }
end

return lc_B_FullHandJoker
