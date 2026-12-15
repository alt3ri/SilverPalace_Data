local lc_B_SpaceJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_SpaceJoker:EmitOnSetupSteps(ctx, scoreSteps)
  local handType = ctx.handType
  if not handType then
    return
  end
  local chance = self.Params[1] or 2500
  if not self.LCGRandom then
    return
  end
  if chance < self.LCGRandom:randomInt(10000) then
    return
  end
  local gm = ctx.gameManager
  if not gm then
    return
  end
  local oldLevel = gm.HandLevels and gm.HandLevels[handType] or 1
  local ok = gm:UpgradeHand(handType, 0, self.Config.ID)
  if not ok then
    return
  end
  local newLevel = gm.HandLevels[handType] or oldLevel + 1
  scoreSteps:Push({
    Type = _ST.JokerGrowUP,
    Joker = self,
    JokerIndex = ctx.jokerIndex,
    Label = string.format("\229\164\170\231\169\186\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139JokerGrowUP handType=%d  Lv%d \226\134\146 Lv%d", handType, oldLevel, newLevel)
  })
  scoreSteps:Push({
    Type = _ST.HandLevelUp,
    Joker = self,
    JokerIndex = ctx.jokerIndex,
    HandType = handType,
    OldLevel = oldLevel,
    NewLevel = newLevel,
    ChipsDelta = 0,
    MultDelta = 0,
    MultFactor = 1.0,
    Label = string.format("\229\164\170\231\169\186\229\176\143\228\184\145\229\141\135\231\186\167\231\137\140\229\158\139 handType=%d  Lv%d \226\134\146 Lv%d", handType, oldLevel, newLevel)
  })
end

function lc_B_SpaceJoker:_GetJokerDescParams(gameManager)
  local chance = self.Params[1] or 2500
  return {
    chance / 100
  }
end

return lc_B_SpaceJoker
