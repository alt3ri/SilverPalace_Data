local GameSubModuleBase_TabContentUI = _SP.MakeClass("Module/ModuleBase/GameSubModuleBase_UI")
local BaseClass = GameSubModuleBase_TabContentUI.Super

function GameSubModuleBase_TabContentUI:OnControllerFadeInAnimationEnd(widget_name, controller_id, system_function_type)
  if not _SP.SPUtil.IsNullOrEmpty(widget_name) and self:GetTabWidgetName() == widget_name then
    self:OnTabActiveFinish()
  end
  BaseClass.OnControllerFadeInAnimationEnd(self, widget_name, controller_id, system_function_type)
end

function GameSubModuleBase_TabContentUI:OnControllerFadeOutAnimationEnd(widget_name, controller_id, system_function_type)
  if not _SP.SPUtil.IsNullOrEmpty(widget_name) and self:GetTabWidgetName() == widget_name then
    self:OnTabDeActiveFinish()
  end
  BaseClass.OnControllerFadeOutAnimationEnd(self, widget_name, controller_id, system_function_type)
end

function GameSubModuleBase_TabContentUI:GetTabContainer()
  return self.TabContainer
end

function GameSubModuleBase_TabContentUI:GetTabContentData()
  return self.TabContentData
end

function GameSubModuleBase_TabContentUI:GetTabCustomData()
  return self.TabContentData.CustomData
end

function GameSubModuleBase_TabContentUI:GetTabWidgetName()
  if self.TabWidgetName ~= nil then
    return self.TabWidgetName
  end
  if nil ~= self.TabContentData and nil ~= self.TabContentData.SystemFunctionType and nil ~= self.SubModuleConfig and nil ~= self.SubModuleConfig.WidgetPanelList then
    for _, widget_cfg in pairs(self.SubModuleConfig.WidgetPanelList) do
      if widget_cfg.SystemFunctionType == self.TabContentData.SystemFunctionType then
        self.TabWidgetName = widget_cfg.WidgetName
        break
      end
    end
  end
  return self.TabWidgetName
end

function GameSubModuleBase_TabContentUI:SetTabWidgetName(widget_name)
  if type(widget_name) ~= "string" or _SP.SPUtil.IsNullOrEmpty(widget_name) then
    _SP.Logger.LogWarn("GameSubModuleBase_TabContentUI:SetTabWidgetName: Invalid widget name = %s", tostring(widget_name))
    return
  end
  self.TabWidgetName = widget_name
end

function GameSubModuleBase_TabContentUI:OnTabCustomData_SubModuleBase(tab_content, custom_data)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContentUI:OnTabCustomData_SubModuleBase: tab: %s, data: %s", tab_content:GetNameForLog(), type(custom_data) == "table" and _SP.TableToString(custom_data, 1) or tostring(custom_data))
  self:OnTabCustomData(tab_content, custom_data)
end

function GameSubModuleBase_TabContentUI:OnTabInitialize_SubModuleBase(tab_current, tab_before, waiting_list)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContentUI:OnTabInitialize_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContentUI:OnTabActive_SubModuleBase(tab_current, tab_before)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContentUI:OnTabActive_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabActive(tab_current, tab_before)
end

function GameSubModuleBase_TabContentUI:OnTabActiveFinish()
  if self.TabContainer == nil then
    _SP.Logger.LogWarn("GameSubModuleBase_TabContentUI:OnTabActiveFinish: Tab container not found !")
    return
  end
  if nil == self.TabContentData then
    _SP.Logger.LogWarn("GameSubModuleBase_TabContentUI:OnTabActiveFinish: Tab content not found !")
    return
  end
  self.TabContainer:OnTabActiveFinish_SubModuleBase(self.TabContentData)
end

function GameSubModuleBase_TabContentUI:OnTabDeActive_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContentUI:OnTabDeActive_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  self:OnTabDeActive(tab_current, tab_next)
end

function GameSubModuleBase_TabContentUI:OnTabDeActiveFinish()
  if self.TabContainer == nil then
    _SP.Logger.LogWarn("GameSubModuleBase_TabContentUI:OnTabDeActiveFinish: Tab container not found !")
    return
  end
  if nil == self.TabContentData then
    _SP.Logger.LogWarn("GameSubModuleBase_TabContentUI:OnTabDeActiveFinish: Tab content not found ! container: %s", tostring(self.TabContainer.SubModuleName))
    return
  end
  self.TabContainer:OnTabDeActiveFinish_SubModuleBase(self.TabContentData)
end

function GameSubModuleBase_TabContentUI:OnTabUnInitialize_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContentUI:OnTabUnInitialize_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  self:OnTabUnInitialize(tab_current, tab_next)
end

function GameSubModuleBase_TabContentUI:OnTabCustomData(tab_content, custom_data)
end

function GameSubModuleBase_TabContentUI:OnTabInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContentUI:OnTabActive(tab_current, tab_before)
  local widget_name = self:GetTabWidgetName()
  if nil ~= widget_name then
    self:OpenWidget(widget_name)
  else
    self:OnTabActiveFinish()
  end
end

function GameSubModuleBase_TabContentUI:OnTabDeActive(tab_current, tab_next)
  local widget_name = self:GetTabWidgetName()
  if nil ~= widget_name then
    self:CloseWidget(widget_name)
  else
    self:OnTabDeActiveFinish()
  end
end

function GameSubModuleBase_TabContentUI:OnTabUnInitialize(tab_current, tab_next)
end

return GameSubModuleBase_TabContentUI
