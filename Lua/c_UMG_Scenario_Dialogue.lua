local c_UMG_Scenario_Dialogue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TypewriterFinishMargin = 0.2
local TypewriterTimeTolerance = 1.0E-6

function c_UMG_Scenario_Dialogue:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SpeakerName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NextLineSwitcherIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SpeakerNameSizeSupport = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueContentSizeSupport = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleVisiable1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_AutoPlay_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Scenario_Skip_Btn_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:OnInitialize")
  local Time = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "IntervalTime")
  self.IntervalTime = tonumber(Time)
  self.WidgetBP.SPRichTextBlock_Hypertext.DefaultPlayTime = self.IntervalTime
  self.isAutoPlay = false
  self.bForbidAutoPlay = false
  self.bAutoNext = false
  self.nowScenarioType = self:GetCurrentScenarioType()
  self.isShowProtect = true
  self.canSkip = true
  self.bRequestedSkipVisibleWhenDisabled = false
  self.bDynamicSkipBlocked = false
  self.bShowCrosshair = false
end

function c_UMG_Scenario_Dialogue:RefreshAutoPlayButtonState(BIsAutoPlay, BPlayAnimation)
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:RefreshAutoPlayButtonState BIsAutoPlay=%s, BPlayAnimation=%s, bForbidAutoPlay=%s, bAutoNext=%s", tostring(BIsAutoPlay), tostring(BPlayAnimation), tostring(self.bForbidAutoPlay), tostring(self.bAutoNext)))
  self.isAutoPlay = true == BIsAutoPlay
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_WidgetSwitcher_State_ActiveWidgetIndex", self.isAutoPlay and 1 or 0)
  if not BPlayAnimation then
    return
  end
  local ScenarioSkipWidget = self.WidgetBP and self.WidgetBP.UMG_Scenario_Skip
  if not ScenarioSkipWidget then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:RefreshAutoPlayButtonState return, ScenarioSkipWidget is nil.")
    return
  end
end

function c_UMG_Scenario_Dialogue:RefreshAutoPlayButtonDisableState()
  local ScenarioSkipWidget = self.WidgetBP and self.WidgetBP.UMG_Scenario_Skip
  local AutoPlayButton = ScenarioSkipWidget and ScenarioSkipWidget.Btn_AutoPlay
  local bDisableNotHit = self.bForbidAutoPlay == true or true == self.bAutoNext or true == self:IsDynamicSkipBlocked()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:RefreshAutoPlayButtonDisableState bForbidAutoPlay=%s, bAutoNext=%s, bDynamicSkipBlocked=%s, bDisableNotHit=%s", tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(self:IsDynamicSkipBlocked()), tostring(bDisableNotHit)))
  if AutoPlayButton and AutoPlayButton.WBPSetDisableNotHit then
    AutoPlayButton:WBPSetDisableNotHit(bDisableNotHit)
  end
end

function c_UMG_Scenario_Dialogue:OnPreCurrentNodeStart(Param)
  local EventScenarioInstanceID = Param and Param.ScenarioInstanceID
  if self.ScenarioInstanceID ~= nil and nil ~= EventScenarioInstanceID and EventScenarioInstanceID ~= self.ScenarioInstanceID then
    _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:OnPreCurrentNodeStart ignored, EventScenarioInstanceID=%s, ActiveScenarioInstanceID=%s", tostring(EventScenarioInstanceID), tostring(self.ScenarioInstanceID)))
    return
  end
  self.bForbidAutoPlay = Param and Param.bForbidAutoPlay == true or false
  self.bAutoNext = Param and true == Param.bAutoNext or false
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:OnPreCurrentNodeStart bForbidAutoPlay=%s, bAutoNext=%s, isAutoPlay=%s, bAutoButtonIsVisible=%s", tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(self.isAutoPlay), tostring(self.bAutoButtonIsVisible)))
  self:RefreshAutoPlayButtonDisableState()
  if self.WidgetBP then
    self:RefreshBindKeyState()
  end
end

function c_UMG_Scenario_Dialogue:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:OnUnInitialize")
end

function c_UMG_Scenario_Dialogue:IsCScenario()
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  local ScenarioType = ScenarioUISys and ScenarioUISys.nowScenarioType or self.nowScenarioType
  return ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C
end

function c_UMG_Scenario_Dialogue:GetCurrentScenarioType()
  local NowScenarioType = -1
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_Dialogue:GetCurrentScenarioType - ScenarioSys is nil")
    return nil
  end
  if not ScenarioSys.OnlyPlayingPlayer then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_Dialogue:GetCurrentScenarioType - OnlyPlayingPlayer is nil")
    return nil
  end
  self.ScenarioInstanceID = ScenarioSys.OnlyPlayingPlayer.ScenarioInstanceID
  if self.ScenarioInstanceID then
    NowScenarioType = ScenarioSys:GetScenarioType(self.ScenarioInstanceID)
    _SP.Logger.Log("[Linc] c_UMG_Scenario_Dialogue:GetCurrentScenarioType - NowScenarioType is " .. tostring(NowScenarioType))
  end
  return NowScenarioType
end

function c_UMG_Scenario_Dialogue:CanTriggerAutoButton()
  return self:CanInteractSkipWidget() and self.bAutoButtonIsVisible == true and true ~= self.bForbidAutoPlay and true ~= self.bAutoNext
end

function c_UMG_Scenario_Dialogue:GetCurrentScenarioNodeForLog()
  local ScenarioSys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  return Player and Player.CurrentNode
end

function c_UMG_Scenario_Dialogue:GetSkipVisibilityLog()
  local bEnableVisibilityLog = false
  if not bEnableVisibilityLog then
    return "SkipVisibilityLog=Disabled"
  end
  
  local function GetWidgetState(Widget, bReadOpacity)
    if not UE.UKismetSystemLibrary.IsValid(Widget) then
      return "Invalid"
    end
    if bReadOpacity then
      return string.format("(Visibility=%s,Opacity=%s)", tostring(Widget:GetVisibility()), tostring(Widget:GetRenderOpacity()))
    end
    return tostring(Widget:GetVisibility())
  end
  
  local SkipWidget = UE.UKismetSystemLibrary.IsValid(self.WidgetBP) and self.WidgetBP.UMG_Scenario_Skip or nil
  local ScenarioSys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  return string.format("ActiveScenarioInstanceID=%s ControllerID=%s bIsShow=%s Dialogue=%s Skip=%s SkipButton=%s AutoButton=%s ReviewButton=%s", tostring(Player and Player.ScenarioInstanceID), tostring(self.ControllerID), tostring(self.bIsShow), GetWidgetState(self.WidgetBP, true), GetWidgetState(SkipWidget, true), GetWidgetState(UE.UKismetSystemLibrary.IsValid(SkipWidget) and SkipWidget.Btn_Skip or nil), GetWidgetState(UE.UKismetSystemLibrary.IsValid(SkipWidget) and SkipWidget.Btn_AutoPlay or nil), GetWidgetState(UE.UKismetSystemLibrary.IsValid(SkipWidget) and SkipWidget.Btn_Review or nil))
end

function c_UMG_Scenario_Dialogue:OnShow()
  self.LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self.ColonString = "\239\188\154"
  if self.LanguageType ~= _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh then
    self.ColonString = ":"
  elseif "c_zh" ~= _SP.MultiLanguageManager.LanguageTable then
    self.ColonString = ":"
  end
  self.nowScenarioType = self:GetCurrentScenarioType()
  self.registId3 = self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:Register(self, self.HideCurrentLine)
  self.registId4 = self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:Register(self, self.ShowLine)
  self.registId5 = self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:Register(self, self.ShowSpeaker)
  self.registId6 = self.ParentSubModule.SubSystems.ScenarioUISys.OnNextLineCanClick:Register(self, self.ShowNextLineCanClick)
  self.registId7 = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnNodeProtectStateChangedEvent(self, self.OnNodeProtectStateChanged)
  if not self.OnPreCurrentNodeStartBindId then
    self.OnPreCurrentNodeStartBindId = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnPreCurrentNodeStartEvent(self, self.OnPreCurrentNodeStart)
  end
  self.ParentSubModule.SubSystems.Dialogue.ShowLineEndEvent:Bind(self, self.ShowLineEnd)
  self:SetWidgetLuaBindingValue("NextLineSwitcherIndex", 1)
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    self.LK_Key_SpaceHandle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space, UE.ESPInputTriggerType.Pressed, self, self.Space_Key_OnKeyPressed)
    self.LK_Mouse0_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Click, self, self.OnMouse0Click)
    self.LK_Gamepad_RightAxis_Handle = InputSys:BindLogicKeyAxisValueEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis, self, self.OnMouseRightAxis)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_WBPText", 1000001010)
  self:SetPhotoVisibility(false)
  self.OperateTextAssigned = false
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:RefreshBindKeyState()
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Hidden)
  self.needAnimation = true
  local BIsAutoPlay = self.ParentSubModule.SubSystems.ScenarioSys:GetIsCTypeAutoPlay()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:OnShow BIsAutoPlay=%s, bForbidAutoPlay=%s, bAutoNext=%s, bAutoButtonIsVisible=%s", tostring(BIsAutoPlay), tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(self.bAutoButtonIsVisible)))
  self:RefreshAutoPlayButtonState(BIsAutoPlay, true)
  self:SetAutoButtonVisibility(true)
  self:SetReviewButtonVisibility(false)
  self.EndFlag = true
  self:UpdateRightUpButtonState()
  self:UpdateFOVPanelState()
end

function c_UMG_Scenario_Dialogue:UpdateFOVPanelState()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:UpdateFOVPanelState hide mobile observation panel on PC")
  self.WidgetBP.Panel_Observation_Mobile:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_Dialogue:UpdateFOVTipState(bFOVEnable)
  if bFOVEnable then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:UpdateFOVTipState refresh bind key state")
    self:RefreshBindKeyState()
  else
    if self.WidgetBP.Panel_Operation then
      _SP.Logger.Log("c_UMG_Scenario_Dialogue:UpdateFOVTipState hide Panel_Operation")
      self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.OperateBar_Handle then
      _SP.Logger.Log("c_UMG_Scenario_Dialogue:UpdateFOVTipState hide OperateBar_Handle")
      self.WidgetBP.OperateBar_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Scenario_Dialogue:UpdateRightUpButtonState()
  local bTransitioning, RemainTime = self.ParentSubModule.SubSystems.ScenarioUISys:IsBlackBorderTransitioning()
  local SkipWidget = self.WidgetBP.UMG_Scenario_Skip
  local TimerHandleID
  if bTransitioning then
    SkipWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    TimerHandleID = self.ViewModel:StartTimer_Callback(RemainTime, self, self.UpdateRightUpButtonState, {})
  elseif self:IsDynamicSkipBlocked() then
    SkipWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    SkipWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Scenario_Dialogue:RegDrag(strategyClass, context)
  if self.WidgetBP.DragSurface_Drag == nil then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:not found DragSurface_Drag")
    return
  end
  if nil == strategyClass then
    _SP.Logger.LogError("c_UMG_Scenario_Dialogue:RegDrag strategyClass is nil")
    return
  end
  local strategyTemplate = require(strategyClass.LuaFile)
  local Systems = self.ParentSubModule and self.ParentSubModule.SubSystems
  local ScenarioSys = Systems and Systems.ScenarioSys
  local player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  local handler = self._dragHandler
  local strategyChanged = self._dragStrategyLuaFile ~= strategyClass.LuaFile
  local ownerChanged = false
  if ScenarioSys and player and nil ~= self._dragOwnerPlayer then
    ownerChanged = self._dragOwnerPlayer ~= player or self._dragOwnerInstanceID ~= player.ScenarioInstanceID
  end
  if handler and (handler.bUseFastCoreTick or strategyTemplate.bUseFastCoreTick) and (strategyChanged or ownerChanged) then
    self:UnRegDrag(true)
    handler = nil
  end
  self._dragStrategyLuaFile = strategyClass.LuaFile
  if player then
    self._dragOwnerPlayer = player
    self._dragOwnerInstanceID = player.ScenarioInstanceID
  end
  if nil ~= handler then
    handler:UpdateContext(context)
    if nil ~= self.DelegateHandle_OnDrag then
      self:UpdateRightMouseHandle()
      return
    end
  else
    handler = strategyTemplate:New()
    handler:Init(self, context)
    self._dragHandler = handler
  end
  handler:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  if handler.bUsePointerDragEvents then
    handler.bDragInputActive = true
  end
  self.WidgetBP.DragSurface_Drag:CancelGamePadInput()
  self.WidgetBP.DragSurface_Drag:SetDragRequiresPressedMouse(handler.bDragRequiresPressedMouse)
  self.WidgetBP.DragSurface_Drag:SetVisibility(UE.ESlateVisibility.Visible)
  self.DelegateHandle_OnDrag = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnDrag, handler, handler.OnDrag)
  if handler.bUsePointerDragEvents then
    self.DelegateHandle_DragStart = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnLeftMouseStartExecute, handler, handler.OnDragStart)
    self.DelegateHandle_DragEnd = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnLeftMouseEndExecute, handler, handler.OnDragEnd)
    self._TouchDragStartHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnTouchStartExecute, handler, handler.OnDragStart)
    self._TouchDragEndHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnTouchEndExecute, handler, handler.OnDragEnd)
  else
    self.DelegateHandle_DragStart = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnStartExecute, handler, handler.OnDragStart)
    self.DelegateHandle_DragEnd = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnEndExecute, handler, handler.OnDragEnd)
  end
  if handler and handler.OnCoreTick and nil == self.DelegateHandle_OnCoreTickHandle then
    self._dragTickUsesFastTick = handler.bUseFastCoreTick == true
    if self._dragTickUsesFastTick then
      self.DelegateHandle_OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(handler, handler.OnCoreTick)
    else
      self.DelegateHandle_OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(handler, handler.OnCoreTick)
    end
  end
  self:UpdateRightMouseHandle()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.bShowCrosshair and 1 or 2, false, true, false, true)
  self:UpdateFOVTipState(true)
end

function c_UMG_Scenario_Dialogue:UnRegisterDragCoreTick()
  if self.DelegateHandle_OnCoreTickHandle then
    if self._dragTickUsesFastTick then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DelegateHandle_OnCoreTickHandle)
    else
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DelegateHandle_OnCoreTickHandle)
    end
    self.DelegateHandle_OnCoreTickHandle = nil
  end
  self._dragTickUsesFastTick = nil
end

function c_UMG_Scenario_Dialogue:FinishBlendOut()
  self:UnRegRightMouse()
  if self._dragHandler and self._dragHandler.bUsePointerDragEvents then
    self._dragHandler:OnReset()
  end
  self._dragHandler = nil
  self:UnRegisterDragCoreTick()
  self:UpdateFOVPanelState()
end

function c_UMG_Scenario_Dialogue:BindEvent_Btn_FOVTouch_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_Btn_FOVTouch_OnPressed - Enter")
  if not (self._dragHandler and self._dragHandler.bEnableMouseRight) or self._dragHandler.bBlendingOut then
    return
  end
  if self.WidgetBP.MobileButton_Zoom and self.WidgetBP.MobileButton_Zoom.Btn_Press then
    self.WidgetBP.MobileButton_Zoom:PlayAnimation(self.WidgetBP.MobileButton_Zoom.Btn_Press)
  end
  if self._dragHandler then
    self._dragHandler:OnRightMouseStart(nil, nil, nil, 2)
  end
end

function c_UMG_Scenario_Dialogue:BindEvent_Btn_FOVTouch_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_Btn_FOVTouch_OnReleased - Enter")
  if self.WidgetBP.MobileButton_Zoom and self.WidgetBP.MobileButton_Zoom.Btn_Release then
    self.WidgetBP.MobileButton_Zoom:PlayAnimation(self.WidgetBP.MobileButton_Zoom.Btn_Release)
  end
  if self._dragHandler then
    self._dragHandler:OnRightMouseEnd(nil, nil, nil, 2)
  end
end

function c_UMG_Scenario_Dialogue:UnRegDrag(bFinishScenario)
  self:UnRegRightMouse()
  if self.WidgetBP.DragSurface_Drag then
    self.WidgetBP.DragSurface_Drag:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.DragSurface_Drag.bDragRequiresPressedMouse = false
  end
  if self.DelegateHandle_OnDrag ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDrag)
    self.DelegateHandle_OnDrag = nil
  end
  if nil ~= self.DelegateHandle_DragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_DragStart)
    self.DelegateHandle_DragStart = nil
  end
  if nil ~= self.DelegateHandle_DragEnd then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_DragEnd)
    self.DelegateHandle_DragEnd = nil
  end
  if nil ~= self._TouchDragStartHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchDragStartHandle)
    self._TouchDragStartHandle = nil
  end
  if nil ~= self._TouchDragEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchDragEndHandle)
    self._TouchDragEndHandle = nil
  end
  if self.WidgetBP.DragSurface_Drag then
    self.WidgetBP.DragSurface_Drag:CancelGamePadInput()
  end
  if self._dragHandler then
    if bFinishScenario then
      self._dragHandler:OnReset()
      self:UnRegisterDragCoreTick()
      self._dragHandler = nil
    else
      self._dragHandler:OnProactiveReset()
    end
  end
  self:UpdateFOVPanelState()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, true, false, true)
  self:UpdateFOVTipState(false)
end

function c_UMG_Scenario_Dialogue:HideDragSurface()
  if self.WidgetBP.DragSurface_Drag then
    self.DragSurfaceVisibility = self.WidgetBP.DragSurface_Drag:GetVisibility()
    self.WidgetBP.DragSurface_Drag:CancelGamePadInput()
    self.WidgetBP.DragSurface_Drag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Dialogue:RestoreDragSurface()
  if self.WidgetBP.DragSurface_Drag then
    self.WidgetBP.DragSurface_Drag:CancelGamePadInput()
    self.WidgetBP.DragSurface_Drag:SetVisibility(self.DragSurfaceVisibility)
    self.DragSurfaceVisibility = UE.ESlateVisibility.Hidden
  end
end

function c_UMG_Scenario_Dialogue:SetLookStickVisible(bLookStickVisible)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.WidgetBP.LookStick then
      if bLookStickVisible then
        self.WidgetBP.LookStick:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self.WidgetBP.LookStick:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue:SetLookStickVisible self.WidgetBP.LookStick is nil")
    end
  end
end

function c_UMG_Scenario_Dialogue:UpdateRightMouseHandle()
  self:UnRegRightMouse()
  self:RegRightMouse()
  self:UpdateFOVPanelState()
end

function c_UMG_Scenario_Dialogue:RegRightMouse()
  if self._dragHandler and self._dragHandler.bEnableMouseRight then
    self.DelegateHandle_OnRightMouseStart = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnRightMouseStartExecute, self._dragHandler, self._dragHandler.OnRightMouseStart)
    self.DelegateHandle_OnRightMouseEnd = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnRightMouseEndExecute, self._dragHandler, self._dragHandler.OnRightMouseEnd)
  end
end

function c_UMG_Scenario_Dialogue:UnRegRightMouse()
  if self._dragHandler then
    if self.DelegateHandle_OnRightMouseStart ~= nil then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnRightMouseStart)
      self.DelegateHandle_OnRightMouseStart = nil
    end
    if nil ~= self.DelegateHandle_OnRightMouseEnd then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnRightMouseEnd)
      self.DelegateHandle_OnRightMouseEnd = nil
    end
  end
end

function c_UMG_Scenario_Dialogue:NotifyCrosshairVisible(bShow)
  if nil == bShow then
    _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue:NotifyCrosshairVisible bShow is nil")
    return
  end
  self.bShowCrosshair = bShow
  self:RefreshBindKeyState()
end

function c_UMG_Scenario_Dialogue:SetSkipState(canSkip, bKeepVisibleWhenDisabled)
  self.canSkip = canSkip
  self.bRequestedSkipVisibleWhenDisabled = true == bKeepVisibleWhenDisabled
  local bEffectiveCanSkip = self.canSkip and not self:IsDynamicSkipBlocked()
  local SkipButton = self.WidgetBP and self.WidgetBP.UMG_Scenario_Skip and self.WidgetBP.UMG_Scenario_Skip.Btn_Skip
  if SkipButton and SkipButton.WBPSetDisableNotHit then
    SkipButton:WBPSetDisableNotHit(not bEffectiveCanSkip)
  end
  local bIsVisible = bEffectiveCanSkip or true == bKeepVisibleWhenDisabled and not self:IsDynamicSkipBlocked()
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Visibility", bIsVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_Dialogue:IsDynamicSkipBlocked()
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.IsDynamicSkipBlocked then
    return ScenarioUISys:IsDynamicSkipBlocked()
  end
  return self.bDynamicSkipBlocked == true
end

function c_UMG_Scenario_Dialogue:CanInteractSkipWidget()
  return self:IsDynamicSkipBlocked() ~= true
end

function c_UMG_Scenario_Dialogue:RefreshSkipWidgetStateByCurrentNode()
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  self:SetSkipState(self.canSkip ~= false, self.bRequestedSkipVisibleWhenDisabled)
  self:SetReviewButtonVisibility(self.ParentSubModule.SubSystems.ScenarioUISys:HasDialogueText())
  if Player and Player.RefreshAutoButtonVisibilityByCurrentNode and type(Player.RefreshAutoButtonVisibilityByCurrentNode) == "function" then
    Player:RefreshAutoButtonVisibilityByCurrentNode()
  end
  if ScenarioSys then
    self:RefreshAutoPlayButtonState(ScenarioSys:GetIsCTypeAutoPlay(), false)
  end
  self:RefreshAutoPlayButtonDisableState()
  self:UpdateRightUpButtonState()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:RefreshSkipWidgetStateByCurrentNode ScenarioInstanceID=%s CurrentNode=%s isAutoPlay=%s, bForbidAutoPlay=%s, bAutoNext=%s, canSkip=%s, bKeepVisibleWhenDisabled=%s", tostring(self.ScenarioInstanceID), tostring(self:GetCurrentScenarioNodeForLog()), tostring(self.isAutoPlay), tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(self.canSkip), tostring(self.bRequestedSkipVisibleWhenDisabled)))
end

function c_UMG_Scenario_Dialogue:SetDynamicSkipBlocked(bBlocked)
  self.bDynamicSkipBlocked = true == bBlocked
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:SetDynamicSkipBlocked bBlocked=%s, canSkip=%s, bKeepVisibleWhenDisabled=%s, isAutoPlay=%s", tostring(self.bDynamicSkipBlocked), tostring(self.canSkip), tostring(self.bRequestedSkipVisibleWhenDisabled), tostring(self.isAutoPlay)))
  if self.bDynamicSkipBlocked then
    self:SetSkipState(self.canSkip ~= false, self.bRequestedSkipVisibleWhenDisabled)
    self:RefreshAutoPlayButtonDisableState()
    self:UpdateRightUpButtonState()
  else
    self:RefreshSkipWidgetStateByCurrentNode()
  end
end

function c_UMG_Scenario_Dialogue:ShowNextLineCanClick()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowNextLineCanClick")
  self.isShowProtect = false
  self.WidgetBP.SPRichTextBlock_Hypertext:SkipToLineEnd()
  self:RefreshNextLineSwitcherState()
end

function c_UMG_Scenario_Dialogue:RefreshNextLineSwitcherState()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  local bNodeProtected = ScenarioUISys and ScenarioUISys:IsNodeProtected()
  self:SetWidgetLuaBindingValue("NextLineSwitcherIndex", bNodeProtected and 1 or 0)
end

function c_UMG_Scenario_Dialogue:OnNodeProtectStateChanged(bNodeProtected)
  if bNodeProtected or not self.EndFlag then
    return
  end
  self:RefreshNextLineSwitcherState()
end

function c_UMG_Scenario_Dialogue:PrepareTypewriterPlayback(HypertextWidget, ConvertedRichText, ContentTime, ContentTimeScale)
  HypertextWidget.DefaultPlayTime = self.IntervalTime
  if not ContentTime or ContentTime <= 0 then
    return false
  end
  if nil == ContentTimeScale then
    ContentTimeScale = 1
  end
  if ContentTimeScale <= 0 then
    return false
  end
  local LetterCount = UE.UKismetStringLibrary.Len(ConvertedRichText)
  if 0 == LetterCount then
    return false
  end
  if self.IntervalTime <= 0 then
    return false
  end
  local PlayTimeBudget = ContentTime / ContentTimeScale - TypewriterFinishMargin
  local AlphaTime = HypertextWidget.AlphaTime
  if PlayTimeBudget <= AlphaTime + TypewriterTimeTolerance then
    return true
  end
  if 1 == LetterCount then
    return false
  end
  local DefaultDuration = (LetterCount - 1) * self.IntervalTime + AlphaTime
  if PlayTimeBudget >= DefaultDuration then
    return false
  end
  local IntervalTime = (PlayTimeBudget - AlphaTime) / (LetterCount - 1)
  if IntervalTime <= 0 then
    return true
  end
  HypertextWidget.DefaultPlayTime = IntervalTime
  return false
end

function c_UMG_Scenario_Dialogue:ShowLine(text, LineID, ContentTime, ContentTimeScale)
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowLine" .. tostring(text))
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowLine - Dialogue widget is unavailable")
    return
  end
  local HypertextWidget = self.WidgetBP.SPRichTextBlock_Hypertext
  if not HypertextWidget or not HypertextWidget:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowLine - Dialogue hypertext is unavailable")
    return
  end
  local Visibility = HypertextWidget:GetVisibility()
  if Visibility == UE.ESlateVisibility.Hidden or Visibility == UE.ESlateVisibility.Collapsed then
    HypertextWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:StopAnimation("_Out")
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local ScenarioTextID = tonumber(text)
  local TransText, ConvertedRichText = self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "DialogueContentSizeSupport", ScenarioTextID)
  if nil == ScenarioTextID or nil == TransText then
    TransText = self.ParentSubModule.SubSystems.ScenarioUISys:GetScenarioTransFormatText(text)
    ConvertedRichText = nil
  end
  if self.needAnimation then
    self:PlayAnimation("_In")
    self.needAnimation = false
  end
  self.EndFlag = true
  if nil == ConvertedRichText then
    ConvertedRichText = _SP.RichTextUtil.TryRichTextConversation(TransText)
  end
  local bShowFullLine = self:PrepareTypewriterPlayback(HypertextWidget, ConvertedRichText, ContentTime, ContentTimeScale)
  HypertextWidget:PlayLine(ConvertedRichText)
  if bShowFullLine then
    HypertextWidget:SkipToLineEnd()
  end
  self:PlayAnimation("FontChange_Start", 0, 1, 0, false)
  self.EndFlag = false
end

function c_UMG_Scenario_Dialogue:ShowSpeaker(speakerID)
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowSpeaker:" .. tostring(speakerID))
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowSpeaker - Dialogue widget is unavailable")
    return
  end
  local NameWidget = self.WidgetBP.Name
  if NameWidget and NameWidget:IsValid() then
    local Visibility = NameWidget:GetVisibility()
    if Visibility == UE.ESlateVisibility.Hidden or Visibility == UE.ESlateVisibility.Collapsed then
      NameWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:ShowSpeaker - Dialogue name is unavailable")
  end
  local speakerId = tonumber(speakerID)
  if 0 == speakerId then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    local playName = "Player"
    if playerInfo then
      playName = playerInfo.role_name
    end
    playName = playName .. self.ColonString
    self:SetWidgetLuaBindingValue("SpeakerNameSizeSupport", playName)
    self:SetWidgetLuaBindingValue("SpeakerName", playName)
  else
    local speakerRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, speakerId)
    if speakerRow then
      local speakerName = self.ParentSubModule.SubSystems.ScenarioUISys:GetGeneralTransFormatText(speakerRow.TextID) .. self.ColonString or ""
      self:SetWidgetLuaBindingValue("SpeakerNameSizeSupport", speakerName)
      self:SetWidgetLuaBindingValue("SpeakerName", speakerName)
    else
      self:SetWidgetLuaBindingValue("SpeakerNameSizeSupport", "")
      self:SetWidgetLuaBindingValue("SpeakerName", "")
      _SP.Logger.LogWarn("speakerId\239\188\154" .. speakerID .. " not in the table ScenarioSpeakerNameConfig")
    end
  end
  self.isShowProtect = true
  self:SetWidgetLuaBindingValue("NextLineSwitcherIndex", 1)
end

function c_UMG_Scenario_Dialogue:ShowLineEnd()
  if self.EndFlag then
    return
  end
  local HasFinishedPlayingLine = self.WidgetBP.SPRichTextBlock_Hypertext:HasFinishedPlayingLine()
  if HasFinishedPlayingLine then
    self:PlayAnimation("FontChange_End", 0, 1, 0, false)
    self:RefreshNextLineSwitcherState()
    self.EndFlag = true
    self.isShowProtect = false
  end
end

function c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked()
  if not self:CanInteractSkipWidget() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked return, dynamic skip block is active.")
    return
  end
  local PhotoModule = self.ParentSubModule:GetOtherSubModule("PhotoModule")
  if not PhotoModule then
    _SP.Logger.LogError("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked photoModule is nil.")
    return
  end
  if not self.bPhotoButtonIsVisible then
    return
  end
  PhotoModule:StartSequencePhoto()
end

function c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked")
  if not self:CanInteractSkipWidget() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked return, dynamic skip block is active.")
    return
  end
  if self.ParentSubModule.SubSystems.ScenarioUISys:IsReviewOpened() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked bIsReviewOpened is true")
    return
  end
  if not self.canSkip then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked return:canSkip is false.")
    return
  end
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
  self.ParentSubModule.SubSystems.ScenarioUISys:OnSkipCurScenarioClick()
end

function c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_AutoPlay_Btn_Click_OnClicked()
  local bCanTriggerAutoButton = self:CanTriggerAutoButton()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_AutoPlay_Btn_Click_OnClicked isAutoPlay=%s, bAutoButtonIsVisible=%s, bForbidAutoPlay=%s, bAutoNext=%s, bCanTriggerAutoButton=%s", tostring(self.isAutoPlay), tostring(self.bAutoButtonIsVisible), tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(bCanTriggerAutoButton)))
  if not bCanTriggerAutoButton then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_AutoPlay_Btn_Click_OnClicked return, auto button can not trigger.")
    return
  end
  local BIsAutoPlay = not self.isAutoPlay
  self:RefreshAutoPlayButtonState(BIsAutoPlay, true)
  self.ParentSubModule.SubSystems.ScenarioUISys:OnAutoBtnIsClicked(BIsAutoPlay)
end

function c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked()
  if not self:CanInteractSkipWidget() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked return, dynamic skip block is active.")
    return
  end
  if self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked bIsSkipPopWindowOpened is true")
    return
  end
  self.ParentSubModule.SubSystems.ScenarioUISys:OnReviewBtnClicked()
end

function c_UMG_Scenario_Dialogue:AutoPlay_Key_OnKeyPressed()
  local bCanTriggerAutoButton = self:CanTriggerAutoButton()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Dialogue:AutoPlay_Key_OnKeyPressed isAutoPlay=%s, bAutoButtonIsVisible=%s, bForbidAutoPlay=%s, bAutoNext=%s, bCanTriggerAutoButton=%s", tostring(self.isAutoPlay), tostring(self.bAutoButtonIsVisible), tostring(self.bForbidAutoPlay), tostring(self.bAutoNext), tostring(bCanTriggerAutoButton)))
  if not bCanTriggerAutoButton then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:AutoPlay_Key_OnKeyPressed return, auto button can not trigger.")
    return
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
  local BIsAutoPlay = not self.isAutoPlay
  self:RefreshAutoPlayButtonState(BIsAutoPlay, true)
  self.ParentSubModule.SubSystems.ScenarioUISys:OnAutoBtnIsClicked(BIsAutoPlay)
end

function c_UMG_Scenario_Dialogue:TryClickNextLine()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:TryClickNextLine")
  self.ParentSubModule.SubSystems.ScenarioUISys:OnNextLineClicked(self.isShowProtect)
end

function c_UMG_Scenario_Dialogue:Next_Button_OnButtonClicked()
  _SP.Logger.Log("[Linc] c_UMG_Scenario_Dialogue:Next_Button_OnButtonClicked")
  _SP.AudioUtil.PlayAudioAt2DSync(14005)
  if self.ParentSubModule.SubSystems.ScenarioUISys:IsInQTE() then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Next_Button_OnButtonClicked return:ScenarioUISys is inQTE")
    return
  end
  local isShowOption = self.ParentSubModule.SubSystems.ScenarioUISys:GetIsShowOption()
  if isShowOption then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Next_Button_OnButtonClicked return:isShowOption is true")
    return
  end
  self:TryClickNextLine()
end

function c_UMG_Scenario_Dialogue:Confirm_Key_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:Confirm_Key_OnKeyPressed")
  local IsSkipPopWindowIsOpened = self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState()
  if IsSkipPopWindowIsOpened then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Confirm_Key_OnKeyPressed return:IsSkipPopWindowIsOpened is true")
    return
  end
  local isShowOption = self.ParentSubModule.SubSystems.ScenarioUISys:GetIsShowOption()
  if isShowOption then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Confirm_Key_OnKeyPressed return:isShowOption is true")
    self.ParentSubModule.SubSystems.ScenarioUISys:OnPressSelectedKey()
    return
  end
  self:TryClickNextLine()
end

function c_UMG_Scenario_Dialogue:Space_Key_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:Space_Key_OnKeyPressed")
  local IsSkipPopWindowIsOpened = self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState()
  if IsSkipPopWindowIsOpened then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Space_Key_OnKeyPressed return:IsSkipPopWindowIsOpened is true")
    return
  end
  local IsReviewPanelOpened = self.ParentSubModule.SubSystems.ScenarioUISys:IsReviewOpened()
  if IsReviewPanelOpened then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Space_Key_OnKeyPressed return:IsReviewOpened is true")
    return
  end
  local isShowOption = self.ParentSubModule.SubSystems.ScenarioUISys:GetIsShowOption()
  if isShowOption then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:Space_Key_OnKeyPressed return:isShowOption is true")
    return
  end
  self:TryClickNextLine()
end

function c_UMG_Scenario_Dialogue:OnMouse0Click()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys or ScenarioUISys:GetIsShowOption() or ScenarioUISys:GetLastMouseCursorState() then
    return
  end
  self:Next_Button_OnButtonClicked()
end

function c_UMG_Scenario_Dialogue:OnHidden()
  if self.nowScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    self:StopAnimation("_Out")
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Hidden)
    self.needAnimation = true
  end
  self:ResetAllWidgetState()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if self.LK_Key_SpaceHandle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_SpaceHandle)
      self.LK_Key_SpaceHandle = nil
    end
    if self.LK_Mouse0_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Mouse0_Handle)
      self.LK_Mouse0_Handle = nil
    end
    if self.LK_Gamepad_RightAxis_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Gamepad_RightAxis_Handle)
      self.LK_Gamepad_RightAxis_Handle = nil
    end
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:UnRegister(self.registId3)
  self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:UnRegister(self.registId4)
  self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:UnRegister(self.registId5)
  self.ParentSubModule.SubSystems.ScenarioUISys.OnNextLineCanClick:UnRegister(self.registId6)
  if self.registId7 then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnNodeProtectStateChangedEvent(self.registId7)
    self.registId7 = nil
  end
  if self.OnPreCurrentNodeStartBindId then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnPreCurrentNodeStartEvent(self.OnPreCurrentNodeStartBindId)
    self.OnPreCurrentNodeStartBindId = nil
  end
  self.ParentSubModule.SubSystems.Dialogue.ShowLineEndEvent:UnBind()
  self:UnRegDrag(true)
end

function c_UMG_Scenario_Dialogue:ResetAllWidgetState()
  local SkipWidget = self.WidgetBP and self.WidgetBP.UMG_Scenario_Skip
  local bHasAutoOut = SkipWidget and SkipWidget.Auto_Out ~= nil
  if SkipWidget and SkipWidget.Auto_Out then
    SkipWidget:PlayAnimation(SkipWidget.Auto_Out)
  end
end

function c_UMG_Scenario_Dialogue:HideCurrentLine()
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:HideCurrentLine")
  local Visibility = self.WidgetBP.TextView:GetVisibility()
  if Visibility == UE.ESlateVisibility.Hidden or Visibility == UE.ESlateVisibility.Collapsed then
    return
  end
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP._Out) then
    return
  end
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

function c_UMG_Scenario_Dialogue:_Out_OnAnimationEnd()
  _SP.Logger.LogFormat("c_UMG_Scenario_Dialogue:_Out_OnAnimationEnd needAnimation=%s curUIStyle=%s", tostring(self.needAnimation), tostring(self.ParentSubModule.SubSystems.ScenarioUISys.curUIStyle[self.nowScenarioType]))
  if not self.needAnimation then
    _SP.Logger.Log("c_UMG_Scenario_Dialogue:_Out_OnAnimationEnd skip, new line is showing")
    return
  end
  self.WidgetBP.SPRichTextBlock_Hypertext:SkipToLineEnd()
  if self.ParentSubModule.SubSystems.ScenarioUISys:UIStyleIsVaild(self.nowScenarioType, 2) then
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_Scenario_Dialogue:SetAutoButtonVisibility(bIsVisible)
  if self.bPhotoButtonIsVisible and bIsVisible then
    return
  end
  self.bAutoButtonIsVisible = bIsVisible
  if bIsVisible then
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP then
    self:RefreshBindKeyState()
  end
end

function c_UMG_Scenario_Dialogue:SetPhotoVisibility(bIsVisible)
  if bIsVisible then
    self:SetAutoButtonVisibility(false)
  end
  self.bPhotoButtonIsVisible = bIsVisible
  self.WidgetBinding.UMG_Scenario_Skip_Btn_Photo_Visibility = self.bPhotoButtonIsVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_Scenario_Dialogue:SetArrowVisibility(bIsVisible)
  _SP.Logger.Log("c_UMG_Scenario_Dialogue:SetArrowVisibility" .. tostring(bIsVisible))
  if bIsVisible then
    if self.WidgetBP.WidgetSwitcher_0 then
      self.WidgetBP.WidgetSwitcher_0:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif self.WidgetBP.WidgetSwitcher_0 then
    self.WidgetBP.WidgetSwitcher_0:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Dialogue:SetReviewButtonVisibility(bIsVisible)
  local ReviewBtnVis = bIsVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Review_Visibility", ReviewBtnVis)
end

function c_UMG_Scenario_Dialogue:OnMouseRightAxis(_, MoveVec)
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:OnMouseMoved(MoveVec)
  end
end

function c_UMG_Scenario_Dialogue:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if false == IsPressed then
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    self:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    self:AutoPlay_Key_OnKeyPressed()
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked()
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:Confirm_Key_OnKeyPressed()
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    self:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked()
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_L and _SP.GameSettingSystem:GetCurrentInputDevice() ~= UE.EHardwareDevicePrimaryType.Gamepad then
    self:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked()
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
    if ScenarioUISys then
      ScenarioUISys:OnMouseMoved(UIInputEvent.AxisValue)
    end
  end
  return true
end

function c_UMG_Scenario_Dialogue:OnInputDeviceChanged()
  if self._dragHandler then
    self._dragHandler:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  end
  self:RefreshBindKeyState()
end

function c_UMG_Scenario_Dialogue:RefreshBindKeyState()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HandleVisiable1", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, true, false, true)
    if self._dragHandler and self._dragHandler.bEnableMouseRight then
      if self.WidgetBP.Panel_Operation and self.WidgetBP.Txt_Operation_Prompt then
        self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Txt_Operation_Prompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1510000320))
      end
      if self.WidgetBP.OperateBar_Handle then
        self.WidgetBP.OperateBar_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      if self.WidgetBP.Panel_Operation then
        self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if self.WidgetBP.OperateBar_Handle then
        self.WidgetBP.OperateBar_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_WBPText", 1000001211)
  elseif 2 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("HandleVisiable1", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.SPRichText_OperateText and not self.OperateTextAssigned then
      self.WidgetBP.SPRichText_OperateText:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
      self.OperateTextAssigned = true
    end
    if self.WidgetBP.Panel_Operation then
      self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self._dragHandler and self.DelegateHandle_OnDrag ~= nil then
      if self.bShowCrosshair and self._dragHandler.bEnableMouseRight then
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, true, false, true)
      elseif not self.bShowCrosshair and self._dragHandler.bEnableMouseRight then
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, true, false, true)
      elseif self.bShowCrosshair and not self._dragHandler.bEnableMouseRight then
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, false, true, false, true)
      else
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, true, false, true)
      end
    else
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, true, false, true)
    end
    if self.WidgetBP.Panel_Operation then
      self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.OperateBar_Handle then
      self.WidgetBP.OperateBar_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_WBPText", 1000001010)
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HandleVisiable1", UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, true, false, true)
    if self.WidgetBP.Panel_Operation then
      self.WidgetBP.Panel_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.OperateBar_Handle then
      self.WidgetBP.OperateBar_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

return c_UMG_Scenario_Dialogue
