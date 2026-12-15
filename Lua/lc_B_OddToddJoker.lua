local lc_B_OddToddJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_OddToddJoker:InitializeByType()
  self.ChipsValue = self.Params[#self.Params] or 31
  self.TriggerNumbers = {}
  for i = 1, #self.Params - 1 do
    table.insert(self.TriggerNumbers, self.Params[i] or 0)
  end
  if 0 == #self.TriggerNumbers then
    self.TriggerNumbers = {
      1,
      3,
      5,
      7,
      9
    }
  end
  self._triggerSet = {}
  for _, n in ipairs(self.TriggerNumbers) do
    self._triggerSet[n] = true
  end
end

function lc_B_OddToddJoker:OnCardChips(ctx)
  local card = ctx.card
  if card.Number and self._triggerSet[card.Number] then
    return ctx.currentChips + self.ChipsValue
  end
  return ctx.currentChips
end

function lc_B_OddToddJoker:_GetJokerDescParams(gameManager)
  return {
    self.ChipsValue
  }
end

return lc_B_OddToddJoker
