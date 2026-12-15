local SM_Common_IntelCenter_ArchitectureUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_IntelCenter_ArchitectureUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter_ArchitectureUI/SMC_Common_IntelCenter_ArchitectureUI"):New()
SM_Common_IntelCenter_ArchitectureUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter_ArchitectureUI/SL_Common_IntelCenter_ArchitectureUI"):New()

function SM_Common_IntelCenter_ArchitectureUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.IntelRealtyUI,
    WidgetName = "UMG_Intelligence_Center_Architecture_Main"
  })
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
end

function SM_Common_IntelCenter_ArchitectureUI:OnUnInitialize()
end

function SM_Common_IntelCenter_ArchitectureUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local ArchitectureMainSystem = self:GetSubModuleSystem("ArchitectureUISystem")
  if ArchitectureMainSystem then
    self:_CloseArchitectureWidgets()
    ArchitectureMainSystem:InitSubPageList(self.HandleProxy.FunctionHandleParam.WidgetName)
    if Params.SwitcherParams then
      ArchitectureMainSystem:SetSwitcherParams(_SP.SPUtil.clone(Params.SwitcherParams))
    end
    ArchitectureMainSystem:BuildIntelHouseList()
    self:OpenWidget("UMG_Intelligence_Center_Architecture_Main")
    self:_RefreshArchitectureListIfShown()
  end
end

function SM_Common_IntelCenter_ArchitectureUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  if Reason ~= _SP.SystemFunctionController.Config.UpdateReason.Active then
    return
  end
  self:_RefreshArchitectureListIfShown()
end

function SM_Common_IntelCenter_ArchitectureUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy then
    local ArchitectureMainSystem = self:GetSubModuleSystem("ArchitectureUISystem")
    if ArchitectureMainSystem then
      local _, CurrHouseID = ArchitectureMainSystem:GetCurrHouseID()
      self.HandleProxy:SetSwitcherParams(SystemFunctionType, {SelectedHouseID = CurrHouseID})
    end
    self:_CloseArchitectureWidgets()
  end
end

function SM_Common_IntelCenter_ArchitectureUI:_CloseArchitectureWidgets()
  local SubPageList = self.SubModuleConfig.SubPageList or {}
  for _, PageInfo in pairs(SubPageList) do
    if PageInfo.WidgetName then
      self:CloseWidget(PageInfo.WidgetName)
    end
  end
  if self.HandleProxy and self.HandleProxy.FunctionHandleParam then
    self:CloseWidget(self.HandleProxy.FunctionHandleParam.WidgetName)
  end
end

function SM_Common_IntelCenter_ArchitectureUI:_RefreshArchitectureListIfShown()
  local ViewModel = self:GetViewModel()
  if not ViewModel then
    return
  end
  local ListWidget = ViewModel:GetWidgetLuaObject("UMG_Intelligence_Center_Architecture_List")
  if ListWidget and ListWidget.bIsShow then
    ListWidget:RefreshIncome()
    ListWidget:RefreshHouseList()
  end
end

function SM_Common_IntelCenter_ArchitectureUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

return SM_Common_IntelCenter_ArchitectureUI
