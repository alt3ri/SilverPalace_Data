local c_UMG_PhotoUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TaskCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_NormalCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PhonePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Photo_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Photo_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_34_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_FindTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Photo_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_FindTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Photo_PC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hide_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Menu_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Hide_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_PC_Image_Icon_Collapse_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_Image_Icon_Collapse_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Menu_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Operation_NormalCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Photo_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Operation_TaskCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Image_Icon_Collapse_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Image_Icon_Collapse_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_Info_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Menu_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Photo_PC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Photo_PC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self._PhotoMode = self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal
  self._HideModelInfo = self.ParentSubModule.SubModuleConfig.HideModelInfo2Index
  self._NormalPhotoPrompt = self.ParentSubModule.SubModuleConfig.NormalPhotoPrompt
  self._TaskPhotoPrompt = self.ParentSubModule.SubModuleConfig.TaskPhotoPrompt
  self._BtnClickHandle = {}
  self._BtnSelectedState = {}
  self._PhotoTipPointInfo = {}
  self._PointPoolHandle = _SP.UIManager:CreateUIPool(self.ParentSubModule.SubModuleConfig.PointWidgetPath, self.ParentSubModule.SubModuleConfig.PointWidgetPoolCount, self.ParentSubModule, nil, self, self.OnPointWidgetCreated)
  if not self._PointPoolHandle then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnInitialize CreateUIPool PointWidget failed")
  end
  self._MoveVector = UE.FVector2D(0, 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Txt_Key_Text", 1000001008)
end

function c_UMG_PhotoUI_Main:OnUnInitialize()
  self._PhotoMode = nil
  self._HideModelInfo = nil
  self._NormalPhotoPrompt = nil
  self._TaskPhotoPrompt = nil
  self._BtnClickHandle = nil
  self._BtnSelectedState = nil
  self:_DetachTipPointsFromTrackBox()
  _SP.SPUtil.ResetTable(self._PhotoTipPointInfo)
  self._PhotoTipPointInfo = nil
  if self._PointPoolHandle then
    _SP.UIManager:DestroyUIPool(self._PointPoolHandle)
    self._PointPoolHandle = nil
  end
  self._MoveVector = nil
end

function c_UMG_PhotoUI_Main:OnShow()
  self._PhotoModule = self:GetOtherSubModule("PhotoModule")
  if not self._PhotoModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnShow Can not find PhotoModule SubModule")
    return
  end
  self._PhotoMode = self._PhotoModule:GetPhotoMode()
  local InitZoom = self._PhotoModule:GetPhotoZoom()
  self.InitZoom = InitZoom
  if self._PhotoMode == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.InSequence or self._PhotoMode == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.InConnection then
    self._HideModelInfo = self.ParentSubModule.SubModuleConfig.HideModelInfo2IndexInSequencePhoto
  else
    self._HideModelInfo = self.ParentSubModule.SubModuleConfig.HideModelInfo2Index
  end
  if self._PhotoMode == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.InTask then
    self._PhotoMode = self.ParentSubModule.SubModuleConfig.EPhotoMode.Task
  else
    self._PhotoMode = self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal
  end
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false, false, false, false)
    self.WidgetBinding.Overlay_NormalCamera_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Overlay_TaskCamera_Visibility = UE.ESlateVisibility.Collapsed
    if self:IsShowPhotoSetting() then
      self.WidgetBinding.Button_Reset_Info_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.Button_Reset_Info_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
    self.WidgetBinding.Button_Reset_Phone_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Reset_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Photo_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Photo_Phone_Visibility = UE.ESlateVisibility.Hidden
    self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Operation_NormalCamera.BP_OnEntryInitialized, self, self.OnOpepartionPromptInitialized)
    self.WidgetBP.UniFallView_Operation_NormalCamera:BP_SetListItems(#self._NormalPhotoPrompt)
    self.WidgetBinding.Button_Hide_PC_Image_Bg_Phone_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Menu_PC_Image_Bg_Phone_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Reset_Info_Image_Bg_Phone_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Reset_PC_Image_Bg_Phone_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Hide_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = 0
    self.WidgetBinding.Button_Reset_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = 1
    self.WidgetBinding.Button_Menu_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = 2
    self.WidgetBinding.Button_Hide_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = 0
    self.WidgetBinding.Button_Reset_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = 1
    self.WidgetBinding.Button_Menu_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = 2
    self.WidgetBinding.Button_Reset_Info_WidgetSwitcher_Icon_ActiveWidgetIndex = 3
    self.PhotoSettingChangedDelegateID = self._PhotoModule:RegisterOnPhotoSettingChanged(self, self.OnPhotoSettingChanged)
    self:OnGuideLineSettingChange(self._PhotoModule:GetPhotoSettingValue(_SP.DataManager.DataEnumTypeConfig.EPhotoSetting.GuideLine) or 0)
  elseif self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Task then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false, false, false)
    self.WidgetBinding.Overlay_NormalCamera_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Overlay_TaskCamera_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Reset_Info_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Photo_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Photo_Phone_Visibility = UE.ESlateVisibility.Hidden
    self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Operation_TaskCamera.BP_OnEntryInitialized, self, self.OnOpepartionPromptInitialized)
    self.WidgetBP.UniFallView_Operation_TaskCamera:BP_SetListItems(#self._TaskPhotoPrompt)
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Des_Text", self._PhotoModule:GetDetectionDescription())
    self._PhotoDetectionDelegateID = self._PhotoModule:RegisterOnPhotoDetectionDelegate(self, self.OnPhotoDetectionDelegate)
    self:_TryAttachTipPointsToTrackBox()
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_FindTips_Text", self.ParentSubModule.SubModuleConfig.LocID.SearchTarget)
    self.WidgetBinding.SPTextBlock_FindTips_ColorAndOpacity = self.WidgetBP.FindColor[1]
    self.WidgetBinding.Photo_PC_RenderOpacity = 0.6
    self.WidgetBinding.Button_Photo_PC_bIsEnabled = false
    self.TimerEvent_AnimFrameProcess = _SP.DeclarationUtil:LuaTimerEvent()
    self.TimerEvent_AnimFrameProcess:Bind(self, self.FindInProcess)
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnShow Can not find PhotoModule SubModule self._PhotoMode: %s", self._PhotoMode)
  end
  self.WidgetBinding.PhonePanel_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.PCPanel_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Button_Menu_PC_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_PC_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Setting_PC_Image_Icon_Collapse_Phone_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_PC_Image_Icon_Collapse_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self._SettingEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Setting_PC.UniFallView_SettingList.BP_OnEntryInitialized, self, self.OnSettingEntryInitialized)
  self._SettingEntryReleaseHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Setting_PC.UniFallView_SettingList.BP_OnEntryReleased, self, self.OnSettingEntryReleased)
  self.WidgetBP.Setting_PC.UniFallView_SettingList:BP_SetListItems(#self._HideModelInfo)
  self._SettingCollapseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Setting_PC.Button_CollapseSetting.OnClicked, self, self.OnClicked_SettingCollapsePC)
  self._TouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedStart, self, self.OnTouchStarted)
  self._TouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedMove, self, self.OnTouchMoved)
  self._TouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedEnd, self, self.OnTouchEnded)
  self._TouchEventBindID4 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnGestureEvent, self, self.OnTouchGesture)
  self._MouseWheelBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnWheelEvent, self, self.OnMouseWheel)
  self._DefaultZoom = self._PhotoModule:GetDefaultZoomRatio()
  self._MinZoom = 0
  self._MaxZoom = 1
  self._StepSizeZoom = 0.1
  self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = self._MaxZoom - InitZoom
  self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent = self._MaxZoom - InitZoom
  self._PhotoModule:SetPhotoZoom(InitZoom)
  self.PlayAudio = true
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChanged)
  self._BNormalPhotoShow = true
  self.WidgetBinding.Button_Close_Visibility = UE.ESlateVisibility.Collapsed
  self._RequestPhotoDelegateID = self._PhotoModule:RegisterOnRequestPhotoDelegate(self, self.OnRequestPhotoDelegate)
  self._BDetectionSuccess = false
  if self.WidgetBP.Common_In_Custom then
    local AnimEndTime = self.WidgetBP.Common_In_Custom:GetEndTime()
    if self.AimSucceedTimerHandle then
      self.ViewModel:ClearTimer(self.AimSucceedTimerHandle)
      self.AimSucceedTimerHandle = nil
    end
    self.AimSucceedTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.Common_In_Custom_OnAnimationEnd, {})
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In_Custom)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_Main:OnShow Common_In_Custom not in WidgetBP")
  end
  self.UILongPresser = _SP.MakeClass("Module/CommonSubModule/SubModule_PhotoUI/LongPress/UILongPresser").New("c_UMG_PhotoUI_Main")
  self.UILongPresser:ConfigLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, nil, self, self.BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent)
  self.UILongPresser:ConfigLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, nil, self, self.BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent)
  self.UILongPresser:AddMutexInputLogic(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT)
  self.UILongPresser:ConfigLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move, 0.01, self, self._OnCameraMovedProcess)
  local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
  if TargetWidegt and TargetWidegt.bIsShow then
    TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:ForceSetNavigationContextId(TargetWidegt.WidgetBP, 13)
    TargetWidegt:RecoverWeatherFocus()
  end
end

function c_UMG_PhotoUI_Main:OnHidden()
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self._SettingEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._SettingEntryInitHandle)
    self._SettingEntryInitHandle = nil
  end
  if self._SettingEntryReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._SettingEntryReleaseHandle)
    self._SettingEntryReleaseHandle = nil
  end
  for _, v in pairs(self._BtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  if self._SettingCollapseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._SettingCollapseClickHandle)
    self._SettingCollapseClickHandle = nil
  end
  if self._TouchEventBindID1 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID1)
    self._TouchEventBindID1 = nil
  end
  if self._TouchEventBindID2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID2)
    self._TouchEventBindID2 = nil
  end
  if self._TouchEventBindID3 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID3)
    self._TouchEventBindID3 = nil
  end
  if self._TouchEventBindID4 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID4)
    self._TouchEventBindID4 = nil
  end
  if self._MouseWheelBindID1 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._MouseWheelBindID1)
    self._MouseWheelBindID1 = nil
  end
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  if self._RequestPhotoDelegateID then
    self._PhotoModule:UnRegisterOnRequestPhotoDelegate(self._RequestPhotoDelegateID)
    self._RequestPhotoDelegateID = nil
  end
  if self._PhotoDetectionDelegateID then
    self._PhotoModule:UnRegisterOnPhotoDetectionDelegate(self._PhotoDetectionDelegateID)
    self._PhotoDetectionDelegateID = nil
  end
  if self.PhotoSettingChangedDelegateID then
    self._PhotoModule:UnRegisterOnPhotoSettingChanged(self.PhotoSettingChangedDelegateID)
    self.PhotoSettingChangedDelegateID = nil
  end
  if self._PhoneTouchEventBindID1 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID1)
    self._PhoneTouchEventBindID1 = nil
  end
  if self._PhoneTouchEventBindID2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID2)
    self._PhoneTouchEventBindID2 = nil
  end
  if self._PhoneTouchEventBindID3 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._PhoneTouchEventBindID3)
    self._PhoneTouchEventBindID3 = nil
  end
  self:_DetachTipPointsFromTrackBox()
  _SP.SPUtil.ResetTable(self._PhotoTipPointInfo)
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.TimerEvent_AnimFrameProcess then
    self.TimerEvent_AnimFrameProcess:UnBind()
    self.TimerEvent_AnimFrameProcess = nil
  end
  self.TouchInfo = nil
  if self._bDraggingCharacter then
    self._bDraggingCharacter = false
    if self._PhotoModule then
      self._PhotoModule:CancelDragCharacter()
    end
  end
  self._CanDrag = false
  self.UILongPresser:UnInit()
  self.UILongPresser = nil
  self.ViewModel:CloseWidget("UMG_PhotoUI_SidePopup_Line")
  self:StopAnimation("Loop")
  if self.AimSucceedTimerHandle then
    self.ViewModel:ClearTimer(self.AimSucceedTimerHandle)
    self.AimSucceedTimerHandle = nil
  end
end

function c_UMG_PhotoUI_Main:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  if not self._BNormalPhotoShow then
    return
  end
  local Geometry = self.WidgetBP.UMG_Common_Frame_Panel_47:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchPos) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._CanDrag = true
  self._bDraggingCharacter = false
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
    self._bDraggingCharacter = true == self._PhotoModule:TryBeginDragCharacter(TouchPos)
  end
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_PhotoUI_Main:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if not self._BNormalPhotoShow then
    return
  end
  if not self._CanDrag then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if self._bDraggingCharacter then
    self._PhotoModule:UpdateDragCharacter(TouchInfo.CurrentStayPos)
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  local Geometry = self.WidgetBP.UMG_Common_Frame_Panel_47:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
  local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.LastStayPos)
  local MouseOffset = LocalPos - LocalLastPos
  self._PhotoModule:OnCameraRotated(MouseOffset)
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_PhotoUI_Main:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent()
  if self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value < self._MaxZoom then
    if 2 == self.DeviceType then
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = math.min(self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value + self._StepSizeZoom * self.WidgetBP.CameraDistanceSpeed, self._MaxZoom)
    else
      self.NotPlaySliderSound = true
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = math.min(self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value + self._StepSizeZoom, self._MaxZoom)
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent()
  if self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value > self._MinZoom then
    if 2 == self.DeviceType then
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = math.max(self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value - self._StepSizeZoom * self.WidgetBP.CameraDistanceSpeed, self._MinZoom)
    else
      self.NotPlaySliderSound = true
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = math.max(self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value - self._StepSizeZoom, self._MinZoom)
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Slider_Map_OnValueChanged(fValue)
  fValue = math.min(fValue, self._MaxZoom)
  fValue = math.max(fValue, self._MinZoom)
  if self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent and self.PlayAudio then
    if self.NotPlaySliderSound then
      self.NotPlaySliderSound = false
    elseif fValue ~= self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent then
      if fValue > self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent then
        _SP.AudioUtil.PlayAudioAt2DSync(14004)
      else
        _SP.AudioUtil.PlayAudioAt2DSync(14002)
      end
    end
  end
  self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent = fValue
  self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = fValue
  self._PhotoModule:SetPhotoZoom(self._MaxZoom - fValue)
end

function c_UMG_PhotoUI_Main:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  if not self._BNormalPhotoShow then
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self._BNormalPhotoShow = true
    if self.RecoverSidePopupUI then
      local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
      if TargetWidegt and TargetWidegt.bIsShow then
        TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.RecoverSidePopupUI = false
    end
    return
  end
  if not self._CanDrag then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._CanDrag = false
  if self._bDraggingCharacter then
    self._bDraggingCharacter = false
    self._PhotoModule:EndDragCharacter()
  end
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_PhotoUI_Main:OnTouchGesture(DelegateID, KeyName, Value)
  if "Gesture_Pinch" == KeyName then
    if Value > 1.0 then
      _SP.AudioUtil.PlayAudioAt2DSync(14004)
      self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent()
    else
      _SP.AudioUtil.PlayAudioAt2DSync(14002)
      self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent()
    end
  end
end

function c_UMG_PhotoUI_Main:OnMouseWheel(DelegateID, KeyName, WheelValue, MousePosition)
  local Geometry = self.WidgetBP.UMG_Common_Frame_Panel_47:GetTickSpaceGeometry()
  local IsUnder = UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, MousePosition)
  if not IsUnder then
    _SP.Logger.LogFormat("c_UMG_PhotoUI_Main:OnMouseWheel not IsUnder")
    return
  end
  if WheelValue < 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(14002)
    self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent()
  else
    _SP.AudioUtil.PlayAudioAt2DSync(14004)
    self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent()
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_PhotoUI_Main:OnSettingEntryInitialized(DeleID, Index, Widget, SubFallView)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnSettingEntryInitialized Widgetis nil Index: %s", Index)
    return
  end
  if not self._HideModelInfo[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnSettingEntryInitialized Index Error: %s", Index)
    return
  end
  Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self._HideModelInfo[Index].Name))
  Widget.UMG_Common_Btn_Switch:WBPSetActive(false)
  self._BtnSelectedState[Index] = false
  if self._BtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnClickHandle[Index])
  end
  self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Btn_Switch.ButtonClickedEvent, self, function()
    self._BtnSelectedState[Index] = not self._BtnSelectedState[Index]
    Widget.UMG_Common_Btn_Switch:WBPSetActive(self._BtnSelectedState[Index])
    self._PhotoModule:HideModel(self._HideModelInfo[Index].HideModelType, self._BtnSelectedState[Index])
  end)
end

function c_UMG_PhotoUI_Main:OnSettingEntryReleased(delegateID, index, widget)
  index = index + 1
  if self._BtnClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnClickHandle[index])
  end
  self._BtnClickHandle[index] = nil
  if self._BtnSelectedState[index] then
    self._BtnSelectedState[index] = nil
  end
end

function c_UMG_PhotoUI_Main:OnOpepartionPromptInitialized(DeleID, Index, Widget, SubFallView)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnOpepartionPromptInitialized Widgetis nil Index: %s", Index)
    return
  end
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
    if not self._NormalPhotoPrompt[Index] then
      _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnOpepartionPromptInitialized not self._NormalPhotoPrompt[Index] Index Error: %s", Index)
      return
    end
    Widget.SPRichTextBlock_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self._NormalPhotoPrompt[Index].Name))
  elseif self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Task then
    if not self._TaskPhotoPrompt[Index] then
      _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnOpepartionPromptInitialized not self._TaskPhotoPrompt[Index] Index Error: %s", Index)
      return
    end
    Widget.SPRichTextBlock_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self._TaskPhotoPrompt[Index].Name))
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnOpepartionPromptInitialized Can not find PhotoModule SubModule self._PhotoMode: %s", self._PhotoMode)
  end
end

function c_UMG_PhotoUI_Main:OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  if 1 == DeviceType then
    self.WidgetBinding.Setting_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Right\"/>"
    self.WidgetBinding.Button_Hide_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"H\"/>"
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"R\"/>"
    self.WidgetBinding.Button_Menu_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Right\"/>"
    self.WidgetBinding.Button_Reset_Info_UMG_InputPrompt_Txt_Key_Text = "<img id=\"M\"/>"
    self.WidgetBinding.UMG_InputPrompt_Photo_Txt_Key_Text = "<img id=\"SpaceBar\"/>"
    self.WidgetBinding.Setting_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Hide_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Menu_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Reset_Info_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_InputPrompt_Photo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Operation_NormalCamera_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Operation_TaskCamera_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  elseif 2 == DeviceType then
    self.WidgetBinding.Setting_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Right\"/>"
    self.WidgetBinding.Button_Hide_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Left\"/>"
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_RightThumbstick\"/>"
    self.WidgetBinding.Button_Menu_PC_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Right\"/>"
    self.WidgetBinding.Button_Reset_Info_UMG_InputPrompt_Txt_Key_Text = "<img id=\"Gamepad_Special_Right\"/>"
    self.WidgetBinding.UMG_InputPrompt_Photo_Txt_Key_Text = "<img id=\"Gamepad_FaceButton_Top\"/>"
    self.WidgetBinding.Setting_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Hide_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Menu_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Button_Reset_Info_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_InputPrompt_Photo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Operation_NormalCamera_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Operation_TaskCamera_Visibility = UE.ESlateVisibility.Collapsed
    if not self:NotMoveMode() then
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  elseif 3 == DeviceType then
    self.WidgetBinding.Setting_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Hide_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Reset_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Menu_PC_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Button_Reset_Info_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_InputPrompt_Photo_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Operation_NormalCamera_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Operation_TaskCamera_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_PhotoUI_Main:OnWorldStateChanged(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    if popup then
      popup:ShowToastWidgetByID(1910000001)
    end
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_PhotoUI_Main:IsShowPhotoSetting()
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
  if LuaObject and LuaObject.bIsShow then
    return true
  end
  return false
end

function c_UMG_PhotoUI_Main:NotMoveMode()
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
  if LuaObject and LuaObject.bIsShow then
    if LuaObject.IsMoveMode then
      return false
    else
      return true
    end
  end
  return false
end

function c_UMG_PhotoUI_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  _SP.Logger.LogFormat("[PhotoUI]c_UMG_PhotoUI_Main:OnKeyHappened_UIManager bIsTrigger:%s InputLogicKey:%s MoveVec.X:%s MoveVec.Y:%s", bIsTrigger, UIInputEvent.InputLogicKey, UIInputEvent.AxisValue.X, UIInputEvent.AxisValue.Y)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self.bExitFromKey = true
      self:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked(true)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
      self.UILongPresser:EnableLongPress(UIInputEvent.InputLogicKey)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
      self.UILongPresser:EnableLongPress(UIInputEvent.InputLogicKey)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self:IsShowPhotoSetting() then
        return false
      end
      self._PhotoModule:OnCameraMoved(UIInputEvent.AxisValue)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
      self._MoveVector.X = UIInputEvent.AxisValue.X * 10 * self.WidgetBP.CameraRotateSpeed
      self._MoveVector.Y = UIInputEvent.AxisValue.Y * -10 * self.WidgetBP.CameraRotateSpeed
      self._PhotoModule:OnCameraRotated(self._MoveVector)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space then
      self:BindEvent_Button_Photo_PC_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H and self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      self:BindEvent_Button_Hide_PC_Button_Click_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_R and self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      self:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_M and self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      self:BindEvent_Button_Reset_Info_Button_Click_OnClicked()
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
    self.UILongPresser:DisableLongPress(UIInputEvent.InputLogicKey)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
    self.UILongPresser:DisableLongPress(UIInputEvent.InputLogicKey)
    return true
  end
  return false
end

function c_UMG_PhotoUI_Main:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked(bFromEscape)
  local SMC = self.ParentSubModule.SubModuleConfig
  if self._BNormalPhotoShow then
    if bFromEscape then
      self:_TrackPhotoMain(SMC.ETrackButtonName_Main.Escape, SMC.ETrackType.On)
    else
      self:_TrackPhotoMain(SMC.ETrackButtonName_Main.Close, SMC.ETrackType.On)
    end
    self.ParentSubModule:TryExitSystem()
  else
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self._BNormalPhotoShow = true
    if self.RecoverSidePopupUI then
      local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
      if TargetWidegt and TargetWidegt.bIsShow then
        TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.RecoverSidePopupUI = false
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Close_OnClicked()
  self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self._BNormalPhotoShow = true
  if self.RecoverSidePopupUI then
    local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
    if TargetWidegt and TargetWidegt.bIsShow then
      TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.RecoverSidePopupUI = false
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Hide_PC_Button_Click_OnClicked()
  local SMC = self.ParentSubModule.SubModuleConfig
  if self._BNormalPhotoShow then
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.Hidden
    self._BNormalPhotoShow = false
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.HideUI, SMC.ETrackType.On)
    local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
    if TargetWidegt and TargetWidegt.bIsShow then
      TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.RecoverSidePopupUI = true
    end
  else
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self._BNormalPhotoShow = true
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.ShowUI, SMC.ETrackType.On)
    if self.RecoverSidePopupUI then
      local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
      if TargetWidegt and TargetWidegt.bIsShow then
        TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.RecoverSidePopupUI = false
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
  _SP.Logger.LogFormat("[PhotoUI]c_UMG_PhotoUI_Main:BindEvent_Button_Reset_PC_Button_Click_OnClicked")
  if self._PhotoModule then
    self._PhotoModule:ResetAllSetting()
    local photoZoom = self._DefaultZoom ~= nil and self._MaxZoom - self._DefaultZoom or 0.5
    self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Slider_Map_OnValueChanged(photoZoom)
    local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
    if TargetWidegt and TargetWidegt.bIsShow and TargetWidegt.ForceSwitchPage then
      TargetWidegt:ForceSwitchPage()
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Photo_PC_OnClicked()
  local SMC = self.ParentSubModule.SubModuleConfig
  if self._PhotoMode == SMC.EPhotoMode.Normal then
    if self._BNormalPhotoShow then
      self._PhotoModule:OnTakePhoto()
      self:_TrackPhotoMain(SMC.ETrackButtonName_Main.TakePhoto, SMC.ETrackType.On)
    else
      self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self._BNormalPhotoShow = true
      if self.RecoverSidePopupUI then
        local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
        if TargetWidegt and TargetWidegt.bIsShow then
          TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
        self.RecoverSidePopupUI = false
      end
    end
  elseif self.WidgetBinding.Button_Photo_PC_bIsEnabled then
    self._PhotoModule:OnTakePhoto()
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.TakePhoto, SMC.ETrackType.On)
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Menu_PC_Button_Click_OnClicked()
  self.WidgetBinding.Button_Menu_PC_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Setting_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_PC, "Common_In")
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_PC, "Common_Out")
  local args = {
    WidgetBP = self.WidgetBP.Setting_PC,
    AnimationName = "Common_In"
  }
  self:PlayUserWidgetAnimation(args)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
end

function c_UMG_PhotoUI_Main:OnClicked_SettingCollapsePC()
  self.WidgetBinding.Button_Menu_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_PC, "Common_In")
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_PC, "Common_Out")
  local args = {
    WidgetBP = self.WidgetBP.Setting_PC,
    AnimationName = "Common_Out"
  }
  self:PlayUserWidgetAnimation(args)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Hide_Phone_Button_Click_OnClicked()
  local SMC = self.ParentSubModule.SubModuleConfig
  if self._BNormalPhotoShow then
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.Hidden
    self._BNormalPhotoShow = false
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.HideUI, SMC.ETrackType.On)
    local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
    if TargetWidegt and TargetWidegt.bIsShow and TargetWidegt.ForceSwitchPage then
      TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.RecoverSidePopupUI = true
    end
  else
    self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self._BNormalPhotoShow = true
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.ShowUI, SMC.ETrackType.On)
    if self.RecoverSidePopupUI then
      local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
      if TargetWidegt and TargetWidegt.bIsShow then
        TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.RecoverSidePopupUI = false
    end
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Reset_Phone_Button_Click_OnClicked()
  _SP.Logger.LogFormat("[PhotoUI]c_UMG_PhotoUI_Main:BindEvent_Button_Reset_Phone_Button_Click_OnClicked")
  if self._PhotoModule then
    self._PhotoModule:ResetAllSetting()
    local photoZoom = self._DefaultZoom ~= nil and self._MaxZoom - self._DefaultZoom or 0.5
    self:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Slider_Map_OnValueChanged(photoZoom)
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Photo_Phone_OnClicked()
  local SMC = self.ParentSubModule.SubModuleConfig
  if self._PhotoMode == SMC.EPhotoMode.Normal then
    if self._BNormalPhotoShow then
      self._PhotoModule:OnTakePhoto()
      self:_TrackPhotoMain(SMC.ETrackButtonName_Main.TakePhoto, SMC.ETrackType.On)
    else
      self.WidgetBinding.Overlay_34_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self._BNormalPhotoShow = true
      if self.RecoverSidePopupUI then
        local TargetWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_SidePopup_L")
        if TargetWidegt and TargetWidegt.bIsShow then
          TargetWidegt.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
        self.RecoverSidePopupUI = false
      end
    end
  elseif self.WidgetBinding.Button_Photo_PC_bIsEnabled then
    self._PhotoModule:OnTakePhoto()
    self:_TrackPhotoMain(SMC.ETrackButtonName_Main.TakePhoto, SMC.ETrackType.On)
  end
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Menu_Phone_Button_Click_OnClicked()
  self.WidgetBinding.Button_Menu_Phone_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Setting_Phone_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_Phone, "Common_In")
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_Phone, "Common_Out")
  local args = {
    WidgetBP = self.WidgetBP.Setting_Phone,
    AnimationName = "Common_In"
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_PhotoUI_Main:OnClicked_SettingCollapsePhone()
  self.WidgetBinding.Button_Menu_Phone_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_Phone, "Common_In")
  self:StopUserWidgetAnimation(self.WidgetBP.Setting_Phone, "Common_Out")
  local args = {
    WidgetBP = self.WidgetBP.Setting_Phone,
    AnimationName = "Common_Out"
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_PhotoUI_Main:BindEvent_Button_Reset_Info_Button_Click_OnClicked()
  self.ViewModel:OpenWidget("UMG_PhotoUI_SidePopup_L")
  self.WidgetBinding.Button_Reset_Info_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_PhotoUI_Main:RecoverMainUIState()
  self.WidgetBinding.Button_Reset_Info_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_PhotoUI_Main:OnRequestPhotoDelegate(PhotoTexture)
  if PhotoTexture then
    local ShareWidegt = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_Share")
    ShareWidegt:InitData(PhotoTexture, self._BDetectionSuccess)
    self.ViewModel:OpenWidget("UMG_PhotoUI_Share")
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnRequestPhotoDelegate photoTexture is nil!")
  end
end

function c_UMG_PhotoUI_Main:OnPointWidgetCreated(UIPoolHandle)
  if not UIPoolHandle then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:OnPointWidgetCreated UIPoolHandle is nil!")
    return
  end
  self._PointPoolHandle = UIPoolHandle
  self:_TryAttachTipPointsToTrackBox()
end

function c_UMG_PhotoUI_Main:OnPhotoDetectionDelegate(bDetectionSuccess)
  if bDetectionSuccess then
    self.WidgetBinding.Photo_PC_RenderOpacity = 1
    self.WidgetBinding.Button_Photo_PC_bIsEnabled = true
    for i = 1, #self._PhotoTipPointInfo do
      if self._PhotoTipPointInfo[i].Widget then
        self._PhotoTipPointInfo[i].Widget.Image_Outline:SetColorAndOpacity(self.WidgetBP.FindColor[2])
        self._PhotoTipPointInfo[i].Widget.Image_Outline:SetDesiredSizeOverride(self.ParentSubModule.SubModuleConfig.TaskPhotoStyle.FoundSize)
        self._PhotoTipPointInfo[i].Widget.Image_Searching_Center:SetColorAndOpacity(self.WidgetBP.FindColor[2])
        self._PhotoTipPointInfo[i].Widget.Image_Find_Center:SetOpacity(1)
        self._PhotoTipPointInfo[i].Widget.Image_Searching_Center:SetOpacity(0)
        self._PhotoTipPointInfo[i].Widget.Fx_Img_Searching_Glow:SetColorAndOpacity(self.WidgetBP.FindColorToAnim[2])
        self._PhotoTipPointInfo[i].Widget.Fx_Img_Ring:SetColorAndOpacity(self.WidgetBP.FindColorToAnim[3])
        local args = {
          WidgetBP = self._PhotoTipPointInfo[i].Widget,
          AnimationName = "FindTips_In"
        }
        self:PlayUserWidgetAnimation(args)
      end
    end
  else
    self.WidgetBinding.Photo_PC_RenderOpacity = 0.6
    self.WidgetBinding.Button_Photo_PC_bIsEnabled = false
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_FindTips_Text", self.ParentSubModule.SubModuleConfig.LocID.SearchTarget)
    self.WidgetBinding.SPTextBlock_FindTips_ColorAndOpacity = self.WidgetBP.FindColor[1]
    for i = 1, #self._PhotoTipPointInfo do
      if self._PhotoTipPointInfo[i].Widget then
        self._PhotoTipPointInfo[i].Widget.Image_Outline:SetColorAndOpacity(self.WidgetBP.FindColor[1])
        self._PhotoTipPointInfo[i].Widget.Image_Outline:SetDesiredSizeOverride(self.ParentSubModule.SubModuleConfig.TaskPhotoStyle.SearchSize)
        self._PhotoTipPointInfo[i].Widget.Image_Searching_Center:SetColorAndOpacity(self.WidgetBP.FindColor[1])
        self._PhotoTipPointInfo[i].Widget.Image_Find_Center:SetOpacity(0)
        self._PhotoTipPointInfo[i].Widget.Image_Searching_Center:SetOpacity(1)
        self._PhotoTipPointInfo[i].Widget.Fx_Img_Searching_Glow:SetColorAndOpacity(self.WidgetBP.FindColorToAnim[1])
        self._PhotoTipPointInfo[i].Widget.Fx_Img_Ring:SetColorAndOpacity(self.WidgetBP.FindColorToAnim[1])
      end
    end
  end
  if bDetectionSuccess then
    self:StopAnimation("Searching_Loop")
    self:StopAnimation("FindTips_In")
    self:StopAnimation("FindTips_Out")
    self:PlayAnimation("FindTips_In")
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    self.TimerEvent_AnimFrameProcess:Reset()
    self.TimerEvent_AnimFrameProcess:Start(false, self.ParentSubModule.SubModuleConfig.FindInTime)
  else
    self.TimerEvent_AnimFrameProcess:Reset()
    if self._BDetectionSuccess then
      self:StopAnimation("FindTips_In")
      self:StopAnimation("FindTips_Out")
      self:PlayAnimation("FindTips_Out")
    end
    self:PlayAnimation("Searching_Loop", 0, 0)
  end
  self._BDetectionSuccess = bDetectionSuccess
end

function c_UMG_PhotoUI_Main:OnPointPoolExpansion(handleID)
  self:_TryAttachTipPointsToTrackBox()
end

function c_UMG_PhotoUI_Main:_TryAttachTipPointsToTrackBox()
  local pool = self._PointPoolHandle
  if not pool or not pool:IsCreateFinishedAndIdle() then
    return
  end
  if not self._PhotoModule then
    return
  end
  local TrackBox = self.WidgetBP.TrackBox
  if not TrackBox then
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:_TryAttachTipPointsToTrackBox TrackBox is nil")
    return
  end
  local targetList = self._PhotoModule:GetDetectionTipPoints()
  if not targetList or 0 == #targetList then
    return
  end
  local NeedNum = #targetList
  for i = 1, NeedNum do
    if not self._PhotoTipPointInfo[i] then
      local TipPoint = targetList[i].TipPoint
      if TipPoint then
        local Widget = pool:Pick(self.ParentSubModule, self)
        if not Widget then
          _SP.UIManager:ExpandUIPoolAsync(pool, NeedNum - (i - 1), self, self.OnPointPoolExpansion)
          return
        end
        local TrackID = TrackBox:AddTrackByWidget_CPP(Widget, TipPoint.x, TipPoint.y, TipPoint.z, 0.5, 0.5, 0, 0, 0, false, true)
        self._PhotoTipPointInfo[i] = {Widget = Widget, TrackID = TrackID}
      end
    end
  end
end

function c_UMG_PhotoUI_Main:_DetachTipPointsFromTrackBox()
  local TrackBox = self.WidgetBP and self.WidgetBP.TrackBox
  if TrackBox then
    for i = 1, #self._PhotoTipPointInfo do
      local info = self._PhotoTipPointInfo[i]
      if info then
        if info.TrackID then
          TrackBox:RemoveTrackWidgetByID_CPP(info.TrackID)
        end
        if info.Widget and self._PointPoolHandle then
          self._PointPoolHandle:Push(info.Widget)
        end
      end
    end
  end
end

function c_UMG_PhotoUI_Main:Common_In_Custom_OnAnimationEnd()
  _SP.Logger.LogFormat("[PhotoUI]c_UMG_PhotoUI_Main:Common_In_Custom_OnAnimationEnd")
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Task then
    local tempVec = UE.FVector2D(0, 0)
    local TopLeftInViewport = UE.FVector2D(0, 0)
    local RightBottomInViewport = UE.FVector2D(0, 0)
    local TargetGeometry = self.WidgetBP.FindObject:GetCachedGeometry()
    local ParentGeometry = self.WidgetBP.Overlay_TaskCamera:GetCachedGeometry()
    local TopLeft = UE.USlateBlueprintLibrary.GetLocalTopLeft(TargetGeometry)
    UE.USlateBlueprintLibrary.LocalToViewport(self.WidgetBP, ParentGeometry, TopLeft, tempVec, TopLeftInViewport)
    local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
    UE.USlateBlueprintLibrary.LocalToViewport(self.WidgetBP, ParentGeometry, TopLeft + LocalSize, tempVec, RightBottomInViewport)
    self._PhotoModule:SetDetectionRange(TopLeftInViewport, RightBottomInViewport)
    self:PlayAnimation("Loop", nil, 0)
  else
    local TargetGeometry = self.WidgetBP.Image_Photo_Normal:GetCachedGeometry()
    local TopLeft = UE.USlateBlueprintLibrary.GetLocalTopLeft(TargetGeometry)
    local RightBottom = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
    self._Image_Photo_Normal_CenterAbsolutePos = UE.USlateBlueprintLibrary.LocalToAbsolute(TargetGeometry, (TopLeft + RightBottom) / 2)
  end
  if self.AimSucceedTimerHandle then
    self.ViewModel:ClearTimer(self.AimSucceedTimerHandle)
    self.AimSucceedTimerHandle = nil
  end
end

function c_UMG_PhotoUI_Main:_OnGetDirection(TouchInfo)
  local Dir = TouchInfo.CurrentStayPos - self._Image_Photo_Normal_CenterAbsolutePos
  local AngleInRadians = UE.UKismetMathLibrary.Atan2(-Dir.Y, Dir.X)
  local HandleAngle = 90 - UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
  if HandleAngle > self.ParentSubModule.SubModuleConfig.TopOpenInterval and HandleAngle <= self.ParentSubModule.SubModuleConfig.TopClosedInterval then
    return self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top
  elseif HandleAngle > self.ParentSubModule.SubModuleConfig.RightOpenInterval and HandleAngle <= self.ParentSubModule.SubModuleConfig.RightClosedInterval then
    return self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right
  elseif HandleAngle > self.ParentSubModule.SubModuleConfig.BottomOpenInterval and HandleAngle <= self.ParentSubModule.SubModuleConfig.BottomClosedInterval then
    return self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom
  end
  return self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left
end

function c_UMG_PhotoUI_Main:_OnCameraMovedProcess()
  local TouchInfo = self.TouchInfo
  if not TouchInfo then
    self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:_OnCameraMovedProcess TouchInfo is nil!")
    return
  end
  local PhotoGeometry = self.WidgetBP.Image_Photo_Normal:GetTickSpaceGeometry()
  local BtnGeometry = self.WidgetBP.Photo_Phone:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(PhotoGeometry, TouchInfo.CurrentStayPos) and UE.USlateBlueprintLibrary.IsUnderLocation(BtnGeometry, TouchInfo.CurrentStayPos) then
    local Direction = self:_OnGetDirection(TouchInfo)
    if Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top then
      self._PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.TopVector * self.WidgetBP.CameraMovedSpeedOnPhone)
    elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right then
      self._PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.RightVector * self.WidgetBP.CameraMovedSpeedOnPhone)
    elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom then
      self._PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.BottomVector * self.WidgetBP.CameraMovedSpeedOnPhone)
    elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left then
      self._PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.LeftVector * self.WidgetBP.CameraMovedSpeedOnPhone)
    else
      _SP.Logger.LogError("c_UMG_PhotoUI_Main:_OnCameraMovedProcess Direction Error! Direction: %s", Direction)
    end
  end
end

function c_UMG_PhotoUI_Main:_PlayDirectionPressedAnim(Widget)
  self:StopUserWidgetAnimation(Widget, "Pressed")
  self:StopUserWidgetAnimation(Widget, "Unpressed")
  local args = {WidgetBP = Widget, AnimationName = "Pressed"}
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_PhotoUI_Main:_PlayDirectionUnpressedAnim(Widget)
  self:StopUserWidgetAnimation(Widget, "Pressed")
  self:StopUserWidgetAnimation(Widget, "Unpressed")
  local args = {WidgetBP = Widget, AnimationName = "Unpressed"}
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_PhotoUI_Main:_PlayDirectionPressedAnimByDirection(Direction)
  if Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top then
    self:_PlayDirectionPressedAnim(self.WidgetBP.Direction_Top)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right then
    self:_PlayDirectionPressedAnim(self.WidgetBP.Direction_Right)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom then
    self:_PlayDirectionPressedAnim(self.WidgetBP.Direction_Bottom)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left then
    self:_PlayDirectionPressedAnim(self.WidgetBP.Direction_Left)
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:_PlayDirectionPressedAnimByDirection Direction Error! Direction: %s", Direction)
  end
end

function c_UMG_PhotoUI_Main:_PlayDirectionUnPressedAnimByDirection(Direction)
  if Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Top then
    self:_PlayDirectionUnpressedAnim(self.WidgetBP.Direction_Top)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Right then
    self:_PlayDirectionUnpressedAnim(self.WidgetBP.Direction_Right)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Bottom then
    self:_PlayDirectionUnpressedAnim(self.WidgetBP.Direction_Bottom)
  elseif Direction == self.ParentSubModule.SubModuleConfig.EnumPhotoDirection.Left then
    self:_PlayDirectionUnpressedAnim(self.WidgetBP.Direction_Left)
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Main:_PlayDirectionUnPressedAnimByDirection Direction Error! Direction: %s", Direction)
  end
end

function c_UMG_PhotoUI_Main:OnPhoneTouchStarted(DelegateID, TouchInfo, TouchPos)
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
    local PhotoPanelGeometry = self.WidgetBP.Photo_Phone:GetTickSpaceGeometry()
    if UE.USlateBlueprintLibrary.IsUnderLocation(PhotoPanelGeometry, TouchInfo.CurrentStayPos) then
      self._CanPhoneTouchDrag = true
      local PhotoImageGeometry = self.WidgetBP.Image_Photo_Normal:GetTickSpaceGeometry()
      self._ABS_Origin = UE.USlateBlueprintLibrary.IsUnderLocation(PhotoImageGeometry, TouchInfo.CurrentStayPos)
      self._ABS_Old = self._ABS_Origin
      self._APressed = false
      self._APhotoHide = false
      if self._ABS_Old then
        self:StopAnimation("Photo_Phone_Pressed")
        self:PlayAnimation("Photo_Phone_Pressed", nil, nil, 0)
        self._APressed = true
        self._BS_Old = 0
      else
        if not self._APhotoHide then
          self:StopAnimation("Pressed_Change")
          self:PlayAnimation("Pressed_Change", nil, nil, 0)
          self._APhotoHide = true
        end
        self._BS_Old = self:_OnGetDirection(TouchInfo)
        self:_PlayDirectionPressedAnimByDirection(self._BS_Old)
      end
      self.TouchInfo = TouchInfo
      self.UILongPresser:EnableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
    end
  end
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_PhotoUI_Main:OnPhoneBtnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal and self._CanPhoneTouchDrag then
    local PhotoPanelGeometry = self.WidgetBP.Photo_Phone:GetTickSpaceGeometry()
    if UE.USlateBlueprintLibrary.IsUnderLocation(PhotoPanelGeometry, TouchInfo.CurrentStayPos) then
      local PhotoImageGeometry = self.WidgetBP.Image_Photo_Normal:GetTickSpaceGeometry()
      local _ABS_New = UE.USlateBlueprintLibrary.IsUnderLocation(PhotoImageGeometry, TouchInfo.CurrentStayPos)
      local _BS_New = self:_OnGetDirection(TouchInfo)
      if self._ABS_Old then
        if _ABS_New then
          self._BS_Old = 0
        else
          if self._APressed then
            self:StopAnimation("Photo_Phone_Pressed")
            self:PlayAnimation("Photo_Phone_Pressed", nil, nil, 1)
            self._APressed = false
          end
          if not self._APhotoHide then
            self:StopAnimation("Pressed_Change")
            self:PlayAnimation("Pressed_Change", nil, nil, 0)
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
      if 0 ~= self._BS_Old then
        self:_PlayDirectionUnPressedAnimByDirection(self._BS_Old)
        self._BS_Old = 0
      end
      if self._APhotoHide then
        self:StopAnimation("Pressed_Change", nil, nil, 1)
        self:PlayAnimation("Pressed_Change", nil, nil, 1)
        self._APhotoHide = false
      end
      self._CanPhoneTouchDrag = false
      self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
    end
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_PhotoUI_Main:OnPhoneBtnTouchEnded(DelegateID, TouchInfo, TouchPos)
  self.UILongPresser:DisableLongPress(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move)
  if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal and self._CanPhoneTouchDrag then
    local Geometry = self.WidgetBP.Image_Photo_Normal:GetTickSpaceGeometry()
    if self._ABS_Origin and UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchInfo.CurrentStayPos) then
      self._PhotoModule:OnTakePhoto()
    end
    if self._PhotoMode == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      local PhotoPanelGeometry = self.WidgetBP.Photo_Phone:GetTickSpaceGeometry()
      if UE.USlateBlueprintLibrary.IsUnderLocation(PhotoPanelGeometry, TouchInfo.CurrentStayPos) then
        local _BS_New = self:_OnGetDirection(TouchInfo)
        local Geometry = self.WidgetBP.Image_Photo_Normal:GetTickSpaceGeometry()
        local _ABS_New = UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchPos)
        self._ABS_Old = _ABS_New
        self._BS_Old = _BS_New
        if _ABS_New then
        else
          self:_PlayDirectionUnPressedAnimByDirection(self._BS_Old)
          self._BS_Old = 0
        end
        self.TouchInfo = TouchInfo
        if self._APressed then
          self:StopAnimation("Photo_Phone_Pressed")
          self:PlayAnimation("Photo_Phone_Pressed", nil, nil, 1)
          self._APressed = false
        end
        if self._APhotoHide then
          self:StopAnimation("Pressed_Change", nil, nil, 1)
          self:PlayAnimation("Pressed_Change", nil, nil, 1)
          self._APhotoHide = false
        end
      end
    end
  end
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_PhotoUI_Main:OnCoreTick(DeltaTime)
  self.TimerEvent_AnimFrameProcess:TickEvent(DeltaTime)
end

function c_UMG_PhotoUI_Main:FindInProcess()
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_FindTips_Text", self.ParentSubModule.SubModuleConfig.LocID.FindTarget)
  self.WidgetBinding.SPTextBlock_FindTips_ColorAndOpacity = self.WidgetBP.FindColor[2]
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_PhotoUI_Main:_TrackPhotoMain(button_name, type)
  local event_data = self.ParentSubModule:TrackGetCommonData()
  event_data.button_name = tostring(button_name)
  event_data.type = tostring(type)
  self.ParentSubModule:AppendSourceContext(event_data)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Photo, config.SubCategoryType.Photo_Main, event_data)
end

function c_UMG_PhotoUI_Main:OnPhotoSettingChanged(settingID, value)
  if settingID == _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.GuideLine then
    self:OnGuideLineSettingChange(value)
  end
end

function c_UMG_PhotoUI_Main:OnGuideLineSettingChange(Value)
  if 1 == Value then
    self.ViewModel:OpenWidget("UMG_PhotoUI_SidePopup_Line")
  else
    self.ViewModel:CloseWidget("UMG_PhotoUI_SidePopup_Line")
  end
end

return c_UMG_PhotoUI_Main
