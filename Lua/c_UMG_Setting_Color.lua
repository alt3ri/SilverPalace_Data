local c_UMG_Setting_Color = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Setting_Color:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Rent_Collection_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Prompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Brightness_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Brightness_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Brightness_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Saturation_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Saturation_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Saturation_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Contrast_Ratio_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Contrast_Ratio_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Contrast_Ratio_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Rent_Collection_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Saturation_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Contrast_Ratio_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GameSettingUISystem = self.ParentSubModule.SubSystems.GameSettingUI
  self.BrightnessSettingId = _SP.DataManager.DataEnumTypeConfig.ESettingID.Color_Brightness
  self.SaturationSettingId = _SP.DataManager.DataEnumTypeConfig.ESettingID.Color_Saturation
  self.ContrastSettingId = _SP.DataManager.DataEnumTypeConfig.ESettingID.Color_Contrast
  self.SettingMap = {
    [self.BrightnessSettingId] = {
      Widget = self.WidgetBP.Setting_Brightness,
      TitleVM = "Setting_Brightness_Txt_Title_Text",
      TransID = 1010300033,
      PercentVM = "Setting_Brightness_Progress_Settings_Percent",
      SiderValueVM = "Setting_Brightness_Txt_Sound_Num_Text"
    },
    [self.SaturationSettingId] = {
      Widget = self.WidgetBP.Setting_Saturation,
      TitleVM = "Setting_Saturation_Txt_Title_Text",
      TransID = 1010300034,
      PercentVM = "Setting_Saturation_Progress_Settings_Percent",
      SiderValueVM = "Setting_Saturation_Txt_Sound_Num_Text"
    },
    [self.ContrastSettingId] = {
      Widget = self.WidgetBP.Setting_Contrast_Ratio,
      TitleVM = "Setting_Contrast_Ratio_Txt_Title_Text",
      TransID = 1010300035,
      PercentVM = "Setting_Contrast_Ratio_Progress_Settings_Percent",
      SiderValueVM = "Setting_Contrast_Ratio_Txt_Sound_Num_Text"
    }
  }
  self.WidgetBinding.Setting_Brightness_Switcher_Settings_ActiveWidgetIndex = 1
  self.WidgetBinding.Setting_Brightness_Panel_Sound_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Brightness_Overlay_944_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Brightness_Txt_Key_Left_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001007)
  self.WidgetBinding.Setting_Brightness_Txt_Key_Right_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001008)
  self.WidgetBP.Setting_Brightness.UMG_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Setting_Saturation_Switcher_Settings_ActiveWidgetIndex = 1
  self.WidgetBinding.Setting_Saturation_Panel_Sound_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Saturation_Overlay_944_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Saturation_Txt_Key_Left_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001007)
  self.WidgetBinding.Setting_Saturation_Txt_Key_Right_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001008)
  self.WidgetBP.Setting_Saturation.UMG_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Setting_Contrast_Ratio_Switcher_Settings_ActiveWidgetIndex = 1
  self.WidgetBinding.Setting_Contrast_Ratio_Panel_Sound_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Contrast_Ratio_Overlay_944_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Setting_Contrast_Ratio_Txt_Key_Left_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001007)
  self.WidgetBinding.Setting_Contrast_Ratio_Txt_Key_Right_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(1000001008)
  self.WidgetBP.Setting_Contrast_Ratio.UMG_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Setting_Color:OnUnInitialize()
  self.GameSettingUISystem = nil
  self.BrightnessSettingId = nil
  self.SaturationSettingId = nil
  self.ContrastSettingId = nil
  self.SettingMap = nil
end

function c_UMG_Setting_Color:OnShow()
  self.OldBrightnessValue = _SP.GameSettingSystem:GetSettingValue(self.BrightnessSettingId)
  self.OldSaturationValue = _SP.GameSettingSystem:GetSettingValue(self.SaturationSettingId)
  self.OldContrastValue = _SP.GameSettingSystem:GetSettingValue(self.ContrastSettingId)
  self:InitText()
  self:UpdateSetting()
  self:BindSliderEvent()
end

function c_UMG_Setting_Color:OnHidden()
  self.OldBrightnessValue = nil
  self.OldSaturationValue = nil
  self.OldContrastValue = nil
  self:UnBindSliderEvent()
end

function c_UMG_Setting_Color:InitText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010300032)
  self:SetWidgetLuaBindingLocalizedText("Txt_Prompt_Text", 1010300036)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Text_Info_Text", 1010300037)
  self:SetWidgetLuaBindingLocalizedText("Btn_Rent_Collection_Text_Info_Text", 1010300038)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Rent_Collection_Key_Console_WBPText", 1000001001)
end

function c_UMG_Setting_Color:UpdateSetting()
  for key, value in pairs(self.SettingMap) do
    self:SetWidgetLuaBindingLocalizedText(value.TitleVM, value.TransID)
    local slider = value.Widget.Slider_Settings
    self:InitSlider(key, slider)
  end
  self:_manualSliderChange()
  self:InitImageEffect()
end

function c_UMG_Setting_Color:InitSlider(settingId, slider)
  local optionInfo = _SP.GameSettingSystem:GetSettingOption(settingId)
  if not optionInfo then
    return
  end
  local settingSaveInfo = _SP.GameSettingSystem:GetSettingInfo(settingId)
  if not settingSaveInfo then
    return
  end
  local maxValue = optionInfo.Option.Max
  local minValue = optionInfo.Option.Min
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, 1)
  if not settingInfo then
    return
  end
  local step = tonumber(settingInfo.FloatStep)
  _SP.UIUtil.InitSlider(slider, maxValue, minValue, step)
  _SP.UIUtil.ChangeSliderValueWithoutNotifyChange(slider, settingSaveInfo.Value or 50)
end

function c_UMG_Setting_Color:_manualSliderChange()
  for settingId, info in pairs(self.SettingMap) do
    local slider = info.Widget.Slider_Settings
    self:OnSliderValueChanged(slider, info.PercentVM, info.SiderValueVM, settingId)
  end
end

function c_UMG_Setting_Color:InitImageEffect()
  self:UpdateImageEffect(self.SaturationSettingId)
  self:UpdateImageEffect(self.BrightnessSettingId)
  self:UpdateImageEffect(self.ContrastSettingId)
end

function c_UMG_Setting_Color:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Setting_Color:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(bFromHomeBtn)
  local BrightnessValue = self.WidgetBP.Setting_Brightness.Slider_Settings:GetValue()
  local SaturationValue = self.WidgetBP.Setting_Saturation.Slider_Settings:GetValue()
  local ContrastValue = self.WidgetBP.Setting_Contrast_Ratio.Slider_Settings:GetValue()
  if self.OldBrightnessValue == BrightnessValue and self.OldSaturationValue == SaturationValue and self.OldContrastValue == ContrastValue then
    local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
    self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
      button_name = E_BN.Close,
      function_id = tostring(self.BrightnessSettingId)
    })
    self.ViewModel:CloseWidget("UMG_Setting_Color")
    if bFromHomeBtn then
      self:BackToHud()
    end
    return
  end
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000012166)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010300341)
  
  function args.confirmCallBack()
    local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
    self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
      button_name = E_BN.Close,
      function_id = tostring(self.BrightnessSettingId)
    })
    self.ViewModel:CloseWidget("UMG_Setting_Color")
    if bFromHomeBtn then
      self:BackToHud()
    end
  end
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  popSystem:OnOpenDialog(args)
end

function c_UMG_Setting_Color:BindEvent_Btn_Go_ButtonClickedEvent()
  local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Reset,
    function_id = tostring(self.BrightnessSettingId)
  })
  self:ResetSetting()
end

function c_UMG_Setting_Color:BindEvent_Btn_Rent_Collection_ButtonClickedEvent()
  local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
  local BrightnessValue = self.WidgetBP.Setting_Brightness.Slider_Settings:GetValue()
  local SaturationValue = self.WidgetBP.Setting_Saturation.Slider_Settings:GetValue()
  local ContrastValue = self.WidgetBP.Setting_Contrast_Ratio.Slider_Settings:GetValue()
  _SP.GameSettingSystem:SetSettingValue(self.BrightnessSettingId, BrightnessValue)
  _SP.GameSettingSystem:SetSettingValue(self.SaturationSettingId, SaturationValue)
  _SP.GameSettingSystem:SetSettingValue(self.ContrastSettingId, ContrastValue)
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Confirm,
    function_id = tostring(self.BrightnessSettingId)
  })
  self.ViewModel:CloseWidget("UMG_Setting_Color")
end

function c_UMG_Setting_Color:ResetSetting()
  for key, value in pairs(self.SettingMap) do
    local slider = value.Widget.Slider_Settings
    self:ResetSlider(key, slider)
  end
  self:_manualSliderChange()
end

function c_UMG_Setting_Color:ResetSlider(settingId, slider)
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, 1)
  if not settingInfo then
    return
  end
  local defaultValue = tonumber(settingInfo.Default)
  _SP.UIUtil.ChangeSliderValueWithoutNotifyChange(slider, defaultValue)
end

function c_UMG_Setting_Color:UpdateImageEffect(colorId)
  local mat1 = self.WidgetBP.Image_Morning:GetDynamicMaterial()
  local mat2 = self.WidgetBP.Image_AfterNoon:GetDynamicMaterial()
  local mat3 = self.WidgetBP.Image_Night:GetDynamicMaterial()
  if colorId == self.BrightnessSettingId then
    local value = 0.5 + self.WidgetBP.Setting_Brightness.Slider_Settings:GetNormalizedValue() * 1.5
    mat1:SetScalarParameterValue("Gain", value)
    mat2:SetScalarParameterValue("Gain", value)
    mat3:SetScalarParameterValue("Gain", value)
  elseif colorId == self.SaturationSettingId then
    local value = 0.5 + self.WidgetBP.Setting_Saturation.Slider_Settings:GetNormalizedValue()
    mat1:SetScalarParameterValue("Saturation", value)
    mat2:SetScalarParameterValue("Saturation", value)
    mat3:SetScalarParameterValue("Saturation", value)
  elseif colorId == self.ContrastSettingId then
    local value = 0.5 + self.WidgetBP.Setting_Contrast_Ratio.Slider_Settings:GetNormalizedValue()
    mat1:SetScalarParameterValue("Contrast", value)
    mat2:SetScalarParameterValue("Contrast", value)
    mat3:SetScalarParameterValue("Contrast", value)
  end
end

function c_UMG_Setting_Color:OnSliderValueChanged(Slider, PercentVM, SiderValueVM, SettingId)
  local fValue = math.floor(Slider:GetValue())
  local progress = Slider:GetNormalizedValue()
  self:SetWidgetLuaBindingValue(PercentVM, progress)
  self:SetWidgetLuaBindingValue(SiderValueVM, fValue)
  self:UpdateImageEffect(SettingId)
end

function c_UMG_Setting_Color:OnSliderCaptureEnd(settingId, slider)
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
  local newValue = tostring(slider:GetValue())
  self:TrackSettingSubClick(settingId, oldValue, newValue)
end

function c_UMG_Setting_Color:BindSliderEvent()
  self.SliderValueChangedBind = {}
  self.SliderCaptureEndBind = {}
  for settingId, info in pairs(self.SettingMap) do
    local slider = info.Widget.Slider_Settings
    self.SliderValueChangedBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(slider.OnValueChanged, self, function()
      self:OnSliderValueChanged(slider, info.PercentVM, info.SiderValueVM, settingId)
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        self:OnSliderCaptureEnd(settingId, slider)
      end
    end)
    self.SliderCaptureEndBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(slider.OnMouseCaptureEnd, self, function()
      self:OnSliderCaptureEnd(settingId, slider)
    end)
  end
end

function c_UMG_Setting_Color:UnBindSliderEvent()
  if self.SliderValueChangedBind then
    for _, handle in pairs(self.SliderValueChangedBind) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
    self.SliderValueChangedBind = nil
  end
  if self.SliderCaptureEndBind then
    for _, handle in pairs(self.SliderCaptureEndBind) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
    self.SliderCaptureEndBind = nil
  end
end

function c_UMG_Setting_Color:TrackSettingSubClick(settingId, oldValue, newValue)
  local SMC = self.ParentSubModule.SubModuleConfig
  local E_BN = SMC.ETrackButtonName_SettingSub
  local E_FT = SMC.ETrackFunctionType
  local E_MT = SMC.ETrackModifiedType
  local params = {
    button_name = E_BN.FunctionClick,
    function_id = tostring(self.BrightnessSettingId),
    sub_function_id = tostring(settingId),
    sub_function_type = E_FT.Slider,
    type = E_MT.NotModified
  }
  if nil ~= oldValue and nil ~= newValue and oldValue ~= newValue then
    params.type = E_MT.Modified
    params.progress_before = oldValue
    params.progress = newValue
  end
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub(params)
end

function c_UMG_Setting_Color:OnExitBackToHud()
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(true)
  return false
end

function c_UMG_Setting_Color:BackToHud()
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
    if SystemFunctionSwitchController then
      SystemFunctionSwitchController:ExitToBackground()
    end
  end
end

return c_UMG_Setting_Color
