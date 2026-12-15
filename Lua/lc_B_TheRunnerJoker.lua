local lc_B_TheRunnerJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_TheRunnerJoker:InitializeByType()
  self.TargetHandType = self.Params[1] or 0
  self.GrowthChips = self.Params[2] or 15
  self.Chips = 0
end

function lc_B_TheRunnerJoker:GetTrackedScoringAttributes()
  return {"Chips"}
end

function lc_B_TheRunnerJoker:OnJokerChips(ctx)
  if not self:ContainsHandType(ctx.allHandTypes, self.TargetHandType) then
    return self.Chips
  end
  local oldChips = self.Chips or 0
  self.Chips = oldChips + self.GrowthChips
  return self.Chips
end

function lc_B_TheRunnerJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = self.Chips or 0
    }
  }
end

function lc_B_TheRunnerJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthChips or 0,
    self.Chips or 0
  }
end

return lc_B_TheRunnerJoker
