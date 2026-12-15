local lc_B_JugglerJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_JugglerJoker:GetHandLimitModifier()
  return self.Params[1] or 1
end

function lc_B_JugglerJoker:OnRemoveFromHand(gameManager)
  gameManager.HandLimit = math.max(gameManager.HandLimit - self:GetHandLimitModifier(), 0)
end

function lc_B_JugglerJoker:EmitOnRemoveFromHandEvents(emitter, gameManager)
  local oldVal = gameManager.HandLimit
  self:OnRemoveFromHand(gameManager)
  if emitter and oldVal ~= gameManager.HandLimit then
    local SMC = gameManager.Config
    emitter:Emit({
      Type = SMC.LiveEventType.GmFieldChanged,
      Source = {
        Kind = SMC.LiveEventSourceKind.Joker,
        Joker = self
      },
      FieldName = "HandLimit",
      OldValue = oldVal,
      NewValue = gameManager.HandLimit,
      Delta = gameManager.HandLimit - oldVal
    })
  end
end

return lc_B_JugglerJoker
