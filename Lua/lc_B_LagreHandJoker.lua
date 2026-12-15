local lc_B_LagreHandJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_LagreHandJoker:InitializeByType()
  self.HandLimitIncrease = self.Params[1] or 2
  self.HandsRemainingReduce = self.Params[2] or 1
end

function lc_B_LagreHandJoker:GetHandLimitModifier()
  return self.HandLimitIncrease
end

function lc_B_LagreHandJoker:GetHandsPerRoundModifier()
  return -self.HandsRemainingReduce
end

function lc_B_LagreHandJoker:OnRemoveFromHand(gameManager)
  gameManager.HandLimit = math.max(gameManager.HandLimit - self:GetHandLimitModifier(), 0)
  gameManager.HandsRemaining = math.max(gameManager.HandsRemaining - self:GetHandsPerRoundModifier(), 0)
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

function lc_B_LagreHandJoker:EmitOnRemoveFromHandEvents(emitter, gameManager)
  local oldHandLimit = gameManager.HandLimit
  local oldHandsRemaining = gameManager.HandsRemaining
  self:OnRemoveFromHand(gameManager)
  _emitGmField(emitter, gameManager, self, "HandLimit", oldHandLimit, gameManager.HandLimit)
  _emitGmField(emitter, gameManager, self, "HandsRemaining", oldHandsRemaining, gameManager.HandsRemaining)
end

function lc_B_LagreHandJoker:_GetJokerDescParams(gameManager)
  return {
    self.HandLimitIncrease or 0,
    self.HandsRemainingReduce or 0
  }
end

return lc_B_LagreHandJoker
