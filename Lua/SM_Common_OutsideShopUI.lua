local SM_Common_OutsideShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_OutsideShopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_OutsideShopUI/SMC_Common_OutsideShopUI"):New()
SM_Common_OutsideShopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_OutsideShopUI/SL_Common_OutsideShopUI"):New()

function SM_Common_OutsideShopUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.OutsideShopUI,
    AudioID = 0,
    WidgetName = "UMG_BuffShopUI_Settlement"
  })
  self.DependentProxy = self:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.OutsideShopUIDependent,
    AudioID = 0,
    WidgetName = "UMG_BuffShopUI_Settlement"
  })
end

function SM_Common_OutsideShopUI:OnUnInitialize()
end

function SM_Common_OutsideShopUI:NeedAutoTickSystem()
  return true
end

function SM_Common_OutsideShopUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local ActiveParams = Params.ActiveParams or {}
  local OutsideShopParams = ActiveParams.OutsideShopUI or ActiveParams.OutsideShopUIDependent or ActiveParams
  if OutsideShopParams then
    self.bShowBackground = OutsideShopParams.bShowBackground
    self.BuyGoodsList = OutsideShopParams.GoodsList
  end
  self:SetBuffShopSettlementUIOpen(true)
  self.bShowBackground = nil
end

function SM_Common_OutsideShopUI:OnSystemFunctionDeActive(Params)
  self:SetBuffShopSettlementUIOpen(false)
  self.BuyGoodsList = nil
end

function SM_Common_OutsideShopUI:GetBuyGoodsList()
  return self.BuyGoodsList
end

function SM_Common_OutsideShopUI:CallActiveFinish()
  self.HandleProxy:OnSystemFunctionActiveFinish()
  self.DependentProxy:OnSystemFunctionActiveFinish()
end

function SM_Common_OutsideShopUI:CallDeactiveFinish()
  self.HandleProxy:OnSystemFunctionDeActiveFinish()
  self.DependentProxy:OnSystemFunctionDeActiveFinish()
end

function SM_Common_OutsideShopUI:SetSystemExit()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_OutsideShopUI:SetBuffShopSettlementUIOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget("UMG_BuffShopUI_Settlement")
  else
    self:OpenWidget("UMG_BuffShopUI_Settlement")
  end
end

return SM_Common_OutsideShopUI
