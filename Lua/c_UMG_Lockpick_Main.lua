local c_UMG_Lockpick_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DRAG_SURFACE_WIDGET_NAME = "DragSurface_Mobile"
local MOBILE_BTN_WIDGET_NAME = "UMG_Btn_Mobile"
local MOBILE_ROTATE_ICON_PATH = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Unlock.T_HUDOperation_Unlock"
local IMG_HEALTH_BAR_MASK_NAME = "MI_UIFX_UMG_Lockpick_Lock_State_Process"
local HEALTH_BAR_PROGRESS_PARAM_NAME = "DissolveProgress"
local INPUT_DEVICE_PC, INPUT_DEVICE_GAMEPAD, INPUT_DEVICE_TOUCH = 1, 2, 3
local DRAG_REASON_TOUCH = 2
local ZERO_COUNT_RICH_TEXT_STYLE = "_H_Warn48"
local DEFAULT_BG_TINT_HEX = "#FFFFFFFF"
local ZERO_COUNT_BG_TINT_HEX = "#FF0000FF"
local INPUT_PROMPT_ENTRIES = {
  {
    LocalizationId = 1890210291,
    PCKeyText = "<img id=\"Mouse2D\"/>",
    GamepadKeyText = "<img id=\"Gamepad_LeftX\"/>"
  },
  {
    LocalizationId = 1890210292,
    PCKeyText = "<img id=\"SpaceBar_Press\"/>",
    GamepadKeyText = "<img id=\"Gamepad_FaceButton_Bottom_Press\"/>"
  },
  {
    LocalizationId = 1831300006,
    PCKeyText = "<img id=\"Escape\"/>",
    GamepadKeyText = "<img id=\"Gamepad_FaceButton_Right\"/>"
  }
}
local QUALITY_TO_IMAGE = {
  [_SP.DataManager.DataEnumTypeConfig.LockPinQuality.Common] = "Img_Lock_Nomal",
  [_SP.DataManager.DataEnumTypeConfig.LockPinQuality.Uncommon] = "Img_Lock_Purple_Group",
  [_SP.DataManager.DataEnumTypeConfig.LockPinQuality.Rare] = "Img_Lock_Gold_Group",
  [_SP.DataManager.DataEnumTypeConfig.LockPinQuality.Epic] = "Img_Lock_Gold_Group",
  [_SP.DataManager.DataEnumTypeConfig.LockPinQuality.Legendary] = "Img_Lock_Gold_Group"
}
local DISSOLVE_PROGRESS_MAX = 0.96
local DISSOLVE_PROGRESS_MIN = 0.42

function c_UMG_Lockpick_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Btn_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Nomal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Gold_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Purple_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_MI_UIFX_UMG_Lockpick_Lock_State_Process_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.UMG_LockNumber_Text_Number_Text = ""
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Empty_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Nomal_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Purple_Group_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Gold_Group_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Btn_Mobile_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DragSurface_Mobile_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.InputPrompt_List_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_Common_Top_Img_Bg_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_MI_UIFX_UMG_Lockpick_Lock_State_Process_Visibility = UE.ESlateVisibility.Collapsed
  self.bRotateCylinderHeld = false
  self.MobileAbsX, self.MobileAbsY = nil, nil
  self.FlowSystem = self:GetSubModuleSystem("FlowSystem")
  self:_BindDragSurface()
  self:_BindMobileRotateButton()
  self:LoadIcon(MOBILE_ROTATE_ICON_PATH, self, self._OnMobileRotateIconLoaded)
  self:_SetLockNumberBgTint(DEFAULT_BG_TINT_HEX)
end

function c_UMG_Lockpick_Main:OnUnInitialize()
  self:_ForceReleaseHeldInput()
  self:_UnBindPinDisplays()
  self:_UnBindMobileRotateButton()
  self:_UnBindDragSurface()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.FlowSystem = nil
end

function c_UMG_Lockpick_Main:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:_RefreshDeviceDependentUI()
  self:_BindPinDisplays()
end

function c_UMG_Lockpick_Main:OnHidden()
  self:_ForceReleaseHeldInput()
  self:_UnBindPinDisplays()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Lockpick_Main:_BindPinDisplays()
  self:_UnBindPinDisplays()
  if self.FlowSystem == nil then
    return
  end
  self.PinCountChangedBindID = self.FlowSystem:RegisterOnPinCountChanged(self, self.OnPinCountChanged)
  self.PinQualityChangedBindID = self.FlowSystem:RegisterOnPinQualityChanged(self, self.OnPinQualityChanged)
  self.PinDurabilityChangedBindID = self.FlowSystem:RegisterOnPinDurabilityChanged(self, self.OnPinDurabilityChanged)
  self.PinBrokenBindID = self.FlowSystem:RegisterOnPinBroken(self, self.OnPinBroken)
  self:_RefreshPinDisplays()
end

function c_UMG_Lockpick_Main:_UnBindPinDisplays()
  if self.FlowSystem ~= nil then
    if nil ~= self.PinCountChangedBindID then
      self.FlowSystem:UnRegisterOnPinCountChanged(self.PinCountChangedBindID)
    end
    if nil ~= self.PinQualityChangedBindID then
      self.FlowSystem:UnRegisterOnPinQualityChanged(self.PinQualityChangedBindID)
    end
    if nil ~= self.PinDurabilityChangedBindID then
      self.FlowSystem:UnRegisterOnPinDurabilityChanged(self.PinDurabilityChangedBindID)
    end
    if nil ~= self.PinBrokenBindID then
      self.FlowSystem:UnRegisterOnPinBroken(self.PinBrokenBindID)
    end
  end
  self.PinCountChangedBindID = nil
  self.PinQualityChangedBindID = nil
  self.PinDurabilityChangedBindID = nil
  self.PinBrokenBindID = nil
end

function c_UMG_Lockpick_Main:_RefreshPinDisplays()
  if self.FlowSystem == nil or not self.FlowSystem.bSessionActive then
    return
  end
  self:OnPinCountChanged(self.FlowSystem:GetPinCount())
  self:OnPinQualityChanged(self.FlowSystem:GetPinQuality())
  self:OnPinDurabilityChanged(self.FlowSystem:GetPinDurability())
end

function c_UMG_Lockpick_Main:OnPinCountChanged(CurrentCount, MaxCount)
  if self.FlowSystem ~= nil and self.FlowSystem:IsNoConsumeLockPin() then
    self.WidgetBinding.UMG_LockNumber_Text_Number_Text = "\226\136\158"
    self:_SetLockNumberBgTint(DEFAULT_BG_TINT_HEX)
    return
  end
  local Current = math.floor(tonumber(CurrentCount) or 0)
  local Max = math.floor(tonumber(MaxCount) or 0)
  if Current <= 0 then
    self.WidgetBinding.UMG_LockNumber_Text_Number_Text = string.format("<%s>%d</>/%d", ZERO_COUNT_RICH_TEXT_STYLE, Current, Max)
    self:OnPinQualityChanged(0)
    self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.UMG_LockNumber_Text_Number_Text = string.format("%d/%d", Current, Max)
    self:_SetLockNumberBgTint(DEFAULT_BG_TINT_HEX)
    self:OnPinQualityChanged(self.FlowSystem:GetPinQuality())
    self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Empty_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Lockpick_Main:_SetLockNumberBgTint(Hex)
  local LockNumber = self.WidgetBP and self.WidgetBP.UMG_LockNumber
  local ImgBg = LockNumber and LockNumber.Img_Bg
  if nil == ImgBg or nil == ImgBg.SetBrushTintColor then
    return
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = _SP.UIUtil.HexToFLinearColor(Hex)
  ImgBg:SetBrushTintColor(SlateColor)
end

function c_UMG_Lockpick_Main:OnPinQualityChanged(Quality)
  Quality = tonumber(Quality or 0)
  local CurrentCount, _MaxCount = self.FlowSystem:GetPinCount()
  local NoPin = CurrentCount <= 0
  Quality = NoPin and 0 or Quality
  local SelectedName = QUALITY_TO_IMAGE[Quality]
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Nomal_Visibility = "Img_Lock_Nomal" == SelectedName and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Purple_Group_Visibility = "Img_Lock_Purple_Group" == SelectedName and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Gold_Group_Visibility = "Img_Lock_Gold_Group" == SelectedName and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_LockNumber_UMG_Lockpick_Lock_State_MI_UIFX_UMG_Lockpick_Lock_State_Process_Visibility = Quality <= 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Lockpick_Main:OnPinDurabilityChanged(Current, Max)
  local LockNumberBP = self.WidgetBP and self.WidgetBP.UMG_LockNumber
  local LockStateBP = LockNumberBP and LockNumberBP.UMG_Lockpick_Lock_State
  local HealthBarImg = LockStateBP and LockStateBP[IMG_HEALTH_BAR_MASK_NAME]
  if nil == HealthBarImg or nil == HealthBarImg.GetDynamicMaterial then
    _SP.Logger.LogWarn("c_UMG_Lockpick_Main: HealthBarMI not found")
    return
  end
  local Material = HealthBarImg:GetDynamicMaterial()
  if nil == Material then
    return
  end
  local Progress = 0
  if Max > 0 then
    Progress = 1 - Current / Max
    Progress = math.max(0, math.min(1, Progress))
  end
  if Material.SetScalarParameterValue then
    Progress = (DISSOLVE_PROGRESS_MAX - DISSOLVE_PROGRESS_MIN) * Progress + DISSOLVE_PROGRESS_MIN
    Material:SetScalarParameterValue(HEALTH_BAR_PROGRESS_PARAM_NAME, Progress)
  end
end

function c_UMG_Lockpick_Main:OnPinBroken()
  local LockNumberBP = self.WidgetBP and self.WidgetBP.UMG_LockNumber
  local LockStateBP = LockNumberBP and LockNumberBP.UMG_Lockpick_Lock_State
  if LockNumberBP and LockNumberBP.Broken then
    LockNumberBP:PlayAnimation(LockNumberBP.Broken)
  end
  local Args = {
    WidgetBP = LockStateBP,
    AnimationName = "Broken",
    LuaObject = self,
    Callback = function()
      if LockStateBP.Move_In then
        self:PlayUserWidgetAnimation({WidgetBP = LockStateBP, AnimationName = "Move_In"})
      end
    end
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_Lockpick_Main:OnCoreTick(_DeltaTime)
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= INPUT_DEVICE_PC then
    return
  end
  local X, Y = self:_GetPointerScreenPosition()
  if nil ~= X and nil ~= self.FlowSystem then
    self.FlowSystem:OnMouseDrag(X, Y, false)
  end
end

function c_UMG_Lockpick_Main:OnDragSurfaceStart(_DelegateID, X, Y, Reason)
  if not self:_IsMobileTouchDrag(Reason) then
    return
  end
  self.MobileAbsX, self.MobileAbsY = X, Y
  self:_PushMobileAbsolutePosition(X, Y)
end

function c_UMG_Lockpick_Main:OnDragSurfaceDrag(_DelegateID, DX, DY, Reason)
  if not self:_IsMobileTouchDrag(Reason) or self.MobileAbsX == nil then
    return
  end
  self.MobileAbsX, self.MobileAbsY = self.MobileAbsX + DX, self.MobileAbsY + DY
  self:_PushMobileAbsolutePosition(self.MobileAbsX, self.MobileAbsY)
end

function c_UMG_Lockpick_Main:OnDragSurfaceEnd(_DelegateID, _X, _Y, Reason)
  if self:_IsMobileTouchDrag(Reason) then
    self.MobileAbsX, self.MobileAbsY = nil, nil
    if nil ~= self.FlowSystem then
      self.FlowSystem:OnMobileDragEnd()
    end
  end
end

function c_UMG_Lockpick_Main:OnInputDeviceChanged(_Device)
  self:_ForceReleaseHeldInput()
  self:_RefreshDeviceDependentUI()
end

function c_UMG_Lockpick_Main:_RefreshDeviceDependentUI()
  local bTouch = _SP.GameSettingSystem:GetCurrentInputDevice() == INPUT_DEVICE_TOUCH
  local MobileVisibility = bTouch and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  local TouchVisibility = bTouch and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local PromptVisibility = bTouch and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.DragSurface_Mobile_Visibility = MobileVisibility
  self.WidgetBinding.UMG_Btn_Mobile_Visibility = MobileVisibility
  self.WidgetBinding.InputPrompt_List_Visibility = PromptVisibility
  local TouchWidget = self:_GetMobileTouchWidget()
  if nil ~= TouchWidget then
    TouchWidget:SetVisibility(TouchVisibility)
    if nil ~= TouchWidget.OnParentVisibilityChanged then
      TouchWidget:OnParentVisibilityChanged(TouchVisibility)
    end
  end
  local List = self.WidgetBP and self.WidgetBP.InputPrompt_List
  if nil == List then
    return
  end
  List:ClearItems()
  List:BP_SetListItems(bTouch and 0 or #INPUT_PROMPT_ENTRIES)
end

function c_UMG_Lockpick_Main:BindEvent_InputPrompt_List_BP_OnEntryInitialized(Index, Widget, _EntryWidgetControllerID)
  local Entry = INPUT_PROMPT_ENTRIES[Index + 1]
  if nil == Widget then
    return
  end
  if nil == Entry then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= Widget.Text_InputPrompt then
    Widget.Text_InputPrompt:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(Entry.LocalizationId)))
  end
  if nil ~= Widget.UMG_InputPrompt then
    local KeyText = _SP.GameSettingSystem:GetCurrentInputDevice() == INPUT_DEVICE_GAMEPAD and Entry.GamepadKeyText or Entry.PCKeyText
    Widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.UMG_InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(KeyText))
  end
end

function c_UMG_Lockpick_Main:_BindDragSurface()
  self:_UnBindDragSurface()
  local DragSurface = self.WidgetBP and self.WidgetBP[DRAG_SURFACE_WIDGET_NAME]
  if nil == DragSurface then
    _SP.Logger.LogWarn("c_UMG_Lockpick_Main: DragSurface_Mobile not found")
    return
  end
  if nil ~= DragSurface.SetDragScale then
    DragSurface:SetDragScale(1)
  end
  self.DragStartBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(DragSurface.OnStartExecute, self, self.OnDragSurfaceStart)
  self.DragMoveBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(DragSurface.OnDrag, self, self.OnDragSurfaceDrag)
  self.DragEndBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(DragSurface.OnEndExecute, self, self.OnDragSurfaceEnd)
end

function c_UMG_Lockpick_Main:_UnBindDragSurface()
  for _, Name in ipairs({
    "DragStartBindID",
    "DragMoveBindID",
    "DragEndBindID"
  }) do
    if nil ~= self[Name] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self[Name])
      self[Name] = nil
    end
  end
end

function c_UMG_Lockpick_Main:_GetMobileButtonRoot()
  return self.WidgetBP and self.WidgetBP[MOBILE_BTN_WIDGET_NAME] or nil
end

function c_UMG_Lockpick_Main:_GetMobileSkillsButton()
  local MobileBtn = self:_GetMobileButtonRoot()
  return MobileBtn and MobileBtn.UMG_Skills_Button or nil
end

function c_UMG_Lockpick_Main:_GetMobileTouchWidget()
  local MobileBtn = self:_GetMobileButtonRoot()
  return MobileBtn and MobileBtn.GenericTouchWidget or nil
end

function c_UMG_Lockpick_Main:_OnMobileRotateIconLoaded(Texture)
  if nil == Texture then
    return
  end
  local SkillsButton = self:_GetMobileSkillsButton()
  if nil == SkillsButton or nil == SkillsButton.SetTexture then
    _SP.Logger.LogWarn("c_UMG_Lockpick_Main: UMG_Btn_Mobile.UMG_Skills_Button.SetTexture not found")
    return
  end
  SkillsButton:SetTexture(Texture)
end

function c_UMG_Lockpick_Main:_BindMobileRotateButton()
  self:_UnBindMobileRotateButton()
  local TouchWidget = self:_GetMobileTouchWidget()
  if nil == TouchWidget or nil == TouchWidget.OnTouchedStart or nil == TouchWidget.OnTouchedEnd then
    _SP.Logger.LogWarn("c_UMG_Lockpick_Main: UMG_Btn_Mobile.GenericTouchWidget OnTouchedStart/End not found")
    return
  end
  self.TouchPressedBindID = _SP.DelegateEntry:RegisterCPPDelegate_Vector2D(TouchWidget.OnTouchedStart, self, self.OnMobileRotateTouchStart)
  self.TouchReleasedBindID = _SP.DelegateEntry:RegisterCPPDelegate_Vector2D(TouchWidget.OnTouchedEnd, self, self.OnMobileRotateTouchEnd)
end

function c_UMG_Lockpick_Main:_UnBindMobileRotateButton()
  if self.TouchPressedBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchPressedBindID)
    self.TouchPressedBindID = nil
  end
  if nil ~= self.TouchReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchReleasedBindID)
    self.TouchReleasedBindID = nil
  end
end

function c_UMG_Lockpick_Main:OnMobileRotateTouchStart(_DelegateID, _Position)
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= INPUT_DEVICE_TOUCH then
    return
  end
  self:_PlayMobileRotatePressAnim()
  self:_SetRotateCylinderHeld(true)
end

function c_UMG_Lockpick_Main:OnMobileRotateTouchEnd(_DelegateID, _Position)
  self:_StopMobileRotatePressAnim()
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= INPUT_DEVICE_TOUCH then
    return
  end
  self:_SetRotateCylinderHeld(false)
end

function c_UMG_Lockpick_Main:_PlayMobileRotatePressAnim()
  local SkillsButton = self:_GetMobileSkillsButton()
  if nil == SkillsButton then
    return
  end
  if nil ~= SkillsButton.Release_Loop then
    SkillsButton:PlayAnimation(SkillsButton.Release_Loop, 0, 0)
  end
end

function c_UMG_Lockpick_Main:_StopMobileRotatePressAnim()
  local SkillsButton = self:_GetMobileSkillsButton()
  if nil == SkillsButton then
    return
  end
  if nil ~= SkillsButton.Release_Loop then
    SkillsButton:StopAnimation(SkillsButton.Release_Loop)
  end
end

function c_UMG_Lockpick_Main:_IsMobileTouchDrag(Reason)
  return _SP.GameSettingSystem:GetCurrentInputDevice() == INPUT_DEVICE_TOUCH and Reason == DRAG_REASON_TOUCH
end

function c_UMG_Lockpick_Main:_PushMobileAbsolutePosition(X, Y)
  if self.FlowSystem == nil then
    return
  end
  local PX, PY = self:_AbsoluteToViewportPixel(X, Y)
  if nil ~= PX then
    PX, PY = self:_ClampToViewport(PX, PY)
    self.FlowSystem:OnMouseDrag(PX, PY, true)
  end
end

function c_UMG_Lockpick_Main:_GetPointerScreenPosition()
  local World = _SP.GetWorld()
  if nil == World then
    return nil, nil
  end
  local Pos = UE.UWidgetLayoutLibrary.GetMousePositionOnViewport(World)
  if nil == Pos then
    return nil, nil
  end
  local Scale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if nil == Scale or Scale <= 0 then
    Scale = 1
  end
  return self:_ClampToViewport(Pos.X * Scale, Pos.Y * Scale)
end

function c_UMG_Lockpick_Main:_AbsoluteToViewportPixel(X, Y)
  local World = _SP.GetWorld()
  if nil == World then
    return nil, nil
  end
  local Geometry = UE.UWidgetLayoutLibrary.GetViewportWidgetGeometry(World)
  if nil == Geometry then
    return nil, nil
  end
  local Pos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, UE.FVector2D(X, Y))
  if nil == Pos then
    return nil, nil
  end
  local Scale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if nil == Scale or Scale <= 0 then
    Scale = 1
  end
  return Pos.X * Scale, Pos.Y * Scale
end

function c_UMG_Lockpick_Main:_ClampToViewport(X, Y)
  local World = _SP.GetWorld()
  local Size = nil ~= World and UE.UWidgetLayoutLibrary.GetViewportSize(World) or nil
  if nil ~= Size then
    if Size.X > 0 then
      X = math.max(0, math.min(X, Size.X))
    end
    if Size.Y > 0 then
      Y = math.max(0, math.min(Y, Size.Y))
    end
  end
  return X, Y
end

function c_UMG_Lockpick_Main:_ForceReleaseHeldInput()
  self.MobileAbsX, self.MobileAbsY = nil, nil
  self:_StopMobileRotatePressAnim()
  self:_SetRotateCylinderHeld(false)
  local TouchWidget = self:_GetMobileTouchWidget()
  if nil ~= TouchWidget and nil ~= TouchWidget.CancelActiveTouch then
    TouchWidget:CancelActiveTouch()
  end
  if nil == self.FlowSystem then
    return
  end
  if _SP.GameSettingSystem:GetCurrentInputDevice() == INPUT_DEVICE_TOUCH then
    self.FlowSystem:OnMobileDragEnd()
  end
  self.FlowSystem:OnControllerPush(0)
end

function c_UMG_Lockpick_Main:_SetRotateCylinderHeld(bHeld)
  if self.bRotateCylinderHeld == bHeld then
    return
  end
  self.bRotateCylinderHeld = bHeld
  if self.FlowSystem == nil then
    return
  end
  if bHeld then
    self.FlowSystem:RotateCylinderPressed()
  else
    self.FlowSystem:RotateCylinderReleased()
  end
end

function c_UMG_Lockpick_Main:_TryExitFromUI()
  self:_ForceReleaseHeldInput()
  if self.FlowSystem ~= nil then
    self.FlowSystem:TryExitSystem()
  end
end

function c_UMG_Lockpick_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:_TryExitFromUI()
end

function c_UMG_Lockpick_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local LK = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Device = _SP.GameSettingSystem:GetCurrentInputDevice()
  if Device == INPUT_DEVICE_GAMEPAD and UIInputEvent.InputLogicKey == LK.LK_Move then
    local PushRatio = UIInputEvent.AxisValue and UIInputEvent.AxisValue.X or 0
    if not bIsTrigger then
      local CachedAxisX = PushRatio
      PushRatio = 0
      _SP.Logger.Log(string.format("[LockpickInput] Released Phase=%s CachedAxisX=%.6f ForwardedAxisX=%.6f FlowEnabled=%s", tostring(UIInputEvent.Phase), CachedAxisX, PushRatio, tostring(self.FlowSystem ~= nil and self.FlowSystem.bInputEnabled)))
    end
    if self.FlowSystem ~= nil then
      self.FlowSystem:OnControllerPush(PushRatio)
    end
    return true
  end
  if Device == INPUT_DEVICE_PC and UIInputEvent.InputLogicKey == LK.LK_Key_Space or Device == INPUT_DEVICE_GAMEPAD and UIInputEvent.InputLogicKey == LK.LK_Gamepad_A then
    self:_SetRotateCylinderHeld(bIsTrigger)
    return true
  end
  if Device == INPUT_DEVICE_PC and bIsTrigger and UIInputEvent.InputLogicKey == LK.LK_Key_Escape then
    self:_TryExitFromUI()
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
    return true
  end
  if Device == INPUT_DEVICE_GAMEPAD and not bIsTrigger and UIInputEvent.InputLogicKey == LK.LK_Gamepad_B then
    self:_TryExitFromUI()
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
    return true
  end
  return false
end

return c_UMG_Lockpick_Main
