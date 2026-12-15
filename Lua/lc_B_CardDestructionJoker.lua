local lc_B_CardDestructionJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_CardDestructionJoker:InitializeByType()
  self.GrowthChip = self.Params[1] or 0
  self.BaseChip = self.Params[2] or 0
  self.DestructCount = 0
end

function lc_B_CardDestructionJoker:OnItemUsed(itemType, gameManager, data, selectedCards)
  if itemType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    return
  end
  if data.TarotType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheDestruct then
    return
  end
  self.DestructCount = self.DestructCount + #selectedCards
end

function lc_B_CardDestructionJoker:EmitOnJokerChipsSteps(ctx, scoreSteps)
  self.scoreSteps = scoreSteps
  return lc_B_CardDestructionJoker.Super.EmitOnJokerChipsSteps(self, ctx, scoreSteps)
end

function lc_B_CardDestructionJoker:OnJokerChips(ctx)
  if ctx.playCards then
    local brokenCount = 0
    for i, v in ipairs(ctx.playCards) do
      local card = v
      if card and card.IsBroken then
        brokenCount = brokenCount + 1
      end
    end
    if brokenCount > 0 then
      if self.scoreSteps then
        self.scoreSteps:Push({
          Type = _ST.JokerGrowUP,
          Joker = self,
          JokerIndex = ctx.jokerIndex,
          Label = string.format("\229\188\186\231\155\151\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139 brokenCount=%s  DestructCount %s \226\134\146 DestructCount %s", tostring(brokenCount), tostring(self.DestructCount), tostring(self.DestructCount + brokenCount))
        })
        self.scoreSteps = nil
      end
      self.DestructCount = self.DestructCount + brokenCount
    end
  end
  self.Chip = self.BaseChip + self.GrowthChip * self.DestructCount
  return self.Chip
end

function lc_B_CardDestructionJoker:GetTrackedScoringAttributes()
  return {"Chips"}
end

function lc_B_CardDestructionJoker:SerializeCustomState()
  return {
    {
      key = "DestructCount",
      value = self.DestructCount
    }
  }
end

function lc_B_CardDestructionJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "DestructCount" then
      self.DestructCount = kv.value or 0
    end
  end
end

function lc_B_CardDestructionJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthChip or 0
  }
end

function lc_B_CardDestructionJoker:_BuildTipDescEntries(gameManager, TipKey)
  local chips = self.BaseChip + self.GrowthChip * self.DestructCount
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = chips
    }
  }
end

return lc_B_CardDestructionJoker
