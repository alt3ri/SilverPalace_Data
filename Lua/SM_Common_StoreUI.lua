local SM_Common_StoreUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_StoreUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StoreUI/SMC_Common_StoreUI"):New()
SM_Common_StoreUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StoreUI/SL_Common_StoreUI"):New()

function SM_Common_StoreUI:OnConstruct(MainModuleConfig)
end

function SM_Common_StoreUI:OnInitialize(MainModuleConfig)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.StoreUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
  end
end

function SM_Common_StoreUI:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle = nil
  end
end

function SM_Common_StoreUI:NeedAutoTickSystem()
  return true
end

function SM_Common_StoreUI:CloseStore()
  local MonthCardModule = self:GetOtherSubModule("MonthCardUI")
  if MonthCardModule then
    MonthCardModule:MakeSureCloseMonthCardMainUI()
  else
    _SP.Logger.LogWarn("SM_Common_StoreUI:OnSystemFuncDeActive    MonthCardModule is nil")
  end
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_StoreUI:OnSystemFuncActive(Params)
  _SP.Logger.Log("SM_Common_StoreUI:OnSystemFuncActive")
  self.SwitcherHandle = Params.SwitcherHandle
  local ParamsVars
  if Params.ActiveParams.SystemJump then
    ParamsVars = {}
    ParamsVars[2] = Params.ActiveParams.SystemJump.IntArgs[1]
  else
    ParamsVars = Params.ActiveParams.active_reason
  end
  if self.SubSystems.CommonSys then
    if ParamsVars then
      self.SubSystems.CommonSys:OpenStore(ParamsVars[1], ParamsVars[2], ParamsVars[3])
    else
      self.SubSystems.CommonSys:OpenStore()
    end
  end
  self:OpenWidget("UMG_StoreUI_Main")
end

function SM_Common_StoreUI:OnSystemFuncDeActive(Params)
  _SP.Logger.Log("SM_Common_StoreUI:OnSystemFuncDeActive")
  self.SubSystems.CommonSys:CloseStore()
  self:SetDetailsPopupOpen(false)
  self:SetMethodPopupOpen(false)
  self:CloseWidget("UMG_StoreUI_Main")
end

function SM_Common_StoreUI:SetDetailsPopupOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget("UMG_PurchaseDetails_Popup")
  else
    self:OpenWidget("UMG_PurchaseDetails_Popup")
  end
end

function SM_Common_StoreUI:SetMethodPopupOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget("UMG_PurchaseMethod_Popup")
  else
    self:OpenWidget("UMG_PurchaseMethod_Popup")
  end
end

function SM_Common_StoreUI:SetMonthCardMainUIOpen(IsOpen, SubStoreID)
  local MonthCardModule = self:GetOtherSubModule("MonthCardUI")
  if not MonthCardModule then
    _SP.Logger.LogWarn("SM_Common_StoreUI:SetMonthCardMainUIOpen    MonthCardModule is nil")
    return
  end
  local ViewModelHere = self:GetViewModel()
  if IsOpen then
    local MainUI_Lua = self:GetViewModel():GetWidgetLuaObject("UMG_StoreUI_Main")
    if MainUI_Lua then
      MainUI_Lua.StoreItemList:BP_SetListItems(0)
    end
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("MonthlyCardVsi", UE.ESlateVisibility.SelfHitTestInvisible)
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("ItemPageVisi", UE.ESlateVisibility.Collapsed)
  else
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("MonthlyCardVsi", UE.ESlateVisibility.Collapsed)
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("ItemPageVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  MonthCardModule:MarkMonthCardMainUIShow(IsOpen, SubStoreID)
end

function SM_Common_StoreUI:AddChildPage(PageWidget, SlotName)
  if self.SubSystems.CommonSys then
    self.SubSystems.CommonSys:AddChildPage(PageWidget, SlotName)
  end
end

function SM_Common_StoreUI:SetMonthCardRulesUIOpen(IsOpen)
  local MonthCardModule = self:GetOtherSubModule("MonthCardUI")
  MonthCardModule:SetMonthCardRulesUIShow(IsOpen)
end

function SM_Common_StoreUI:OpenMonthCardPurchaseUI(PrinceStr, GoodName, GoodsTab)
  if self.SubSystems.CommonSys then
    self.SubSystems.CommonSys:ShowPopupTipsPurchaseConfirmation(PrinceStr, GoodName, GoodsTab)
  end
end

return SM_Common_StoreUI
