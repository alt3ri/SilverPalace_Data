local c_UMG_CreateRole_BloodRelative_Female = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CreateRole_BloodRelative_Female:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BG_Context_Switch_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BG_Context_Switch_Light_BG_Pic_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BG_Context_Switch_Light_BG_Pic_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Input_Content_HandleKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Content_Button_EditBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Content_EditableText_Name_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Content_EditableText_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Content_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Content_Txt_Warn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Btn_Confirm_Panel_BG_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Btn_Confirm_HandleKey_LT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Btn_Confirm_Txt_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Confirm_Img_Feather_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Btn_Confirm_Btn_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BG_Context_Img_Name_Panel_Pic_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    BG_Context_Switch_Txt_Pic_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Input_Content_SPTextBlock_Title_Female_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BG_Context_Img_Name_Panel_Pic_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    BG_Context_Img_Name_Panel_Pic_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BG_Context_Img_Name_Panel_Pic_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BG_Context_Img_Name_Panel_Pic_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    BG_Context_Img_Name_Panel_Pic_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BG_Context_Img_Name_Panel_Pic_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_Content_SPTextBlock_Title_Male_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Content_Txt_Warn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex", 1)
  self.CreateRoleModule = self:GetOtherSubModule("CreateRole")
  if self.CreateRoleModule == nil then
    _SP.Logger.LogError("c_UMG_CreateRole_SelectGender:OnInitialize self.CreateRoleModule == nil")
    return
  end
  self.DelegateID = self.CreateRoleModule:RegisterSecondRoleNameDelegate(self, self.UpdateWidgetContext)
  self.ResultDelegateID = self.CreateRoleModule:RegisterCreateRoleResultDelegate(self, self.UpdateWidgetContext)
  self.WaitingDelegateID = self.CreateRoleModule:RegisterInitRoleWaitingDelegate(self, self.UpdateSubmitWaitingState)
  self.MaxLength = self.CreateRoleModule:GetNameLengthLimit()
  self.IsTextVaild = true
  self.IsFocus = false
  self.TryOnTextCommitedID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Input_Content.EditableText_Name.OnTextCommitted, self, self.OnTextCommited)
  self.TryOnTextChangedID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Input_Content.EditableText_Name.OnTextChanged, self, self.OnTextChanged)
end

function c_UMG_CreateRole_BloodRelative_Female:OnUnInitialize()
  self.MaxLength = nil
  if self.DelegateID and self.CreateRoleModule then
    self.CreateRoleModule:UnRegisterSecondRoleNameDelegate(self.DelegateID)
    self.DelegateID = nil
  end
  if self.ResultDelegateID and self.CreateRoleModule then
    self.CreateRoleModule:UnRegisterCreateRoleResultDelegate(self.ResultDelegateID)
    self.ResultDelegateID = nil
  end
  if self.WaitingDelegateID and self.CreateRoleModule then
    self.CreateRoleModule:UnRegisterInitRoleWaitingDelegate(self.WaitingDelegateID)
    self.WaitingDelegateID = nil
  end
  self.CreateRoleModule = nil
  self.IsTextVaild = nil
  self.IsFocus = nil
  self.IsWaitingNameCheck = nil
  if self.TryOnTextCommitedID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TryOnTextCommitedID)
    self.TryOnTextCommitedID = nil
  end
  if self.TryOnTextChangedID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TryOnTextChangedID)
    self.TryOnTextChangedID = nil
  end
end

function c_UMG_CreateRole_BloodRelative_Female:OnShow()
  self:OnInitNavigation()
  self:InitShowContext()
  self.WidgetBP.BG_Context:PlayAnimation(self.WidgetBP.BG_Context.Common_Loop, 0, 0)
end

function c_UMG_CreateRole_BloodRelative_Female:OnHidden()
  self:UnInitNavigation()
end

function c_UMG_CreateRole_BloodRelative_Female:Common_In_OnAnimationEnd()
end

function c_UMG_CreateRole_BloodRelative_Female:Common_Out_OnAnimationEnd()
  self.WidgetBP.UMG_Btn_Confirm:StopAnimation(self.WidgetBP.UMG_Btn_Confirm.Common_In)
  self.WidgetBP.BG_Context:StopAnimation(self.WidgetBP.BG_Context.Common_Loop)
end

function c_UMG_CreateRole_BloodRelative_Female:UpdateWidgetContext(Result, WarnText)
  if Result then
    return
  end
  if nil ~= WarnText and "" ~= WarnText then
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Text", self.ParentSubModule:MakeWarnText(WarnText))
    self:SetIllegalOrVaildStyle(false)
  else
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Text", "")
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:RefreshWaitingState()
end

function c_UMG_CreateRole_BloodRelative_Female:UpdateSubmitWaitingState(is_waiting)
  if not is_waiting then
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Text", "")
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWaitingState(is_waiting)
end

function c_UMG_CreateRole_BloodRelative_Female:InitShowContext()
  self.IsFocus = false
  self.IsWaitingNameCheck = false
  self.WidgetBP.Input_Content.EditableText_Name:SetIsReadOnly(false)
  self:SetWidgetLuaBindingLocalizedText("Input_Content_SPTextBlock_Title_Female_Text", 1011200003)
  self:SetWidgetLuaBindingLocalizedText("Input_Content_SPTextBlock_Title_Male_Text", 1011200003)
  self:SetWidgetLuaBindingLocalizedText("Input_Content_EditableText_Name_HintText", 1011200004)
  self:SetWidgetLuaBindingLocalizedText("Input_Content_Txt_Num_Text", 1011200005, nil, 0, self.MaxLength)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Confirm_Txt_Confirm_Text", 1011200011)
  self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Img_Feather_ColorAndOpacity", self.WidgetBP.FeatherColor[1])
  self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("BG_Context_Img_Name_Panel_Pic_ColorAndOpacity", self.WidgetBP.Img_Pic_Color[1])
  local DefaultName = self.CreateRoleModule and self.CreateRoleModule:GetSecondRoleName() or ""
  if "" == DefaultName then
    DefaultName = _SP.MultiLanguageManager:GetLanguageTransData(1011200016)
  end
  self.WidgetBP.Input_Content.EditableText_Name:SetText(DefaultName)
  self:SetLengthIsZeroStyle()
  self:JudgeBtnEnable(DefaultName)
end

function c_UMG_CreateRole_BloodRelative_Female:SetIllegalOrVaildStyle(bEnable)
  if bEnable then
    self.WidgetBP.UMG_Btn_Confirm:SetTextColor(true)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Btn_Confirm_bIsEnabled", true)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Img_Feather_ColorAndOpacity", self.WidgetBP.FeatherColor[1])
    self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_ActiveWidgetIndex", 1)
    if not self.IsTextVaild then
      self.WidgetBP.Input_Content:PlayAnimation(self.WidgetBP.Input_Content.Anim_Warn_Out)
    end
    if self.IsFocus then
      self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 0)
    end
    self:SetWidgetLuaBindingValue("BG_Context_Img_Name_Panel_Pic_ColorAndOpacity", self.WidgetBP.Img_Pic_Color[1])
    self.IsTextVaild = true
  else
    self.WidgetBP.UMG_Btn_Confirm:SetTextColor(false)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Btn_Confirm_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Img_Feather_ColorAndOpacity", self.WidgetBP.FeatherColor[2])
    self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Input_Content:PlayAnimation(self.WidgetBP.Input_Content.Anim_Warn_In)
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.BG_Context:PlayAnimation(self.WidgetBP.BG_Context.Ani_Light_In_Red)
    if self.IsFocus then
      self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 1)
    end
    self:SetWidgetLuaBindingValue("BG_Context_Img_Name_Panel_Pic_ColorAndOpacity", self.WidgetBP.Img_Pic_Color[2])
    self.IsTextVaild = false
  end
end

function c_UMG_CreateRole_BloodRelative_Female:SetLengthIsZeroStyle()
  self.WidgetBP.UMG_Btn_Confirm:SetTextColor(false)
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Btn_Confirm_bIsEnabled", false)
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Img_Feather_ColorAndOpacity", self.WidgetBP.FeatherColor[2])
  self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_ActiveWidgetIndex", 1)
  if not self.IsTextVaild then
    self.WidgetBP.Input_Content:PlayAnimation(self.WidgetBP.Input_Content.Anim_Warn_Out)
  end
  self:SetWidgetLuaBindingValue("BG_Context_Img_Name_Panel_Pic_ColorAndOpacity", self.WidgetBP.Img_Pic_Color[1])
  self.IsTextVaild = true
  if self.IsFocus then
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 0)
  end
end

function c_UMG_CreateRole_BloodRelative_Female:SetWaitingState(bWaiting)
  self.IsWaitingNameCheck = bWaiting
  self.WidgetBP.Input_Content.EditableText_Name:SetIsReadOnly(bWaiting)
  if bWaiting then
    self.WidgetBP.UMG_Btn_Confirm:SetTextColor(false)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Btn_Confirm_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Switch_Color_BG_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Img_Feather_ColorAndOpacity", self.WidgetBP.FeatherColor[2])
  elseif self.IsTextVaild then
    self:SetIllegalOrVaildStyle(true)
  end
end

function c_UMG_CreateRole_BloodRelative_Female:RefreshWaitingState()
  if self.CreateRoleModule == nil then
    return
  end
  self:SetWaitingState(self.CreateRoleModule:IsWaitingInitRoleResponse())
end

function c_UMG_CreateRole_BloodRelative_Female:GetCurInputString()
  if self.WidgetBP.Input_Content.EditableText_Name then
    return tostring(self.WidgetBP.Input_Content.EditableText_Name:GetText())
  end
  return ""
end

function c_UMG_CreateRole_BloodRelative_Female:JudgeBtnEnable(InText)
  if self.CreateRoleModule == nil then
    return
  end
  local len = self.CreateRoleModule:GetNameLength(tostring(InText))
  if 0 == len or len > self.MaxLength then
    if len > self.MaxLength then
      local RedLen = {}
      RedLen[1] = "<H_Red24_A>"
      RedLen[2] = tostring(len)
      RedLen[3] = "</>"
      self:SetWidgetLuaBindingLocalizedText("Input_Content_Txt_Num_Text", 1011200005, nil, table.concat(RedLen), self.MaxLength)
      self:SetIllegalOrVaildStyle(false)
      self:SetWidgetLuaBindingValue("Input_Content_Txt_Warn_Text", self.ParentSubModule:MakeWarnTrans(1011200007))
    else
      self:SetWidgetLuaBindingLocalizedText("Input_Content_Txt_Num_Text", 1011200005, nil, len, self.MaxLength)
      self:SetLengthIsZeroStyle()
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Input_Content_Txt_Num_Text", 1011200005, nil, len, self.MaxLength)
    self:SetIllegalOrVaildStyle(true)
  end
end

function c_UMG_CreateRole_BloodRelative_Female:TryClipName(Text)
  if self.CreateRoleModule == nil then
    return
  end
  local InText = Text or self:GetCurInputString()
  local len = self.CreateRoleModule:GetNameLength(tostring(InText))
  if len > self.MaxLength then
    local NewText = self.CreateRoleModule:ClipInputString(InText)
    self.WidgetBP.Input_Content.EditableText_Name:SetText(NewText)
    return NewText
  end
  return InText
end

function c_UMG_CreateRole_BloodRelative_Female:OnTextCommited(DelegateID, Text)
  if self.IsWaitingNameCheck then
    return
  end
  self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Input_Content_Button_EditBox_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Input_Content_EditableText_Name_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IsFocus = false
  self:TryClipName(Text)
end

function c_UMG_CreateRole_BloodRelative_Female:OnTextChanged(DelegateID, Text)
  if self.IsWaitingNameCheck then
    return
  end
  if self.WidgetBP.Input_Content.EditableText_Name:IsComposing() then
    return
  end
  local NewText = self:TryClipName(Text)
  self:JudgeBtnEnable(NewText)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_Input_Content_Button_EditBox_OnClicked()
  if self.IsWaitingNameCheck then
    return
  end
  self.WidgetBP.Input_Content.EditableText_Name:SetFocus()
  self.IsFocus = true
  if not self.IsTextVaild then
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 1)
  else
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Txt_Pic_ActiveWidgetIndex", 0)
  end
  if not self.WidgetBP.BG_Context.Switch_Light_BG_Pic:IsVisible() then
    self.WidgetBP.BG_Context:PlayAnimation(self.WidgetBP.BG_Context.Ani_Light_In_Blue)
    self:SetWidgetLuaBindingValue("BG_Context_Switch_Light_BG_Pic_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.BG_Context:StopAnimation(self.WidgetBP.BG_Context.Ani_Light_In_Red)
    self.WidgetBP.BG_Context:PlayAnimation(self.WidgetBP.BG_Context.Ani_Light_In_Blue)
  end
  self:SetWidgetLuaBindingValue("Input_Content_Button_EditBox_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Input_Content_EditableText_Name_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_Input_Content_Button_EditBox_OnHovered()
  if self.IsWaitingNameCheck then
    return
  end
  if not self.IsTextVaild then
    return
  end
  self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 1)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_Input_Content_Button_EditBox_OnUnhovered()
  if self.IsWaitingNameCheck then
    return
  end
  if not self.IsTextVaild then
    return
  end
  self:SetWidgetLuaBindingValue("BG_Context_Switch_BG_ActiveWidgetIndex", 0)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_UMG_Btn_Confirm_Btn_Confirm_OnClicked()
  if self.IsWaitingNameCheck then
    return
  end
  if self.CreateRoleModule ~= nil and self.CreateRoleModule:IsWaitingInitRoleResponse() then
    return
  end
  local InText = self:GetCurInputString()
  if self.CreateRoleModule then
    self.CreateRoleModule:ConfirmSisterAsSecondRole(InText)
    self:RefreshWaitingState()
  end
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_UMG_Btn_Confirm_Btn_Confirm_OnHovered()
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Panel_BG_State_ActiveWidgetIndex", 1)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_UMG_Btn_Confirm_Btn_Confirm_OnUnhovered()
  self:SetWidgetLuaBindingValue("UMG_Btn_Confirm_Panel_BG_State_ActiveWidgetIndex", 0)
end

function c_UMG_CreateRole_BloodRelative_Female:BindEvent_Btn_Close_Back_btn_OnClicked()
  if self.CreateRoleModule then
    self.CreateRoleModule:RegretBrotherAsFirstRole()
  end
end

function c_UMG_CreateRole_BloodRelative_Female:OnInitNavigation()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CreateRole_BloodRelative_Female:UnInitNavigation()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
end

function c_UMG_CreateRole_BloodRelative_Female:OnInputDeviceChanged(DeviceType)
end

function c_UMG_CreateRole_BloodRelative_Female:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if false ~= IsPressed then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if self.WidgetBP.Input_Content.EditableText_Name:HasAnyUserFocus() then
      UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
    else
      self.WidgetBP.Btn_Close.UMG_Common_Btn_CloseGroup.Btn_ClickArea.OnClicked:Broadcast()
    end
    return true
  end
  return false
end

return c_UMG_CreateRole_BloodRelative_Female
