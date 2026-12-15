local v_CharacterTalent_UpgradeDetails = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_UpgradeDetails")
local c_UMG_CharacterTalent_Popup_Upgrade = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent_Popup_Upgrade:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._inst_id = -1
  self._node_id = -1
  self._level_before = 1
  self._level_after = 1
  self._view_upgrade_details = {}
end

function c_UMG_CharacterTalent_Popup_Upgrade:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reinforcement_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reinforcement_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
  self._upgrade_details_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self._OnDetailsInitialized)
  self._upgrade_details_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self._OnDetailsReleased)
end

function c_UMG_CharacterTalent_Popup_Upgrade:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self._upgrade_details_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._upgrade_details_initialized_delegate_id)
    self._upgrade_details_initialized_delegate_id = nil
  end
  if nil ~= self._upgrade_details_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._upgrade_details_released_delegate_id)
    self._upgrade_details_released_delegate_id = nil
  end
end

function c_UMG_CharacterTalent_Popup_Upgrade:OnShow()
  self._data_system:OnLevelUpResultOpen()
  self:SetWidgetLuaBindingValue("Text_Reinforcement_1_Text", string.format("Lv.%d", self._level_before))
  self:SetWidgetLuaBindingValue("Text_Reinforcement_2_Text", string.format("Lv.%d", self._level_after))
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_Text_Tips_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text", 1000002004)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text", 1010900112)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001020)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_Text_InputPrompt_Text", 1010900137)
  local details_data_list = self._data_system:GetNodeLevelUpDifference(self._inst_id, self._node_id, self._level_before, self._level_after)
  if nil ~= details_data_list then
    for _, details_data in ipairs(details_data_list) do
      local view_upgrade_details = v_CharacterTalent_UpgradeDetails.New(self)
      view_upgrade_details:SetDetailsData(details_data)
      self._view_upgrade_details[#self._view_upgrade_details + 1] = view_upgrade_details
    end
    self.WidgetBP.UniFallView:BP_SetListItems(#details_data_list)
  else
    self.WidgetBP.UniFallView:BP_SetListItems(0)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharShow_Popup.CharShow_PopupBg, 1, false)
end

function c_UMG_CharacterTalent_Popup_Upgrade:OnExitKeyExecute()
  self.ViewModel:CloseWidget(self.WidgetName)
  return true
end

function c_UMG_CharacterTalent_Popup_Upgrade:OnHidden()
  self.WidgetBP.UniFallView:ClearItems()
  self._inst_id = -1
  self._node_id = -1
  self._level_before = 1
  self._level_after = 1
  _SP.SPUtil.ResetTable(self._view_upgrade_details)
  self._data_system:OnLevelUpResultClose()
end

function c_UMG_CharacterTalent_Popup_Upgrade:_OnDetailsInitialized(delegate_id, index, widget)
  index = index + 1
  local view_upgrade_details = self._view_upgrade_details[index]
  if nil ~= view_upgrade_details then
    view_upgrade_details:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Popup_Upgrade:_OnDetailsInitialized: Upgrade details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Popup_Upgrade:_OnDetailsReleased(delegate_id, index, widget)
  index = index + 1
  local view_upgrade_details = self._view_upgrade_details[index]
  if nil ~= view_upgrade_details then
    view_upgrade_details:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Popup_Upgrade:_OnDetailsReleased: Upgrade details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Popup_Upgrade:ShowLevelUpResult(inst_id, node_id, level_before, level_after)
  self._inst_id = inst_id
  self._node_id = node_id
  self._level_before = level_before
  self._level_after = level_after
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_CharacterTalent_Popup_Upgrade:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self:OnExitKeyExecute()
end

return c_UMG_CharacterTalent_Popup_Upgrade
