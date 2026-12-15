local c_UMG_Common_AnnotationPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_AnnotationPopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Annotation_Text_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AnnotationCloseTipVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AnnotationGamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_ScrollTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_ScrollTip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_CloseTip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PopupSystem = self.ParentSubModule:GetSubModuleSystem("PopupSystem")
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.View_Annotation.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self:SetWidgetLuaBindingLocalizedText("Annotation_Text_Tip", 1910000034)
  self:SetWidgetLuaBindingLocalizedText("RTB_ScrollTip_Text", 1910000177)
  self:SetWidgetLuaBindingLocalizedText("RTB_CloseTip_Text", 1910000178)
  self:SetWidgetLuaBindingValue("RTB_ScrollTip_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Common_AnnotationPopup:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
end

function c_UMG_Common_AnnotationPopup:OnEntryInitialized(DelegateID, Index, Widget)
  local AnnotationInfo = self.AnnotationList[Index + 1]
  if not AnnotationInfo then
    return
  end
  local AnnotationConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Annotation, AnnotationInfo.ID)
  if not AnnotationConfig then
    return
  end
  Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AnnotationConfig.Name or 1010700073))
  local OriginalStr = _SP.MultiLanguageManager:GetLanguageTransData(AnnotationConfig.Desc)
  local ValueTbl = AnnotationConfig.DescValue
  if ValueTbl and #ValueTbl > 0 then
    for i, Info in ipairs(ValueTbl) do
      local ReplaceStr = string.format("{%d}", i - 1)
      local valueText = string.gsub(Info, "%%", "%%%%")
      OriginalStr = string.gsub(OriginalStr, ReplaceStr, valueText)
    end
  end
  Widget.Text_Details:SetText(OriginalStr)
end

function c_UMG_Common_AnnotationPopup:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Common_AnnotationPopup:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_Common_AnnotationPopup:Open(IDList)
  self.AnnotationList = IDList
  self.WidgetBP.View_Annotation:BP_SetListItems(#self.AnnotationList)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Common_AnnotationPopup:Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.PopupSystem:ExitAnnotation()
end

function c_UMG_Common_AnnotationPopup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if true == bIsTrigger then
      self:Btn_Close_OnClicked()
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIUtil.ScrollBoxNavigationHappened(self.WidgetBP.AnnotationSPScrollBox, UIInputEvent.AxisValue)
    end
    return true
  end
  return true
end

function c_UMG_Common_AnnotationPopup:SetNavigationToDefault()
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Text_Tip)
end

function c_UMG_Common_AnnotationPopup:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetNavigationToDefault()
    self:SetWidgetLuaBindingValue("AnnotationGamepadVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("AnnotationCloseTipVisi", UE.ESlateVisibility.Collapsed)
  elseif 1 == InputDeviceType then
    self:SetWidgetLuaBindingValue("AnnotationGamepadVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("AnnotationCloseTipVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_Common_AnnotationPopup
