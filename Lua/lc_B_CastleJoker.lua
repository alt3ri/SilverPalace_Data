local lc_B_CastleJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_CastleJoker:InitializeByType()
  self.TargetSuit = self.LCGRandom:randomInt(1, 4)
  self.DiscardCountRequired = self.Params[1] or 1
  self.GrowthChips = self.Params[2] or 3
  self.Chips = self.Params[3] or 0
end

function lc_B_CastleJoker:OnDiscard(discardedCards, gameManager)
  if not discardedCards then
    return
  end
  local count = 0
  for _, card in ipairs(discardedCards) do
    if card.SuitDismissed and card:SuitDismissed() then
      count = count + 1
    elseif card.Suit == self.TargetSuit then
      count = count + 1
    end
  end
  local matchedTimes = math.floor(count / self.DiscardCountRequired)
  self.Chips = self.Chips + matchedTimes * self.GrowthChips
end

function lc_B_CastleJoker:OnRoundEnd(gameManager)
  self.TargetSuit = self.LCGRandom:randomInt(1, 4)
end

function lc_B_CastleJoker:OnJokerChips(ctx)
  return self.Chips
end

function lc_B_CastleJoker:SerializeCustomState()
  return {
    {
      key = "TargetSuit",
      value = self.TargetSuit or 0
    }
  }
end

function lc_B_CastleJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "TargetSuit" and kv.value > 0 then
      self.TargetSuit = kv.value
    end
  end
end

function lc_B_CastleJoker:EmitOnRoundEndEvents(emitter, gameManager, jokerIndex)
  local oldSuit = self.TargetSuit
  self:OnRoundEnd(gameManager)
  if emitter and oldSuit ~= self.TargetSuit then
    local SMC = gameManager.Config
    emitter:Emit({
      Type = SMC.LiveEventType.JokerAttrChanged,
      Source = {
        Kind = SMC.LiveEventSourceKind.Joker,
        Joker = self,
        JokerIndex = jokerIndex
      },
      AttributeName = "TargetSuit",
      OldValue = oldSuit,
      NewValue = self.TargetSuit,
      Delta = self.TargetSuit - oldSuit,
      Trigger = "OnRoundEnd",
      JokerIndex = jokerIndex
    })
  end
end

function lc_B_CastleJoker:GetTrackedScoringAttributes()
  return {"Chips"}
end

return lc_B_CastleJoker
