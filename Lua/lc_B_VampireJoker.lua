local lc_B_VampireJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST_Vampire = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_VampireJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 1
  self.GrowthMult = self.Params[2] or 0.1
  self.MultMultiplier = self.Params[3] or 1.0
  self.EnhancedCardCount = 0
end

function lc_B_VampireJoker:EmitOnBeforeScoreSteps(ctx, scoreSteps, cards)
  local snapMultiplier = self.MultMultiplier
  local jokerIndex = ctx.jokerIndex
  local devouredCardIndices = {}
  for ci, card in ipairs(cards) do
    if card.BuffType and card.BuffType > 0 then
      local buffBefore = card.BuffType
      card:RemoveBuff()
      self.EnhancedCardCount = self.EnhancedCardCount + 1
      table.insert(devouredCardIndices, ci)
      scoreSteps:Push({
        Type = _ST_Vampire.JokerVampireDevour,
        Joker = self,
        JokerIndex = jokerIndex,
        Card = card,
        CardIndex = ci,
        BuffBefore = buffBefore,
        ChipsDelta = 0,
        MultDelta = 0,
        MultFactor = 1.0,
        Label = string.format("\229\144\184\232\161\128\233\172\188 \226\134\146 %s \229\144\158 enhancement", card:GetFullName())
      })
    end
  end
  if #devouredCardIndices > 0 then
    scoreSteps:Push({
      Type = _ST_Vampire.JokerVampireDevourAnim,
      Joker = self,
      JokerIndex = jokerIndex,
      CardIndices = devouredCardIndices,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\144\184\232\161\128\233\172\188 \226\134\146 \229\144\158 %d \229\188\160\229\162\158\229\188\186\231\137\140", #devouredCardIndices)
    })
  end
  local times = math.floor(self.EnhancedCardCount / self.TriggerCount)
  self.MultMultiplier = (self.Params[3] or 1.0) + times * self.GrowthMult
  local delta = self.MultMultiplier - snapMultiplier
  if math.abs(delta) > 1.0E-6 then
    scoreSteps:Push({
      Type = _ST_Vampire.JokerVampireGainMult,
      Joker = self,
      JokerIndex = jokerIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      OldValue = snapMultiplier,
      NewValue = self.MultMultiplier,
      Delta = delta,
      Label = string.format("\229\144\184\232\161\128\233\172\188 \226\134\146 \229\128\141\231\142\135\230\136\144\233\149\191 \195\151%.4g \226\134\146 \195\151%.4g", snapMultiplier, self.MultMultiplier)
    })
  end
  return cards
end

function lc_B_VampireJoker:OnJokerMultMul(ctx)
  return self.MultMultiplier
end

function lc_B_VampireJoker:GetTrackedScoringAttributes()
  return {}
end

function lc_B_VampireJoker:_BuildTipDescEntries(gameManager, TipKey)
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = self.MultMultiplier or 1.0
    }
  }
end

function lc_B_VampireJoker:SerializeCustomState()
  return {
    {
      key = "EnhancedCardCount",
      value = self.EnhancedCardCount or 0
    }
  }
end

function lc_B_VampireJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "EnhancedCardCount" then
      self.EnhancedCardCount = kv.value or 0
      local times = math.floor(self.EnhancedCardCount / self.TriggerCount)
      self.MultMultiplier = (self.Params[3] or 1.0) + times * self.GrowthMult
    end
  end
end

function lc_B_VampireJoker:_GetJokerDescParams(gameManager)
  return {
    self.TriggerCount or 1,
    self.GrowthMult or 0,
    self.MultMultiplier or 1.0
  }
end

return lc_B_VampireJoker
