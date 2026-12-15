local lc_B_MagicJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_MagicJoker:InitializeByType()
  self.TargetHandType = self.Params[1] or 0
  self.BuffTypes = {}
  for i = 2, #self.Params do
    local buffType = self.Params[i]
    if buffType and 0 ~= buffType then
      self.BuffTypes[#self.BuffTypes + 1] = buffType
    end
  end
end

local function _rollBuff(self)
  local count = #self.BuffTypes
  if count <= 0 then
    return nil
  end
  return self.BuffTypes[self.LCGRandom:randomInt(count)]
end

function lc_B_MagicJoker:OnBeforeScore(cards, gameManager, ctx, scoreSteps)
  local addBuffCardIndices = {}
  local addBuffCard = {}
  local mainHandType = ctx.allHandTypes and ctx.allHandTypes[1] or 0
  if mainHandType ~= self.TargetHandType then
    return cards
  end
  for index, card in ipairs(ctx.cards) do
    if not card.BuffType or 0 == card.BuffType then
      local buffType = _rollBuff(self)
      if buffType then
        table.insert(addBuffCardIndices, index)
        table.insert(addBuffCard, card)
        card:ApplyBuff(buffType)
      end
    end
  end
  if scoreSteps and #addBuffCardIndices > 0 then
    scoreSteps:Push({
      Type = _ST.JokerShake,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\231\139\172\232\167\146\229\176\143\228\184\145 \226\134\146 \230\183\187\229\138\160 %d \229\188\160\229\162\158\229\188\186\231\137\140", #addBuffCardIndices)
    })
    scoreSteps:Push({
      Type = _ST.CardAddBuff,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      Cards = addBuffCard,
      CardIndices = addBuffCardIndices,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\231\139\172\232\167\146\229\176\143\228\184\145 \226\134\146 \230\183\187\229\138\160 %d \229\188\160\229\162\158\229\188\186\231\137\140", #addBuffCardIndices)
    })
  end
  return cards
end

return lc_B_MagicJoker
