local c_UMG_StoreUI_PassCombo_Button = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local ButtonType = {BattlePass = 1, MonthCard = 2}
local MonthCardID = 2001

function c_UMG_StoreUI_PassCombo_Button:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_NameGo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Go_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameGet_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Get_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ButtonType = nil
  self.OnRewardStatusUpdatedBindID = nil
  self:InitButtonType()
end

function c_UMG_StoreUI_PassCombo_Button:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_StoreUI_PassCombo_Button:OnShow()
  self:InitTransText()
  self:RefreshType()
  self:RegisterDelegateEvents()
end

function c_UMG_StoreUI_PassCombo_Button:OnHidden()
  self:UnRegisterDelegateEvents()
end

function c_UMG_StoreUI_PassCombo_Button:OnRewardStatusUpdated()
  self:RefreshType()
end

function c_UMG_StoreUI_PassCombo_Button:InitButtonType()
  local DynamicWidgetList = self.ParentSubModule.SubModuleConfig.DynamicWidgetList or {}
  for _, WidgetInfo in pairs(DynamicWidgetList) do
    if WidgetInfo.ControllerName == self.WidgetName then
      self.ButtonType = WidgetInfo.ButtonType
      break
    end
  end
end

function c_UMG_StoreUI_PassCombo_Button:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Text_Go_Text", 1030000106)
  self:SetWidgetLuaBindingLocalizedText("Text_Get_Text", 1040500009)
  local GamePadBtnTextTransID
  if self.ButtonType == ButtonType.BattlePass then
    GamePadBtnTextTransID = 1000001003
  elseif self.ButtonType == ButtonType.MonthCard then
    GamePadBtnTextTransID = 1000001004
  end
  if GamePadBtnTextTransID then
    self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", GamePadBtnTextTransID)
  end
end

function c_UMG_StoreUI_PassCombo_Button:RefreshType()
  local StoreModule, ActiveIndex = self:_GetStoreModule(), 0
  local PanelGoNameTransID, PanelGetNameTransID
  if StoreModule then
    local MonthCardRewardStatus = StoreModule:GetCumulativePurchaseRewardStatus()
    if self.ButtonType == ButtonType.BattlePass then
      if MonthCardRewardStatus.bBigCardOwned then
        ActiveIndex = 1
      end
      PanelGoNameTransID = 1010700169
      PanelGetNameTransID = 1010700169
    elseif self.ButtonType == ButtonType.MonthCard then
      if MonthCardRewardStatus.bMonthCardActive then
        ActiveIndex = 1
      end
      PanelGoNameTransID = 1010700218
      PanelGetNameTransID = 1010700218
    end
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", ActiveIndex)
  if PanelGoNameTransID then
    self:SetWidgetLuaBindingLocalizedText("Text_NameGo_Text", PanelGoNameTransID)
  end
  if PanelGetNameTransID then
    self:SetWidgetLuaBindingLocalizedText("Text_NameGet_Text", PanelGetNameTransID)
  end
end

function c_UMG_StoreUI_PassCombo_Button:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  local StoreModule = self:_GetStoreModule()
  if StoreModule then
    self.OnRewardStatusUpdatedBindID = StoreModule:RegisterOnCumulativePurchaseRewardStatusUpdated(self, self.OnRewardStatusUpdated)
  end
end

function c_UMG_StoreUI_PassCombo_Button:UnRegisterDelegateEvents()
  local StoreModule = self:_GetStoreModule()
  if self.OnRewardStatusUpdatedBindID and StoreModule then
    StoreModule:UnRegisterOnCumulativePurchaseRewardStatusUpdated(self.OnRewardStatusUpdatedBindID)
  end
  self.OnRewardStatusUpdatedBindID = nil
end

function c_UMG_StoreUI_PassCombo_Button:BindEvent_Btn_Click_OnClicked()
  local StoreModule = self:_GetStoreModule()
  if StoreModule and StoreModule:IsCumulativePurchaseRewardStatusPending() then
    return
  end
  local RewardStatus = StoreModule and StoreModule:GetCumulativePurchaseRewardStatus() or {}
  if self.ButtonType == ButtonType.BattlePass then
    if not RewardStatus.bBigCardOwned then
      _SP.SystemFunctionController:SwitchMutexGroup("BigMonthCardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {JumpToBuyPage = true}, false)
    end
  elseif self.ButtonType == ButtonType.MonthCard and not RewardStatus.bMonthCardActive then
    self:_JumpToMonthCardSubTab()
  end
end

function c_UMG_StoreUI_PassCombo_Button:_JumpToMonthCardSubTab()
  local CommonSys = self:GetSubModuleSystem("CommonSys")
  local RecommendSystem = self:GetSubModuleSystem("RecommendSystem")
  if not CommonSys or not RecommendSystem then
    return
  end
  local MonthCardSubStoreID = self:_GetMonthCardSubStoreID(CommonSys)
  if not MonthCardSubStoreID then
    return
  end
  local SubTabIndex = RecommendSystem:GetSubTabIndexBySubStoreId(MonthCardSubStoreID)
  if nil == SubTabIndex then
    return
  end
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if not MainController then
    return
  end
  MainController:SwitchSubTabBtnByIndex(SubTabIndex)
end

function c_UMG_StoreUI_PassCombo_Button:_GetMonthCardSubStoreID(CommonSys)
  local RecommondStoreID = CommonSys:GetStoreIdByChargeType(_SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond)
  if not RecommondStoreID then
    return nil
  end
  local StoreModule = self:_GetStoreModule()
  local SubStoreIDs = StoreModule and StoreModule:GetSortedSubIDs(RecommondStoreID) or {}
  for _, SubStoreID in ipairs(SubStoreIDs) do
    local SubStoreInfo = CommonSys:GetSubStoreInfoById(SubStoreID)
    if SubStoreInfo and SubStoreInfo.ChargeType == _SP.DataManager.DataEnumTypeConfig.ChargeType.MonthCard then
      return SubStoreID
    end
  end
  return nil
end

function c_UMG_StoreUI_PassCombo_Button:_GetStoreModule()
  if not self.StoreModule then
    self.StoreModule = self:GetOtherSubModule("StoreModule")
  end
  return self.StoreModule
end

return c_UMG_StoreUI_PassCombo_Button
