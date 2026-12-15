local lc_B_RefreshStronger1Joker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

local function _getEffectiveRefreshCount(self, gameManager)
  local currentRefreshCount = gameManager and gameManager.ShopRefreshCount or 0
  return (self.SavedRefreshCount or 0) + currentRefreshCount
end

local function _getRefreshTimes(self, gameManager)
  local interval = self.RefreshInterval or 1
  if interval <= 0 then
    interval = 1
  end
  return math.floor(_getEffectiveRefreshCount(self, gameManager) / interval)
end

function lc_B_RefreshStronger1Joker:InitializeByType()
  self.RefreshInterval = self.Params[1] or 1
  self.ChipsGrowth = self.Params[2] or 0
  self.Chips = self.Params[3] or 0
  self.MultGrowth = self.Params[4] or 0
  self.Mult = self.Params[5] or 0
  self.SavedRefreshCount = self.SavedRefreshCount or 0
  if self.RefreshInterval <= 0 then
    self.RefreshInterval = 1
  end
end

function lc_B_RefreshStronger1Joker:OnRoundEnd(gameManager)
  local currentRefreshCount = gameManager and gameManager.ShopRefreshCount or 0
  self.SavedRefreshCount = (self.SavedRefreshCount or 0) + currentRefreshCount
end

function lc_B_RefreshStronger1Joker:OnJokerChips(ctx)
  local times = _getRefreshTimes(self, ctx and ctx.gameManager)
  return self.Chips + times * self.ChipsGrowth
end

function lc_B_RefreshStronger1Joker:OnJokerMult(ctx)
  local times = _getRefreshTimes(self, ctx and ctx.gameManager)
  return self.Mult + times * self.MultGrowth
end

function lc_B_RefreshStronger1Joker:_BuildTipDescEntries(gameManager, TipKey)
  local times = _getRefreshTimes(self, gameManager)
  local chipsValue = (self.Chips or 0) + times * (self.ChipsGrowth or 0)
  local multValue = (self.Mult or 0) + times * (self.MultGrowth or 0)
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = chipsValue
    },
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = multValue
    }
  }
end

function lc_B_RefreshStronger1Joker:SerializeCustomState()
  return {
    {
      key = "SavedRefreshCount",
      value = self.SavedRefreshCount or 0
    }
  }
end

function lc_B_RefreshStronger1Joker:DeserializeCustomState(kvList)
  self.SavedRefreshCount = 0
  for _, kv in ipairs(kvList or {}) do
    if "SavedRefreshCount" == kv.key then
      self.SavedRefreshCount = kv.value or 0
    end
  end
end

return lc_B_RefreshStronger1Joker
