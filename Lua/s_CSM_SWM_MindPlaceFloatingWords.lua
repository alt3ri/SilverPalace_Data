local s_CSM_SWM_MindPlaceFloatingWords = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_MindPlaceFloatingWords:OnConstruct(waitingList)
  self.Delegate_InfoViewStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_SWM_MindPlaceFloatingWords:OnInitialize(waitingList)
  local InfoViewMangerModule = self.ParentSubModule:GetOtherSubModule("InfoViewManager")
  self.InfoViewManger = InfoViewMangerModule and InfoViewMangerModule:GetSubModuleSystem("InfoViewManager")
  if self.InfoViewManger then
    self.InfoViewStateChangeHandle = self.InfoViewManger.Delegate_InfoViewStateChange:Register(self, self.OnInfoViewStateChange)
  end
end

function s_CSM_SWM_MindPlaceFloatingWords:OnUnInitialize()
  if self.InfoViewStateChangeHandle then
    self.InfoViewManger.Delegate_InfoViewStateChange:UnRegister(self.InfoViewStateChangeHandle)
    self.InfoViewStateChangeHandle = nil
  end
end

function s_CSM_SWM_MindPlaceFloatingWords:OnInitializeNetworkData(waitingList)
end

function s_CSM_SWM_MindPlaceFloatingWords:OnActive()
end

function s_CSM_SWM_MindPlaceFloatingWords:OnClear(waitingList)
end

function s_CSM_SWM_MindPlaceFloatingWords:GetTransInfoByWidgetCommpID(WidgetCompID)
  if self.InfoViewManger then
    return self.InfoViewManger:GetTransInfoByWidgetCommpID(WidgetCompID)
  end
end

function s_CSM_SWM_MindPlaceFloatingWords:OnInfoViewStateChange(WidgetCompID, CurState)
  self.Delegate_InfoViewStateChange:Broadcast(WidgetCompID, CurState)
end

return s_CSM_SWM_MindPlaceFloatingWords
