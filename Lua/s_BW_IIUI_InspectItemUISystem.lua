local s_BW_IIUI_InspectItemUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_IIUI_InspectItemUISystem:OnConstruct(waitingList)
  self.OnClueStateChangeMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHideUIMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurFocusClueID = nil
  self.OnFocusClueChangeMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPressClueMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUIStateChangeMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCollectAnimationFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClueHoverStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.InspectStateInfo = {}
  self.TimeOfSwitchToHideUI = 0.01
  self.Timer_SwitchToHideUI = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_SwitchToHideUI:Bind(self, self.SwitchToHideUI)
  self.AudioIdTab = {
    14301,
    14300,
    14299
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.bShowContinue = false
end

function s_BW_IIUI_InspectItemUISystem:OnInitialize(waitingList)
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.Controller_CluePointPanel = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_CluePointPanel")
  self:InitInspectStateInfo()
  self.CaseInspectModule = self:GetOtherSubModule("CaseInspectModule")
  if not self.CaseInspectModule then
    return
  end
  self.CaseInspectSystem = self.CaseInspectModule:GetSubModuleSystem("CaseInspectSystem")
  self.UIState = self.SubModuleConfig.CaseInspectState
  self.CurUIState = self.UIState.None
  self.CaseInspectModule:BindCaseInspectUIStateChange(self, self.OnCaseInspectUIStateChange)
  self.CaseInspectModule:BindCaseInspectClueChange(self, self.OnClueStateChange)
  self.CaseInspectModule:BindCaseInspectEndEvent(self, self.OnCurSceneEnd)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Platform_SwitcherIndex", 0)
  self:ObserveSystem()
  self.CaseInputSystem = self:GetSubModuleOtherSystem("CaseInspectInput")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function s_BW_IIUI_InspectItemUISystem:OnUnInitialize()
  self:UnObserveSystem()
  if self.CaseInspectModule then
    self.CaseInspectModule:UnBindCaseInspectUIStateChange()
    self.CaseInspectModule:UnBindCaseInspectClueChange()
    self.CaseInspectModule:UnbindOnClickEvent()
    self.CaseInspectModule:UnbindCaseInspectEndEvent()
  end
  self.InspectStateInfo = {}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function s_BW_IIUI_InspectItemUISystem:OnActive()
  _SP.SPUtil.ShowMouseCursor(true, "s_BW_IIUI_InspectItemUISystem")
  self:UpdateStaticText()
  self.CurUIState = self.CaseInspectModule:GetCurrentUIState()
  self:EnterMainInspectUI()
  self.CaseInspectModule:UIStartComplete()
  self.OnUIStateChangeMultiDelegate:Broadcast(self.CurUIState)
end

function s_BW_IIUI_InspectItemUISystem:OnClear(waitingList)
  _SP.SPUtil.ShowMouseCursor(false, "s_BW_IIUI_InspectItemUISystem")
end

function s_BW_IIUI_InspectItemUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_IIUI_InspectItemUISystem:OnCoreTick(DeltaTime)
  self.Timer_SwitchToHideUI:TickEvent(DeltaTime)
end

function s_BW_IIUI_InspectItemUISystem:TryExitCurScene()
  self.CaseInspectModule:TryExitCurCaseInspectScene()
end

function s_BW_IIUI_InspectItemUISystem:GetClueByClueID(ClueList, ClueID)
  if not ClueList then
    return nil, -1
  end
  for index, Clue in ipairs(ClueList) do
    if Clue.ID == ClueID then
      return Clue, index
    end
  end
  return nil, -1
end

function s_BW_IIUI_InspectItemUISystem:GetCollectedClueCount(ClueList)
  if not ClueList then
    return 0
  end
  local Count = 0
  for index, Clue in ipairs(ClueList) do
    if Clue.bCollected then
      Count = Count + 1
    end
  end
  return Count
end

function s_BW_IIUI_InspectItemUISystem:GetScreenPositionFromWorldLocation(InWorldPosition)
  local screenPosition = UE.FVector2D(0, 0)
  if not InWorldPosition then
    return screenPosition
  end
  local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if not PlayerController then
    return screenPosition
  end
  local bRet = UE.UWidgetLayoutLibrary.ProjectWorldLocationToWidgetPosition(PlayerController, InWorldPosition, screenPosition, false)
  if bRet then
    return screenPosition
  end
  return screenPosition
end

function s_BW_IIUI_InspectItemUISystem:GetShownClueIDList()
  return self.CaseInspectModule:GetShownClueIDList()
end

function s_BW_IIUI_InspectItemUISystem:IsCrosshairCanInteract()
  return self.CaseInspectModule:IsCrosshairCanInteract()
end

function s_BW_IIUI_InspectItemUISystem:PlayEndAnimation(InEndAnimationType, bAutoClose)
  if "CloseEye" == InEndAnimationType then
    self.ViewModel:OpenWidget("UMG_BW_IIUI_CloseEye")
  end
end

function s_BW_IIUI_InspectItemUISystem:GetCrosshairScreenPos()
end

function s_BW_IIUI_InspectItemUISystem:TransferTouchPos(TouchPos)
  local ViewportPos = UE.USPGameLuaFunctionLibrary.ScreenPointToViewPoint(TouchPos)
  self.CaseInspectModule:UpdateCursorPos(ViewportPos)
end

function s_BW_IIUI_InspectItemUISystem:OnTouchedStart(TouchPos)
  local ViewportPos = UE.USPGameLuaFunctionLibrary.ScreenPointToViewPoint(TouchPos)
  self.CaseInspectModule:TouchStart(ViewportPos)
end

function s_BW_IIUI_InspectItemUISystem:CanExitCurScene()
  return self.CaseInspectModule:GetCurrentCaseInspectCanExit()
end

function s_BW_IIUI_InspectItemUISystem:IsCameraCanMove()
  return self.CaseInspectModule:IsCameraCanMove()
end

function s_BW_IIUI_InspectItemUISystem:TryEnterEnjoymentMode()
  self.CaseInspectModule:TryEnterEnjoymentMode()
end

function s_BW_IIUI_InspectItemUISystem:TryExitEnjoymentMode()
  self.CaseInspectModule:TryExitEnjoymentMode()
end

function s_BW_IIUI_InspectItemUISystem:GetHoveredClueID()
  return self.CaseInspectModule:GetHoveredClueID()
end

function s_BW_IIUI_InspectItemUISystem:GetCurUIState()
  return self.CurUIState
end

function s_BW_IIUI_InspectItemUISystem:CanRotateItem()
  return self.CaseInspectModule:GetIsRotatable()
end

function s_BW_IIUI_InspectItemUISystem:SetCurFocusClueID(ClueID)
  if self.CurFocusClueID ~= ClueID then
    local PrevClueID = self.CurFocusClueID
    self.CurFocusClueID = ClueID
    self.OnFocusClueChangeMultiDelegate:Broadcast(ClueID, PrevClueID)
    _SP.Logger.Log("s_BW_IIUI_InspectItemUISystem:SetCurFocusClueID OnFocusClueChange", "ClueID is", ClueID)
  end
end

function s_BW_IIUI_InspectItemUISystem:SetCluePressed(CluID)
  self.OnPressClueMultiDelegate:Broadcast(CluID)
end

function s_BW_IIUI_InspectItemUISystem:GetCurFocusClueID()
  return self.CurFocusClueID
end

function s_BW_IIUI_InspectItemUISystem:OnCaseInspectUIStateChange(InUIState)
  if InUIState == self.UIState.None and self.CurUIState ~= InUIState then
    self:ExitMainInspectUI()
    self.CurUIState = InUIState
    return
  end
  if self.CurUIState ~= self.UIState.None then
    self:CloseCurUI(InUIState)
  end
  local OldUIState = self.CurUIState
  self.CurUIState = InUIState
  if self.bInHideUI then
    self.ViewModel:CloseWidget("UMG_BW_IIUI_HIdeUI")
    self.bInHideUI = false
  end
  if not self:CheckTransition(OldUIState, InUIState) then
    self:OpenCurUI()
  end
end

function s_BW_IIUI_InspectItemUISystem:CloseCurUI(NewUIState)
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo then
    return
  end
  if CurInspectStateInfo.Type == "Main" or NewUIState == self.UIState.Enjoyment then
    self.ViewModel:CloseWidget(CurInspectStateInfo.WidgetName)
  else
    local LuaObject = self:GetCurInspectStateLuaObject()
    if LuaObject then
      LuaObject:Close()
    end
  end
end

function s_BW_IIUI_InspectItemUISystem:OpenCurUI()
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo then
    return
  end
  if self.CurUIState == self.UIState.Enjoyment then
    local LuaObject = self:GetCurInspectStateLuaObject()
    if LuaObject then
      LuaObject:Open()
    end
  elseif CurInspectStateInfo.Type == "Main" then
    self.ViewModel:OpenWidget(CurInspectStateInfo.WidgetName)
  else
    local LuaObject = self:GetCurInspectStateLuaObject()
    if LuaObject then
      local ClueList = self.CaseInspectModule:GetCurrentClueList()
      LuaObject:Open(ClueList)
    end
  end
  self.OnUIStateChangeMultiDelegate:Broadcast(self.CurUIState)
end

function s_BW_IIUI_InspectItemUISystem:EnterMainInspectUI()
  local LuaObject = self:GetCurInspectStateLuaObject()
  if self.CurUIState == self.UIState.InvestigateScene then
    self.bShowContinue = false
  else
    self.bShowContinue = true
  end
  if LuaObject then
    local ClueList = self.CaseInspectModule:GetCurrentClueList()
    LuaObject:Open(ClueList)
  end
end

function s_BW_IIUI_InspectItemUISystem:ExitMainInspectUI()
  local LuaObject = self:GetCurInspectStateLuaObject()
  if LuaObject then
    LuaObject:Close()
  end
end

function s_BW_IIUI_InspectItemUISystem:InitInspectStateInfo()
  self.InspectStateInfo = self.ParentSubModule.SubModuleConfig.CaseInspectStateUIConfig
  for key, Info in pairs(self.InspectStateInfo) do
    Info.LuaObject = self.ViewModel:GetWidgetLuaObject(Info.WidgetName)
  end
end

function s_BW_IIUI_InspectItemUISystem:OnClueStateChange(ClueID)
  self.OnClueStateChangeMultiDelegate:Broadcast(ClueID)
  if self.CurFocusClueID == ClueID then
    self:SetCurFocusClueID(nil)
  end
end

function s_BW_IIUI_InspectItemUISystem:ShouldShowContinue()
  return self.bShowContinue
end

function s_BW_IIUI_InspectItemUISystem:UpdateStaticText()
end

function s_BW_IIUI_InspectItemUISystem:OnCurSceneEnd()
  local LuaObject = self:GetCurInspectStateLuaObject()
  if LuaObject and LuaObject.OnCurSceneEnd then
    LuaObject:OnCurSceneEnd()
  end
end

function s_BW_IIUI_InspectItemUISystem:OnEndAnimationEnd()
  local LuaObject = self:GetCurInspectStateLuaObject()
  if LuaObject and LuaObject.OnEndAnimationEnd then
    LuaObject:OnEndAnimationEnd()
  end
end

function s_BW_IIUI_InspectItemUISystem:GetCurInspectStateLuaObject()
  if not self.CurUIState then
    return nil
  end
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo then
    return nil
  end
  return CurInspectStateInfo.LuaObject
end

function s_BW_IIUI_InspectItemUISystem:OpenSkipPopup()
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    return
  end
  local ClueList = self.CaseInspectModule:GetCurrentClueList()
  if not ClueList then
    return
  end
  local bFinishedAllClue = true
  for _, Clue in pairs(ClueList) do
    if not Clue.bCollected then
      bFinishedAllClue = false
      break
    end
  end
  if bFinishedAllClue then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1080100006)
  args.luaObject = self
  args.confirmCallBack = self.TrySkipCurScene
  args.cancelCallBack = self.CloseSkipPopup
  popSystem:OnOpenDialog(args)
end

function s_BW_IIUI_InspectItemUISystem:TrySkipCurScene()
  self.CaseInspectModule:AutomaticAcquireAllItemClues()
end

function s_BW_IIUI_InspectItemUISystem:CloseSkipPopup()
end

function s_BW_IIUI_InspectItemUISystem:OpenExitPopup()
  local PopUpModule = self:GetOtherSubModule("Popup")
  if not PopUpModule then
    return
  end
  local ClueList = self.CaseInspectModule:GetCurrentClueList()
  if not ClueList then
    return
  end
  local bFinishedAllClue = true
  for _, Clue in pairs(ClueList) do
    if not Clue.bCollected then
      bFinishedAllClue = false
      break
    end
  end
  if bFinishedAllClue then
    return
  end
  local PopupSystem = PopUpModule:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1080100030)
  args.luaObject = self
  args.confirmCallBack = self.TryExitPopup
  args.cancelCallBack = self.CloseExitPopup
  PopupSystem:OnOpenDialog(args)
end

function s_BW_IIUI_InspectItemUISystem:TryExitPopup()
  self:TryExitCurScene()
end

function s_BW_IIUI_InspectItemUISystem:CloseExitPopup()
end

function s_BW_IIUI_InspectItemUISystem:HideUI()
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo or self.bInHideUI then
    return
  end
  self.bInHideUI = true
  if not self.Timer_SwitchToHideUI:IsStart() then
    self.Timer_SwitchToHideUI:Start(false, self.TimeOfSwitchToHideUI)
  end
end

function s_BW_IIUI_InspectItemUISystem:ShowUI()
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo or not self.bInHideUI then
    return
  end
  self.bInHideUI = false
  if not self.Timer_SwitchToHideUI:IsStart() then
    self.Timer_SwitchToHideUI:Start(false, self.TimeOfSwitchToHideUI)
  end
end

function s_BW_IIUI_InspectItemUISystem:SwitchToHideUI()
  local CurInspectStateInfo = self.InspectStateInfo[self.CurUIState]
  if not CurInspectStateInfo then
    return
  end
  if self.bInHideUI then
    self.ViewModel:CloseWidget(CurInspectStateInfo.WidgetName)
    self.ViewModel:OpenWidget("UMG_BW_IIUI_HIdeUI")
  else
    self.ViewModel:CloseWidget("UMG_BW_IIUI_HIdeUI")
    self.ViewModel:OpenWidget(CurInspectStateInfo.WidgetName)
  end
  self.OnHideUIMultiDelegate:Broadcast(self.bInHideUI)
end

function s_BW_IIUI_InspectItemUISystem:ObserveSystem()
  self.ObserverHandle_CommonDialog = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog)
  if self.ObserverHandle_CommonDialog then
    self.OnCommonDialogActiveHandle = self.ObserverHandle_CommonDialog:RegisterOnSystemFunctionActive(self, self.OnCommonDialogActive)
    self.OnCommonDialogDeActiveHandle = self.ObserverHandle_CommonDialog:RegisterOnSystemFunctionDeActive(self, self.OnCommonDialogDeActive)
  end
end

function s_BW_IIUI_InspectItemUISystem:UnObserveSystem()
  if self.ObserverHandle_CommonDialog then
    self.ObserverHandle_CommonDialog:UnRegisterOnSystemFunctionActive(self.OnCommonDialogActiveHandle)
    self.ObserverHandle_CommonDialog:UnRegisterOnSystemFunctionDeActive(self.OnCommonDialogDeActiveHandle)
    self.ObserverHandle_CommonDialog = nil
  end
end

function s_BW_IIUI_InspectItemUISystem:OnCommonDialogActive()
  self.CaseInspectModule:PauseGame()
  self.CaseInputSystem:ResetTrackCamera()
end

function s_BW_IIUI_InspectItemUISystem:OnCommonDialogDeActive()
  self.CaseInspectModule:ResumeGame()
end

function s_BW_IIUI_InspectItemUISystem:AddCluePointToPanel(ClueList, ParentController, bNeedTick)
  if self.Controller_CluePointPanel then
    return self.Controller_CluePointPanel:AddCluePointToPanel(ClueList, ParentController, bNeedTick)
  end
end

function s_BW_IIUI_InspectItemUISystem:HideCluePointByDelegateID(PoolDelegateID)
  self.Controller_CluePointPanel:HideCluePointByDelegateID(PoolDelegateID)
end

function s_BW_IIUI_InspectItemUISystem:RemoveCluePointByDelegateID(PoolDelegateID, bNoClearHandle)
  if self.Controller_CluePointPanel then
    self.Controller_CluePointPanel:RemoveCluePointByDelegateID(PoolDelegateID, bNoClearHandle)
  end
end

function s_BW_IIUI_InspectItemUISystem:GetCurActiveCluePointMap()
  local LuaObject = self:GetCurInspectStateLuaObject()
  if LuaObject then
    return LuaObject.CluePointMap
  end
  return nil
end

function s_BW_IIUI_InspectItemUISystem:ClickedCluePoint(ClueID)
  if self.CaseInspectModule then
    _SP.Logger.Log(string.format("s_BW_IIUI_InspectItemUISystem:ClickedCluePoint, ClueID=%s", tostring(ClueID)))
    self.CaseInspectModule:OnMouseLeftClick(ClueID)
  end
end

function s_BW_IIUI_InspectItemUISystem:OnClueCollectedAnimationEnd(ClueID)
  self.OnCollectAnimationFinished:Broadcast(ClueID)
  self.CaseInspectModule:NotifyClueCollectAnimationFinished(ClueID)
end

function s_BW_IIUI_InspectItemUISystem:SetClueHoverStateChange(ClueID, bHover)
  self.OnClueHoverStateChange:Broadcast(ClueID, bHover)
end

function s_BW_IIUI_InspectItemUISystem:GetCurCameraMode()
  return self.CaseInspectModule:GetCameraMode()
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnCollectAnimationFinished(LuaObject, Callback, ...)
  return self.OnCollectAnimationFinished:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnCollectAnimationFinished(Handle)
  self.OnCollectAnimationFinished:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnClueStateChangeMultiDelegate(LuaObject, Callback, ...)
  return self.OnClueStateChangeMultiDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnClueStateChangeMultiDelegate(Handle)
  self.OnClueStateChangeMultiDelegate:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnClueHoverStateChange(LuaObject, Callback, ...)
  return self.OnClueHoverStateChange:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnClueHoverStateChange(Handle)
  self.OnClueHoverStateChange:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnFocusClueChangeMultiDelegate(LuaObject, Callback, ...)
  return self.OnFocusClueChangeMultiDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnFocusClueChangeMultiDelegate(Handle)
  self.OnFocusClueChangeMultiDelegate:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnHideUIMultiDelegate(LuaObject, Callback, ...)
  return self.OnHideUIMultiDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnHideUIMultiDelegate(Handle)
  self.OnHideUIMultiDelegate:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:RegisterOnPressClueMultiDelegate(LuaObject, Callback, ...)
  return self.OnPressClueMultiDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_IIUI_InspectItemUISystem:UnRegisterOnPressClueMultiDelegate(Handle)
  self.OnPressClueMultiDelegate:UnRegister(Handle)
end

function s_BW_IIUI_InspectItemUISystem:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self:SetCurFocusClueID(nil)
  end
end

function s_BW_IIUI_InspectItemUISystem:CheckTransition(OldTransition, NewTransition)
  if OldTransition ~= self.UIState.Enjoyment and NewTransition == self.UIState.Settlement then
    if self.InputSystemModule then
      self.InputSystemModule:ResetMousePositionToCenter()
    end
  elseif OldTransition == self.UIState.Settlement and NewTransition ~= self.UIState.None and self.InputSystemModule then
    self.InputSystemModule:ResetMousePositionToCenter()
  end
  return false
end

function s_BW_IIUI_InspectItemUISystem:OnContinueFadeInComplete()
  if self.TransitionID then
    _SP.UIManager:EndTransition(self.TransitionID, nil, "s_BW_IIUI_InspectItemUISystem:OnContinueFadeInComplete")
    self.TransitionID = nil
  end
  self:OpenCurUI()
end

return s_BW_IIUI_InspectItemUISystem
