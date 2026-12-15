local lc_B_SuitStraightJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_SuitStraightJoker:InitializeByType()
  self.TargetHandType = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand.Straight
  self.SameSuitCount = self.Params[1] or 3
  self.GrowthChip = self.Params[2] or 0
  self.Chips = self.Params[3] or 0
  self.bAccumulated = false
end

function lc_B_SuitStraightJoker:OnBeforeScore(cards)
  self.bAccumulated = false
  return cards
end

function lc_B_SuitStraightJoker:OnJokerChips(ctx)
  if not ctx.cards then
    return self.Chips
  end
  if not self.bAccumulated and ctx.allHandTypes then
    self.bAccumulated = true
    local bContainsTargetHandType = false
    for i, handType in ipairs(ctx.allHandTypes) do
      if handType == self.TargetHandType then
        bContainsTargetHandType = true
        break
      end
    end
    if bContainsTargetHandType then
      local modifiedRules = HandRecognizer.GetModifiedRules(ctx.gameManager.JokerSlots)
      local bSameSuitMin = HandRecognizer.IsSameSuit(ctx.playCards, modifiedRules, self.SameSuitCount)
      if bSameSuitMin then
        self.Chips = self.Chips + self.GrowthChip
      end
    end
  end
  return self.Chips
end

function lc_B_SuitStraightJoker:GetTrackedScoringAttributes()
  return {"Chips"}
end

function lc_B_SuitStraightJoker:SerializeCustomState()
  return {
    {
      key = "Chips",
      value = self.Chips
    }
  }
end

function lc_B_SuitStraightJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Chips" then
      self.Chips = kv.value or 0
    end
  end
end

function lc_B_SuitStraightJoker:_GetJokerDescParams(gameManager)
  return {
    self.SameSuitCount or 0,
    self.GrowthChip or 0
  }
end

function lc_B_SuitStraightJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = self.Chips
    }
  }
end

return lc_B_SuitStraightJoker
