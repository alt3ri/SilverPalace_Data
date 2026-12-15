local s_CSM_IP_PreciousItemGet = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IP_PreciousItemGet:OnConstruct(waitingList)
  self.OnAllTipsFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bHasActiveBatch = false
  self.CurTipType = nil
  self.bIsInAnyTip = false
  self.bEndingTip = false
  self.bCoreTick = false
  self.bIdleFinish = false
  self.bLoadedFinished = {}
  self.bCreatedFinished = {}
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bWidgetTimeOut = false
  self.CurWaitingShowInfoList = {}
  self.ControllerIDList = {}
  self.LoadingHandleTblList = {}
  self.LoadedHandleTblList = {}
  self._inAnimationHandleID = nil
  self._outAnimationHandleID = nil
end

function s_CSM_IP_PreciousItemGet:OnInitialize(waitingList)
  self.PreciousItemType = self.ParentSubModule.SubModuleConfig.PreciousItemType
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet: UIControllerSubModule is nil")
    return
  end
  self.bInHUD = true
  if _SP.SystemFunctionController then
    self.SystemSwitchFinishHandle = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self.OnSystemGroupSwitchFinished)
  end
  self.LoadUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.LoadUMGTimer:Bind(self, self.OnLoadTimeOut)
  self.CreateUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CreateUMGTimer:Bind(self, self.OnCreateTimeOut)
  self.WidgetUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.WidgetUMGTimer:Bind(self, self.OnWidgetTimeOut)
  self.IdleUMGTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.IdleUMGTimer:Bind(self, self.OnIdleFinish)
end

function s_CSM_IP_PreciousItemGet:OnUnInitialize()
  if self.OnAllTipsFinished then
    self.OnAllTipsFinished:RemoveAll()
  end
  self.bHasActiveBatch = false
  self.bLoadedFinished = {}
  self.bCreatedFinished = {}
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bWidgetTimeOut = false
  for _, EachHandleTbl in pairs(self.LoadedHandleTblList) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(EachHandleTbl[1])
  end
  self.LoadedHandleTblList = {}
  for _, EachHandleTbl in pairs(self.LoadingHandleTblList) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(EachHandleTbl[1])
  end
  self.LoadingHandleTblList = {}
  self.ControllerIDList = {}
  self.bIsInAnyTip = false
  self.bCoreTick = false
  self.bIdleFinish = false
  self.CurWaitingShowInfoList = {}
  if _SP.SystemFunctionController and self.SystemSwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SystemSwitchFinishHandle)
    self.SystemSwitchFinishHandle = nil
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
end

function s_CSM_IP_PreciousItemGet:OnInitializeNetworkData(waitingList)
end

function s_CSM_IP_PreciousItemGet:OnActive()
end

function s_CSM_IP_PreciousItemGet:OnClear(waitingList)
  self:ClearList()
end

function s_CSM_IP_PreciousItemGet:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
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
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnCoreTick Load Time Out")
    self:OnShowTipEnd()
    return
  end
  if self.bCreateTimeOut then
    self.bCreateTimeOut = false
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnCoreTick Create Time Out")
    self:OnShowTipEnd()
    return
  end
  if not self.bInHUD then
    return
  end
  self.IdleUMGTimer:TickEvent(DeltaTime)
  self.WidgetUMGTimer:TickEvent(DeltaTime)
  if self.bWidgetTimeOut then
    self.bWidgetTimeOut = false
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnCoreTick Widget Time Out")
    self:OnShowTipEnd()
    return
  end
  if self.bIdleFinish then
    self.bIdleFinish = false
    self.IdleUMGTimer:Reset()
    self:CloseCurrentWidget()
  end
end

function s_CSM_IP_PreciousItemGet:TryProcessLoadFinishedLogic()
  if self.bLoadedFinished[self.CurTipType] then
    self.bLoadedFinished[self.CurTipType] = false
    if self.LoadUMGTimer then
      self.LoadUMGTimer:Reset()
    end
    if self.ControllerIDList[self.CurTipType] then
      self.bCreatedFinished[self.CurTipType] = true
      return
    end
    self.CreateUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.CreateTimeOutTime)
    local ControllerIDList = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.LoadedHandleTblList[self.CurTipType], true, self.ParentSubModule, self.ParentSubModule.ViewModelID, self, self.OnCreateFinish, self.CurTipType)
    self.ControllerIDList[self.CurTipType] = ControllerIDList[1]
  end
end

function s_CSM_IP_PreciousItemGet:TryProcessCreateFinishedLogic()
  if self.bCreatedFinished[self.CurTipType] then
    self.bCreatedFinished[self.CurTipType] = false
    if self.CreateUMGTimer then
      self.CreateUMGTimer:Reset()
    end
    self.WidgetUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.WidgetTimeOutTime)
    self:TryAddChild()
    local ControllerID = self.ControllerIDList[self.CurTipType]
    self:TryOpenOneWidget(ControllerID)
  end
end

function s_CSM_IP_PreciousItemGet:TryAddChild()
  local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(self.ControllerIDList[self.CurTipType])
  if not Widget then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:TryAddChild can not find Widget for ControllerID " .. tostring(self.ControllerIDList[self.CurTipType]))
    return
  end
  local ParentWidget = self.ViewModel:GetWidgetLuaObject("UMG_PreciousItemGetPanel")
  if not ParentWidget then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:TryAddChild ParentWidget is nil")
    return
  end
  ParentWidget:OnAddChild(Widget)
end

function s_CSM_IP_PreciousItemGet:TryClearInAnimationHandleID(Widget)
  if self._inAnimationHandleID then
    if Widget then
      Widget:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    else
      _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:TryClearInAnimationHandleID Widget is nil")
    end
    self._inAnimationHandleID = nil
  end
end

function s_CSM_IP_PreciousItemGet:TryClearOutAnimationHandleID(Widget)
  if self._outAnimationHandleID then
    if Widget then
      Widget:UnRegisterCommonOutAnimationEndDelegate(self._outAnimationHandleID)
    else
      _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:TryClearOutAnimationHandleID Widget is nil")
    end
    self._outAnimationHandleID = nil
  end
end

function s_CSM_IP_PreciousItemGet:_onCommonInAnimationEnd(Widget)
  self:TryClearInAnimationHandleID(Widget)
  self:StartIdle()
end

function s_CSM_IP_PreciousItemGet:_onCommonOutAnimationEnd(Widget)
  if not Widget or Widget.ControllerID ~= self.ControllerIDList[self.CurTipType] then
    return
  end
  self:OnShowTipEnd()
end

function s_CSM_IP_PreciousItemGet:OnLoadTimeOut()
  self.bLoadTimeOut = true
  self.LoadUMGTimer:Reset()
end

function s_CSM_IP_PreciousItemGet:OnCreateTimeOut()
  self.ControllerIDList[self.CurTipType] = nil
  self.bCreateTimeOut = true
  self.CreateUMGTimer:Reset()
end

function s_CSM_IP_PreciousItemGet:OnWidgetTimeOut()
  self.bWidgetTimeOut = true
  self.WidgetUMGTimer:Reset()
end

function s_CSM_IP_PreciousItemGet:OnIdleFinish()
  self.bIdleFinish = true
end

function s_CSM_IP_PreciousItemGet:OnLoadFinish(HandleID, _, TipType)
  self.LoadedHandleTblList[TipType] = {HandleID}
  self.LoadingHandleTblList[TipType] = nil
  if TipType ~= self.CurTipType then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnLoadFinish TipType mismatch, expected " .. tostring(self.CurTipType) .. " but got " .. tostring(TipType))
    return
  end
  self.bLoadedFinished[TipType] = true
end

function s_CSM_IP_PreciousItemGet:OnCreateFinish(ControllerID, TipType)
  if TipType ~= self.CurTipType then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnCreateFinish TipType mismatch, expected " .. tostring(self.CurTipType) .. " but got " .. tostring(TipType))
    return
  end
  self.bCreatedFinished[TipType] = true
end

function s_CSM_IP_PreciousItemGet:ShowNewTip()
  if self.bIsInAnyTip or not self.bInHUD then
    return
  end
  if 0 == #self.CurWaitingShowInfoList then
    self:OnFinishedAllTips()
    return
  end
  self.bIsInAnyTip = true
  local curInfo = self:GetCurrentTipInfo()
  local TipType = curInfo.TipType
  self.CurTipType = TipType
  local WidgetList = self.ParentSubModule.SubModuleConfig.PreciousUIInfoTable[TipType]
  if not WidgetList then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:ShowNewTip can not find WidgetList for TipType " .. tostring(TipType))
    self:OnShowTipEnd()
    return
  end
  if self.LoadedHandleTblList[TipType] then
    self.bLoadedFinished[TipType] = true
    return
  end
  self.LoadUMGTimer:Start(false, self.ParentSubModule.SubModuleConfig.LoadTimeOutTime)
  if self.LoadingHandleTblList[TipType] then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:ShowNewTip TipType %s is in loading process already", TipType)
    return
  end
  local HandleTable = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {WidgetList}, WidgetList.WidgetName, self, self.OnLoadFinish, TipType)
  self.LoadingHandleTblList[TipType] = HandleTable
end

function s_CSM_IP_PreciousItemGet:OnFinishedAllTips()
  for _, EachControllerID in pairs(self.ControllerIDList) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(EachControllerID)
  end
  self.CreatedUserWidgetList = {}
  self.ControllerIDList = {}
  self.bCoreTick = false
  self.CurTipType = nil
  if self.bHasActiveBatch then
    self.bHasActiveBatch = false
    self.OnAllTipsFinished:Broadcast()
  end
end

function s_CSM_IP_PreciousItemGet:ClearList()
  local bShouldNotifyFinished = self.bHasActiveBatch
  local ControllerID = self.CurTipType and self.ControllerIDList[self.CurTipType] or nil
  local WidgetObj = ControllerID and self.ViewModel and self.ViewModel:GetWidgetLuaObjectByID(ControllerID) or nil
  self:TryClearInAnimationHandleID(WidgetObj)
  self:TryClearOutAnimationHandleID(WidgetObj)
  for _, EachControllerID in pairs(self.ControllerIDList) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(EachControllerID)
  end
  self.ControllerIDList = {}
  self.CurWaitingShowInfoList = {}
  self.CurTipType = nil
  self.bIsInAnyTip = false
  self.bCoreTick = false
  self.bIdleFinish = false
  self.bLoadTimeOut = false
  self.bCreateTimeOut = false
  self.bWidgetTimeOut = false
  if self.LoadUMGTimer then
    self.LoadUMGTimer:Reset()
  end
  if self.CreateUMGTimer then
    self.CreateUMGTimer:Reset()
  end
  if self.WidgetUMGTimer then
    self.WidgetUMGTimer:Reset()
  end
  if self.IdleUMGTimer then
    self.IdleUMGTimer:Reset()
  end
  self.bHasActiveBatch = false
  if bShouldNotifyFinished then
    self.OnAllTipsFinished:Broadcast()
  end
end

function s_CSM_IP_PreciousItemGet:BackToMainUI()
  self.bInHUD = true
  if not self.bIsInAnyTip then
    self:ShowNewTip()
  end
end

function s_CSM_IP_PreciousItemGet:LeaveMainUI()
  self.bInHUD = false
end

function s_CSM_IP_PreciousItemGet:OpenCurrentWidget()
  local controllerID = self.ControllerIDList[self.CurTipType]
  if not controllerID then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OpenCurrentWidget can not find controllerID " .. tostring(self.CurTipType))
    self:OnShowTipEnd()
    return
  end
  self.ViewModel:OpenWidgetByID(controllerID)
end

function s_CSM_IP_PreciousItemGet:CloseCurrentWidget()
  local controllerID = self.ControllerIDList[self.CurTipType]
  if not controllerID then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:CloseCurrentWidget can not find controllerID " .. tostring(self.CurTipType))
    return
  end
  self.ViewModel:CloseWidgetByID(controllerID)
end

function s_CSM_IP_PreciousItemGet:TryOpenOneWidget(ControllerID)
  local CurInfo = self:GetCurrentTipInfo()
  if not CurInfo then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:TryOpenOneWidget CurWaitingShowInfoList is empty")
    return false
  end
  local WidgetObj = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if WidgetObj then
    self._inAnimationHandleID = WidgetObj:RegisterCommonInAnimationEndDelegate(self, self._onCommonInAnimationEnd)
    self._outAnimationHandleID = WidgetObj:RegisterCommonOutAnimationEndDelegate(self, self._onCommonOutAnimationEnd)
    if WidgetObj.OnLoadData then
      _SP.Logger.Log("s_CSM_IP_PreciousItemGet:Run Widget OnLoadData function, CurTipType is", tostring(self.CurTipType), tostring(CurInfo.id))
      WidgetObj:OnLoadData(CurInfo)
    else
      self:OpenCurrentWidget()
    end
    return true
  end
  return false
end

function s_CSM_IP_PreciousItemGet:OnSystemGroupSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if Result ~= _SP.SystemFunctionController.Config.SwitchResult.Success then
    return
  end
  if _SP.SystemFunctionController then
    local SystemFunctionGroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
    local _, missMatch = _SP.SystemFunctionController:GetCurrentGroupsByCategory({
      SystemFunctionGroupCategory.Background,
      SystemFunctionGroupCategory.Floating
    })
    if #missMatch > 0 then
      _SP.Logger.Log("s_CSM_IP_PreciousItemGet:OnSystemGroupSwitchFinished LeaveMainUI")
      self:LeaveMainUI()
    else
      _SP.Logger.Log("s_CSM_IP_PreciousItemGet:OnSystemGroupSwitchFinished BackToMainUI")
      self:BackToMainUI()
    end
  end
end

function s_CSM_IP_PreciousItemGet:PushNewSideTip(SideTipList)
  if not SideTipList then
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:PushNewSideTip SideTipList is nil")
    return
  end
  self.bHasActiveBatch = true
  for _, EachTipInfo in pairs(SideTipList) do
    local TipType = EachTipInfo.TipType
    if not TipType then
      local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
      if nil ~= PlayerDetailDataModule then
        self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
      end
      local ItemType = nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(EachTipInfo.id) or 0
      if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
        EachTipInfo.TipType = self.ParentSubModule.SubModuleConfig.PreciousItemType.Character
      elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SilverCreature then
        EachTipInfo.TipType = self.ParentSubModule.SubModuleConfig.PreciousItemType.Creature
      else
        EachTipInfo.TipType = self.ParentSubModule.SubModuleConfig.PreciousItemType.Item
      end
    end
    if self:InvalidationTipData(EachTipInfo) then
      EachTipInfo.WaitingTime = self.ParentSubModule.SubModuleConfig.PreciousUIInfoTable[EachTipInfo.TipType].WaitingTime
      self.CurWaitingShowInfoList[#self.CurWaitingShowInfoList + 1] = EachTipInfo
    end
  end
  self.bCoreTick = true
  self:ShowNewTip()
end

function s_CSM_IP_PreciousItemGet:InvalidationTipData(EachTipInfo)
  local TipType = EachTipInfo.TipType
  if TipType == self.ParentSubModule.SubModuleConfig.PreciousItemType.Clue then
    local ClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, EachTipInfo.id)
    if not ClueCfg then
      return false
    end
    return ClueCfg.ShowReminder
  end
  return true
end

function s_CSM_IP_PreciousItemGet:GetCurrentTipInfo()
  if not self.CurWaitingShowInfoList then
    return
  end
  return self.CurWaitingShowInfoList[1]
end

function s_CSM_IP_PreciousItemGet:OnShowTipEnd()
  if self.bEndingTip or not self.bIsInAnyTip then
    return
  end
  self.bEndingTip = true
  local TipType = self.CurTipType
  local FirstInfo = self.CurWaitingShowInfoList[1]
  self.WidgetUMGTimer:Reset()
  self.LoadUMGTimer:Reset()
  self.CreateUMGTimer:Reset()
  self.IdleUMGTimer:Reset()
  local ControllerID = self.ControllerIDList[TipType]
  local WidgetObj = ControllerID and self.ViewModel:GetWidgetLuaObjectByID(ControllerID) or nil
  self:TryClearInAnimationHandleID(WidgetObj)
  self:TryClearOutAnimationHandleID(WidgetObj)
  if ControllerID then
    self.ControllerIDList[TipType] = nil
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
  if FirstInfo and self.CurWaitingShowInfoList[1] == FirstInfo then
    table.remove(self.CurWaitingShowInfoList, 1)
  end
  self.bEndingTip = false
  self.bIsInAnyTip = false
  self:ShowNewTip()
end

function s_CSM_IP_PreciousItemGet:StartIdle()
  local CurInfo = self:GetCurrentTipInfo()
  self.IdleUMGTimer:Start(false, CurInfo.WaitingTime)
end

function s_CSM_IP_PreciousItemGet:OnLoadDataFinished()
  if not self.CurTipType or not self.CurWaitingShowInfoList[1] then
    return
  end
  _SP.Logger.Log("s_CSM_IP_PreciousItemGet:OnLoadDataFinished, CurTipType is", tostring(self.CurTipType), tostring(self.CurWaitingShowInfoList[1].id))
  self:OpenCurrentWidget()
end

return s_CSM_IP_PreciousItemGet
