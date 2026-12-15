local s_CSM_SUIV2_StoreUI_MonthCardBuyUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:OnInitialize(waitingList)
  self.MonthCardModule = self:GetOtherSubModule("StoreModule")
  self.MonthCardInfoHandle = nil
  self.SubStoreID = 1
  self.CardID = 2001
  self.ActiveMonthCardInfo = nil
  if not self.MonthCardModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_MonthCardBuyUI:OnInitialize MonthCardModule is nil")
    return
  end
  self.OnMonthCardDisplayInfoChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MonthCardInfoHandle = self.MonthCardModule:RegisterOnGetMonthCardInfo(self, self.OnMonthCardInfoChanged)
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:OnActive()
  if self.MonthCardModule then
    self.MonthCardModule:RequestPlayerMonthCardInfo()
  end
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:OnUnInitialize()
  if self.MonthCardModule and self.MonthCardInfoHandle then
    self.MonthCardModule:UnRegisterOnMonthCardInfo(self.MonthCardInfoHandle)
    self.MonthCardInfoHandle = nil
  end
  if self.OnMonthCardDisplayInfoChanged then
    self.OnMonthCardDisplayInfoChanged:RemoveAll()
    self.OnMonthCardDisplayInfoChanged = nil
  end
  self.MonthCardModule = nil
  self.ActiveMonthCardInfo = nil
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:OnMonthCardInfoChanged()
  self:ProcessMonthCardInfo()
  self.OnMonthCardDisplayInfoChanged:Broadcast()
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:RegisterOnMonthCardDisplayInfoChanged(LuaObject, Callback, ...)
  if self.OnMonthCardDisplayInfoChanged then
    return self.OnMonthCardDisplayInfoChanged:Register(LuaObject, Callback, ...)
  end
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:UnRegisterOnMonthCardDisplayInfoChanged(BindID)
  if self.OnMonthCardDisplayInfoChanged then
    self.OnMonthCardDisplayInfoChanged:UnRegister(BindID)
  end
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:ProcessMonthCardInfo()
  local MonthCardInfoArrays = {}
  local MonthCardInfo
  if self.MonthCardModule then
    MonthCardInfo = self.MonthCardModule:GetMonthCardInfo()
  end
  for MonthCardID, MonthCardConfig in pairs(MonthCardInfo or {}) do
    MonthCardInfoArrays[#MonthCardInfoArrays + 1] = MonthCardConfig
  end
  table.sort(MonthCardInfoArrays, function(a, b)
    return a.card_id < b.card_id
  end)
  self.ActiveMonthCardInfo = MonthCardInfoArrays[self.SubStoreID or 0]
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:SetSubStoreID(SubStoreID)
  self.SubStoreID = SubStoreID or self.SubStoreID
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:GetMonthCardDisplayInfo()
  local CardID
  if self.ActiveMonthCardInfo then
    CardID = self.ActiveMonthCardInfo.card_id
  else
    CardID = self.CardID
  end
  if self.MonthCardModule then
    return self.MonthCardModule:GetMonthCardDisplayInfo(CardID)
  end
end

function s_CSM_SUIV2_StoreUI_MonthCardBuyUI:GetActiveMonthCardID()
  if self.ActiveMonthCardInfo then
    return self.ActiveMonthCardInfo.card_id
  end
  return self.CardID
end

return s_CSM_SUIV2_StoreUI_MonthCardBuyUI
