local c_UMG_SafeDepositBox_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TOUCH_ITEM_NAMES = {
  [1] = "MobileTouch_Item01",
  [2] = "MobileTouch_Item02",
  [3] = "MobileTouch_Item03",
  [4] = "MobileTouch_Item04"
}

function c_UMG_SafeDepositBox_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Explain02_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Explain01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Direction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text03_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text03_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text03_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text02_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text02_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text02_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text01_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text01_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text01_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WraBox_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SafeDepositBox_MobileTouch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SafeDepositBox_MobileTouch_MobileTouch_Item01_Fx_Image_Frame_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SafeDepositBox_MobileTouch_MobileTouch_Item02_Fx_Image_Frame_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SafeDepositBox_MobileTouch_MobileTouch_Item03_Fx_Image_Frame_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SafeDepositBox_MobileTouch_MobileTouch_Item04_Fx_Image_Frame_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text01_Text_InputPrompt_Text", 1831300004)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text02_Text_InputPrompt_Text", 1831300005)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text03_Text_InputPrompt_Text", 1831300006)
  self:SetWidgetLuaBindingLocalizedText("Text_Explain01_Text", 1831300005)
  self:SetWidgetLuaBindingLocalizedText("Text_Explain02_Text", 1831300004)
  self.WidgetBinding.UMG_InputPrompt_Text01_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_InputPrompt_Text02_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_InputPrompt_Text03_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.MoveDelta = UE.FVector2D(0, 0)
  self.AnimArgs = {}
end

function c_UMG_SafeDepositBox_Main:OnUnInitialize()
end

function c_UMG_SafeDepositBox_Main:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:ProcessUIStyle()
  for Index, _ in ipairs(TOUCH_ITEM_NAMES) do
    self:OnTouchStyleSwitch(Index, false)
  end
  self.BTouching = false
  self.BTouchingIndex = nil
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item01.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item02.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item03.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item04.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
end

function c_UMG_SafeDepositBox_Main:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for Index, _ in ipairs(TOUCH_ITEM_NAMES) do
    self:OnTouchStyleSwitch(Index, false)
  end
  if self.TouchHideTimerHandle then
    for _, Handle in pairs(self.TouchHideTimerHandle) do
      if Handle and self.ViewModel then
        self.ViewModel:ClearTimer(Handle)
      end
    end
    self.TouchHideTimerHandle = {}
  end
  self.BTouching = false
  self.BTouchingIndex = nil
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item01.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item02.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item03.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item04.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
end

function c_UMG_SafeDepositBox_Main:OnInputDeviceChanged(deviceType)
  self.DeviceType = deviceType
  self:ProcessUIStyle()
end

function c_UMG_SafeDepositBox_Main:ProcessUIStyle()
  if 1 == self.DeviceType then
    self.WidgetBinding.WraBox_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_InputPrompt_Text01_UMG_InputPrompt_Txt_Key_Text = "<img id=\"W\"/><img id=\"S\"/>"
    self.WidgetBinding.UMG_InputPrompt_Text02_UMG_InputPrompt_Txt_Key_Text = "<img id=\"A\"/><img id=\"D\"/>"
    self.WidgetBinding.UMG_InputPrompt_Text03_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Escape\"/>"
    self.WidgetBinding.CanvasPanel_Direction_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_SafeDepositBox_MobileTouch_Visibility = UE.ESlateVisibility.Collapsed
    self:PlayAnimation("Common_In")
  elseif 2 == self.DeviceType then
    self.WidgetBinding.WraBox_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_InputPrompt_Text01_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_LeftY\"/><img id=\"GamePad_DPad_UpDown\"/>"
    self.WidgetBinding.UMG_InputPrompt_Text02_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_LeftX\"/><img id=\"GamePad_DPad_LeftRight\"/>"
    self.WidgetBinding.UMG_InputPrompt_Text03_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_FaceButton_Right\"/>"
    self.WidgetBinding.CanvasPanel_Direction_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_SafeDepositBox_MobileTouch_Visibility = UE.ESlateVisibility.Collapsed
    self:PlayAnimation("Common_In")
  elseif 3 == self.DeviceType then
    self.WidgetBinding.WraBox_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CanvasPanel_Direction_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_SafeDepositBox_MobileTouch_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item01.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
    self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item02.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
    self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item03.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
    self.WidgetBP.UMG_SafeDepositBox_MobileTouch.MobileTouch_Item04.Fx_Image_Frame_Pressed_Glow:SetRenderOpacity(0)
  end
end

function c_UMG_SafeDepositBox_Main:BindEvent_UMG_DirectionItem01_Btn_ClickArea_OnClicked()
  self:_ProcessLeft()
end

function c_UMG_SafeDepositBox_Main:BindEvent_UMG_DirectionItem02_Btn_ClickArea_OnClicked()
  self:_ProcessRight()
end

function c_UMG_SafeDepositBox_Main:BindEvent_UMG_DirectionItem03_Btn_ClickArea_OnClicked()
  self:_ProcessUp()
end

function c_UMG_SafeDepositBox_Main:BindEvent_UMG_DirectionItem04_Btn_ClickArea_OnClicked()
  self:_ProcessDown()
end

function c_UMG_SafeDepositBox_Main:_ProcessUp()
  self.MoveDelta.X = 0
  self.MoveDelta.Y = 1
  self.ParentSubModule:MoveKeyDelta(self.MoveDelta, false)
end

function c_UMG_SafeDepositBox_Main:_ProcessDown()
  self.MoveDelta.X = 0
  self.MoveDelta.Y = -1
  self.ParentSubModule:MoveKeyDelta(self.MoveDelta, false)
end

function c_UMG_SafeDepositBox_Main:_ProcessLeft()
  self.MoveDelta.X = -1
  self.MoveDelta.Y = 0
  self.ParentSubModule:MoveKeyDelta(self.MoveDelta, false)
end

function c_UMG_SafeDepositBox_Main:_ProcessRight()
  self.MoveDelta.X = 1
  self.MoveDelta.Y = 0
  self.ParentSubModule:MoveKeyDelta(self.MoveDelta, false)
end

function c_UMG_SafeDepositBox_Main:ExitUI()
  self.ParentSubModule:ExitSafeView()
end

function c_UMG_SafeDepositBox_Main:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:ExitUI()
end

function c_UMG_SafeDepositBox_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if 1 == self.DeviceType then
      if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        self.ParentSubModule:MoveKeyDelta(UIInputEvent.AxisValue, false)
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
        self:ExitUI()
      end
    elseif 2 == self.DeviceType then
      if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Top or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Top then
        self:_ProcessUp()
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Bottom or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Bottom then
        self:_ProcessDown()
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Left or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Left then
        self:_ProcessLeft()
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Right or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Right then
        self:_ProcessRight()
      end
    end
  end
  return false
end

function c_UMG_SafeDepositBox_Main:GetTouchItem(Index)
  return self.WidgetBP.UMG_SafeDepositBox_MobileTouch[TOUCH_ITEM_NAMES[Index]]
end

function c_UMG_SafeDepositBox_Main:OnTouchStyleSwitch(Index, IsShow)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:OnTouchStyleSwitch %d IsShow %s", Index, tostring(IsShow))
  local TouchItem = self:GetTouchItem(Index)
  if not TouchItem then
    _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:OnTouchStyleSwitch %s TouchItem is nil", tostring(Index))
    return
  end
  TouchItem.Image_Frame:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  TouchItem.Fx_Image_Frame_Glow:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_SafeDepositBox_Main:TouchHideHandle(Index)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:TouchHideHandle %d self.bIsShow %s", Index, tostring(self.bIsShow))
  if self.bIsShow ~= true then
    return
  end
  self:OnTouchStyleSwitch(Index, false)
end

function c_UMG_SafeDepositBox_Main:HandleTouchStarted(Index, TouchInfo)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchStarted %d", Index)
  if self.BTouching then
    _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchStarted Index:%s self.BTouchingIndex:%s BTouching is true ", tostring(Index), tostring(self.BTouchingIndex))
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  local TouchItem = self:GetTouchItem(Index)
  if not TouchItem then
    _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchStarted %s TouchItem is nil", tostring(Index))
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  local TargetGeometry = TouchItem.CanvasPanel_Frame:GetTickSpaceGeometry()
  if UE.USlateBlueprintLibrary.IsUnderLocation(TargetGeometry, TouchInfo.CurrentStayPos) then
    self.ParentSubModule:OnMobileDialPressed(Index)
    self.AnimArgs.WidgetBP = TouchItem
    self.AnimArgs.AnimationName = "Pressed_In"
    self:PlayUserWidgetAnimation(self.AnimArgs)
    self.CanTouchDrags[Index] = true
    if self.TouchHideTimerHandle[Index] and self.ViewModel then
      self.ViewModel:ClearTimer(self.TouchHideTimerHandle[Index])
      self.TouchHideTimerHandle[Index] = nil
    end
    self.BTouching = true
    self.BTouchingIndex = Index
    self:OnTouchStyleSwitch(Index, true)
    return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
  end
  self.CanTouchDrags[Index] = false
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_SafeDepositBox_Main:HandleTouchMoved(Index, TouchInfo)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchMoved %d", Index)
  if not self.CanTouchDrags[Index] then
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  local TouchItem = self:GetTouchItem(Index)
  if not TouchItem then
    _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchMoved %s TouchItem is nil", tostring(Index))
    return
  end
  local TargetGeometry = TouchItem.CanvasPanel_Frame:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(TargetGeometry, TouchInfo.CurrentStayPos) then
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(TargetGeometry, TouchInfo.CurrentStayPos)
  local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(TargetGeometry, TouchInfo.LastStayPos)
  local MouseOffset = LocalPos - LocalLastPos
  local Delta = math.abs(MouseOffset.Y)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchMoved Delta %s", tostring(Delta))
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchMoved self.MinMoveDist %s", tostring(self.MinMoveDist))
  if Delta > self.MinMoveDist then
    self.MoveDelta.X = 0
    self.MoveDelta.Y = MouseOffset.Y > 0 and -1 or 1
    self.ParentSubModule:MobileMoveKeyDelta(self.MoveDelta, false)
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_SafeDepositBox_Main:HandleTouchEnded(Index, TouchInfo)
  _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchEnded %d", Index)
  if self.BTouchingIndex == Index then
    self.BTouchingIndex = nil
    self.BTouching = false
  end
  self.CanTouchDrags[Index] = false
  local TouchItem = self:GetTouchItem(Index)
  if not TouchItem then
    _SP.Logger.LogFormat("c_UMG_SafeDepositBox_Main:HandleTouchEnded %s TouchItem is nil", tostring(Index))
    return
  end
  self.AnimArgs.WidgetBP = TouchItem
  self.AnimArgs.AnimationName = "Pressed_Out"
  self:PlayUserWidgetAnimation(self.AnimArgs)
  if self.TouchHideTimerHandle[Index] and self.ViewModel then
    self.ViewModel:ClearTimer(self.TouchHideTimerHandle[Index])
    self.TouchHideTimerHandle[Index] = nil
  end
  self.TouchHideTimerHandle[Index] = self.ViewModel:StartTimer_Callback(self.TouchFrameHideTime, self, self.TouchHideHandle, {Index})
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_SafeDepositBox_Main:OnTouchStarted1(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchStarted(1, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchStarted2(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchStarted(2, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchStarted3(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchStarted(3, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchStarted4(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchStarted(4, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchMoved1(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchMoved(1, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchMoved2(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchMoved(2, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchMoved3(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchMoved(3, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchMoved4(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchMoved(4, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchEnded1(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchEnded(1, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchEnded2(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchEnded(2, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchEnded3(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchEnded(3, TouchInfo)
end

function c_UMG_SafeDepositBox_Main:OnTouchEnded4(DelegateID, TouchInfo, TouchPos)
  return self:HandleTouchEnded(4, TouchInfo)
end

return c_UMG_SafeDepositBox_Main
