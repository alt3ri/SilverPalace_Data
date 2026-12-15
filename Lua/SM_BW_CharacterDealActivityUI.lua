local SM_BW_CharacterDealActivityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_CharacterDealActivityUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CharacterDealActivityUI/SMC_BW_CharacterDealActivityUI"):New()
SM_BW_CharacterDealActivityUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CharacterDealActivityUI/SL_BW_CharacterDealActivityUI"):New()

function SM_BW_CharacterDealActivityUI:OnInitialize(MainModuleConfig)
  self.WidgetName = nil
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterDealActivityUI,
    WidgetName = "UMG_CharacterDealActivityUI_Main"
  })
  self.CharacterDealActivityUISystem = self:GetSubModuleSystem("CharacterDealActivityUISystem")
end

function SM_BW_CharacterDealActivityUI:OnUnInitialize()
end

function SM_BW_CharacterDealActivityUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function SM_BW_CharacterDealActivityUI:OnSystemFunctionActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    _SP.Logger.LogFormat("SM_BW_CharacterDealActivityUI>>>OnSystemFunctionActive>>>SwitcherParams is nil")
    return
  end
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self.WidgetName = SwitcherParams.WidgetName
  else
    self.WidgetName = self.ParentSubModule:GetActivityWidgetName()
  end
  self:OpenWidget(self.WidgetName)
  self:SetActivityID(SwitcherParams.ActivityID or 0)
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if ActivitySubModule then
    ActivitySubModule:OnOtherActivitySubSystemActive(self:GetActivityID(), self.CharacterDealActivityUISystem)
  end
end

function SM_BW_CharacterDealActivityUI:OnSystemFunctionDeActive(Params)
  if self.WidgetName then
    self:CloseWidget(self.WidgetName)
  end
end

function SM_BW_CharacterDealActivityUI:NeedAutoTickSystem()
  return true
end

function SM_BW_CharacterDealActivityUI:HasRedDot()
  local CharacterDealActivityModule = self:GetOtherSubModule("CharacterDealActivity")
  local ServerRedDot = CharacterDealActivityModule:GetServerRedPoint()
  local TabPageRedPint = CharacterDealActivityModule:GetActiveRedPoint().TabPageRedPint
  if 0 ~= ServerRedDot or 0 ~= TabPageRedPint then
    return true
  end
  return false
end

function SM_BW_CharacterDealActivityUI:GetActivityWidgetName()
  return self.SubModuleConfig.WidgetPanelList[1].WidgetName or ""
end

function SM_BW_CharacterDealActivityUI:GetActivityWidgetLuaObject()
  local ActivityWidgetName = self:GetActivityWidgetName()
  return self:GetViewModel():GetWidgetLuaObject(ActivityWidgetName)
end

function SM_BW_CharacterDealActivityUI:SetActivityID(ActivityID)
  self.CharacterDealActivityUISystem:SetActivityID(ActivityID)
end

function SM_BW_CharacterDealActivityUI:GetActivityID()
  return self.CharacterDealActivityUISystem:GetActivityID()
end

return SM_BW_CharacterDealActivityUI
