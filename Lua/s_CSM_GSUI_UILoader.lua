local s_CSM_GSUI_UILoader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GSUI_UILoader:OnInitialize(waitingList)
  local WidgetInfoTbl
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    WidgetInfoTbl = self.SubModuleConfig.WidgetPanelListForStartUp
  else
    WidgetInfoTbl = self.SubModuleConfig.WidgetPanelListForOther
  end
  self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoTbl, self.ParentSubModule, "s_CSM_GSUI_UILoader")
  if not self.UILoadHandle then
    _SP.Logger.LogWarn("s_CSM_GSUI_UILoader:OnInitialize - RequestUILoadHandle failed!")
    return
  end
  self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnWidgetCreated)
  self.UILoadHandle:LoadWidget()
  self.UILoadHandle:CreateWidget()
  if waitingList then
    _SP.Logger.LogFormat("s_CSM_GSUI_UILoader:OnInitialize RegisterWaitingList")
    self.WaitingListHandle = waitingList:RegisterWaitingList(self.SubSystemName)
  end
end

function s_CSM_GSUI_UILoader:OnUnInitialize()
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
  end
end

function s_CSM_GSUI_UILoader:OnWidgetCreated(ControllerIDList)
  if not ControllerIDList or type(ControllerIDList) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_GSUI_UILoader:OnWidgetCreated ControllerID invalid!")
    if self.WaitingListHandle then
      self.WaitingListHandle:OnWaitingOver()
      self.WaitingListHandle = nil
    end
    return
  end
  if self.WaitingListHandle then
    _SP.Logger.LogFormat("s_CSM_GSUI_UILoader:OnWidgetCreated OnWaitingOver")
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

return s_CSM_GSUI_UILoader
