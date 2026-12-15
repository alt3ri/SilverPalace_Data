local lc_B_HandLevelUpJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_HandLevelUpJoker:InitializeByType()
  self.TriggerCount = self.Params[1] or 0
  self.PlayHandType = self.Params[2] or 0
  self.UpgradeHandType = self.Params[3] or 0
  self.TotalPlayCount = 0
end

function lc_B_HandLevelUpJoker:EmitOnSetupSteps(ctx, scoreSteps)
  local gm = ctx.gameManager
  if not gm or self.UpgradeHandType <= 0 or self.TriggerCount <= 0 then
    return
  end
  local mainHandType = ctx.allHandTypes and ctx.allHandTypes[1] or 0
  if mainHandType ~= self.PlayHandType then
    return
  end
  self.TotalPlayCount = self.TotalPlayCount + 1
  local prevTimes = math.floor((self.TotalPlayCount - 1) / self.TriggerCount)
  local newTimes = math.floor(self.TotalPlayCount / self.TriggerCount)
  if prevTimes < newTimes then
    local oldLevel = gm.HandLevels and gm.HandLevels[self.UpgradeHandType] or 1
    local ok = gm:UpgradeHand(self.UpgradeHandType, 0, self.Config.ID)
    if ok and scoreSteps then
      local newLevel = gm.HandLevels and gm.HandLevels[self.UpgradeHandType] or oldLevel + 1
      scoreSteps:Push({
        Type = _ST.JokerGrowUP,
        Joker = self,
        JokerIndex = ctx.jokerIndex,
        Label = string.format("\229\129\143\231\136\177\228\185\139\229\134\160\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139JokerGrowUP handType=%d  Lv%d \226\134\146 Lv%d", self.UpgradeHandType, oldLevel, newLevel)
      })
      scoreSteps:Push({
        Type = _ST.HandLevelUp,
        Joker = self,
        JokerIndex = ctx.jokerIndex,
        HandType = self.UpgradeHandType,
        OldLevel = oldLevel,
        NewLevel = newLevel,
        ChipsDelta = 0,
        MultDelta = 0,
        MultFactor = 1.0,
        Label = string.format("\229\129\143\231\136\177\228\185\139\229\134\160\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139HandLevelUp handType=%d  Lv%d \226\134\146 Lv%d", self.UpgradeHandType, oldLevel, newLevel)
      })
    end
  end
end

function lc_B_HandLevelUpJoker:SerializeCustomState()
  return {
    {
      key = "TotalPlayCount",
      value = self.TotalPlayCount or 0
    }
  }
end

function lc_B_HandLevelUpJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "TotalPlayCount" then
      self.TotalPlayCount = kv.value or 0
    end
  end
end

return lc_B_HandLevelUpJoker
