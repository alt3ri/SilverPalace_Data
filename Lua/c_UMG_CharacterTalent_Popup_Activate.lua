local c_UMG_CharacterTalent_Popup_Activate = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent_Popup_Activate:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._inst_id = -1
  self._node_id = -1
end

function c_UMG_CharacterTalent_Popup_Activate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_SkillIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_SkillIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharTal_AttrIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_AttrIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_AttrIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
end

function c_UMG_CharacterTalent_Popup_Activate:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterTalent_Popup_Activate:OnShow()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  self._data_system:OnLevelUpResultOpen()
  local character_id = character_data.character_id
  local node_id = self._node_id
  local is_skill_node = training_module.PlayerDetailData:IsSkillTalentNodeFromTable(character_id, node_id)
  local icon_path = training_module.PlayerDetailData:GetTalentNodeIconPathFromTable(character_id, node_id)
  if nil ~= icon_path then
    if nil ~= self._icon_handle then
      self.IconLoader:ReleaseHandle(self._icon_handle)
    end
    self._icon_handle = self.IconLoader:LoadIcon(icon_path, self, self._OnIconLoaded)
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", is_skill_node and 0 or 1)
  self:SetWidgetLuaBindingValue("CharTal_SkillIcon_NotActivated_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_SkillIcon_Activated_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharTal_AttrIcon_NotActivated_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_AttrIcon_Activated_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Text_Name_Text", training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_id, node_id))
  self:SetWidgetLuaBindingValue("Text_Description_Text", training_module.PlayerDetailData:GetTalentNodeBriefDescFromTable(character_id, node_id))
  self:SetWidgetLuaBindingLocalizedText("UMG_CharacterShow_Popup_CharShow_PopupBg_Text_Tips_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("UMG_CharacterShow_Popup_CharShow_PopupBg_TextBlock_Title_Text", 1010900111)
  self:SetWidgetLuaBindingLocalizedText("UMG_CharacterShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text", 1000002004)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_CharacterShow_Popup.CharShow_PopupBg, 0, false)
end

function c_UMG_CharacterTalent_Popup_Activate:OnExitKeyExecute()
  self.ViewModel:CloseWidget(self.WidgetName)
  return true
end

function c_UMG_CharacterTalent_Popup_Activate:OnHidden()
  self._inst_id = -1
  self._node_id = -1
  if self._icon_handle ~= nil then
    self.IconLoader:ReleaseHandle(self._icon_handle)
    self._icon_handle = nil
  end
  self._data_system:OnLevelUpResultClose()
end

function c_UMG_CharacterTalent_Popup_Activate:_OnIconLoaded(icon_texture)
  self._icon_handle = nil
  self:SetWidgetLuaBindingValue("CharTal_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture", icon_texture)
  self:SetWidgetLuaBindingValue("CharTal_AttrIcon_Icon_Skill_Activated_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterTalent_Popup_Activate:ShowUnlockResult(inst_id, node_id)
  self._inst_id = inst_id
  self._node_id = node_id
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_CharacterTalent_Popup_Activate:BindEvent_UMG_CharacterShow_Popup_Btn_Close_OnClicked()
  self:OnExitKeyExecute()
end

return c_UMG_CharacterTalent_Popup_Activate
