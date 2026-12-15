local c_UMG_Scenario_DialogueB = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DialogueB:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_Hypertext_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichTextBlock_Hypertext_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:OnInitialize")
  self.skipBtnShow = true
  self.canSkip = true
end

function c_UMG_Scenario_DialogueB:OnUnInitialize()
  self.ScenarioUILayoutActive = false
  self:SetScenarioUILayout(nil)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:OnUnInitialize")
end

function c_UMG_Scenario_DialogueB:SetScenarioUILayout(Layout)
  if self.ScenarioUILayout == Layout then
    return
  end
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Unregister(self, true)
  end
  self.ScenarioUILayout = Layout
  if Layout and self.ScenarioUILayoutActive then
    Layout:Register(self, self:GetScenarioUILayoutDefinition())
  end
end

function c_UMG_Scenario_DialogueB:GetScenarioUILayoutDefinition()
  local Widget = self.WidgetBP
  local DeviceWidget = Widget.TextView
  for _ = 1, 3 do
    DeviceWidget = DeviceWidget and DeviceWidget:GetParent()
  end
  return {
    Role = "Subtitle",
    Widgets = {
      Widget.HorizontalBox_1 and Widget.HorizontalBox_1:GetParent()
    },
    MeasureWidgets = {
      Widget.HorizontalBox_1,
      Widget.HorizontalBox_2
    },
    DeviceWidget = DeviceWidget
  }
end

function c_UMG_Scenario_DialogueB:MarkScenarioUILayoutDirty()
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Restore(self)
    self.ScenarioUILayout:MarkDirty(self)
  end
end

function c_UMG_Scenario_DialogueB:ResetSkipButtonAnimationState()
  if not self.WidgetBP or not self.WidgetBP.UMG_Scenario_Skip then
    return
  end
  local ScenarioSkipWidget = self.WidgetBP.UMG_Scenario_Skip
  local CommonOutAnimation = ScenarioSkipWidget.Common_Out
  local CommonInAnimation = ScenarioSkipWidget.Common_In
  if not CommonOutAnimation or not CommonInAnimation then
    return
  end
  ScenarioSkipWidget:StopAnimation(CommonOutAnimation)
  ScenarioSkipWidget:StopAnimation(CommonInAnimation)
  ScenarioSkipWidget:PlayAnimation(CommonInAnimation)
end

function c_UMG_Scenario_DialogueB:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:OnShow")
  self.LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self.ColonString = "\239\188\154"
  if self.LanguageType ~= _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh then
    self.ColonString = ":"
  elseif "c_zh" ~= _SP.MultiLanguageManager.LanguageTable then
    self.ColonString = ":"
  end
  self.bindID = self.ParentSubModule.SubSystems.ScenarioUISys.OnShowSkipBtnEvent:Register(self, self.OnHideSkipBtn)
  self.registId1 = self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:Register(self, self.ShowLine)
  self.registId2 = self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:Register(self, self.ShowSpeaker)
  self.registId3 = self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:Register(self, self.HideCurrentLine)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    self.LK_Gamepad_RightAxis_Handle = InputSys:BindLogicKeyAxisValueEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis, self, self.OnMouseRightAxis)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_AutoPlay_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  self.NextSlot = 1
  self.SlotLineMap = {
    [1] = nil,
    [2] = nil
  }
  self.needAnimation = true
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled", true)
  self.skipBtnShow = true
  self.canSkip = true
  self:ResetSkipButtonAnimationState()
  self.ParentSubModule.SubSystems.ScenarioUISys:OnShowSkipBtn(self.skipBtnShow)
  self.ScenarioUILayoutActive = true
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Register(self, self:GetScenarioUILayoutDefinition())
  end
end

function c_UMG_Scenario_DialogueB:SetSkipState(canSkip)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:SetSkipState" .. tostring(canSkip))
  self.canSkip = canSkip
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Visibility", self.canSkip and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_DialogueB:OnHidden()
  self.ScenarioUILayoutActive = false
  self:SetScenarioUILayout(nil)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:OnHidden")
  self.ParentSubModule.SubSystems.ScenarioUISys.OnShowSkipBtnEvent:UnRegister(self.bindID)
  self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:UnRegister(self.registId1)
  self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:UnRegister(self.registId2)
  self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:UnRegister(self.registId3)
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Gamepad_RightAxis_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Gamepad_RightAxis_Handle)
    self.LK_Gamepad_RightAxis_Handle = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.NextSlot = 1
  self.SlotLineMap = {
    [1] = nil,
    [2] = nil
  }
  self.skipBtnShow = false
end

function c_UMG_Scenario_DialogueB:OnMouseRightAxis(_, MoveVec)
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:OnMouseMoved(MoveVec)
  end
end

function c_UMG_Scenario_DialogueB:ShowSpeaker(speakerID, LineID)
  self:MarkScenarioUILayoutDirty()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:ShowSpeaker:" .. tostring(speakerID))
  local VMBindingName = "Name_1_Text"
  if nil ~= LineID then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:ShowSpeaker - Multi line number : " .. tostring(LineID))
    local TargetSlot
    for Slot = 1, 2 do
      if self.SlotLineMap[Slot] == LineID then
        TargetSlot = Slot
        break
      end
    end
    if 2 == TargetSlot then
      VMBindingName = "Name_2_Text"
    end
  end
  local speakerId = tonumber(speakerID)
  if 0 == speakerId then
    self:SetWidgetLuaBindingValue(VMBindingName, "")
  else
    local speakerRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, speakerId)
    if speakerRow then
      local speakerName = ""
      local NameFormatText = self.ParentSubModule.SubSystems.ScenarioUISys:GetGeneralTransFormatText(speakerRow.TextID)
      if NameFormatText then
        speakerName = NameFormatText .. self.ColonString
      end
      self:SetWidgetLuaBindingValue(VMBindingName, speakerName)
    else
      self:SetWidgetLuaBindingValue(VMBindingName, "")
      _SP.Logger.LogWarn("speakerId\239\188\154" .. speakerID .. " not in the table ScenarioSpeakerNameConfig")
    end
  end
end

function c_UMG_Scenario_DialogueB:ShowLine(text, LineID)
  self:MarkScenarioUILayoutDirty()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:ShowLine" .. tostring(text))
  if nil ~= LineID then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:ShowLine - Multi line number : " .. tostring(LineID))
    local Slot = self.NextSlot
    if nil ~= self.SlotLineMap[Slot] then
      local OtherSlot = 1 == Slot and 2 or 1
      if nil == self.SlotLineMap[OtherSlot] then
        Slot = OtherSlot
      end
    end
    if nil ~= self.SlotLineMap[Slot] then
      if 1 == Slot then
        self:SetWidgetLuaBindingValue("HorizontalBox_1_Visibility", UE.ESlateVisibility.Collapsed)
      else
        self:SetWidgetLuaBindingValue("HorizontalBox_2_Visibility", UE.ESlateVisibility.Collapsed)
      end
    end
    if 1 == Slot then
      self:SetWidgetLuaBindingScenarioLocalized("SPRichTextBlock_Hypertext_1_Text", tonumber(text))
      self:SetWidgetLuaBindingValue("HorizontalBox_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingScenarioLocalized("SPRichTextBlock_Hypertext_2_Text", tonumber(text))
      self:SetWidgetLuaBindingValue("HorizontalBox_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.SlotLineMap[Slot] = LineID
    self.NextSlot = 1 == Slot and 2 or 1
  else
    self:SetWidgetLuaBindingScenarioLocalized("SPRichTextBlock_Hypertext_1_Text", tonumber(text))
    self:SetWidgetLuaBindingValue("HorizontalBox_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("HorizontalBox_2_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Scenario_DialogueB:HideCurrentLine(LineID)
  self:MarkScenarioUILayoutDirty()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:HideCurrentLine")
  local TargetSlot
  if nil ~= LineID then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:HideCurrentLine - Multi line number : " .. tostring(LineID))
    for Slot = 1, 2 do
      if self.SlotLineMap[Slot] == LineID then
        TargetSlot = Slot
        break
      end
    end
  end
  if nil ~= TargetSlot then
    if 1 == TargetSlot then
      self:SetWidgetLuaBindingValue("HorizontalBox_1_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("HorizontalBox_2_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self.SlotLineMap[TargetSlot] = nil
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_1_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HorizontalBox_2_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_DialogueB:OnHideSkipBtn()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:OnHideSkipBtn")
  self.skipBtnShow = false
  self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled", false)
  self.WidgetBP.UMG_Scenario_Skip:PlayAnimation(self.WidgetBP.UMG_Scenario_Skip.Common_Out)
end

function c_UMG_Scenario_DialogueB:XBox_Skip_OnButtonClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:XBox_Skip_OnButtonClicked")
  if not self.canSkip then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:XBox_Skip_OnButtonClicked return:canSkip is false")
    return
  end
  if self.skipBtnShow then
    self.ParentSubModule.SubSystems.ScenarioUISys:OnSkipCurScenarioClick()
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled", true)
    self.WidgetBP.UMG_Scenario_Skip:PlayAnimation(self.WidgetBP.UMG_Scenario_Skip.Common_In)
    self.skipBtnShow = true
    self.ParentSubModule.SubSystems.ScenarioUISys:OnShowSkipBtn(self.skipBtnShow)
  end
end

function c_UMG_Scenario_DialogueB:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked")
  if not self.canSkip then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked return: canSkip is false")
    return
  end
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
  self.ParentSubModule.SubSystems.ScenarioUISys:OnSkipCurScenarioClick()
end

function c_UMG_Scenario_DialogueB:VisibilitySkip_Button_OnButtonClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:VisibilitySkip_Button_OnButtonClicked")
  if not self.canSkip then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB:VisibilitySkip_Button_OnButtonClicked return: canSkip is false")
    return
  end
  if self.skipBtnShow then
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled", true)
    self.WidgetBP.UMG_Scenario_Skip:PlayAnimation(self.WidgetBP.UMG_Scenario_Skip.Common_In)
    self.skipBtnShow = true
    self.ParentSubModule.SubSystems.ScenarioUISys:OnShowSkipBtn(self.skipBtnShow)
  end
end

function c_UMG_Scenario_DialogueB:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if not self.canSkip or true ~= IsPressed or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    return false
  end
  if self.skipBtnShow and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    self:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  end
  if self.skipBtnShow then
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled", true)
    self.WidgetBP.UMG_Scenario_Skip:PlayAnimation(self.WidgetBP.UMG_Scenario_Skip.Common_In)
    self.skipBtnShow = true
    self.ParentSubModule.SubSystems.ScenarioUISys:OnShowSkipBtn(self.skipBtnShow)
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
    if ScenarioUISys then
      ScenarioUISys:OnMouseMoved(UIInputEvent.AxisValue)
    end
  end
  return true
end

function c_UMG_Scenario_DialogueB:_Out_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB:_Out_OnAnimationEnd")
  if self.ParentSubModule.SubSystems.ScenarioUISys:UIStyleIsVaild(_SP.DataManager.DataEnumTypeConfig.ScenarioType.B, 1) then
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_DialogueB:RefreshBindKeyState()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Scenario_DialogueB
