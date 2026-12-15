local lc_B_JokerBase = {}

function lc_B_JokerBase._PickPriceByEdition(priceArray, edition)
  if nil == priceArray then
    return 0
  end
  if type(priceArray) == "number" then
    return priceArray
  end
  if type(priceArray) ~= "table" then
    return 0
  end
  local idx = edition or 1
  return priceArray[idx] or priceArray[1] or 0
end

function lc_B_JokerBase:OnConstruct(config, LCGRandom, edition)
  self.JokerID = config.ID
  self.JokerType = config.Type
  self.Quality = config.Quality
  self.Edition = edition or 1
  self.Price = lc_B_JokerBase._PickPriceByEdition(config.BuyPrice, self.Edition)
  self.Config = config
  self.LCGRandom = LCGRandom
  self.SalePrice = lc_B_JokerBase._PickPriceByEdition(config.SellPrice, self.Edition)
  local _cardNameToNum = {
    A = 1,
    J = 11,
    Q = 12,
    K = 13
  }
  
  local function _parseParamValue(v)
    local s = tostring(v):match("^%s*(.-)%s*$")
    return tonumber(s) or _cardNameToNum[s:upper()] or 0
  end
  
  self.Params = {}
  if config.Param then
    for i, v in ipairs(config.Param) do
      self.Params[i] = _parseParamValue(v)
    end
  end
  if config.Param1 then
    for _, v in ipairs(config.Param1) do
      table.insert(self.Params, _parseParamValue(v))
    end
  end
  self.Chips = 0
  self.Mult = 0
  self.MultMultiplier = 1.0
  self.Money = 0
  self.IsEternal = false
  self:InitializeByType()
end

function lc_B_JokerBase:InitializeByType()
end

function lc_B_JokerBase:OnAddToHand(gameManager)
end

function lc_B_JokerBase:OnRemoveFromHand(gameManager)
end

function lc_B_JokerBase:OnPlanetUsed()
end

function lc_B_JokerBase:OnItemUsed(itemType, gameManager, data, selectedCards)
end

function lc_B_JokerBase:OnDiscard(discardedCards, gameManager)
end

function lc_B_JokerBase:OnRoundStart(gameManager)
end

function lc_B_JokerBase:OnRoundEnd(gameManager)
end

function lc_B_JokerBase:OnBlindSettle(gameManager, opts)
  return 0
end

function lc_B_JokerBase:OnBeforeScore(cards, gameManager, ctx, scoreSteps)
  return cards
end

function lc_B_JokerBase:OnSetup(ctx)
end

function lc_B_JokerBase:OnAfterScore(ctx)
  return ctx.score, ctx.scoreDetails
end

function lc_B_JokerBase:OnCardChips(ctx)
  return ctx.currentChips
end

function lc_B_JokerBase:OnCardMult(ctx)
  return 0
end

function lc_B_JokerBase:OnCardMultMul(ctx)
  return 1.0
end

function lc_B_JokerBase:OnHeldCardEffect(ctx)
  return ctx.totalChips, ctx.totalMult
end

function lc_B_JokerBase:OnJokerChips(ctx)
  return 0
end

function lc_B_JokerBase:OnJokerMult(ctx)
  return 0
end

function lc_B_JokerBase:OnJokerMultMul(ctx)
  return 1.0
end

function lc_B_JokerBase:GetCardRetriggerCount(card, jokers)
  return 0
end

function lc_B_JokerBase:GetTrackedScoringAttributes()
  return {}
end

function lc_B_JokerBase:ContainsHandType(allHandTypes, targetHandType)
  for _, handType in ipairs(allHandTypes) do
    if handType == targetHandType then
      return true
    end
  end
  return false
end

function lc_B_JokerBase:GetSalePrice()
  return self.SalePrice
end

function lc_B_JokerBase:OnSomethingSell(gameManager)
end

function lc_B_JokerBase:SerializeCustomState()
  return nil
end

function lc_B_JokerBase:DeserializeCustomState(kvList)
end

function lc_B_JokerBase:GetHandLimitModifier()
  return 0
end

function lc_B_JokerBase:GetDiscardsPerRoundModifier()
  return 0
end

function lc_B_JokerBase:GetHandsPerRoundModifier()
  return 0
end

function lc_B_JokerBase:GetCustomDebugFields()
  return self:SerializeCustomState()
end

function lc_B_JokerBase:ToString()
  local editionName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition, self.Edition) or "Normal"
  local base = string.format("Joker(ID=%s, Type=%s, Quality=%d, BuyPrice=%d, SalePrice=%d, Chips=%.2f, Mult=%.2f, MultMultiplier=%.2f, Money=%d, Edition=%s, Eternal=%s)", self.JokerID, self.JokerType, self.Quality, self.Price, self.SalePrice, self.Chips, self.Mult, self.MultMultiplier, self.Money, editionName, tostring(self.IsEternal))
  local custom = self:GetCustomDebugFields()
  if custom and #custom > 0 then
    local parts = {}
    for _, kv in ipairs(custom) do
      table.insert(parts, tostring(kv.key) .. "=" .. tostring(kv.value))
    end
    base = base .. " | " .. table.concat(parts, " ")
  end
  return base
end

function lc_B_JokerBase:ToDebugName()
  local JokerName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType, self.JokerType)
  local editionName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition, self.Edition) or "Normal"
  local suffix = ""
  if self.Edition and self.Edition > 1 then
    suffix = suffix .. " " .. editionName
  end
  if self.IsEternal then
    suffix = suffix .. " [\230\176\184\230\129\146]"
  end
  return string.format("[%s] %s (\229\147\129\232\180\168%d)%s", self.JokerType, JokerName, self.Quality, suffix)
end

local _ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_JokerBase:EmitOnBeforeScoreSteps(ctx, scoreSteps, cards)
  return self:OnBeforeScore(cards, ctx.gameManager, ctx, scoreSteps)
end

function lc_B_JokerBase:EmitOnSetupSteps(ctx, scoreSteps)
  self:OnSetup(ctx)
end

function lc_B_JokerBase:_EmitAttrDeltas(scoreSteps, snap, jokerIndex, card, cardIndex)
  local changes = self:GetAttributeDeltas(snap)
  for _, change in ipairs(changes) do
    scoreSteps:Push({
      Type = _ST.JokerGrowUP,
      Joker = self,
      JokerIndex = jokerIndex,
      Card = card,
      CardIndex = cardIndex,
      AttributeName = change.AttributeName,
      OldValue = change.OldValue,
      NewValue = change.NewValue,
      Delta = change.Delta,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s \226\134\146 \229\177\158\230\128\167\231\180\175\231\167\175: %s: %s \226\134\146 %s", jokerIndex, self:ToDebugName(), change.AttributeName, tostring(change.OldValue), tostring(change.NewValue))
    })
  end
end

function lc_B_JokerBase:EmitOnCardChipsSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local newChips = self:OnCardChips(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, ctx.card, ctx.cardIndex)
  if newChips ~= ctx.currentChips then
    local delta = newChips - ctx.currentChips
    scoreSteps:Push({
      Type = _ST.JokerCardChips,
      Card = ctx.card,
      CardIndex = ctx.cardIndex,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = delta,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s \226\134\146 %s  +%d chips", ctx.jokerIndex, self:ToDebugName(), ctx.card:GetFullName(), delta)
    })
  end
  return newChips
end

function lc_B_JokerBase:EmitOnCardMultSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local cardMultBonus = self:OnCardMult(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, ctx.card, ctx.cardIndex)
  if 0 ~= cardMultBonus then
    scoreSteps:Push({
      Type = _ST.JokerCardMult,
      Card = ctx.card,
      CardIndex = ctx.cardIndex,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = 0,
      MultDelta = cardMultBonus,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s \226\134\146 %s  +%.4g mult", ctx.jokerIndex, self:ToDebugName(), ctx.card:GetFullName(), cardMultBonus)
    })
  end
  return cardMultBonus
end

function lc_B_JokerBase:EmitOnCardMultMulSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local cardMultMul = self:OnCardMultMul(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, ctx.card, ctx.cardIndex)
  if 1.0 ~= cardMultMul then
    scoreSteps:Push({
      Type = _ST.JokerCardMultMul,
      Card = ctx.card,
      CardIndex = ctx.cardIndex,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = cardMultMul,
      Label = string.format("\229\176\143\228\184\145[%d]%s \226\134\146 %s  \195\151%.4g mult", ctx.jokerIndex, self:ToDebugName(), ctx.card:GetFullName(), cardMultMul)
    })
  end
  return cardMultMul
end

function lc_B_JokerBase:EmitOnHeldCardEffectSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local oldChips, oldMult = ctx.totalChips, ctx.totalMult
  local newChips, newMult = self:OnHeldCardEffect(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, nil, nil)
  if newChips ~= oldChips or newMult ~= oldMult then
    local chipsDelta = newChips - oldChips
    local multDelta = newMult - oldMult
    scoreSteps:Push({
      Type = _ST.JokerHeldEffect,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = chipsDelta,
      MultDelta = multDelta,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s \230\137\139\231\137\140\230\149\136\230\158\156", ctx.jokerIndex, self:ToDebugName())
    })
  end
  return newChips, newMult
end

function lc_B_JokerBase:EmitOnJokerChipsSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local bonus = self:OnJokerChips(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, nil, nil)
  if 0 ~= bonus then
    scoreSteps:Push({
      Type = _ST.JokerChips,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = bonus,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s  +%d chips", ctx.jokerIndex, self:ToDebugName(), bonus)
    })
  end
  return bonus
end

function lc_B_JokerBase:EmitOnJokerMultSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local bonus = self:OnJokerMult(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, nil, nil)
  if 0 ~= bonus then
    scoreSteps:Push({
      Type = _ST.JokerMult,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = 0,
      MultDelta = bonus,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s  +%.4g mult", ctx.jokerIndex, self:ToDebugName(), bonus)
    })
  end
  return bonus
end

function lc_B_JokerBase:EmitOnJokerMultMulSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local multiplier = self:OnJokerMultMul(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, nil, nil)
  if 1.0 ~= multiplier then
    scoreSteps:Push({
      Type = _ST.JokerMultMul,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = multiplier,
      Label = string.format("\229\176\143\228\184\145[%d]%s  \195\151%.4g mult", ctx.jokerIndex, self:ToDebugName(), multiplier)
    })
  end
  return multiplier
end

function lc_B_JokerBase:EmitEditionSteps(ctx, scoreSteps)
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local edition = self.Edition or 1
  local config = ctx.config
  local newChips = ctx.totalChips
  local newMult = ctx.totalMult
  local jokerIndex = ctx.jokerIndex
  if edition == EEdition.Foil then
    local bonus = config.GameConstants.FoilChips or 50
    newChips = newChips + bonus
    scoreSteps:Push({
      Type = _ST.JokerEditionChips,
      Joker = self,
      JokerIndex = jokerIndex,
      ChipsDelta = bonus,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s Edition Foil +%d chips", jokerIndex, self:ToDebugName(), bonus)
    })
  elseif edition == EEdition.Holographic then
    local bonus = config.GameConstants.HolographicMult or 10
    newMult = newMult + bonus
    scoreSteps:Push({
      Type = _ST.JokerEditionMult,
      Joker = self,
      JokerIndex = jokerIndex,
      ChipsDelta = 0,
      MultDelta = bonus,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s Edition Holo +%d mult", jokerIndex, self:ToDebugName(), bonus)
    })
  elseif edition == EEdition.Polychrome then
    local factor = config.GameConstants.PolychromeMult or 1.5
    newMult = newMult * factor
    scoreSteps:Push({
      Type = _ST.JokerEditionMultMul,
      Joker = self,
      JokerIndex = jokerIndex,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = factor,
      Label = string.format("\229\176\143\228\184\145[%d]%s Edition Polychrome \195\151%.2f mult", jokerIndex, self:ToDebugName(), factor)
    })
  end
  return newChips, newMult
end

function lc_B_JokerBase:EmitOnAfterScoreSteps(ctx, scoreSteps)
  local snap = self:TakeSnapshot()
  local beforeChips = ctx.score
  local newChips, newDetails = self:OnAfterScore(ctx)
  self:_EmitAttrDeltas(scoreSteps, snap, ctx.jokerIndex, nil, nil)
  if newChips ~= beforeChips then
    local delta = newChips - beforeChips
    scoreSteps:Push({
      Type = _ST.JokerAfterScore,
      Joker = self,
      JokerIndex = ctx.jokerIndex,
      ChipsDelta = delta,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("\229\176\143\228\184\145[%d]%s  OnAfterScore +%d chips", ctx.jokerIndex, self:ToDebugName(), delta)
    })
  end
  return newChips, newDetails
end

function lc_B_JokerBase:TakeSnapshot()
  local snap = {}
  for _, attr in ipairs(self:GetTrackedScoringAttributes()) do
    snap[attr] = self[attr]
  end
  return snap
end

function lc_B_JokerBase:GetAttributeDeltas(snap)
  local changes = {}
  for _, attr in ipairs(self:GetTrackedScoringAttributes()) do
    local oldVal = snap[attr]
    local newVal = self[attr]
    if newVal ~= oldVal then
      table.insert(changes, {
        AttributeName = attr,
        OldValue = oldVal,
        NewValue = newVal,
        Delta = newVal - oldVal
      })
    end
  end
  return changes
end

local _SMC_LiveEvent = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")
local _LiveEventType = _SMC_LiveEvent.LiveEventType
local _LiveSourceKind = _SMC_LiveEvent.LiveEventSourceKind

function lc_B_JokerBase:_AutoEmitAttrChanges(emitter, snap, triggerName, jokerIndex)
  if not emitter then
    return
  end
  for _, change in ipairs(self:GetAttributeDeltas(snap)) do
    emitter:Emit({
      Type = _LiveEventType.JokerAttrChanged,
      Source = {
        Kind = _LiveSourceKind.Joker,
        Joker = self,
        JokerIndex = jokerIndex
      },
      AttributeName = change.AttributeName,
      OldValue = change.OldValue,
      NewValue = change.NewValue,
      Delta = change.Delta,
      Trigger = triggerName,
      JokerIndex = jokerIndex
    })
  end
end

function lc_B_JokerBase:EmitOnDiscardEvents(emitter, discardedCards, gameManager)
  local snap = self:TakeSnapshot()
  self:OnDiscard(discardedCards, gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnDiscard")
end

function lc_B_JokerBase:EmitOnRoundStartEvents(emitter, gameManager)
  local snap = self:TakeSnapshot()
  self:OnRoundStart(gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnRoundStart")
end

function lc_B_JokerBase:EmitOnRoundEndEvents(emitter, gameManager, jokerIndex)
  local snap = self:TakeSnapshot()
  self:OnRoundEnd(gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnRoundEnd", jokerIndex)
end

function lc_B_JokerBase:EmitOnPlanetUsedEvents(emitter)
  local snap = self:TakeSnapshot()
  self:OnPlanetUsed()
  self:_AutoEmitAttrChanges(emitter, snap, "OnPlanetUsed")
end

function lc_B_JokerBase:EmitOnCardAddedToDeckEvents(emitter)
  local snap = self:TakeSnapshot()
  if self.OnCardAddedToDeck then
    self:OnCardAddedToDeck()
  end
  self:_AutoEmitAttrChanges(emitter, snap, "OnCardAddedToDeck")
end

function lc_B_JokerBase:EmitOnAddToHandEvents(emitter, gameManager)
  local snap = self:TakeSnapshot()
  self:OnAddToHand(gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnAddToHand")
end

function lc_B_JokerBase:EmitOnRemoveFromHandEvents(emitter, gameManager)
  local snap = self:TakeSnapshot()
  self:OnRemoveFromHand(gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnRemoveFromHand")
end

function lc_B_JokerBase:EmitOnItemUsedEvents(emitter, itemType, gameManager, data, selectedCards)
  local snap = self:TakeSnapshot()
  self:OnItemUsed(itemType, gameManager, data, selectedCards)
  self:_AutoEmitAttrChanges(emitter, snap, "OnItemUsed")
end

function lc_B_JokerBase:EmitOnSomethingSellEvents(emitter, gameManager)
  local snap = self:TakeSnapshot()
  self:OnSomethingSell(gameManager)
  self:_AutoEmitAttrChanges(emitter, snap, "OnSomethingSell")
end

lc_B_JokerBase.TipKey = {
  Chips = 1699000001,
  Mult = 1699000002,
  MultMultiplier = 1699000002,
  Money = 1699000003
}

function lc_B_JokerBase:_BuildTipEntry(attr)
  local TipKey = lc_B_JokerBase.TipKey
  if "Chips" == attr then
    return {
      key = TipKey.Chips,
      attr = "Chips",
      value = self.Chips or 0
    }
  elseif "Mult" == attr then
    return {
      key = TipKey.Mult,
      attr = "Mult",
      value = self.Mult or 0
    }
  elseif "MultMultiplier" == attr then
    return {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = self.MultMultiplier or 1.0
    }
  elseif "Money" == attr then
    return {
      key = TipKey.Money,
      attr = "Money",
      value = self.Money or 0
    }
  end
  return nil
end

function lc_B_JokerBase:_NumberFormat(inVal)
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

function lc_B_JokerBase:_FormatMultMultiplier(val)
  return string.format("x%.4g", val)
end

function lc_B_JokerBase:_PostFormatTipEntries(entries)
  for _, entry in ipairs(entries) do
    if type(entry.value) == "number" then
      if entry.attr == "MultMultiplier" then
        entry.value = self:_FormatMultMultiplier(entry.value)
      elseif entry.attr == "Money" then
        entry.value = "+" .. self:_NumberFormat(entry.value)
      elseif entry.attr == "MoneyStatic" then
        entry.value = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1699000005), entry.value)
      elseif entry.attr == "Chips" then
        entry.value = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1699000007), entry.value)
      else
        entry.value = "+" .. self:_NumberFormat(entry.value)
      end
    end
  end
  return entries
end

function lc_B_JokerBase:GetJokerTipDesc(gameManager)
  local entries = self:_BuildTipDescEntries(gameManager, lc_B_JokerBase.TipKey) or {}
  return self:_PostFormatTipEntries(entries)
end

function lc_B_JokerBase:_BuildTipDescEntries(gameManager, TipKey)
  local result = {}
  for _, attr in ipairs(self:GetTrackedScoringAttributes()) do
    local entry = self:_BuildTipEntry(attr)
    if entry then
      table.insert(result, entry)
    end
  end
  return result
end

function lc_B_JokerBase:FormatParamNumber(...)
  local Result = {}
  local args = {
    ...
  }
  if 0 == #args then
    return Result
  end
  local source = args[1]
  if type(source) == "table" then
    for i, v in ipairs(source) do
      Result[i] = self:_NumberFormat(v)
    end
  else
    for i, v in ipairs(args) do
      Result[i] = self:_NumberFormat(v)
    end
  end
  return Result
end

function lc_B_JokerBase:GetJokerDescParams(gameManager)
  return self:FormatParamNumber(self:_GetJokerDescParams(gameManager))
end

function lc_B_JokerBase:_GetJokerDescParams(gameManager)
  return self.Params or {}
end

return lc_B_JokerBase
