local lc_B_FaceDestructionJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_FaceDestructionJoker:InitializeByType()
  self.GrowthMult = self.Params[1] or 0.25
  self.BaseMult = self.Params[2] or 1
  self.MultMultiplier = 1.0
  self.DestructCount = 0
end

function lc_B_FaceDestructionJoker:OnItemUsed(itemType, gameManager, data, selectedCards)
  if itemType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    return
  end
  if data.TarotType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheDestruct then
    return
  end
  for i, card in ipairs(selectedCards) do
    local jokers = gameManager and gameManager.JokerSlots or nil
    if HandRecognizer.IsCardConsideredFace(card, jokers) then
      self.DestructCount = self.DestructCount + 1
    end
  end
end

function lc_B_FaceDestructionJoker:EmitOnJokerMultMulSteps(ctx, scoreSteps)
  self.scoreSteps = scoreSteps
  return lc_B_FaceDestructionJoker.Super.EmitOnJokerMultMulSteps(self, ctx, scoreSteps)
end

function lc_B_FaceDestructionJoker:OnJokerMultMul(ctx)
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
          Label = string.format("\229\165\184\231\187\134\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139 brokenCount=%s  DestructCount %s \226\134\146 DestructCount %s", tostring(brokenCount), tostring(self.DestructCount), tostring(self.DestructCount + brokenCount))
        })
        self.scoreSteps = nil
      end
      self.DestructCount = self.DestructCount + brokenCount
    end
  end
  if self.DestructCount > 0 then
    self.MultMultiplier = self.BaseMult + self.GrowthMult * self.DestructCount
    return self.MultMultiplier
  end
  return self.BaseMult
end

function lc_B_FaceDestructionJoker:SerializeCustomState()
  return {
    {
      key = "DestructCount",
      value = self.DestructCount
    }
  }
end

function lc_B_FaceDestructionJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "DestructCount" then
      self.DestructCount = kv.value or 0
    end
  end
end

function lc_B_FaceDestructionJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 0
  }
end

function lc_B_FaceDestructionJoker:_BuildTipDescEntries(gameManager, TipKey)
  local MultMultiplier = self.BaseMult + self.GrowthMult * self.DestructCount
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = MultMultiplier
    }
  }
end

return lc_B_FaceDestructionJoker
