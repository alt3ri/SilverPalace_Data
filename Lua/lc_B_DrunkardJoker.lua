local lc_B_DrunkardJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_DrunkardJoker:GetDiscardsPerRoundModifier()
  return self.Params[1] or 1
end

function lc_B_DrunkardJoker:OnRemoveFromHand(gameManager)
  gameManager.DiscardsRemaining = math.max(gameManager.DiscardsRemaining - self:GetDiscardsPerRoundModifier(), 0)
end

function lc_B_DrunkardJoker:EmitOnRemoveFromHandEvents(emitter, gameManager)
  local oldVal = gameManager.DiscardsRemaining
  self:OnRemoveFromHand(gameManager)
  local newVal = gameManager.DiscardsRemaining
  if emitter and oldVal ~= newVal then
    local SMC = gameManager.Config
    emitter:Emit({
      Type = SMC.LiveEventType.GmFieldChanged,
      Source = {
        Kind = SMC.LiveEventSourceKind.Joker,
        Joker = self
      },
      FieldName = "DiscardsRemaining",
      OldValue = oldVal,
      NewValue = newVal,
      Delta = newVal - oldVal
    })
  end
end

return lc_B_DrunkardJoker
