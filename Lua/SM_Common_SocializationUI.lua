local SM_Common_SocializationUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContainerUI)
SM_Common_SocializationUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SocializationUI/SMC_Common_SocializationUI"):New()
SM_Common_SocializationUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SocializationUI/SL_Common_SocializationUI"):New()

function SM_Common_SocializationUI:OnConstruct(MainModuleConfig)
  self._main_frame_system = self:GetSubModuleSystem("MainFrame")
  self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SocializationUI,
    WidgetName = self:GetMainFrameWidgetName()
  })
  self.TabManager._context._keep_count = #self.SubModuleConfig.TabConfig
  for _, tab_cfg in ipairs(self.SubModuleConfig.TabConfig) do
    if tab_cfg.SystemFunctionType ~= nil then
      self.TabManager:RegisterTabContentFromSystemType(tab_cfg.Name, tab_cfg.SystemFunctionType, tab_cfg)
    elseif nil ~= tab_cfg.SubModuleName then
      self.TabManager:RegisterTabContent(tab_cfg.Name, tab_cfg.SubModuleName, tab_cfg)
    end
  end
end

function SM_Common_SocializationUI:OnInitialize(MainModuleConfig)
  self.DataModule = self:GetOtherSubModule("Socialization")
  self.Popup = self:GetOtherSubModule("Popup")
end

function SM_Common_SocializationUI:OnUnInitialize()
end

function SM_Common_SocializationUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local tab_name = "FriendList"
  local tab_switch_params
  if Params.SwitcherParams ~= nil then
    tab_name = Params.SwitcherParams.TabName or tab_name
    tab_switch_params = Params.SwitcherParams.TabSwitchParams
  else
    tab_name = nil ~= Params.ActiveParams.SocializationUI and type(Params.ActiveParams.SocializationUI.TabIndex) == "number" and _SP.FindValueKeyInTbl(self.SubModuleConfig.TabID, Params.ActiveParams.SocializationUI.TabIndex) or tab_name
  end
  self._pending_tab_name = tab_name
  self._pending_tab_switch_params = tab_switch_params
  self._pending_opened_from_switcher = Params.SwitcherParams ~= nil
  self._b_deactive_by_true_exit = nil
  self:OpenWidget(self:GetMainFrameWidgetName())
end

function SM_Common_SocializationUI:OnSystemFunctionDeActive_SubModuleBase(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self._b_deactive_by_true_exit = false
    local tab_data = self.TabManager:GetCurrentTab()
    if nil ~= tab_data then
      local tab_switch_params
      local content_module = tab_data.ContentModule
      if nil ~= content_module and nil ~= content_module.GetTabSwitchParams then
        tab_switch_params = content_module:GetTabSwitchParams(tab_data)
      end
      self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.SocializationUI, {
        TabName = tab_data.Name,
        TabSwitchParams = tab_switch_params
      })
    end
  else
    self._b_deactive_by_true_exit = true
  end
  self._pending_opened_from_switcher = nil
  self.TabManager:OnContainerDeActive()
  self:CloseWidget(self:GetMainFrameWidgetName())
end

function SM_Common_SocializationUI:OnTabPreInitialize(tab_current, tab_before, waiting_list)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.RefreshTopTabUI then
    main_frame:RefreshTopTabUI(tab_current)
  end
end

function SM_Common_SocializationUI:OnTabPostInitialize(tab_current, tab_before, waiting_list)
  self:ClearPendingOpenedFromSwitcher()
end

function SM_Common_SocializationUI:OnTabEnable(tab_content)
  if tab_content.Enable ~= true then
    if self._pending_restore_tab_name == nil and self.TabManager:IsCurrentTab(tab_content.Name) then
      self._pending_restore_tab_name = tab_content.Name
    end
    return
  end
  if self._pending_restore_tab_name ~= tab_content.Name then
    return
  end
  self._pending_restore_tab_name = nil
  if nil == self.TabManager:GetCurrentTab() then
    _SP.Logger.LogWithGFrameNumber("SM_Common_SocializationUI:OnTabEnable: tab %s enable again, switch it back", tab_content.Name)
    if not self.TabManager:SwitchTab(tab_content.Name, true) then
      _SP.Logger.LogWarn(string.format("SM_Common_SocializationUI:OnTabEnable: SwitchTab failed name=%s", tab_content.Name))
    end
  end
end

function SM_Common_SocializationUI:GetPendingTabName()
  local tab_name = self._pending_tab_name
  self._pending_tab_name = nil
  return tab_name
end

function SM_Common_SocializationUI:GetPendingTabSwitchParams()
  local tab_switch_params = self._pending_tab_switch_params
  self._pending_tab_switch_params = nil
  return tab_switch_params
end

function SM_Common_SocializationUI:IsPendingOpenedFromSwitcher()
  return self._pending_opened_from_switcher == true
end

function SM_Common_SocializationUI:ClearPendingOpenedFromSwitcher()
  self._pending_opened_from_switcher = nil
end

function SM_Common_SocializationUI:IsDeActiveByTrueExit()
  return self._b_deactive_by_true_exit == true
end

function SM_Common_SocializationUI:GetMainFrameWidgetName()
  return self._main_frame_system:GetMainFrameWidgetName()
end

function SM_Common_SocializationUI:GetMainFrameController()
  return self._main_frame_system:GetMainFrameController()
end

function SM_Common_SocializationUI:RegisterMainFrameContent(controller)
  return self._main_frame_system:RegisterMainFrameContent(controller)
end

function SM_Common_SocializationUI:UnRegisterMainFrameContent(controller)
  return self._main_frame_system:UnRegisterMainFrameContent(controller)
end

function SM_Common_SocializationUI:HideTabUI()
  self._main_frame_system:HideTabUI()
end

function SM_Common_SocializationUI:ShowTabUI()
  self._main_frame_system:ShowTabUI()
end

function SM_Common_SocializationUI:SetProfileBg(BgHUDIconPath)
  self._main_frame_system:SetProfileBg(BgHUDIconPath)
end

function SM_Common_SocializationUI:RevertCommonBg()
  self._main_frame_system:RevertCommonBg()
end

function SM_Common_SocializationUI:ShowToastWidgetByID(trans_index, localize_mark, ...)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_SocializationUI:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index, localize_mark, ...)
end

function SM_Common_SocializationUI:OnShowPropsTips(params, custom_dependent_group)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_SocializationUI:OnShowPropsTips: Popup module not found")
    return
  end
  self.Popup:OnShowPropsTips(params, custom_dependent_group)
end

function SM_Common_SocializationUI:OnOpenDialog(args)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_SocializationUI:OnOpenDialog: Popup module not found")
    return
  end
  self.Popup:OnOpenDialog(args)
end

return SM_Common_SocializationUI
