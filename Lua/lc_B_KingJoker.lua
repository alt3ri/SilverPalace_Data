local lc_B_KingJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")

function lc_B_KingJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 1
  self.GrowthChips = self.Params[2] or 0
  self.Chips = self.Params[3] or 0
  self._pendingFaceCards = 0
end

function lc_B_KingJoker:OnDiscard(discardedCards, gameManager)
  if not discardedCards then
    return
  end
  local jokers = gameManager and gameManager.JokerSlots or nil
  for _, card in ipairs(discardedCards) do
    if HandRecognizer.IsCardConsideredFace(card, jokers) then
      self._pendingFaceCards = self._pendingFaceCards + 1
    end
  end
  local times = math.floor(self._pendingFaceCards / self.TriggerCount)
  if times > 0 then
    self.Chips = self.Chips + times * self.GrowthChips
    self._pendingFaceCards = self._pendingFaceCards % self.TriggerCount
  end
end

function lc_B_KingJoker:OnJokerChips(ctx)
  return self.Chips
end

function lc_B_KingJoker:GetTrackedScoringAttributes()
  return {"Chips"}
end

function lc_B_KingJoker:SerializeCustomState()
  return {
    {
      key = "Chips",
      value = self.Chips or 0
    },
    {
      key = "Pending",
      value = self._pendingFaceCards or 0
    }
  }
end

function lc_B_KingJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "Chips" then
      self.Chips = kv.value or 0
    elseif kv.key == "Pending" then
      self._pendingFaceCards = kv.value or 0
    end
  end
end

function lc_B_KingJoker:_GetJokerDescParams(gameManager)
  return {
    self.TriggerCount or 1,
    self.GrowthChips or 0,
    self.Chips or 0
  }
end

return lc_B_KingJoker
