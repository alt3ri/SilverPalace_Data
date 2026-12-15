local SubModuleBase_WantedPosterTabContentUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SubModuleBase_WantedPosterTabContentUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SubModuleBase_WantedPosterTabContentUI/SMC_WP_WantedPosterBackground"):New()
SubModuleBase_WantedPosterTabContentUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SubModuleBase_WantedPosterTabContentUI/SL_WP_WantedPosterBackground"):New()

function SubModuleBase_WantedPosterTabContentUI:OnTabCustomData(Tab_Content, CustomData)
  self:OnSystemOpen_Base(CustomData.EventID, table.unpack(CustomData.Args))
end

function SubModuleBase_WantedPosterTabContentUI:OnTabInitialize()
  local CustomData = self:GetTabCustomData()
  self:OnSystemOpen_Base(CustomData.EventID, table.unpack(CustomData.Args))
end

function SubModuleBase_WantedPosterTabContentUI:OnSystemOpen_Base(EventID, ...)
  self.EventID = EventID
  self:OnSystemOpen(...)
end

function SubModuleBase_WantedPosterTabContentUI:OnEventEnd(bIsFinish)
  if not self.EventID then
    _SP.Logger.Log("SubModuleBase_WantedPosterTabContentUI:OnEventEnd EventID is nil")
    local TabContainer = self:GetTabContainer()
    if TabContainer then
      TabContainer:TryExitSystem()
    end
    return
  end
  local WantedPosterUIDispatcher = self:GetOtherSubModule("WantedPosterUIDispatcher")
  if WantedPosterUIDispatcher then
    WantedPosterUIDispatcher:OnEventEnd(self.EventID, bIsFinish)
  else
    local TabContainer = self:GetTabContainer()
    if TabContainer then
      TabContainer:TryExitSystem()
    end
  end
end

function SubModuleBase_WantedPosterTabContentUI:SetBackgroundWidgetBindingValue(WidgetBindingName, Value)
  local TabContainer = self:GetTabContainer()
  if TabContainer then
    TabContainer:SetBackgroundWidgetBindingValue(WidgetBindingName, Value)
  end
end

function SubModuleBase_WantedPosterTabContentUI:SetConfirmButtonDisable(bDisable)
  local TabContainer = self:GetTabContainer()
  if TabContainer then
    return TabContainer:SetConfirmButtonDisable(bDisable)
  end
end

function SubModuleBase_WantedPosterTabContentUI:HideButton()
  local TabContainer = self:GetTabContainer()
  if TabContainer then
    return TabContainer:HideButton()
  end
end

function SubModuleBase_WantedPosterTabContentUI:OnSystemOpen(...)
end

function SubModuleBase_WantedPosterTabContentUI:GetSystemDeActiveParams()
end

function SubModuleBase_WantedPosterTabContentUI:OnRefreshButtonClicked()
end

function SubModuleBase_WantedPosterTabContentUI:OnConfirmButtonClicked()
end

return SubModuleBase_WantedPosterTabContentUI
