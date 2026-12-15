local s_CSM_MUP_MiddleUpPop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MUP_MiddleUpPop:OnConstruct(waitingList)
  self.CurWidgetDataTab = {}
  self.WidgetNameList = {}
  self.DelayAddPopUpSingleInfo = {}
  self.ReadyShowNextWidget = false
  self.worldLevelLoopTime = 0
  self.CurrentDataItem = nil
  self.DataItemCacheTable = {}
  self.CurrentWaitingList = {}
  self.bWidgetDisplaying = false
  self.bRemovingPopup = false
  self.LastConsumedLevel = nil
  self.IsPreTestFailed = false
end

function s_CSM_MUP_MiddleUpPop:OnInitialize(waitingList)
  self.OnWorldLevelLoopEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_MUP_MiddleUpPop:OnActive()
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogError("s_CSM_MUP_MiddleUpPop:OnActive - UIControllerSubModule is nil")
    return
  end
end

function s_CSM_MUP_MiddleUpPop:OnClear(waitingList)
end

function s_CSM_MUP_MiddleUpPop:OnUnInitialize()
  self:ClearPopUpAll()
end

function s_CSM_MUP_MiddleUpPop:StartLoopAnim(Time)
  self.worldLevelLoopTime = Time
end

function s_CSM_MUP_MiddleUpPop:OnCoreTick(DeltaTime)
  if not self.bWidgetDisplaying and self.ParentSubModule:GetBIsActive() and not _SP.SystemFunctionController:IsGroupSwitching() then
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
      if self.IsPreTestFailed then
        self.ParentSubModule:OnMiddleUpReady()
        self.IsPreTestFailed = false
      end
      if self.CurrentDataItem == nil and #self.CurrentWaitingList > 0 then
        self.CurrentDataItem = self.CurrentWaitingList[1]
        table.remove(self.CurrentWaitingList, 1)
      end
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
        end
      end
    end
  elseif _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    if self.CurrentDataItem then
      self.CurrentDataItem:ResumeAnimation()
    end
  elseif self.CurrentDataItem then
    self.CurrentDataItem:PauseAnimation()
  end
  if self.worldLevelLoopTime > 0 then
    self.worldLevelLoopTime = self.worldLevelLoopTime - DeltaTime
    if self.worldLevelLoopTime <= 0 then
      self.OnWorldLevelLoopEvent:Broadcast()
    end
  end
end

function s_CSM_MUP_MiddleUpPop:GetDataItem(WidgetType, bUseLast)
  if bUseLast then
    for _, v in ipairs(self.CurrentWaitingList) do
      if v.ShowType == WidgetType then
        return v
      end
    end
    if not self.DataItemCacheTable[WidgetType] then
      local DataItemClass = _SP.MakeClass(self.SubModuleConfig.DataItemPath[WidgetType])
      self.DataItemCacheTable[WidgetType] = DataItemClass.New(self.ParentSubModule, WidgetType, self.SubModuleConfig.WidgetList[WidgetType])
    end
    return self.DataItemCacheTable[WidgetType]
  else
    local DataItemClass = _SP.MakeClass(self.SubModuleConfig.DataItemPath[WidgetType])
    return DataItemClass.New(self.ParentSubModule, WidgetType, self.SubModuleConfig.WidgetList[WidgetType])
  end
end

function s_CSM_MUP_MiddleUpPop:SortWatingList()
  table.sort(self.CurrentWaitingList, function(a, b)
    return a.ShowType < b.ShowType
  end)
end

function s_CSM_MUP_MiddleUpPop:OnQueueConsumePreTest()
  local Result = false
  if not self.bWidgetDisplaying and self.ParentSubModule:GetBIsActive() and not _SP.SystemFunctionController:IsGroupSwitching() and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    Result = true
  end
  self.IsPreTestFailed = not Result
  return Result
end

function s_CSM_MUP_MiddleUpPop:AddPopUpSingle(WidgetType, ShowData, QueueLevel)
  if not WidgetType then
    _SP.Logger.LogError("s_CSM_MUP_MiddleUpPop:AddPopUpSingle - WidgetType is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_MUP_MiddleUpPop:AddPopUpSingle - Adding PopUp: %s", tostring(WidgetType))
  if not self.SubModuleConfig or not self.SubModuleConfig.WidgetList then
    _SP.Logger.LogError("s_CSM_MUP_MiddleUpPop:AddPopUpSingle - SubModuleConfig or WidgetList is nil")
    return
  end
  if not self.SubModuleConfig.DataItemPath[WidgetType] then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPop:AddPopUpSingle - WidgetType not found: %s", WidgetType))
    return
  end
  local bUseLast = self.SubModuleConfig.WidgetList[WidgetType] and self.SubModuleConfig.WidgetList[WidgetType].bUseLast or false
  if self.CurrentDataItem and self.CurrentDataItem.ShowType == WidgetType and bUseLast then
    self.CurrentDataItem:SetData(ShowData, bUseLast)
    return
  end
  local DataItemObj = self:GetDataItem(WidgetType, bUseLast)
  if not DataItemObj then
    _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPop:AddPopUpSingle - Failed to get DataItem: %s", WidgetType))
    return
  end
  DataItemObj:SetData(ShowData, bUseLast)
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
  self:SortWatingList()
end

function s_CSM_MUP_MiddleUpPop:FinishPopupEarly(WidgetType, QueueLevel)
  local current = self.CurrentDataItem
  if current and (current.ShowType ~= WidgetType or current.QueueLevel ~= QueueLevel) then
    _SP.Logger.LogError("[MiddleUpPop] FinishPopupEarly: current popup does not match, type=%s, level=%s", tostring(WidgetType), tostring(QueueLevel))
    return false
  end
  for index = #self.CurrentWaitingList, 1, -1 do
    local item = self.CurrentWaitingList[index]
    if item.ShowType == WidgetType and item.QueueLevel == QueueLevel then
      table.remove(self.CurrentWaitingList, index)
      item:CloseWidget()
    end
  end
  self:RemovePopUpCur()
  _SP.Logger.LogWithGFrameNumber("[MiddleUpPop] FinishPopupEarly: type=%s, level=%s", tostring(WidgetType), tostring(QueueLevel))
  return self.CurrentDataItem == nil and nil == next(self.CurrentWaitingList)
end

function s_CSM_MUP_MiddleUpPop:RemovePopUpCur(bIgnoreCloseWidget)
  if self.bRemovingPopup then
    return
  end
  self.bRemovingPopup = true
  local ClosedLevel
  local CurrentDataItem = self.CurrentDataItem
  if CurrentDataItem then
    ClosedLevel = CurrentDataItem.QueueLevel
    self.CurrentDataItem = nil
    self.bWidgetDisplaying = false
    if not bIgnoreCloseWidget then
      CurrentDataItem:CloseWidget()
    end
  end
  self.bWidgetDisplaying = false
  if nil == next(self.CurrentWaitingList) then
    self.LastConsumedLevel = ClosedLevel
    self.ParentSubModule:OnMiddlePopupFinish()
  end
  self.bRemovingPopup = false
end

function s_CSM_MUP_MiddleUpPop:ClearPopUpAll()
  self:RemovePopUpCur()
  self.TagHandleID = {}
  self.CurWidgetDataTab = {}
  self.DelayAddPopUpSingleInfo = {}
  self.CurrentWaitingList = {}
  self.CurrentDataItem = nil
  self.bWidgetDisplaying = false
  for k, v in pairs(self.DataItemCacheTable) do
    if v then
      local success, err = pcall(function()
        v:CloseWidget()
      end)
      if not success then
        _SP.Logger.LogError(string.format("s_CSM_MUP_MiddleUpPop:ClearPopUpAll - Error destroying %s: %s", tostring(k), tostring(err)))
      end
    end
  end
  self.DataItemCacheTable = {}
end

return s_CSM_MUP_MiddleUpPop
