local lc_B_SameHandJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_SameHandJoker:InitializeByType()
  self.MoneyValue = self.Params[#self.Params] or 0
  self.TargetHandTypes = {}
  for i = 1, #self.Params - 1 do
    table.insert(self.TargetHandTypes, self.Params[i] or 0)
  end
  self.TargetHandType = 1 == #self.TargetHandTypes and self.TargetHandTypes[1] or 0
  self.LastHandType = 0
  self._currentHandType = 0
end

function lc_B_SameHandJoker:EmitOnSetupSteps(ctx, scoreSteps)
  local mainType = ctx.allHandTypes and ctx.allHandTypes[1] or 0
  self._currentHandType = mainType
  local inTarget = false
  if #self.TargetHandTypes > 0 then
    for _, t in ipairs(self.TargetHandTypes) do
      if t == mainType then
        inTarget = true
        break
      end
    end
  else
    inTarget = mainType == self.TargetHandType
  end
  if inTarget and 0 ~= mainType and mainType == self.LastHandType then
    local gm = ctx.gameManager
    if gm then
      local oldMoney = gm.CurrentMoney or 0
      gm.CurrentMoney = oldMoney + self.MoneyValue
      scoreSteps:Push({
        Type = _ST.SameHandMoney,
        Joker = self,
        JokerIndex = ctx.jokerIndex,
        HandType = mainType,
        MoneyBonus = self.MoneyValue,
        OldMoney = oldMoney,
        NewMoney = gm.CurrentMoney,
        ChipsDelta = 0,
        MultDelta = 0,
        MultFactor = 1.0,
        Label = string.format("\232\191\158\229\135\187\229\165\150\229\138\177: handType=%d +$%d", mainType, self.MoneyValue)
      })
    end
  end
  self.LastHandType = mainType
end

function lc_B_SameHandJoker:OnJokerChips(ctx)
  return 0
end

function lc_B_SameHandJoker:OnRoundEnd(gameManager)
  self.LastHandType = 0
end

function lc_B_SameHandJoker:SerializeCustomState()
  return {
    {
      key = "LastHandType",
      value = self.LastHandType or 0
    }
  }
end

function lc_B_SameHandJoker:DeserializeCustomState(kvList)
  for _, kv in ipairs(kvList) do
    if kv.key == "LastHandType" then
      self.LastHandType = kv.value or 0
    end
  end
end

function lc_B_SameHandJoker:_GetJokerDescParams(gameManager)
  return {
    self.MoneyValue or 0
  }
end

return lc_B_SameHandJoker
