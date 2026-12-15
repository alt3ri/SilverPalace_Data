local c_UMG_BigMap_Popup_Air_Duct_UnLock = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnInitialize()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.WidgetBP.UMG_UnLock.Txt_UnLock:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1820300064))
  self.WidgetBP.UMG_UnLock_Current.Txt_UnLock:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1820300065))
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnUnInitialize()
  self:UnRegisterMoneyDelegate()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnLoadData(TagInfo, WaitingList)
  self:UnRegisterMoneyDelegate()
  self.TagInfo = TagInfo
  self.CostMoneyType = nil
  self.CostCount = nil
  self.IconLoadedMoneyType = nil
  if TagInfo then
    local DuctCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject, TagInfo.TagID)
    if DuctCfg then
      self.CostMoneyType = DuctCfg.CostID
      self.CostCount = DuctCfg.CostCount
    end
  end
  self:RefreshView()
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnShow()
  self:RefreshView()
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:RefreshView()
  local bShow = self:IsUnlockCostVisible()
  local Visibility = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Visibility)
  if self.ParentController then
    self.ParentController:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", Visibility)
  end
  if not bShow then
    return
  end
  self.WidgetBP.UMG_UnLock.Text_Currency:SetText(tostring(self.CostCount))
  self:RefreshCurrentCount()
  self:LoadCurrencyIcon()
  self:RegisterMoneyDelegate()
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:IsUnlockCostVisible()
  if not (self.TagInfo and self.CostMoneyType) or not self.CostCount then
    return false
  end
  if self.CostMoneyType <= 0 or self.CostCount <= 0 then
    return false
  end
  local DuctModule = self:GetOtherSubModule("Duct")
  if not DuctModule or not DuctModule.GetDuctLockState then
    return false
  end
  return DuctModule:GetDuctLockState(self.TagInfo.TagID) == _SP.DataManager.DataEnumTypeConfig.DuctState.Locked
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:RefreshCurrentCount()
  if not self.CostMoneyType then
    return
  end
  local MoneyAmount = _SP.NetWork:GetMoneyAmount(self.CostMoneyType) or 0
  self.WidgetBP.UMG_UnLock_Current.Text_Currency:SetText(tostring(MoneyAmount))
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:LoadCurrencyIcon()
  if not self.IconLoader or not self.CostMoneyType then
    return
  end
  if self.IconLoadedMoneyType == self.CostMoneyType then
    return
  end
  local MoneyCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, self.CostMoneyType)
  if not MoneyCfg or not MoneyCfg.IconPath then
    _SP.Logger.LogCfgError("C_MoneyTable", self.CostMoneyType, "IconPath", "c_UMG_BigMap_Popup_Air_Duct_UnLock:LoadCurrencyIcon IconPath is nil")
    return
  end
  self.IconLoadedMoneyType = self.CostMoneyType
  self.IconLoader:LoadIcon(MoneyCfg.IconPath, self, self.OnLoadCurrencyIcon)
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnLoadCurrencyIcon(IconObject)
  if not IconObject or not self.WidgetBP then
    return
  end
  self.WidgetBP.UMG_UnLock.Icon_Currency:SetBrushFromTexture(IconObject)
  self.WidgetBP.UMG_UnLock_Current.Icon_Currency:SetBrushFromTexture(IconObject)
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:RegisterMoneyDelegate()
  if self.MoneyDelegateBindID or not self.CostMoneyType then
    return
  end
  local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.CostMoneyType)
  if not MoneyDelegate then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_Air_Duct_UnLock:RegisterMoneyDelegate MoneyDelegate is nil, MoneyType: %s", tostring(self.CostMoneyType))
    return
  end
  self.MoneyDelegateBindID = MoneyDelegate:Register(self, self.OnMoneyAmountChanged)
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:UnRegisterMoneyDelegate()
  if not self.MoneyDelegateBindID then
    return
  end
  if self.CostMoneyType then
    local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.CostMoneyType)
    if MoneyDelegate then
      MoneyDelegate:UnRegister(self.MoneyDelegateBindID)
    end
  end
  self.MoneyDelegateBindID = nil
end

function c_UMG_BigMap_Popup_Air_Duct_UnLock:OnMoneyAmountChanged(NewAmount, OldAmount, MoneyType)
  if MoneyType and MoneyType ~= self.CostMoneyType then
    return
  end
  self:RefreshCurrentCount()
end

return c_UMG_BigMap_Popup_Air_Duct_UnLock
