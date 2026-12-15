local lc_B_Poker = {}
local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff

function lc_B_Poker:OnConstruct(Number, Suit)
  self.Number = Number
  self.Suit = Suit or 1
  self.BuffType = nil
  self.BuffValue = 0
  self.IsSelected = false
  self.IsBroken = false
  self.ExtraBonus = 0
  self.Edition = 0
  self.Seal = 0
end

function lc_B_Poker:GetNumberName()
  local names = {
    "A",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "J",
    "Q",
    "K"
  }
  return names[self.Number] or "?"
end

function lc_B_Poker:GetSuitName()
  if self.BuffType == EBalatroPorkerBuff.WildCard then
    return "\228\184\135\232\131\189\231\137\140"
  end
  local names = {
    "\233\187\145\230\161\131",
    "\231\186\162\230\161\131",
    "\230\150\185\229\157\151",
    "\230\162\133\232\138\177"
  }
  return names[self.Suit] or "?"
end

function lc_B_Poker:SuitDismissed()
  return self.BuffType == EBalatroPorkerBuff.WildCard
end

function lc_B_Poker:GetCardChipValue()
  local number = self.Number
  if 1 == number then
    return 11
  elseif number >= 2 and number <= 10 then
    return number
  elseif number then
    return 10
  else
    return 0
  end
end

function lc_B_Poker:IsFaceCard()
  return self.Number ~= nil and self.Number >= 11 and self.Number <= 13
end

function lc_B_Poker:GetFullName()
  return self:GetSuitName() .. self:GetNumberName()
end

function lc_B_Poker:ApplyBuff(buffType, buffValue)
  self.BuffType = buffType
  self.BuffValue = buffValue or 0
end

function lc_B_Poker:GetBuff()
  return self.BuffType, self.BuffValue
end

function lc_B_Poker:RemoveBuff()
  self.BuffType = nil
  self.BuffValue = 0
end

function lc_B_Poker:IsStoneCard()
  return self.BuffType == EBalatroPorkerBuff.StoneCard
end

function lc_B_Poker:GetChipContribution(config)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  if self.BuffType == EBalatroPorkerBuff.BonusCard then
    return self:GetCardChipValue() + config.GameConstants.BonusCardChips, "BonusCard"
  elseif self.BuffType == EBalatroPorkerBuff.StoneCard then
    local BuffConfig = self:GetBuffConfig(EBalatroPorkerBuff.StoneCard)
    local ChipValue = 50
    ChipValue = BuffConfig and BuffConfig.Param and tonumber(BuffConfig.Param[1]) or ChipValue
    return ChipValue, "StoneCard"
  else
    return self:GetCardChipValue(), "Normal"
  end
end

function lc_B_Poker:GetMultContribution(config, currentMult, LCGRandom)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local BuffConfig = self:GetBuffConfig(self.BuffType)
  if self.BuffType == EBalatroPorkerBuff.MultCard then
    local delta = 5
    delta = BuffConfig and BuffConfig.Param and tonumber(BuffConfig.Param[1]) or delta
    return currentMult + delta, delta, 1.0, "MultCard"
  elseif self.BuffType == EBalatroPorkerBuff.GlassCard then
    local factor = 2.0
    local breakChance = 25
    if BuffConfig and BuffConfig.Param then
      factor = tonumber(BuffConfig.Param[1]) or factor
      breakChance = tonumber(BuffConfig.Param[2]) or breakChance
    end
    if breakChance >= LCGRandom:randomInt(100) then
      self.IsBroken = true
    end
    return currentMult * factor, 0, factor, "GlassCard"
  elseif self.BuffType == EBalatroPorkerBuff.LuckyCard then
    local MultiChance = "2000=20"
    local MoneyChance = "700=20"
    if BuffConfig and BuffConfig.Param then
      MultiChance = BuffConfig.Param[1] or MultiChance
      MoneyChance = BuffConfig.Param[2] or MoneyChance
    end
    local multChance = tonumber(MultiChance:match("^(%d+)")) or 2000
    local multBonus = tonumber(MultiChance:match("=(%d+)")) or 20
    local moneyChance = tonumber(MoneyChance:match("^(%d+)")) or 700
    local moneyBonus = tonumber(MoneyChance:match("=(%d+)")) or 20
    local delta = 0
    local moneyReward = 0
    if multChance >= LCGRandom:randomInt(10000) then
      delta = multBonus
    end
    if moneyChance >= LCGRandom:randomInt(10000) then
      moneyReward = moneyBonus
    end
    if delta > 0 or moneyReward > 0 then
      return currentMult + delta, delta, 1.0, "LuckyCard", moneyReward
    end
    return currentMult, 0, 1.0, nil
  else
    return currentMult, 0, 1.0, nil
  end
end

local _ST_Poker = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_Poker._ChipContribStepType(contribType)
  if "BonusCard" == contribType then
    return _ST_Poker.CardBonusBuff
  elseif "StoneCard" == contribType then
    return _ST_Poker.CardStoneBuff
  else
    return _ST_Poker.CardChips
  end
end

function lc_B_Poker._MultContribStepType(contribType)
  if "MultCard" == contribType then
    return _ST_Poker.CardMultBuff
  elseif "GlassCard" == contribType then
    return _ST_Poker.CardGlassMult
  elseif "SteelCard" == contribType then
    return _ST_Poker.CardSteelMult
  elseif "LuckyCard" == contribType then
    return _ST_Poker.CardLuckyMult
  else
    return nil
  end
end

function lc_B_Poker:EmitChipContributionSteps(ctx, scoreSteps)
  local chips, contribType = self:GetChipContribution(ctx.config)
  local stepType = lc_B_Poker._ChipContribStepType(contribType)
  scoreSteps:Push({
    Type = stepType,
    Card = self,
    CardIndex = ctx.cardIndex,
    ChipsDelta = chips,
    MultDelta = 0,
    MultFactor = 1.0,
    Label = string.format("%s  +%d chips", self:GetFullName(), chips)
  })
  return chips, contribType
end

function lc_B_Poker:EmitMultContributionSteps(ctx, scoreSteps)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local newMult, multDelta, multFactor, contribType, moneyBonus = self:GetMultContribution(ctx.config, ctx.totalMult, ctx.LCGRandom)
  if not contribType then
    return newMult, 0, 1.0, nil
  end
  if self.BuffType == EBalatroPorkerBuff.GlassCard then
    self:_EmitGlassMultSteps(ctx, scoreSteps, newMult, multFactor)
  elseif self.BuffType == EBalatroPorkerBuff.LuckyCard then
    self:_EmitLuckyMultMoneySteps(ctx, scoreSteps, multDelta, moneyBonus)
  else
    local stepType = lc_B_Poker._MultContribStepType(contribType)
    scoreSteps:Push({
      Type = stepType,
      Card = self,
      CardIndex = ctx.cardIndex,
      IsBroken = self.IsBroken,
      ChipsDelta = 0,
      MultDelta = multDelta,
      MultFactor = multFactor,
      MoneyBonus = moneyBonus or 0,
      Label = string.format("%s  mult\226\134\146%.4g%s", self:GetFullName(), newMult, self.IsBroken and " [\231\160\180\231\162\142]" or "")
    })
  end
  return newMult, multDelta, multFactor, contribType, moneyBonus
end

function lc_B_Poker:EmitEditionSteps(ctx, scoreSteps)
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local edition = self.Edition or 1
  local config = ctx.config
  local newChips = ctx.currentChips
  local newMult = ctx.totalMult
  local cardIndex = ctx.cardIndex
  if edition == EEdition.Foil then
    local bonus = config.GameConstants.FoilChips or 50
    newChips = newChips + bonus
    scoreSteps:Push({
      Type = _ST_Poker.CardEditionChips,
      Card = self,
      CardIndex = cardIndex,
      ChipsDelta = bonus,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\230\137\139\231\137\140[%d]%s Edition Foil +%d chips", cardIndex, self:GetFullName(), bonus)
    })
  elseif edition == EEdition.Holographic then
    local bonus = config.GameConstants.HolographicMult or 10
    newMult = newMult + bonus
    scoreSteps:Push({
      Type = _ST_Poker.CardEditionMult,
      Card = self,
      CardIndex = cardIndex,
      ChipsDelta = 0,
      MultDelta = bonus,
      MultFactor = 1.0,
      Label = string.format("\230\137\139\231\137\140[%d]%s Edition Holo +%d mult", cardIndex, self:GetFullName(), bonus)
    })
  elseif edition == EEdition.Polychrome then
    local factor = config.GameConstants.PolychromeMult or 1.5
    newMult = newMult * factor
    scoreSteps:Push({
      Type = _ST_Poker.CardEditionMultMul,
      Card = self,
      CardIndex = cardIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = factor,
      Label = string.format("\230\137\139\231\137\140[%d]%s Edition Polychrome \195\151%.2f mult", cardIndex, self:GetFullName(), factor)
    })
  end
  if self.IsBroken then
    scoreSteps:Push({
      Type = _ST_Poker.CardGlassShatter,
      Card = self,
      CardIndex = ctx.cardIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      IsBroken = true,
      Label = string.format("%s  [\231\160\180\231\162\142]", self:GetFullName())
    })
  end
  return newChips, newMult
end

function lc_B_Poker:_EmitGlassMultSteps(ctx, scoreSteps, newMult, multFactor)
  scoreSteps:Push({
    Type = _ST_Poker.CardGlassMult,
    Card = self,
    CardIndex = ctx.cardIndex,
    ChipsDelta = 0,
    MultDelta = 0,
    MultFactor = multFactor,
    Label = string.format("%s  mult\226\134\146%.4g", self:GetFullName(), newMult)
  })
end

function lc_B_Poker:_EmitLuckyMultMoneySteps(ctx, scoreSteps, multDelta, moneyBonus)
  if not ctx.luckyTriggerCount then
    ctx.luckyTriggerCount = 0
  end
  if multDelta and multDelta > 0 then
    ctx.luckyTriggerCount = ctx.luckyTriggerCount + 1
    scoreSteps:Push({
      Type = _ST_Poker.CardLuckyMult,
      Card = self,
      CardIndex = ctx.cardIndex,
      ChipsDelta = 0,
      MultDelta = multDelta,
      MultFactor = 1.0,
      Label = string.format("%s  \229\185\184\232\191\144 +%d mult", self:GetFullName(), multDelta)
    })
  end
  if moneyBonus and moneyBonus > 0 then
    ctx.luckyTriggerCount = ctx.luckyTriggerCount + 1
    scoreSteps:Push({
      Type = _ST_Poker.CardLuckyMoney,
      Card = self,
      CardIndex = ctx.cardIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      MoneyBonus = moneyBonus,
      Label = string.format("%s  \229\185\184\232\191\144 +$%d", self:GetFullName(), moneyBonus)
    })
  end
end

function lc_B_Poker:EmitHeldEffectSteps(ctx, scoreSteps)
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  if self.BuffType == EBalatroPorkerBuff.SteelCard then
    local BuffConfig = self:GetBuffConfig(self.BuffType)
    local factor = 1.5
    factor = BuffConfig and BuffConfig.Param and tonumber(BuffConfig.Param[1]) or factor
    scoreSteps:Push({
      Type = _ST_Poker.HeldCardEffect,
      Card = self,
      CardIndex = ctx.cardIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = factor,
      Label = string.format("\230\137\139\231\137\140 %s (\233\146\162\229\136\182) \195\151%.4g mult", self:GetFullName(), factor)
    })
    return factor
  end
  return 1.0
end

function lc_B_Poker:GetBuffConfig(BuffType)
  local configTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroPokerBuffTable)
  if not configTable then
    return nil
  end
  for _, config in pairs(configTable) do
    if config.Type == BuffType then
      return config
    end
  end
  return nil
end

return _SP.LuaClass(lc_B_Poker)
