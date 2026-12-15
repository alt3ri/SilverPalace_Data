local c_UMG_BW_IIUI_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Continue_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_Continue_Text_Info_Text = ""
  self.WidgetBinding.Btn_Exit_Text_Info_Text = ""
  self.WidgetBinding.TextBlock_Title_Text = ""
  self:SetWidgetLuaBindingLocalizedText("Btn_Continue_Text_Info_Text", 1080100025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Text_Info_Text", 1080100026)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Title_Text", 1080100005)
  self.ClueList = {}
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Information.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.bFirstOpen = true
  self.bExit = false
  self.TimeOfDelayPlayCollectAnimation = 0.8
  self.Timer_DelayPlayCollectAnimation = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayPlayCollectAnimation:Bind(self, self.OnDelayPlayCollectAnim)
end

function c_UMG_BW_IIUI_Settlement:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
end

function c_UMG_BW_IIUI_Settlement:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BW_IIUI_Settlement:OnHidden()
  self:StopAnimation("Finish_Animation")
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BW_IIUI_Settlement:OnCoreTick(DeltaTime)
  self.Timer_DelayPlayCollectAnimation:TickEvent(DeltaTime)
end

function c_UMG_BW_IIUI_Settlement:OnShow_ControllerBase()
  local btoShow = self.bIsShow == false
  if true == btoShow then
    self.bIsShow = true
    if _SP.GEnv.PrintViewModelEvent then
      _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:OnShow_ControllerBase name : %s SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)", tostring(self.WidgetName))
    end
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:OnWidgetOpened(self.ControllerID, self.WidgetPath)
    if self.bFirstOpen then
      self.bFirstOpen = false
      self:StopAnimation("Exit_Animation")
      self:StopAnimation("Common_Out")
      self:PlayAnimation("Finish_Animation")
      self.Timer_DelayPlayCollectAnimation:Start(false, self.TimeOfDelayPlayCollectAnimation)
    else
      self:StopAnimation("Exit_Animation")
      self:StopAnimation("Common_Out")
      self:PlayCommonStateAnimation("Common_In")
      self:PlayCollectNoFlashAnim()
    end
    self:OnShow()
  end
end

function c_UMG_BW_IIUI_Settlement:OnHide_ControllerBase()
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID)
    self:OnHidden()
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    if self.bExit then
      self:StopAnimation("Finish_Animation")
      self:StopAnimation("Common_In")
      self:PlayAnimation("Exit_Animation")
    else
      self:StopAnimation("Finish_Animation")
      self:StopAnimation("Common_In")
      self:PlayCommonStateAnimation("Common_Out")
    end
  end
end

function c_UMG_BW_IIUI_Settlement:Open(InClueList)
  self.ClueList = InClueList
  self.WidgetBP.UniFallView_Information:BP_ResetItems(#self.ClueList)
  if self.InspectItemUISystem:ShouldShowContinue() then
    self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_Settlement:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_Settlement:OnEntryInitialized(DelegateID, itemIndex, Widget)
  local Clue = self.ClueList[itemIndex + 1]
  if Clue then
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(Clue.ClueDescID)
    Widget.TextBlock_Content:SetText(DescText)
  end
end

function c_UMG_BW_IIUI_Settlement:OnDelayPlayCollectAnim()
  for index, value in ipairs(self.ClueList) do
    local Widget = self.WidgetBP.UniFallView_Information:GetEntryWidgetFromItem(index - 1)
    if Widget then
      Widget:PlayAnimation(Widget.Clue_Collect)
    end
  end
end

function c_UMG_BW_IIUI_Settlement:PlayCollectNoFlashAnim()
  for index, value in ipairs(self.ClueList) do
    local Widget = self.WidgetBP.UniFallView_Information:GetEntryWidgetFromItem(index - 1)
    if Widget then
      Widget:PlayAnimation(Widget.Clue_Collect_NoFlash)
    end
  end
end

function c_UMG_BW_IIUI_Settlement:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurrentInputDevice then
    return false
  end
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      _SP.AudioUtil.PlayAudioAt2DSync(14007)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      _SP.AudioUtil.PlayAudioAt2DSync(14007)
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:BindEvent_Btn_Continue_ButtonClickedEvent()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:BindEvent_Btn_Exit_ButtonClickedEvent()
    return true
  end
  return false
end

function c_UMG_BW_IIUI_Settlement:BindEvent_Btn_Continue_ButtonClickedEvent()
  if self.WidgetBinding.Btn_Continue_Visibility == UE.ESlateVisibility.Collapsed or self.bExit then
    return
  end
  if self.TransitionID then
    return
  end
  self.TransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard, 0.5, "c_UMG_BW_IIUI_Settlement:OnContinue")
  if self.TransitionID then
    _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self.OnContinueFadeInComplete, nil)
  else
    self:OnContinueFadeInComplete()
  end
end

function c_UMG_BW_IIUI_Settlement:OnContinueFadeInComplete()
  if self.TransitionID then
    _SP.UIManager:EndTransition(self.TransitionID, nil, "c_UMG_BW_IIUI_Settlement:OnContinueFadeInFinished")
    self.TransitionID = nil
  end
  self.InspectItemUISystem:TryEnterEnjoymentMode()
end

function c_UMG_BW_IIUI_Settlement:BindEvent_Btn_Exit_ButtonClickedEvent()
  self.bExit = true
  self.InspectItemUISystem:TryExitCurScene()
end

return c_UMG_BW_IIUI_Settlement
