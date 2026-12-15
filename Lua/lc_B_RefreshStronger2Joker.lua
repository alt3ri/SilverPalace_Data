local lc_B_RefreshStronger2Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

local function _getEffectiveRefreshCount(self, gameManager)
  local currentRefreshCount = gameManager and gameManager.ShopRefreshCount or 0
  return (self.SavedRefreshCount or 0) + currentRefreshCount - self.RefreshCountAfterBuy
end

local function _getRefreshTimes(self, gameManager)
  local interval = self.RefreshInterval or 1
  if interval <= 0 then
    interval = 1
  end
  return math.floor(_getEffectiveRefreshCount(self, gameManager) / interval)
end

function lc_B_RefreshStronger2Joker:InitializeByType()
  self.RefreshInterval = self.Params[1] or 1
  self.ChipsGrowth = self.Params[2] or 0
  self.Chips = self.Params[3] or 0
  self.MultGrowthMul = self.Params[4] or 0
  self.MultMultiplier = self.Params[5] or 1.0
  self.SavedRefreshCount = self.SavedRefreshCount or 0
  self.RefreshCountAfterBuy = 0
  self.AlreadyAddToHand = false
  if self.RefreshInterval <= 0 then
    self.RefreshInterval = 1
  end
end

function lc_B_RefreshStronger2Joker:OnAddToHand(gameManager)
  if self.AlreadyAddToHand then
    return
  end
  self.RefreshCountAfterBuy = 0
  if gameManager and gameManager.ShopRefreshCount ~= nil then
    self.RefreshCountAfterBuy = gameManager.ShopRefreshCount
  end
  self.AlreadyAddToHand = true
end

function lc_B_RefreshStronger2Joker:OnRoundEnd(gameManager)
  local currentRefreshCount = gameManager and gameManager.ShopRefreshCount or 0
  self.SavedRefreshCount = (self.SavedRefreshCount or 0) + currentRefreshCount
  self.RefreshCountAfterBuy = 0
end

function lc_B_RefreshStronger2Joker:OnJokerChips(ctx)
  local times = _getRefreshTimes(self, ctx and ctx.gameManager)
  return self.Chips + times * self.ChipsGrowth
end

function lc_B_RefreshStronger2Joker:OnJokerMultMul(ctx)
  local times = _getRefreshTimes(self, ctx and ctx.gameManager)
  return self.MultMultiplier + times * self.MultGrowthMul
end

function lc_B_RefreshStronger2Joker:_BuildTipDescEntries(gameManager, TipKey)
  local times = _getRefreshTimes(self, gameManager)
  local chipsValue = (self.Chips or 0) + times * (self.ChipsGrowth or 0)
  local multMultiplierValue = (self.MultMultiplier or 1.0) + times * (self.MultGrowthMul or 0)
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = chipsValue
    },
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = multMultiplierValue
    }
  }
end

function lc_B_RefreshStronger2Joker:SerializeCustomState()
  return {
    {
      key = "SavedRefreshCount",
      value = self.SavedRefreshCount or 0
    },
    {
      key = "RefreshCountAfterBuy",
      value = self.RefreshCountAfterBuy or 0
    }
  }
end

function lc_B_RefreshStronger2Joker:DeserializeCustomState(kvList)
  self.SavedRefreshCount = 0
  for _, kv in ipairs(kvList or {}) do
    if "SavedRefreshCount" == kv.key then
      self.SavedRefreshCount = kv.value or 0
    elseif kv.key == "RefreshCountAfterBuy" then
      self.RefreshCountAfterBuy = kv.value or 0
    end
  end
end

function lc_B_RefreshStronger2Joker:_GetJokerDescParams(gameManager)
  local times = _getRefreshTimes(self, gameManager)
  local chipsValue = (self.Chips or 0) + times * (self.ChipsGrowth or 0)
  local multValue = (self.MultMultiplier or 1.0) + times * (self.MultGrowthMul or 0)
  return {
    self.ChipsGrowth or 0,
    self.MultGrowthMul or 0,
    chipsValue,
    multValue
  }
end

return lc_B_RefreshStronger2Joker
