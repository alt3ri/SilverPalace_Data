local lc_B_HappyAndyJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HappyAndyJoker:InitializeByType()
  self.HandLimitReduce = self.Params[1] or 1
  self.DiscardsIncrease = self.Params[2] or 3
end

function lc_B_HappyAndyJoker:GetHandLimitModifier()
  return -self.HandLimitReduce
end

function lc_B_HappyAndyJoker:GetDiscardsPerRoundModifier()
  return self.DiscardsIncrease
end

function lc_B_HappyAndyJoker:OnRemoveFromHand(gameManager)
  gameManager.HandLimit = math.max(gameManager.HandLimit - self:GetHandLimitModifier(), 0)
  gameManager.DiscardsRemaining = math.max(gameManager.DiscardsRemaining - self:GetDiscardsPerRoundModifier(), 0)
  gameManager:RefillHand()
end

local function _emitGmField(emitter, gameManager, joker, fieldName, oldVal, newVal)
  if not emitter or oldVal == newVal then
    return
  end
  local SMC = gameManager.Config
  emitter:Emit({
    Type = SMC.LiveEventType.GmFieldChanged,
    Source = {
      Kind = SMC.LiveEventSourceKind.Joker,
      Joker = joker
    },
    FieldName = fieldName,
    OldValue = oldVal,
    NewValue = newVal,
    Delta = newVal - oldVal
  })
end

function lc_B_HappyAndyJoker:EmitOnRemoveFromHandEvents(emitter, gameManager)
  local oldHandLimit = gameManager.HandLimit
  local oldDiscards = gameManager.DiscardsRemaining
  self:OnRemoveFromHand(gameManager)
  _emitGmField(emitter, gameManager, self, "HandLimit", oldHandLimit, gameManager.HandLimit)
  _emitGmField(emitter, gameManager, self, "DiscardsRemaining", oldDiscards, gameManager.DiscardsRemaining)
end

return lc_B_HappyAndyJoker
