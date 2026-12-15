local lc_B_FailedStandUpJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_FailedStandUpJoker:InitializeByType()
  self.RetriggerCount = self.Params[#self.Params] or 1
  self.TriggerNumbers = {}
  for i = 1, #self.Params - 1 do
    table.insert(self.TriggerNumbers, self.Params[i] or 0)
  end
  if 0 == #self.TriggerNumbers then
    self.TriggerNumbers = {
      2,
      3,
      4,
      5
    }
  end
end

function lc_B_FailedStandUpJoker:GetCardRetriggerCount(card, jokers)
  for _, num in ipairs(self.TriggerNumbers) do
    if card.Number == num then
      return self.RetriggerCount
    end
  end
  return 0
end

function lc_B_FailedStandUpJoker:_GetJokerDescParams(gameManager)
  return {
    self.RetriggerCount
  }
end

return lc_B_FailedStandUpJoker
