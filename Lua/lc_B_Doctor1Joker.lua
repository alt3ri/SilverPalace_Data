local lc_B_Doctor1Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_Doctor1Joker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.RecoverCount = self.Params[2] or 0
  self._roundBuff = 0
end

function lc_B_Doctor1Joker:OnBeforeScore(cards)
  if self.TriggerCount <= 0 then
    return cards
  end
  for _, card in ipairs(cards) do
    if card.BuffType and card.BuffType > 0 then
      self._roundBuff = self._roundBuff + 1
    end
  end
  local times = math.floor(self._roundBuff / self.TriggerCount)
  if times > 0 then
    local gm
    self._pendingRecover = (self._pendingRecover or 0) + times * self.RecoverCount
    self._roundBuff = self._roundBuff % self.TriggerCount
  end
  return cards
end

function lc_B_Doctor1Joker:OnJokerChips(ctx)
  if self._pendingRecover and self._pendingRecover > 0 then
    local gm = ctx.gameManager
    if gm then
      gm.DiscardsRemaining = gm.DiscardsRemaining + self._pendingRecover
      self._pendingRecover = 0
    end
  end
  return 0
end

function lc_B_Doctor1Joker:OnRoundEnd(gameManager)
  self._roundBuff = 0
  self._pendingRecover = 0
end

return lc_B_Doctor1Joker
