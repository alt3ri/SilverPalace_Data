local lc_B_Doctor3Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")

function lc_B_Doctor3Joker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.RecoverCount = self.Params[2] or 0
  self._roundBuff = 0
  self._pendingRecover = 0
end

function lc_B_Doctor3Joker:OnBeforeScore(cards)
  if self.TriggerCount <= 0 then
    return cards
  end
  for _, card in ipairs(cards) do
    if HandRecognizer.IsCardConsideredFace(card, nil) then
      self._roundBuff = self._roundBuff + 1
    end
  end
  local times = math.floor(self._roundBuff / self.TriggerCount)
  if times > 0 then
    self._pendingRecover = self._pendingRecover + times * self.RecoverCount
    self._roundBuff = self._roundBuff % self.TriggerCount
  end
  return cards
end

function lc_B_Doctor3Joker:OnJokerChips(ctx)
  if self._pendingRecover > 0 then
    local gm = ctx.gameManager
    if gm then
      local jokers = gm.JokerSlots
      if HandRecognizer.HasVisionJoker(jokers) then
        local visionExtra = 0
        for _, card in ipairs(ctx.cards or {}) do
          if not card.IsFaceCard or not card:IsFaceCard() then
            visionExtra = visionExtra + 1
          end
        end
        self._roundBuff = self._roundBuff + visionExtra
        local extraTimes = math.floor(self._roundBuff / self.TriggerCount)
        if extraTimes > 0 then
          self._pendingRecover = self._pendingRecover + extraTimes * self.RecoverCount
          self._roundBuff = self._roundBuff % self.TriggerCount
        end
      end
      gm.DiscardsRemaining = gm.DiscardsRemaining + self._pendingRecover
      self._pendingRecover = 0
    end
  end
  return 0
end

function lc_B_Doctor3Joker:OnRoundEnd(gameManager)
  self._roundBuff = 0
  self._pendingRecover = 0
end

return lc_B_Doctor3Joker
