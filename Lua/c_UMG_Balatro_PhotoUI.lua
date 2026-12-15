local c_UMG_Balatro_PhotoUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DirectionWidgetNames = {
  "Direction_Top",
  "Direction_Right",
  "Direction_Bottom",
  "Direction_Left"
}

function c_UMG_Balatro_PhotoUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PhonePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  if not self.LogicDriver then
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:OnInitialize Can not get LogicDriver")
  end
  self._WaveValue = UE.FVector2D(0, 0)
  self._WaveScale = self.ParentSubModule.SubModuleConfig.PhotoUICameraWaveScale or 1.0
  self._bDragging = false
  self._bRightPressing = false
  self._bZoomPressing = false
  self.longPressBtns = nil
end

function c_UMG_Balatro_PhotoUI:OnUnInitialize()
  self:_ResetRuntimeState(true)
end

function c_UMG_Balatro_PhotoUI:OnShow()
  if not self.LogicDriver then
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:OnShow LogicDriver is nil, camera control disabled")
  end
  self:_ResetRuntimeState(false)
  local SMC = self.ParentSubModule.SubModuleConfig
  self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.PCPanel_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.PhonePanel_Visibility = UE.ESlateVisibility.Collapsed
  self:_UniFallViewBind("UniFallView_Operation_NormalCamera", SMC.BalatroPhotoPrompt)
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Balatro_PhotoUI:OnHidden()
  local DelegateEntry = _SP.DelegateEntry
  if self._TouchEventBindID1 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID1)
    self._TouchEventBindID1 = nil
  end
  if self._TouchEventBindID2 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID2)
    self._TouchEventBindID2 = nil
  end
  if self._TouchEventBindID3 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID3)
    self._TouchEventBindID3 = nil
  end
  if self._TouchEventBindID4 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID4)
    self._TouchEventBindID4 = nil
  end
  if self._PhoneTouchEventBindID1 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID1)
    self._PhoneTouchEventBindID1 = nil
  end
  if self._PhoneTouchEventBindID2 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID2)
    self._PhoneTouchEventBindID2 = nil
  end
  if self._PhoneTouchEventBindID3 then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID3)
    self._PhoneTouchEventBindID3 = nil
  end
  if self._OperationEntryInitHandle then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._OperationEntryInitHandle)
    self._OperationEntryInitHandle = nil
  end
  if self._OperationEntryReleaseHandle then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._OperationEntryReleaseHandle)
    self._OperationEntryReleaseHandle = nil
  end
  if self._ZoomPressHandle then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._ZoomPressHandle)
    self._ZoomPressHandle = nil
  end
  if self._ZoomReleaseHandle then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._ZoomReleaseHandle)
    self._ZoomReleaseHandle = nil
  end
  if self._ZoomClickedHandle then
    DelegateEntry:UnRegisterCppMulticastDelegate(self._ZoomClickedHandle)
    self._ZoomClickedHandle = nil
  end
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self._bZoomPressing then
    self:OnZoomReleased()
  end
  self:_ReleaseMoveKey()
  self:_StopPhoneMove()
  if self.UILongPresser then
    self.UILongPresser:UnInit()
    self.UILongPresser = nil
  end
  self:_ResetRuntimeState(false)
end

function c_UMG_Balatro_PhotoUI:_ResetRuntimeState(bDestroy)
  self._bDragging = false
  self._bRightPressing = false
  self._bZoomPressing = false
  self._bPhoneMovePressing = false
  self._CanPhoneTouchDrag = false
  self._ABS_Origin = false
  self._ABS_Old = false
  self._APressed = false
  self._APhotoHide = false
  self._BS_Old = 0
  self.TouchInfo = nil
  self._WheelCenterAbsolutePos = nil
  self._PhoneShutterRadius = 0.0
  self._PhoneFoundDirectionCount = 0
  self._bPhoneMoveLogged = false
  self:_ClearCameraWave()
  if bDestroy then
    self.LogicDriver = nil
    self._WaveValue = nil
    self._WaveScale = nil
    self._PromptList = nil
  end
end

function c_UMG_Balatro_PhotoUI:OnItemLongPress()
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetFOVZoomMouseHold(true)
  end
  self.WidgetBP.Image_Over:SetVisibility(UE.ESlateVisibility.Visible)
end

function c_UMG_Balatro_PhotoUI:_UniFallViewBind(ViewName, PromptList)
  local View = self.WidgetBP and self.WidgetBP[ViewName]
  if not View then
    _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI:_UniFallViewBind %s not in WidgetBP", ViewName)
    return
  end
  if not PromptList or 0 == #PromptList then
    _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI:_UniFallViewBind PromptList is empty, ViewName: %s", ViewName)
    return
  end
  self._PromptList = PromptList
  self._OperationEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(View.BP_OnEntryInitialized, self, self.OnOperationEntryInitialized)
  self._OperationEntryReleaseHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(View.BP_OnEntryReleased, self, self.OnOperationEntryReleased)
  View:BP_SetListItems(#PromptList)
end

function c_UMG_Balatro_PhotoUI:_BindZoomButtons()
  local Slider = self.WidgetBP and self.WidgetBP.UMG_Common_Slider_ChangeScale_Hor
  local BtnAdd = Slider and Slider.Btn_Add
  if not BtnAdd then
    _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI:_BindZoomButtons UMG_Common_Slider_ChangeScale_Hor.Btn_Add not found, zoom disabled")
    return
  end
  if BtnAdd.OnPressed then
    self._ZoomPressHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BtnAdd.OnPressed, self, self.OnZoomPressed)
    self._ZoomReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BtnAdd.OnReleased, self, self.OnZoomReleased)
  else
    _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI:_BindZoomButtons Btn_Add has no OnPressed/OnReleased, use Clicked fallback")
    self._ZoomClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BtnAdd.ButtonClickedEvent, self, self.OnZoomClicked)
  end
end

function c_UMG_Balatro_PhotoUI:_FindWidget(Name)
  local WidgetBP = self.WidgetBP
  if not WidgetBP then
    return nil
  end
  local ok, Widget = pcall(function()
    return WidgetBP[Name]
  end)
  if not ok then
    Widget = nil
  end
  if not Widget and WidgetBP.GetWidgetFromName then
    local okGet, Found = pcall(WidgetBP.GetWidgetFromName, WidgetBP, Name)
    if okGet then
      Widget = Found
    end
  end
  if not Widget then
    local Finder = UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.FindWidgetByName
    if type(Finder) == "function" then
      local okFind, Found = pcall(Finder, WidgetBP, Name)
      if okFind then
        Widget = Found
      end
    end
  end
  return Widget
end

function c_UMG_Balatro_PhotoUI:OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  local PromptView = self.WidgetBP and self.WidgetBP.UniFallView_Operation_NormalCamera
  if PromptView then
    local bShow = 1 == DeviceType
    PromptView:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if 2 == DeviceType then
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000001026)
  elseif 1 == DeviceType then
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000001217)
  elseif 3 == DeviceType then
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_PhotoUI:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  if TouchInfo and TouchInfo.InputKey == "RightMouseButton" then
    _SP.Logger.LogWarn("[BalatroPhotoUI] RightMouse DOWN (touch)")
    self._bRightPressing = true
    if self.LogicDriver then
      self.LogicDriver:Dealer_SetFOVZoomMouseHold(true)
    end
    return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
  end
  local Geometry = self.WidgetBP.UMG_Common_Frame_Panel_47:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchPos) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._bDragging = true
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_Balatro_PhotoUI:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if not self._bDragging then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local Geometry = self.WidgetBP.UMG_Common_Frame_Panel_47:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
  local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.LastStayPos)
  local Offset = LocalPos - LocalLastPos
  self:_AddCameraWave(Offset)
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Balatro_PhotoUI:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  if self._bRightPressing then
    _SP.Logger.LogWarn("[BalatroPhotoUI] RightMouse UP (touch)")
    self._bRightPressing = false
    if self.LogicDriver then
      _SP.Logger.LogWarn("[BalatroPhotoUI] Dealer_ReleaseZoomMouseHold")
      self.LogicDriver:Dealer_ReleaseZoomHold()
    end
    return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
  end
  if not self._bDragging then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._bDragging = false
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_Balatro_PhotoUI:_AddCameraWave(Offset)
  if not self.LogicDriver then
    return
  end
  local Scale = self._WaveScale or 1.0
  self._WaveValue.X = self._WaveValue.X + Offset.X * Scale
  self._WaveValue.Y = self._WaveValue.Y + Offset.Y * Scale
  self.LogicDriver:Dealer_SetCameraWave(self._WaveValue)
end

function c_UMG_Balatro_PhotoUI:_ClearCameraWave()
  if not self._WaveValue then
    return
  end
  self._WaveValue.X = 0
  self._WaveValue.Y = 0
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetCameraWave(self._WaveValue)
  end
end

function c_UMG_Balatro_PhotoUI:OnTouchGesture(DelegateID, KeyName, Value)
  if "Gesture_Pinch" ~= KeyName then
    return
  end
  if Value > 1.0 then
    self:OnZoomPressed()
  else
    self:OnZoomReleased()
  end
end

function c_UMG_Balatro_PhotoUI:OnZoomPressed()
  if self._bZoomPressing then
    return
  end
  self._bZoomPressing = true
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetFOVZoomExternalHold(true)
  end
end

function c_UMG_Balatro_PhotoUI:OnZoomReleased()
  if not self._bZoomPressing then
    return
  end
  self._bZoomPressing = false
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetFOVZoomExternalHold(false)
  end
end

function c_UMG_Balatro_PhotoUI:OnZoomClicked()
  self:OnZoomPressed()
  self:OnZoomReleased()
end

function c_UMG_Balatro_PhotoUI:_SetMoveAxisInput(AxisValue)
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetMoveAxis(AxisValue)
  end
end

function c_UMG_Balatro_PhotoUI:_ReleaseMoveKey()
  if self.LogicDriver then
    self.LogicDriver:Dealer_ResetMoveInput()
  end
end

function c_UMG_Balatro_PhotoUI:_BindPhoneTouchPanel()
  local PanelName = "TouchEventPanel"
  local Panel = self:_FindWidget(PanelName)
  if not Panel then
    PanelName = "TouchEventWidget"
    Panel = self:_FindWidget(PanelName)
  end
  if not Panel then
    _SP.Logger.LogError("[BalatroPhotoUI][MOBILE] no touch panel found (TouchEventPanel / TouchEventWidget), phone direction wheel disabled")
    return
  end
  local Visibility = Panel.GetVisibility and Panel:GetVisibility() or nil
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] touch panel=%s Visibility=%s", PanelName, tostring(Visibility))
  if nil ~= Visibility and Visibility ~= UE.ESlateVisibility.Visible and Panel.SetVisibility then
    _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] touch panel is not Visible, force SetVisibility(Visible)")
    Panel:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self._PhoneTouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(Panel.OnTouchedStart, self, self.OnPhoneTouchStarted)
  self._PhoneTouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(Panel.OnTouchedMove, self, self.OnPhoneBtnTouchMoved)
  self._PhoneTouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(Panel.OnTouchedEnd, self, self.OnPhoneBtnTouchEnded)
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] phone touch delegates bound: %s / %s / %s", tostring(self._PhoneTouchEventBindID1), tostring(self._PhoneTouchEventBindID2), tostring(self._PhoneTouchEventBindID3))
  local FoundNames = {}
  for _, Name in ipairs({
    "Photo_Phone",
    "Image_Photo_Normal",
    "Overlay_Line_Normal",
    "Overlay_Line_Pressed",
    "Direction_Top",
    "Direction_Right",
    "Direction_Bottom",
    "Direction_Left"
  }) do
    if self:_FindWidget(Name) then
      FoundNames[#FoundNames + 1] = Name
    end
  end
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] wheel widgets found: %s", table.concat(FoundNames, ","))
end

function c_UMG_Balatro_PhotoUI:_GetPhoneShutterWidget()
  return self:_FindWidget("Image_Photo_Normal") or self:_FindWidget("Overlay_Line_Normal") or self:_FindWidget("Overlay_Line_Pressed")
end

function c_UMG_Balatro_PhotoUI:_GetWidgetCenterAbsolute(Widget)
  if not Widget then
    return nil
  end
  local ok, Center = pcall(function()
    local Geometry = Widget:GetTickSpaceGeometry()
    local TopLeft = UE.USlateBlueprintLibrary.GetLocalTopLeft(Geometry)
    local Size = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
    return UE.USlateBlueprintLibrary.LocalToAbsolute(Geometry, (TopLeft + Size) / 2)
  end)
  if ok then
    return Center
  end
  return nil
end

function c_UMG_Balatro_PhotoUI:_RefreshWheelCenterAbsolutePos()
  local Centers = {}
  self._PhoneFoundDirectionCount = 0
  for _, Name in ipairs(DirectionWidgetNames) do
    local Center = self:_GetWidgetCenterAbsolute(self:_FindWidget(Name))
    if Center then
      Centers[#Centers + 1] = Center
      self._PhoneFoundDirectionCount = self._PhoneFoundDirectionCount + 1
    end
  end
  local WheelCenter
  if #Centers > 0 then
    local SX, SY = 0, 0
    for _, C in ipairs(Centers) do
      SX = SX + C.X
      SY = SY + C.Y
    end
    local CX, CY = SX / #Centers, SY / #Centers
    WheelCenter = UE.FVector2D(CX, CY)
    local SumDist = 0.0
    for _, C in ipairs(Centers) do
      local DX, DY = C.X - CX, C.Y - CY
      SumDist = SumDist + math.sqrt(DX * DX + DY * DY)
    end
    self._PhoneShutterRadius = math.max(SumDist / #Centers * 0.5, 1)
  else
    local Fallback = self:_GetPhoneShutterWidget() or self:_FindWidget("Photo_Phone") or self:_FindWidget("TouchEventPanel") or self:_FindWidget("TouchEventWidget")
    WheelCenter = self:_GetWidgetCenterAbsolute(Fallback)
    self._PhoneShutterRadius = 0.0
  end
  self._WheelCenterAbsolutePos = WheelCenter
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] wheel center=(%s,%s) radius=%s directionWidgets=%s", tostring(WheelCenter and WheelCenter.X), tostring(WheelCenter and WheelCenter.Y), tostring(self._PhoneShutterRadius), tostring(self._PhoneFoundDirectionCount))
end

function c_UMG_Balatro_PhotoUI:_IsUnderPhoneShutter(AbsolutePos)
  if not AbsolutePos then
    return false
  end
  local Center = self._WheelCenterAbsolutePos
  local Radius = self._PhoneShutterRadius or 0
  if Center and Radius > 0 and Center.X and AbsolutePos.X then
    local DX = AbsolutePos.X - Center.X
    local DY = AbsolutePos.Y - Center.Y
    return DX * DX + DY * DY <= Radius * Radius
  end
  local Widget = self:_GetPhoneShutterWidget()
  if not Widget then
    return false
  end
  return UE.USlateBlueprintLibrary.IsUnderLocation(Widget:GetTickSpaceGeometry(), AbsolutePos)
end

function c_UMG_Balatro_PhotoUI:_IsUnderPhoneResponseArea(AbsolutePos)
  if not AbsolutePos then
    return false, "nilPos"
  end
  if self:_IsUnderPhoneShutter(AbsolutePos) then
    return true, "A"
  end
  for _, Name in ipairs(DirectionWidgetNames) do
    local W = self:_FindWidget(Name)
    if W and UE.USlateBlueprintLibrary.IsUnderLocation(W:GetTickSpaceGeometry(), AbsolutePos) then
      return true, Name
    end
  end
  for _, Name in ipairs({
    "Overlay_Line_Normal",
    "Overlay_Line_Pressed",
    "Image_Photo_Normal",
    "Photo_Phone"
  }) do
    local W = self:_FindWidget(Name)
    if W and UE.USlateBlueprintLibrary.IsUnderLocation(W:GetTickSpaceGeometry(), AbsolutePos) then
      return true, Name .. "(fill)"
    end
  end
  if 0 == (self._PhoneFoundDirectionCount or 0) then
    for _, Name in ipairs({
      "TouchEventPanel",
      "TouchEventWidget"
    }) do
      local W = self:_FindWidget(Name)
      if W and UE.USlateBlueprintLibrary.IsUnderLocation(W:GetTickSpaceGeometry(), AbsolutePos) then
        return true, Name .. "(fallback)"
      end
    end
  end
  return false, "none"
end

function c_UMG_Balatro_PhotoUI:_OnGetDirection(TouchInfo)
  local Center = self._WheelCenterAbsolutePos
  if not (Center and TouchInfo) or not TouchInfo.CurrentStayPos then
    return nil
  end
  local DirX = TouchInfo.CurrentStayPos.X - Center.X
  local DirY = TouchInfo.CurrentStayPos.Y - Center.Y
  local AngleInRadians = UE.UKismetMathLibrary.Atan2(-DirY, DirX)
  local HandleAngle = 90 - UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
  local SMC = self.ParentSubModule.SubModuleConfig
  if HandleAngle > SMC.TopOpenInterval and HandleAngle <= SMC.TopClosedInterval then
    return SMC.EnumPhotoDirection.Top
  elseif HandleAngle > SMC.RightOpenInterval and HandleAngle <= SMC.RightClosedInterval then
    return SMC.EnumPhotoDirection.Right
  elseif HandleAngle > SMC.BottomOpenInterval and HandleAngle <= SMC.BottomClosedInterval then
    return SMC.EnumPhotoDirection.Bottom
  end
  return SMC.EnumPhotoDirection.Left
end

function c_UMG_Balatro_PhotoUI:_GetDirectionVector(Direction)
  if not Direction then
    return nil
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  if Direction == SMC.EnumPhotoDirection.Top then
    return SMC.TopVector
  elseif Direction == SMC.EnumPhotoDirection.Right then
    return SMC.RightVector
  elseif Direction == SMC.EnumPhotoDirection.Bottom then
    return SMC.BottomVector
  elseif Direction == SMC.EnumPhotoDirection.Left then
    return SMC.LeftVector
  end
  return nil
end

function c_UMG_Balatro_PhotoUI:_SetShutterPressed(bPressed)
  local Normal = self:_FindWidget("Overlay_Line_Normal")
  local Pressed = self:_FindWidget("Overlay_Line_Pressed")
  if Normal then
    Normal:SetVisibility(bPressed and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if Pressed then
    Pressed:SetVisibility(bPressed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_PhotoUI:_SetShutterHidden(bHidden)
  if not bHidden then
    self:_SetShutterPressed(self._APressed == true)
    return
  end
  local Normal = self:_FindWidget("Overlay_Line_Normal")
  local Pressed = self:_FindWidget("Overlay_Line_Pressed")
  if Normal then
    Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Pressed then
    Pressed:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_PhotoUI:_PlayDirectionPressedAnim(Widget)
  if not Widget then
    _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] play Pressed failed: direction widget is nil")
    return false
  end
  self:StopUserWidgetAnimation(Widget, "Pressed")
  self:StopUserWidgetAnimation(Widget, "Unpressed")
  local args = {WidgetBP = Widget, AnimationName = "Pressed"}
  local bSuccess = self:PlayUserWidgetAnimation(args)
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] play Pressed anim ret=%s widget=%s", tostring(bSuccess), tostring(Widget))
  return bSuccess
end

function c_UMG_Balatro_PhotoUI:_PlayDirectionUnpressedAnim(Widget)
  if not Widget then
    _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] play Unpressed failed: direction widget is nil")
    return false
  end
  self:StopUserWidgetAnimation(Widget, "Pressed")
  self:StopUserWidgetAnimation(Widget, "Unpressed")
  local args = {WidgetBP = Widget, AnimationName = "Unpressed"}
  local bSuccess = self:PlayUserWidgetAnimation(args)
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] play Unpressed anim ret=%s widget=%s", tostring(bSuccess), tostring(Widget))
  return bSuccess
end

function c_UMG_Balatro_PhotoUI:_PlayDirectionPressedAnimByDirection(Direction)
  if not Direction then
    return
  end
  if Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top then
    self:_PlayDirectionPressedAnim(self:_FindWidget("Direction_Top"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right then
    self:_PlayDirectionPressedAnim(self:_FindWidget("Direction_Right"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom then
    self:_PlayDirectionPressedAnim(self:_FindWidget("Direction_Bottom"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left then
    self:_PlayDirectionPressedAnim(self:_FindWidget("Direction_Left"))
  else
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:_PlayDirectionPressedAnimByDirection Direction Error! Direction: %s", Direction)
  end
end

function c_UMG_Balatro_PhotoUI:_PlayDirectionUnPressedAnimByDirection(Direction)
  if not Direction then
    return
  end
  if Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top then
    self:_PlayDirectionUnpressedAnim(self:_FindWidget("Direction_Top"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right then
    self:_PlayDirectionUnpressedAnim(self:_FindWidget("Direction_Right"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom then
    self:_PlayDirectionUnpressedAnim(self:_FindWidget("Direction_Bottom"))
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left then
    self:_PlayDirectionUnpressedAnim(self:_FindWidget("Direction_Left"))
  else
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:_PlayDirectionUnPressedAnimByDirection Direction Error! Direction: %s", Direction)
  end
end

function c_UMG_Balatro_PhotoUI:_StartPhoneMove(Vector)
  if not Vector or self._bPhoneMovePressing then
    return
  end
  self._bPhoneMovePressing = true
  self._bPhoneMoveLogged = false
  self:_SetMoveAxisInput(Vector)
end

function c_UMG_Balatro_PhotoUI:_StopPhoneMove()
  if not self._bPhoneMovePressing then
    return
  end
  self._bPhoneMovePressing = false
  self:_SetMoveAxisInput(nil)
  self:_ReleaseMoveKey()
end

function c_UMG_Balatro_PhotoUI:_OnCameraMovedProcess()
  local TouchInfo = self.TouchInfo
  if not TouchInfo then
    if self.UILongPresser then
      self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
    end
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:_OnCameraMovedProcess TouchInfo is nil!")
    return
  end
  if not self.LogicDriver then
    return
  end
  if self:_IsUnderPhoneShutter(TouchInfo.CurrentStayPos) then
    self:_StopPhoneMove()
    return
  end
  local bHit = self:_IsUnderPhoneResponseArea(TouchInfo.CurrentStayPos)
  if not bHit then
    self:_StopPhoneMove()
    return
  end
  local Direction = self:_OnGetDirection(TouchInfo)
  local Vector = self:_GetDirectionVector(Direction)
  if not Vector then
    self:_StopPhoneMove()
    return
  end
  if not self._bPhoneMovePressing then
    self:_StartPhoneMove(Vector)
  else
    self:_SetMoveAxisInput(Vector)
  end
  if not self._bPhoneMoveLogged then
    self._bPhoneMoveLogged = true
    _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] camera move start dir=%s vec=(%s,%s)", tostring(Direction), tostring(Vector.X), tostring(Vector.Y))
  end
end

function c_UMG_Balatro_PhotoUI:_ClearPhoneTouchState()
  if self._BS_Old and 0 ~= self._BS_Old then
    self:_PlayDirectionUnPressedAnimByDirection(self._BS_Old)
  end
  self._BS_Old = 0
  self:_StopPhoneMove()
  if self._APressed then
    self:_SetShutterPressed(false)
    self._APressed = false
  end
  if self._APhotoHide then
    self:_SetShutterHidden(false)
    self._APhotoHide = false
  end
  self._ABS_Origin = false
  self._ABS_Old = false
  self._CanPhoneTouchDrag = false
  self.TouchInfo = nil
  if self.UILongPresser then
    self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
  end
end

function c_UMG_Balatro_PhotoUI:OnPhoneTouchStarted(DelegateID, TouchInfo, TouchPos)
  local Pos = TouchInfo and TouchInfo.CurrentStayPos or TouchPos
  self:_RefreshWheelCenterAbsolutePos()
  local bHit, HitSource = self:_IsUnderPhoneResponseArea(Pos)
  local bUnderShutter = self:_IsUnderPhoneShutter(Pos)
  if not bHit then
    _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] touch START miss=%s pos=(%s,%s)", tostring(HitSource), tostring(Pos and Pos.X), tostring(Pos and Pos.Y))
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._CanPhoneTouchDrag = true
  self._ABS_Origin = bUnderShutter
  self._ABS_Old = bUnderShutter
  self._APressed = false
  self._APhotoHide = false
  if bUnderShutter then
    self:_SetShutterPressed(true)
    self._APressed = true
    self._BS_Old = 0
  else
    self:_SetShutterHidden(true)
    self._APhotoHide = true
    self._BS_Old = self:_OnGetDirection(TouchInfo)
    self:_PlayDirectionPressedAnimByDirection(self._BS_Old)
  end
  self.TouchInfo = TouchInfo
  if self.UILongPresser then
    self.UILongPresser:EnableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
  end
  _SP.Logger.LogWarn("[BalatroPhotoUI][MOBILE] touch START hit=%s A=%s dir=%s longPresser=%s", tostring(HitSource), tostring(bUnderShutter), tostring(self._BS_Old), tostring(self.UILongPresser ~= nil))
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_Balatro_PhotoUI:OnPhoneBtnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if self._CanPhoneTouchDrag then
    if self:_IsUnderPhoneResponseArea(TouchInfo and TouchInfo.CurrentStayPos) then
      local _ABS_New = self:_IsUnderPhoneShutter(TouchInfo.CurrentStayPos)
      local _BS_New = self:_OnGetDirection(TouchInfo)
      if self._ABS_Old then
        if _ABS_New then
          self._BS_Old = 0
        else
          if self._APressed then
            self:_SetShutterPressed(false)
            self._APressed = false
          end
          if not self._APhotoHide then
            self:_SetShutterHidden(true)
            self._APhotoHide = true
          end
          self._BS_Old = _BS_New
          self:_PlayDirectionPressedAnimByDirection(self._BS_Old)
        end
      elseif _ABS_New then
        self:_PlayDirectionUnPressedAnimByDirection(self._BS_Old)
      elseif self._BS_Old ~= _BS_New then
        self:_PlayDirectionUnPressedAnimByDirection(self._BS_Old)
        self._BS_Old = _BS_New
        self:_PlayDirectionPressedAnimByDirection(self._BS_Old)
      end
      self._ABS_Old = _ABS_New
      self.TouchInfo = TouchInfo
    else
      self:_ClearPhoneTouchState()
    end
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Balatro_PhotoUI:OnPhoneBtnTouchEnded(DelegateID, TouchInfo, TouchPos)
  if self.UILongPresser then
    self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
  end
  self:_StopPhoneMove()
  if self._CanPhoneTouchDrag then
    if self:_IsUnderPhoneResponseArea(TouchInfo and TouchInfo.CurrentStayPos) then
      local _BS_New = self:_OnGetDirection(TouchInfo)
      local _ABS_New = self:_IsUnderPhoneShutter(TouchInfo.CurrentStayPos)
      self._ABS_Old = _ABS_New
      self._BS_Old = _BS_New
      if not _ABS_New then
        self:_PlayDirectionUnPressedAnimByDirection(self._BS_New)
        self._BS_Old = 0
      end
      self.TouchInfo = TouchInfo
      if self._APressed then
        self:_SetShutterPressed(false)
        self._APressed = false
      end
      if self._APhotoHide then
        self:_SetShutterHidden(false)
        self._APhotoHide = false
      end
    else
      self:_ClearPhoneTouchState()
    end
    self._CanPhoneTouchDrag = false
  end
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_Balatro_PhotoUI:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if not UIInputEvent then
    return false
  end
  local Key = UIInputEvent.InputLogicKey
  if Key == InputLogicKey.LK_Gamepad_LB then
    if bIsTrigger then
      self:OnZoomPressed()
    else
      self:OnZoomReleased()
    end
    return true
  end
  if Key == InputLogicKey.LK_Key_Mouse1 then
    local Phase = UIInputEvent and UIInputEvent.Phase
    _SP.Logger.LogWarn(string.format("[BalatroPhotoUI] Mouse1 phase=%s trigger=%s", tostring(Phase), tostring(bIsTrigger)))
    if self.LogicDriver then
      if Phase == UE.ESPUIInputPhase.Began then
        self.LogicDriver:Dealer_SetFOVZoomMouseHold(true)
      elseif Phase == UE.ESPUIInputPhase.Released or Phase == UE.ESPUIInputPhase.Cancelled then
        self.LogicDriver:Dealer_ReleaseZoomHold()
      end
    end
    return true
  end
  if not bIsTrigger then
    if Key == InputLogicKey.LK_Move then
      self:_SetMoveAxisInput(nil)
      return true
    end
    return false
  end
  if Key == InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    self:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  elseif Key == InputLogicKey.LK_Move then
    self:_SetMoveAxisInput(UIInputEvent.AxisValue)
    return true
  elseif Key == InputLogicKey.LK_Key_R then
    self:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
    return true
  end
  return false
end

function c_UMG_Balatro_PhotoUI:OnOperationEntryInitialized(DeleID, Index, Widget, SubFallView)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:OnOperationEntryInitialized Widget is nil Index: %s", Index)
    return
  end
  local Info = self._PromptList and self._PromptList[Index]
  if not Info then
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:OnOperationEntryInitialized Index Error: %s", Index)
    return
  end
  Widget.SPRichTextBlock_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Info.Name))
end

function c_UMG_Balatro_PhotoUI:OnOperationEntryReleased(DeleID, Index, Widget, SubFallView)
end

function c_UMG_Balatro_PhotoUI:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetFixedState()
  end
  self:_ClearCameraWave()
end

function c_UMG_Balatro_PhotoUI:BindEvent_Button_Reset_Phone_Button_Click_OnClicked()
  self:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
end

function c_UMG_Balatro_PhotoUI:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
  self.ViewModel:OpenWidget("UMG_Balatro_Run")
  if self.LogicDriver then
    self.LogicDriver:Dealer_ExitObserve()
  end
end

function c_UMG_Balatro_PhotoUI:BindEvent_Button_Zoom_OnReleased()
  self.WidgetBP.Image_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.LogicDriver then
    self.LogicDriver:Dealer_SetFOVZoomMouseHold(false)
  end
end

function c_UMG_Balatro_PhotoUI:BindEvent_Btn_Click_Role_OnClicked()
  local DataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if not DataSystem then
    _SP.Logger.LogError("c_UMG_Balatro_PhotoUI:BindEvent_Btn_Click_Role_OnClicked DataSystem is nil")
    return
  end
  DataSystem:TryDealerInteractCard()
end

function c_UMG_Balatro_PhotoUI:OnMoveKey(LogicKey, MoveVec)
  if not LogicKey then
    return
  end
  self:_SetMoveAxisInput(MoveVec)
end

return c_UMG_Balatro_PhotoUI
