local s_CSM_MUP_SystemUnlockPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MUP_SystemUnlockPopup:OnConstruct(waitingList)
  self.CurrentDataItem = nil
  self.DataItemCacheTable = {}
  self.CurrentWaitingList = {}
  self.LastConsumedLevel = nil
  self.ClosingDataItem = nil
end

function s_CSM_MUP_SystemUnlockPopup:OnInitialize(waitingList)
end

function s_CSM_MUP_SystemUnlockPopup:OnClear(waitingList)
end

function s_CSM_MUP_SystemUnlockPopup:OnUnInitialize()
  self:ClearPopUpAll()
end

function s_CSM_MUP_SystemUnlockPopup:OnCoreTick(DeltaTime)
  if self.CurrentDataItem == nil and not self.ClosingDataItem and #self.CurrentWaitingList > 0 and not _SP.SystemFunctionController:IsGroupSwitching() then
    self.CurrentDataItem = self.CurrentWaitingList[1]
    table.remove(self.CurrentWaitingList, 1)
    if self.CurrentDataItem then
      if not self.CurrentDataItem:ReadyToShow() then
        self.CurrentDataItem:CreateWidget()
        return
      end
      local success = self.CurrentDataItem:ShowWidget()
      if success then
        self.bWidgetDisplaying = true
      else
        _SP.Logger.LogWarn(string.format("s_CSM_MUP_MiddleUpPop:OnCoreTick - Failed to show widget: %s", tostring(self.CurrentDataItem.ShowType)))
        self:RemovePopUpCur(true)
        self.bWidgetDisplaying = false
      end
    end
  end
  if self.ParentSubModule:GetBIsActive() and not _SP.SystemFunctionController:IsGroupSwitching() and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal and self.IsPreTestFailed then
    self.IsPreTestFailed = false
    self:OnSystemUnlockReady()
  end
end

function s_CSM_MUP_SystemUnlockPopup:GetDataItem(WidgetType)
  local DataItemClass = _SP.MakeClass(self.SubModuleConfig.DataItemPath[WidgetType])
  return DataItemClass.New(self.ParentSubModule, WidgetType, self.SubModuleConfig.WidgetList[WidgetType])
end

function s_CSM_MUP_SystemUnlockPopup:OnQueueConsumePreTest()
  local Result = false
  if self.ParentSubModule:GetBIsActive() and not _SP.SystemFunctionController:IsGroupSwitching() and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    Result = true
  end
  self.IsPreTestFailed = not Result
  return Result
end

function s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle(WidgetType, ShowData, QueueLevel)
  if not WidgetType then
    _SP.Logger.LogError("s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle - WidgetType is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle - Adding PopUp: %s", tostring(WidgetType))
  if not self.SubModuleConfig or not self.SubModuleConfig.WidgetList then
    _SP.Logger.LogError("s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle - SubModuleConfig or WidgetList is nil")
    return
  end
  if not self.SubModuleConfig.DataItemPath[WidgetType] then
    _SP.Logger.LogError(string.format("s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle - WidgetType not found: %s", WidgetType))
    return
  end
  local DataItemObj = self:GetDataItem(WidgetType)
  if not DataItemObj then
    _SP.Logger.LogError(string.format("s_CSM_MUP_SystemUnlockPopup:AddPopUpSingle - Failed to get DataItem: %s", WidgetType))
    return
  end
  DataItemObj:SetData(ShowData)
  DataItemObj:CreateWidget()
  DataItemObj.QueueLevel = QueueLevel
  local bAlreadyInList = false
  for _, v in ipairs(self.CurrentWaitingList) do
    if v == DataItemObj then
      bAlreadyInList = true
      break
    end
  end
  if not bAlreadyInList then
    self.CurrentWaitingList[#self.CurrentWaitingList + 1] = DataItemObj
  end
end

function s_CSM_MUP_SystemUnlockPopup:RemovePopUpCur(bIgnoreCloseWidget)
  local CurrentDataItem = self.CurrentDataItem
  if CurrentDataItem then
    self.ClosingDataItem = CurrentDataItem
    self.CurrentDataItem = nil
    self.bWidgetDisplaying = false
    if not bIgnoreCloseWidget then
      CurrentDataItem:CloseWidget()
    end
  end
  if bIgnoreCloseWidget then
    self:OnWidgetClosed()
  end
end

function s_CSM_MUP_SystemUnlockPopup:OnWidgetClosed()
  local CurrentDataItem = self.CurrentDataItem or self.ClosingDataItem
  if not CurrentDataItem then
    return
  end
  local ClosedLevel = CurrentDataItem.QueueLevel
  self.CurrentDataItem = nil
  self.ClosingDataItem = nil
  self.bWidgetDisplaying = false
  CurrentDataItem:Destroy()
  if nil == next(self.CurrentWaitingList) then
    self.LastConsumedLevel = ClosedLevel
    self:OnSystemUnlockPopupFinish()
  end
end

function s_CSM_MUP_SystemUnlockPopup:ClearPopUpAll()
  self:RemovePopUpCur()
  self.TagHandleID = {}
  self.CurrentWaitingList = {}
  self.CurrentDataItem = nil
  self.bWidgetDisplaying = false
  for k, v in pairs(self.DataItemCacheTable) do
    if v then
      local success, err = pcall(function()
        v:CloseWidget()
      end)
      if not success then
        _SP.Logger.LogError(string.format("s_CSM_MUP_SystemUnlockPopup:ClearPopUpAll - Error destroying %s: %s", tostring(k), tostring(err)))
      end
    end
  end
  self.DataItemCacheTable = {}
end

function s_CSM_MUP_SystemUnlockPopup:OnPopupConsumePreCheck(Request)
  _SP.Logger.LogFormat("[s_CSM_MUP_SystemUnlockPopup] OnPopupConsumePreCheck - type=%s, level=%s", tostring(Request.PopupType), tostring(Request.Level))
  return self:OnQueueConsumePreTest()
end

function s_CSM_MUP_SystemUnlockPopup:OnPopupConsume(Request)
  _SP.Logger.LogFormat("[s_CSM_MUP_SystemUnlockPopup] OnPopupConsume - type=%s, level=%s", tostring(Request.PopupType), tostring(Request.Level))
  self:AddPopUpSingle(Request.PopupType, Request.ShowData, Request.Level)
end

function s_CSM_MUP_SystemUnlockPopup:OnPopupPause(Request)
  _SP.Logger.Log("[s_CSM_MUP_SystemUnlockPopup] OnPopupPause - LevelA popup paused by FullScreen")
  if self.CurrentDataItem then
    self.CurrentDataItem:PauseAnimation()
  end
end

function s_CSM_MUP_SystemUnlockPopup:OnPopupResume(Request)
  _SP.Logger.Log("[s_CSM_MUP_SystemUnlockPopup] OnPopupResume - LevelA popup resumed")
  if self.CurrentDataItem then
    self.CurrentDataItem:ResumeAnimation()
  end
end

function s_CSM_MUP_SystemUnlockPopup:OnPopupTimeout(Request)
  local isExpected = self.bWidgetDisplaying == true
  if isExpected then
    _SP.Logger.LogWarn("[s_CSM_MUP_SystemUnlockPopup] OnPopupTimeout - expected (widget displaying, animation stuck), type=%s", tostring(Request.PopupType))
  else
    _SP.Logger.LogError("[s_CSM_MUP_SystemUnlockPopup] OnPopupTimeout - unexpected (widget not displaying), type=%s", tostring(Request.PopupType))
  end
  self.CurrentWaitingList = {}
  self:RemovePopUpCur()
  self.TagHandleID = {}
  for k, v in pairs(self.DataItemCacheTable) do
    if v then
      local ok, err = pcall(function()
        v:CloseWidget()
      end)
      if not ok then
        _SP.Logger.LogError(string.format("s_CSM_MUP_SystemUnlockPopup:OnPopupTimeout - cache cleanup error %s: %s", tostring(k), tostring(err)))
      end
    end
  end
  self.DataItemCacheTable = {}
end

function s_CSM_MUP_SystemUnlockPopup:OnSystemUnlockPopupFinish()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  _SP.Logger.Log("[s_CSM_MUP_SystemUnlockPopup] OnSystemUnlockPopupFinish - notify LevelA ConsumeFinished")
  PopupQueue:NotifyFullScreenFinished(self)
end

function s_CSM_MUP_SystemUnlockPopup:OnSystemUnlockReady()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  _SP.Logger.Log("[s_CSM_MUP_SystemUnlockPopup] OnSystemUnlockReady - notify LevelA ConsumeFinished")
  PopupQueue:NotifyConsumerReady(self)
end

return s_CSM_MUP_SystemUnlockPopup
