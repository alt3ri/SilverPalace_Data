local c_UMG_ExplorationAbility_SkillDesc_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  self.InputDeviceChangedHandle = nil
  self:OnHidden()
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnShow()
  local AbilitySystem = self:GetSubModuleSystem("ExplorationAbilityUI")
  self.AbilityConfig = AbilitySystem.SkillDescriptionConfig
  self:RefreshAbility()
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:RefreshAbility()
  local Config = self.AbilityConfig
  self.WidgetBinding.Text_Name_Text = Config and _SP.MultiLanguageManager:GetLanguageTransData(Config.AbilityName) or ""
  self.WidgetBinding.Text_Description_Text = Config and _SP.MultiLanguageManager:GetLanguageTransData(Config.AbilityDesc) or ""
  self.WidgetBinding.Img_Icon_Visibility = UE.ESlateVisibility.Hidden
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local Request = {}
  self.IconRequest = Request
  self:CancelLoadIcon(self, self.OnAbilityIconLoaded)
  if Config and Config.AbilityIcon and "" ~= Config.AbilityIcon then
    self:LoadIcon(Config.AbilityIcon, self, self.OnAbilityIconLoaded, Request)
  end
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnInputDeviceChanged(DeviceType)
  local TipsTextID = 2 == DeviceType and 1000002004 or 1910000034
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", TipsTextID)
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnAbilityIconLoaded(Texture, Request)
  if not self.bIsShow or self.IconRequest ~= Request or not Texture then
    return
  end
  self.WidgetBinding.Img_Icon_SetBrushFromTexture = Texture
  self.WidgetBinding.Img_Icon_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:OnHidden()
  self.IconRequest = nil
  self:CancelLoadIcon(self, self.OnAbilityIconLoaded)
  self.AbilityConfig = nil
end

function c_UMG_ExplorationAbility_SkillDesc_Popup:BindEvent_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_ExplorationAbility_SkillDesc_Popup
