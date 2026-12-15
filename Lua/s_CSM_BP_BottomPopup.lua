local s_CSM_BP_BottomPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BP_BottomPopup:OnConstruct(waitingList)
  self.CurTipType = nil
  self.CurTipsInfo = nil
  self.InterruptedTime = nil
  self.bIsPlaying = false
  self.bCoreTick = false
  self.bIdleFinish = false
  self.bIsHUD = true
  self.bIsPaused = false
  self.NeedInterrupt = false
  self.HadInterrupted = false
  self.bIsContinune = true
  self.bIsNeedClearNoHUD = false
  self.bLoadedFinished = {}
  self.bCreatedFinished = {}
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bWidgetTimeOut = false
  self.bSystemUnlockProgressDriving = false
  self.ControllerIDMap = {}
  self.LoadedHandleTblList = {}
  self.LoadingHandleTblList = {}
  self.CurHUDWaitingShowInfoList = {}
  self.CurNoHUDWaitingShowInfoList = {}
  self.BottomPopupInfoTable = {}
  self.GlobalTipIndex = 0
  self.Delegate_OnTipShow = _SP.DeclarationUtil.LuaMultiCastDelegate()
  _SP.Logger.Log("s_CSM_BP_BottomPopup:OnConstruct")
end

function s_CSM_BP_BottomPopup:OnInitialize(waitingList)
  self.BottomPopupPanel = self.ViewModel:GetWidgetLuaObject("UMG_BottomPopupPanel")
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup: UIControllerSubModule is nil")
    return
  end
  self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.BackToMainUI)
  self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.LeaveMainUI)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.LoadUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.LoadUMGTimer:Bind(self, self.OnLoadTimeOut)
  self.CreateUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CreateUMGTimer:Bind(self, self.OnCreateTimeOut)
  self.WidgetUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.WidgetUMGTimer:Bind(self, self.OnWidgetTimeOut)
  self.IdleUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.IdleUMGTimer:Bind(self, self.OnIdleFinish)
  _SP.Logger.Log("s_CSM_BP_BottomPopup:OnInitialize")
end

function s_CSM_BP_BottomPopup:OnUnInitialize()
  self.bIsPlaying = false
  self.bCoreTick = false
  self.bIdleFinish = false
  self.bIsHUD = true
  self.NeedInterrupt = false
  self.HadInterrupted = false
  self.bIsContinune = true
  self.bIsNeedClearNoHUD = false
  self.CurHUDWaitingShowInfoList = {}
  self.CurNoHUDWaitingShowInfoList = {}
  self.CurTipType = nil
  self.CurTipsInfo = nil
  self.InterruptedTime = nil
  self.bLoadedFinished = {}
  self.bCreatedFinished = {}
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bWidgetTimeOut = false
  self.ControllerIDMap = {}
  for _, EachHandleTbl in pairs(self.LoadedHandleTblList) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(EachHandleTbl[1])
  end
  self.LoadedHandleTblList = {}
  for _, EachHandleTbl in pairs(self.LoadingHandleTblList) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(EachHandleTbl[1])
  end
  self.LoadingHandleTblList = {}
  self.BottomPopupInfoTable = {}
  self.GlobalTipIndex = 0
  self.BottomPopupPanel = nil
  if self.UIControllerSubModule then
    self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
    self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
  end
  if self.LoadUMGTimer then
    self.LoadUMGTimer:UnBind()
    self.LoadUMGTimer:Reset()
    self.LoadUMGTimer = nil
  end
  if self.CreateUMGTimer then
    self.CreateUMGTimer:UnBind()
    self.CreateUMGTimer:Reset()
    self.CreateUMGTimer = nil
  end
  if self.WidgetUMGTimer then
    self.WidgetUMGTimer:UnBind()
    self.WidgetUMGTimer:Reset()
    self.WidgetUMGTimer = nil
  end
  if self.IdleUMGTimer then
    self.IdleUMGTimer:UnBind()
    self.IdleUMGTimer:Reset()
    self.IdleUMGTimer = nil
  end
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  _SP.Logger.Log("s_CSM_BP_BottomPopup:OnUnInitialize")
end

function s_CSM_BP_BottomPopup:OnInitializeNetworkData(waitingList)
end

function s_CSM_BP_BottomPopup:OnActive()
  self:LoadBottomPopupInfoFromTable()
  _SP.Logger.Log("s_CSM_BP_BottomPopup:OnActive")
end

function s_CSM_BP_BottomPopup:OnClear(waitingList)
  self.BottomPopupInfoTable = {}
  _SP.Logger.Log("s_CSM_BP_BottomPopup:OnClear")
end

function s_CSM_BP_BottomPopup:OnCoreTick(DeltaTime)
  if not self.bCoreTick or self.bIsPaused then
    return
  end
  if self.CurTipType then
    self:TryProcessLoadFinishedLogic()
    self:TryProcessCreateFinishedLogic()
  end
  self.LoadUMGTimer:TickEvent(DeltaTime)
  self.CreateUMGTimer:TickEvent(DeltaTime)
  if self.bLoadTimeOut then
    self.bLoadTimeOut = false
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnCoreTick Load Time Out")
    self:OnTipsTimeOut()
    return
  end
  if self.bCreateTimeOut then
    self.bCreateTimeOut = false
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnCoreTick Create Time Out")
    self:OnTipsTimeOut()
    return
  end
  if self.bWidgetTimeOut then
    self.bWidgetTimeOut = false
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnCoreTick Widget Time Out")
    local ControllerID = self.ControllerIDMap[self.CurTipType]
    local WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if WidgetObj then
      self:TryClearInAnimationHandleID(WidgetObj)
      self:TryClearOutAnimationHandleID(WidgetObj)
    end
    self:CloseCurrentWidget("bWidgetTimeOut\232\182\133\230\151\182")
    self:OnTipsTimeOut()
    return
  end
  self.IdleUMGTimer:TickEvent(DeltaTime)
  self.WidgetUMGTimer:TickEvent(DeltaTime)
  self:UpdateSystemUnlockProgress()
  if self.NeedInterrupt and not self.HadInterrupted and self.InterruptedTime and self.InterruptedTime <= UE.USPGlobalTimeSystem.GetSPGameTime() then
    self:CloseCurrentWidget("OnTick\229\140\186\229\159\159")
    self.HadInterrupted = true
  end
  if self.bIdleFinish then
    self.bIdleFinish = false
    self.IdleUMGTimer:Reset()
    self:OnTimeOut()
  end
end

function s_CSM_BP_BottomPopup:TryProcessLoadFinishedLogic()
  if self.bLoadedFinished[self.CurTipType] then
    self.bLoadedFinished[self.CurTipType] = false
    if self.LoadUMGTimer then
      self.LoadUMGTimer:Reset()
    end
    if self.ControllerIDMap[self.CurTipType] then
      self.bCreatedFinished[self.CurTipType] = true
      return
    end
    self.CreateUMGTimer:Reset()
    self.CreateUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.CreateTimeOutTime)
    local ControllerIDMap = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.LoadedHandleTblList[self.CurTipType], true, self.ParentSubModule, self.ParentSubModule.ViewModelID, self, self.OnCreateFinish, self.CurTipType)
    self.ControllerIDMap[self.CurTipType] = ControllerIDMap[1]
  end
end

function s_CSM_BP_BottomPopup:TryProcessCreateFinishedLogic()
  if self.bCreatedFinished[self.CurTipType] then
    self.bCreatedFinished[self.CurTipType] = false
    if self.CreateUMGTimer then
      self.CreateUMGTimer:Reset()
    end
    self:StartWidgetTimer()
    self:TryAddChild()
    local ControllerID = self.ControllerIDMap[self.CurTipType]
    self:TryOpenOneWidget(ControllerID)
  end
end

function s_CSM_BP_BottomPopup:TryAddChild()
  local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(self.ControllerIDMap[self.CurTipType])
  if not Widget then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:TryAddChild can not find Widget for ControllerID " .. tostring(self.ControllerIDMap[self.CurTipType]))
    return
  end
  self.BottomPopupPanel:OnAddChild(Widget)
end

function s_CSM_BP_BottomPopup:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:PausePlayTips()
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:ResumePlayTips()
  end
end

function s_CSM_BP_BottomPopup:PausePlayTips()
  self.bIsPaused = true
  self.ViewModel:CloseWidget("UMG_BottomPopupPanel")
end

function s_CSM_BP_BottomPopup:ResumePlayTips()
  self.bIsPaused = false
  self.ViewModel:OpenWidget("UMG_BottomPopupPanel")
  self:ShowNewTip("ResumePlayTips")
end

function s_CSM_BP_BottomPopup:BackToMainUI()
  self.bIsHUD = true
  self:RePushTipsList()
  if self.bIsPlaying and self:IsChangeHUDInterrupted(self.CurTipType, true) then
    self.bIsNeedClearNoHUD = true
    self:CloseCurrentWidget("BackToMainUI")
    return
  end
  self:ShowNewTip("BackToMainUI")
end

function s_CSM_BP_BottomPopup:LeaveMainUI()
  self.CurNoHUDWaitingShowInfoList = {}
  self.bIsHUD = false
  self:RePushTipsList()
  local IsContinune = #self.CurNoHUDWaitingShowInfoList > 0
  if self.bIsPlaying and self:IsChangeHUDInterrupted(self.CurTipType, false) then
    self.bIsContinune = IsContinune
    if self.CurTipType == self.ParentSubModule.SubModuleConfig.BottomPopupType.SystemUnlock then
      self:FinishSystemUnlockInterruptedByLeaveHUD()
    else
      self:CloseCurrentWidget("LeaveMainUI")
    end
  elseif IsContinune then
    self:ShowNewTip("LeaveMainUI")
  end
end

function s_CSM_BP_BottomPopup:FinishSystemUnlockInterruptedByLeaveHUD()
  local TipType = self.CurTipType
  local ControllerID = TipType and self.ControllerIDMap[TipType] or nil
  local WidgetObj
  if ControllerID and self.ViewModel then
    WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  end
  if WidgetObj then
    self:TryClearInAnimationHandleID(WidgetObj)
    self:TryClearOutAnimationHandleID(WidgetObj)
  end
  if not self.CurTipsInfo then
    self.bIsPlaying = false
    self.CurTipType = nil
    return
  end
  _SP.Logger.Log("s_CSM_BP_BottomPopup:FinishSystemUnlockInterruptedByLeaveHUD", tostring(self.CurTipsInfo.TipType), tostring(self.CurTipsInfo._index))
  self:StopSystemUnlockProgress()
  self:OnShowTipEnd()
end

function s_CSM_BP_BottomPopup:RePushTipsList()
  local SourceList = self.bIsHUD and self.CurNoHUDWaitingShowInfoList or self.CurHUDWaitingShowInfoList
  if not SourceList or 0 == #SourceList then
    return
  end
  local NoChangeList = {}
  local CurIndex = self.CurTipsInfo and self.CurTipsInfo._index or -1
  for _, ShowInfo in ipairs(SourceList) do
    if CurIndex ~= ShowInfo._index and not self:IsChangeHUDInterrupted(ShowInfo.TipType, self.bIsHUD) then
      self:AddToShowInfoList(ShowInfo)
      _SP.Logger.Log("s_CSM_BP_BottomPopup:RePushTipsList: Type = %s, Index = %s", tostring(ShowInfo.TipType), tostring(ShowInfo._index))
    else
      table.insert(NoChangeList, ShowInfo)
    end
  end
  self:SortTips(self.bIsHUD)
  if self.bIsHUD then
    self.CurNoHUDWaitingShowInfoList = NoChangeList
  else
    self.CurHUDWaitingShowInfoList = NoChangeList
  end
end

function s_CSM_BP_BottomPopup:IsChangeHUDInterrupted(TipType, IsBack)
  local TypeData = self.BottomPopupInfoTable[TipType]
  local bInterrupted = true
  if TypeData then
    if IsBack then
      bInterrupted = 1 == TypeData.bInterruptedOnBackHUD
    else
      bInterrupted = 1 == TypeData.bInterruptedOnLeaveHUD or 0 ~= TypeData.bIsOnlyHUD
    end
  end
  return bInterrupted
end

function s_CSM_BP_BottomPopup:RegisterOnTipShow(LuaObject, Callback)
  return self.Delegate_OnTipShow:Register(LuaObject, Callback)
end

function s_CSM_BP_BottomPopup:UnRegisterOnTipShow(Handle)
  self.Delegate_OnTipShow:UnRegister(Handle)
end

function s_CSM_BP_BottomPopup:PushNewTip(TipsInfo)
  if not TipsInfo then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:PushNewTip TipsInfo is nil")
    return
  end
  local TypeData = self.BottomPopupInfoTable[TipsInfo.TipType]
  if not TypeData then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:PushNewTip can not find TypeData for TipType " .. tostring(TipsInfo.TipType))
    return
  end
  if 1 == TypeData.bIsOnlyOne and self:CheckHadTypeInfo(TipsInfo.TipType) then
    _SP.Logger.Log("s_CSM_BP_BottomPopup: CurTipType:", TipsInfo.TipType, " Only one can exist in the queue")
    return
  end
  if self.GlobalTipIndex >= self.ParentSubModule.SubModuleConfig.INDEX_RESET_THRESHOLD then
    self:NormalizeIndexes()
  end
  TipsInfo.Priority = TypeData.Priority
  if not TipsInfo.WaitingTime then
    TipsInfo.WaitingTime = TypeData.WaitingTime
  end
  TipsInfo._index = self:GetGlobalTipIndex()
  _SP.Logger.Log("s_CSM_BP_BottomPopup:PushNewTip", TipsInfo.TipType, TipsInfo._index)
  self.bCoreTick = true
  if self.bIsPlaying and not self.bIsPaused then
    self:TryInterruptProgress(TipsInfo)
  else
    self:TryPlayProgress(TipsInfo)
  end
end

function s_CSM_BP_BottomPopup:TryInterruptProgress(TipsInfo)
  if not self.CurTipsInfo then
    self:TryPlayProgress(TipsInfo)
    return
  end
  if not self.NeedInterrupt and self.CurTipsInfo.Priority > TipsInfo.Priority then
    self.NeedInterrupt = true
    if self.InterruptedTime and self.InterruptedTime <= UE.USPGlobalTimeSystem.GetSPGameTime() then
      _SP.Logger.Log("s_CSM_BP_BottomPopup:TryInterrupt: Types requiring interruption", self.CurTipType, TipsInfo.TipType, self.NeedInterrupt)
      self.HadInterrupted = true
      self:AddToShowInfoList(TipsInfo)
      self:CloseCurrentWidget("TryInterrupt")
    else
      self:AddToShowInfoList(TipsInfo)
      self.HadInterrupted = false
    end
  else
    self:AddToShowInfoList(TipsInfo)
    if not self.NeedInterrupt then
      self:SortTips(self.bIsHUD)
    end
  end
end

function s_CSM_BP_BottomPopup:TryPlayProgress(TipsInfo)
  self:AddToShowInfoList(TipsInfo)
  self:SortTips(self.bIsHUD)
  self:ShowNewTip("PushNewTip")
end

function s_CSM_BP_BottomPopup:AddToShowInfoList(TipsInfo)
  local TypeData = self.BottomPopupInfoTable[TipsInfo.TipType]
  if not TypeData then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:AddToShowInfoList can not find TypeData for TipType " .. tostring(TipsInfo.TipType))
    return
  end
  if not self.bIsHUD and 0 == TypeData.bIsOnlyHUD then
    _SP.Logger.Log("s_CSM_BP_BottomPopup:Add objects to non HUD queue: TipsType = %s, Index = %s", tostring(TipsInfo.TipType), tostring(TipsInfo._index))
    self.CurNoHUDWaitingShowInfoList[#self.CurNoHUDWaitingShowInfoList + 1] = TipsInfo
  elseif not self.bIsHUD and 1 == TypeData.bIsOnlyHUD or self.bIsHUD then
    _SP.Logger.Log("s_CSM_BP_BottomPopup:Add objects to HUD queue: TipsType = %s, Index = %s ", tostring(TipsInfo.TipType), tostring(TipsInfo._index))
    self.CurHUDWaitingShowInfoList[#self.CurHUDWaitingShowInfoList + 1] = TipsInfo
  else
    _SP.Logger.Log("s_CSM_BP_BottomPopup:\228\184\141\230\187\161\232\182\179\229\133\165\233\152\159\230\157\161\228\187\182: TipsType = %s, Index = %s, bIsHUD = %s, bIsOnlyHUD = %s", tostring(TipsInfo.TipType), tostring(TipsInfo._index), tostring(self.bIsHUD), tostring(TypeData.bIsOnlyHUD))
  end
end

function s_CSM_BP_BottomPopup:ShowNewTip(SrcStr)
  if self.bIsPlaying or self.bIsPaused then
    return
  end
  local NextInfo = self:GetNextTipInfo()
  if not NextInfo then
    return
  end
  if 0 == #self.CurHUDWaitingShowInfoList + #self.CurNoHUDWaitingShowInfoList then
    self:OnFinishedAllTips()
    return
  end
  self.bIsPlaying = true
  _SP.Logger.Log("s_CSM_BP_BottomPopup:ShowNewTip,Start playing the next one: TipsType = %s, Index = %s ", tostring(NextInfo.TipType), tostring(NextInfo._index))
  self.CurTipType = NextInfo.TipType
  self.CurTipsInfo = NextInfo
  self:ShowCommonTips()
end

function s_CSM_BP_BottomPopup:ShowCommonTips()
  local ControllerID = self.ControllerIDMap[self.CurTipType]
  if ControllerID then
    local OpenRes = self:TryOpenOneWidget(ControllerID)
    if OpenRes then
      return
    end
  end
  if self.LoadedHandleTblList[self.CurTipType] then
    self.bLoadedFinished[self.CurTipType] = true
    return
  end
  local WidgetList = self.ParentSubModule.SubModuleConfig.BottomPopupUIInfoTable[self.CurTipType]
  if not WidgetList then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:ShowCommonTips can not find WidgetList for TipType " .. tostring(self.CurTipType))
    self:OnShowTipEnd()
    return
  end
  self.LoadUMGTimer:Reset()
  self.LoadUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.LoadTimeOutTime)
  if self.LoadingHandleTblList[self.CurTipType] then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:ShowNewTip TipType %s is in loading process already", self.CurTipType)
    return
  end
  local HandleTable = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {WidgetList}, WidgetList.WidgetName, self, self.OnLoadFinish, self.CurTipType)
  self.LoadingHandleTblList[self.CurTipType] = HandleTable
end

function s_CSM_BP_BottomPopup:OnFinishedAllTips()
  for _, EachControllerID in pairs(self.ControllerIDMap) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(EachControllerID)
  end
  self.ControllerIDMap = {}
  self.bCoreTick = false
  self.CurTipType = nil
  self.CurTipsInfo = nil
  self.InterruptedTime = nil
  self.GlobalTipIndex = 0
end

function s_CSM_BP_BottomPopup:TryOpenOneWidget(ControllerID)
  local WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if WidgetObj and self.CurTipsInfo then
    self._inAnimationHandleID = WidgetObj:RegisterCommonInAnimationEndDelegate(self, self._onCommonInAnimationEnd, WidgetObj)
    self._outAnimationHandleID = WidgetObj:RegisterCommonOutAnimationEndDelegate(self, self._onCommonOutAnimationEnd, WidgetObj)
    if WidgetObj.OnLoadData then
      WidgetObj:OnLoadData(self.CurTipsInfo)
    else
      self:OpenCurrentWidget()
    end
    return true
  end
  return false
end

function s_CSM_BP_BottomPopup:OpenCurrentWidget()
  local controllerID = self.ControllerIDMap[self.CurTipType]
  if not controllerID then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OpenCurrentWidget can not find controllerID " .. tostring(self.CurTipType))
    self:OnShowTipEnd()
    return
  end
  self.ViewModel:OpenWidgetByID(controllerID)
  self:BeginSystemUnlockProgress()
  if self.CurTipsInfo then
    self.Delegate_OnTipShow:Broadcast(self.CurTipsInfo)
  end
end

function s_CSM_BP_BottomPopup:CloseCurrentWidget(SrcStr)
  self:StopSystemUnlockProgress()
  _SP.Logger.Log("s_CSM_BP_BottomPopup:\230\137\147\230\150\173 \230\157\165\230\186\144:" .. SrcStr)
  local controllerID = self.ControllerIDMap[self.CurTipType]
  if not controllerID then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:CloseCurrentWidget can not find controllerID " .. tostring(self.CurTipType))
    return
  end
  self.ViewModel:CloseWidgetByID(controllerID)
end

function s_CSM_BP_BottomPopup:TryCloseWidget(UMGControllerID)
  local ControllerID = self.ControllerIDMap[self.CurTipType]
  if ControllerID == UMGControllerID then
    _SP.Logger.Log("s_CSM_BP_BottomPopup:TryCloseWidget,ID is CurID")
    self:StopSystemUnlockProgress()
    self.ViewModel:CloseWidgetByID(ControllerID)
  else
    _SP.Logger.Log("s_CSM_BP_BottomPopup:TryCloseWidget,ID not is CurID")
    local WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(UMGControllerID)
    if WidgetObj then
      self:TryClearInAnimationHandleID(WidgetObj)
      self:TryClearOutAnimationHandleID(WidgetObj)
      local Index, IsHUD = self:GetInterruptTipIndex(WidgetObj.Info._index)
      if Index then
        local list = IsHUD and self.CurHUDWaitingShowInfoList or self.CurNoHUDWaitingShowInfoList
        table.remove(list, Index)
      end
      if UMGControllerID then
        _SP.UIManager.UILoader:DestroyCreatedUserWidget(UMGControllerID)
      end
    end
  end
end

function s_CSM_BP_BottomPopup:OnTipsTimeOut()
  self:ResetInfo(true)
  self:OnShowNextTip()
end

function s_CSM_BP_BottomPopup:OnShowTipEnd()
  self:ResetInfo()
  self:OnShowNextTip()
end

function s_CSM_BP_BottomPopup:ResetInfo(bTimeOut)
  self.CreateUMGTimer:Reset()
  self.LoadUMGTimer:Reset()
  self.IdleUMGTimer:Reset()
  self.WidgetUMGTimer:Reset()
  self.InterruptedTime = nil
  self.bWidgetTimeOut = false
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bSystemUnlockProgressDriving = false
  local ControllerID = self.ControllerIDMap[self.CurTipType]
  if ControllerID then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
    self.ControllerIDMap[self.CurTipType] = nil
  end
  local Index, IsHUD = self:GetInterruptTipIndex()
  if Index then
    local list = IsHUD and self.CurHUDWaitingShowInfoList or self.CurNoHUDWaitingShowInfoList
    local removed = table.remove(list, Index)
    if removed and removed.TimeoutCallback and bTimeOut then
      removed.TimeoutCallback()
    end
  else
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnShowTipEnd can not find index,IsHUD:%s", tostring(IsHUD))
  end
  self.CurTipType = nil
  self.CurTipsInfo = nil
  if self.bIsNeedClearNoHUD then
    self.CurNoHUDWaitingShowInfoList = {}
    self.bIsNeedClearNoHUD = false
  end
end

function s_CSM_BP_BottomPopup:OnShowNextTip()
  self.bIsPlaying = false
  if self.NeedInterrupt then
    self.NeedInterrupt = false
    self:SortTips(self.bIsHUD)
  end
  if self.bIsContinune then
    self:ShowNewTip("OnShowTipEnd")
  else
    self.bIsContinune = true
  end
end

function s_CSM_BP_BottomPopup:OnTimeOut()
  if 1 == self.CurTipType then
    return
  end
  self:CloseCurrentWidget("IdleTimeOut")
end

function s_CSM_BP_BottomPopup:OnLoadTimeOut()
  self.bLoadTimeOut = true
  self.LoadUMGTimer:Reset()
end

function s_CSM_BP_BottomPopup:OnCreateTimeOut()
  self.ControllerIDMap[self.CurTipType] = nil
  self.bCreateTimeOut = true
  self.CreateUMGTimer:Reset()
end

function s_CSM_BP_BottomPopup:OnWidgetTimeOut()
  self.bWidgetTimeOut = true
  self.WidgetUMGTimer:Reset()
end

function s_CSM_BP_BottomPopup:OnLoadFinish(HandleID, _, TipType)
  self.LoadedHandleTblList[TipType] = {HandleID}
  self.LoadingHandleTblList[TipType] = nil
  if TipType ~= self.CurTipType then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnLoadFinish TipType mismatch, expected " .. tostring(self.CurTipType) .. " but got " .. tostring(TipType))
    return
  end
  self.bLoadedFinished[TipType] = true
end

function s_CSM_BP_BottomPopup:OnCreateFinish(ControllerID, TipType)
  if TipType ~= self.CurTipType then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup:OnCreateFinish TipType mismatch, expected " .. tostring(self.CurTipType) .. " but got " .. tostring(TipType))
    return
  end
  self.bCreatedFinished[TipType] = true
end

function s_CSM_BP_BottomPopup:OnIdleFinish()
  self.bIdleFinish = true
end

function s_CSM_BP_BottomPopup:_onCommonInAnimationEnd(Widget)
  self:TryClearInAnimationHandleID(Widget)
  _SP.Logger.Log("s_CSM_BP_BottomPopup:Common_In_End")
  self:StartIdleTimer()
end

function s_CSM_BP_BottomPopup:_onCommonOutAnimationEnd(Widget)
  if Widget then
    self:TryClearOutAnimationHandleID(Widget)
  end
  _SP.Logger.Log("s_CSM_BP_BottomPopup:Common_Out_End")
  if not self.CurTipsInfo then
    return
  end
  self:OnShowTipEnd()
end

function s_CSM_BP_BottomPopup:TryClearInAnimationHandleID(Widget)
  if self._inAnimationHandleID and Widget then
    Widget:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
  end
  self._inAnimationHandleID = nil
end

function s_CSM_BP_BottomPopup:TryClearOutAnimationHandleID(Widget)
  if self._outAnimationHandleID and Widget then
    Widget:UnRegisterCommonOutAnimationEndDelegate(self._outAnimationHandleID)
  end
  self._outAnimationHandleID = nil
end

function s_CSM_BP_BottomPopup:BeginSystemUnlockProgress()
  if self.CurTipType ~= self.ParentSubModule.SubModuleConfig.BottomPopupType.SystemUnlock then
    return
  end
  self.bSystemUnlockProgressDriving = true
  self:PushSystemUnlockProgress(1)
end

function s_CSM_BP_BottomPopup:StopSystemUnlockProgress()
  if not self.bSystemUnlockProgressDriving then
    return
  end
  self.bSystemUnlockProgressDriving = false
  self:PushSystemUnlockProgress(0)
end

function s_CSM_BP_BottomPopup:UpdateSystemUnlockProgress()
  if not self.bSystemUnlockProgressDriving then
    return
  end
  if not self.IdleUMGTimer:IsStart() then
    return
  end
  self:PushSystemUnlockProgress(1 - self.IdleUMGTimer:GetTimerPercent())
end

function s_CSM_BP_BottomPopup:PushSystemUnlockProgress(Percent)
  if self.CurTipType ~= self.ParentSubModule.SubModuleConfig.BottomPopupType.SystemUnlock then
    return
  end
  local ControllerID = self.ControllerIDMap[self.CurTipType]
  if not ControllerID or not self.ViewModel then
    return
  end
  local WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not WidgetObj or not WidgetObj.SetProgressTimePercent then
    return
  end
  WidgetObj:SetProgressTimePercent(Percent)
end

function s_CSM_BP_BottomPopup:StartIdleTimer()
  self.IdleUMGTimer:Reset()
  if not self.CurTipsInfo then
    return
  end
  self.InterruptedTime = UE.USPGlobalTimeSystem.GetSPGameTime() + self.ParentSubModule.SubModuleConfig.InterruptLimitTime
  if 0 == self.CurTipsInfo.WaitingTime then
    _SP.Logger.Log("s_CSM_BP_BottomPopup:StartIdleTimer not start, CurInfo.WaitingTime == 0", self.CurTipType)
    return
  end
  _SP.Logger.Log("s_CSM_BP_BottomPopup:StartIdleTimer", self.CurTipType)
  self.IdleUMGTimer:Start(false, self.CurTipsInfo.WaitingTime)
end

function s_CSM_BP_BottomPopup:StartWidgetTimer()
  self.WidgetUMGTimer:Reset()
  if not self.CurTipsInfo then
    return
  end
  if 0 == self.CurTipsInfo.WaitingTime then
    return
  end
  self.WidgetUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.WidgetTimeOutTime)
end

function s_CSM_BP_BottomPopup:OnLoadDataFinished()
  self:OpenCurrentWidget()
end

function s_CSM_BP_BottomPopup:GetNextTipInfo()
  local list = self.bIsHUD and self.CurHUDWaitingShowInfoList or self.CurNoHUDWaitingShowInfoList
  return list and list[1] or nil
end

function s_CSM_BP_BottomPopup:GetInterruptTipIndex(CurIndex)
  local CurIndex = CurIndex or self.CurTipsInfo._index
  for Index, Info in pairs(self.CurHUDWaitingShowInfoList) do
    if Info._index == CurIndex then
      return Index, true
    end
  end
  for Index, Info in pairs(self.CurNoHUDWaitingShowInfoList) do
    if Info._index == CurIndex then
      return Index, false
    end
  end
  return nil
end

function s_CSM_BP_BottomPopup:CheckHadTypeInfo(TipType)
  for _, Info in pairs(self.CurHUDWaitingShowInfoList) do
    if Info.TipType == TipType then
      return true
    end
  end
  for _, Info in pairs(self.CurNoHUDWaitingShowInfoList) do
    if Info.TipType == TipType then
      return true
    end
  end
  return false
end

function s_CSM_BP_BottomPopup:LoadBottomPopupInfoFromTable()
  self.BottomPopupInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BottomPopupTypeTable)
end

function s_CSM_BP_BottomPopup:GetGlobalTipIndex()
  self.GlobalTipIndex = self.GlobalTipIndex + 1
  return self.GlobalTipIndex
end

function s_CSM_BP_BottomPopup:NormalizeIndexes()
  local index = 0
  for _, list in ipairs({
    self.CurHUDWaitingShowInfoList,
    self.CurNoHUDWaitingShowInfoList
  }) do
    if list then
      for _, v in ipairs(list) do
        index = index + 1
        v._index = index
      end
    end
  end
  self.GlobalTipIndex = index
end

function s_CSM_BP_BottomPopup:SortTips(bIsHUD)
  local list = bIsHUD and self.CurHUDWaitingShowInfoList or self.CurNoHUDWaitingShowInfoList
  if list then
    table.sort(list, function(a, b)
      if a.Priority ~= b.Priority then
        return a.Priority < b.Priority
      end
      return a._index < b._index
    end)
  end
end

return s_CSM_BP_BottomPopup
