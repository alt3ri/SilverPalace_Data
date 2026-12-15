local s_CSM_MUP_MiddleUpPopDataItem = {}

function s_CSM_MUP_MiddleUpPopDataItem:OnConstruct(ParentSubModule, WidgetType, WidgetPath)
  self.ParentSubModule = ParentSubModule
  self.ShowType = WidgetType
  self.ShowData = nil
  self.WidgetPath = WidgetPath
  self.WidgetLuaObjectCache = nil
  self.WidgetCreateFinish = false
  self.AnimationPaused = false
  self.AnimationPlaying = false
  self.CreateWidgetHandleIDTab = nil
  self.ControllerIDs = {}
end

function s_CSM_MUP_MiddleUpPopDataItem:CreateWidget()
  if not self.ShowType then
    _SP.Logger.LogError("s_CSM_MUP_MiddleUpPopDataItem:CreateWidget - ShowType is nil")
    return
  end
  if not self.WidgetPath then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:CreateWidget - WidgetPath is nil: %s", self.ShowType))
    return
  end
  if not self.CreateWidgetHandleIDTab then
    self.CreateWidgetHandleIDTab = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {
      self.WidgetPath
    }, self.ShowType, self, self.OnLoadOverMiddlePopWidget, self.ShowType)
  end
end

function s_CSM_MUP_MiddleUpPopDataItem:OnLoadOverMiddlePopWidget(HandleID, LoadedWidget, Tag)
  self:OnCreateUserWidget(HandleID, Tag)
end

function s_CSM_MUP_MiddleUpPopDataItem:ReadyToShow()
  return self.WidgetCreateFinish
end

function s_CSM_MUP_MiddleUpPopDataItem:ShowWidget()
  if not self.WidgetCreateFinish then
    _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPopDataItem:ShowWidget - Widget not ready: %s", tostring(self.ShowType)))
    return false
  end
  if not self.ShowData then
    _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPopDataItem:ShowWidget - ShowData is nil: %s", tostring(self.ShowType)))
    return false
  end
  if not (self.ControllerIDs and self.ControllerIDs[self.ShowType]) or not self.ControllerIDs[self.ShowType][1] then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:ShowWidget - ControllerID is nil: %s", tostring(self.ShowType)))
    return false
  end
  if not self.WidgetLuaObjectCache then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:ShowWidget - Widget object is nil: %s", tostring(self.ShowType)))
    return false
  end
  local ControllerID = self.ControllerIDs[self.ShowType][1]
  self.WidgetLuaObjectCache:InitData(self.ShowData)
  self.ParentSubModule:GetViewModel():OpenWidgetByID(ControllerID)
  self.ShowData = nil
  return true
end

function s_CSM_MUP_MiddleUpPopDataItem:ResumeAnimation()
  if not self.AnimationPaused then
    return
  end
  if not self.WidgetLuaObjectCache then
    return false
  end
  self.WidgetLuaObjectCache:ResumeAnimation()
  self.AnimationPaused = false
end

function s_CSM_MUP_MiddleUpPopDataItem:PauseAnimation()
  if self.AnimationPaused then
    return
  end
  if not self.WidgetLuaObjectCache then
    return false
  end
  self.WidgetLuaObjectCache:PauseAnimation()
  self.AnimationPaused = true
end

function s_CSM_MUP_MiddleUpPopDataItem:OnCreateUserWidget(HandleID, Tag)
  local viewModelID = self.ParentSubModule:GetViewModel()
  if not viewModelID or not viewModelID.ViewModelID then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:OnCreateUserWidget - viewModelID is nil: %s", tostring(Tag)))
    if self.CreateWidgetHandleIDTab and self.CreateWidgetHandleIDTab[1] then
      _SP.UIManager.UILoader:ReleaseLoadedAsset(self.CreateWidgetHandleIDTab[1])
    end
    self.CreateWidgetHandleIDTab = nil
    return
  end
  self.ControllerIDs[Tag] = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, viewModelID.ViewModelID, self, self.OnShowMiddlePopWidget, Tag)
end

function s_CSM_MUP_MiddleUpPopDataItem:OnShowMiddlePopWidget(HandleID, Tag)
  if Tag ~= self.ShowType then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:OnShowMiddlePopWidget - Tag mismatch: %s ~= %s", tostring(self.ShowType), tostring(Tag)))
    return
  end
  if not self.ControllerIDs[self.ShowType] or not self.ControllerIDs[self.ShowType][1] then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:OnShowMiddlePopWidget - ControllerID is nil: %s", tostring(Tag)))
    return
  end
  local ControllerID = self.ControllerIDs[self.ShowType][1]
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
  if not Controller then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:OnShowMiddlePopWidget - Failed to get widget object: %s", tostring(Tag)))
    return
  end
  self.WidgetLuaObjectCache = Controller
  self.WidgetCreateFinish = true
end

function s_CSM_MUP_MiddleUpPopDataItem:SetData(ShowData, bMerge)
  if not ShowData then
    _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPopDataItem:SetData - ShowData is nil: %s", tostring(self.ShowType)))
    return
  end
  if not self.ShowData then
    self.ShowData = ShowData
  elseif bMerge then
    for k, v in pairs(ShowData) do
      if 0 == k % 2 then
        self.ShowData[k] = v
      end
    end
  else
    self.ShowData = ShowData
  end
end

function s_CSM_MUP_MiddleUpPopDataItem:CloseWidget()
  if self.WidgetLuaObjectCache then
    if not self.ControllerIDs[self.ShowType] or not self.ControllerIDs[self.ShowType][1] then
      _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPopDataItem:CloseWidget - ControllerID is nil: %s", tostring(self.ShowType)))
    else
      local ControllerID = self.ControllerIDs[self.ShowType][1]
      self.ParentSubModule:GetViewModel():CloseWidgetByID(ControllerID)
    end
  end
  self:DestroyWidget()
  self.ShowData = nil
end

function s_CSM_MUP_MiddleUpPopDataItem:DestroyWidget()
  if not self.ControllerIDs[self.ShowType] or not self.ControllerIDs[self.ShowType][1] then
    _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPopDataItem:DestroyWidget - ControllerID is nil: %s", tostring(self.ShowType)))
  else
    local ControllerID = self.ControllerIDs[self.ShowType][1]
    local success, err = pcall(function()
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
    end)
    if not success then
      _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPopDataItem:DestroyWidget - Error: %s, type: %s", tostring(err), tostring(self.ShowType)))
    end
  end
  self.WidgetLuaObjectCache = nil
  self.WidgetCreateFinish = false
  if self.CreateWidgetHandleIDTab and self.CreateWidgetHandleIDTab[1] then
    _SP.UIManager.UILoader:ReleaseLoadedAsset(self.CreateWidgetHandleIDTab[1])
  end
  self.CreateWidgetHandleIDTab = nil
end

return s_CSM_MUP_MiddleUpPopDataItem
