local UPGRADE_UI_TAB = {
  [1] = {Title = 1010900107},
  [2] = {Title = 1010900108}
}
local c_UMG_CharacterTalent_ViewSkill = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent_ViewSkill:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._skill_profile_widgets = {}
  self._skill_node_ids = {}
  self._skill_profile_click_delegates = {}
  self._skill_profile_icon_handles = {}
  self._skill_details_widgets = {}
  self._skill_details_data_list = {}
  self._tab_click_delegate_id_list = {}
  self._current_skill_index = 1
  self._current_tab_index = 1
end

function c_UMG_CharacterTalent_ViewSkill:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharTal_Info_CharTal_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharTal_BasicInfo_Text_Parts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CommonTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Btn_LevelUp_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_HorizontalBox_Compare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_Icon_Skill_NotActivated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharT_SkillIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharT_SkillIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  local pdd_module = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= pdd_module then
    self._talent_data_system = pdd_module:GetSubModuleSystem("TalentData")
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:OnInitialize: PlayerDetailDataModule not found !")
  end
  if nil == self._talent_data_system then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:OnInitialize: TalentData system not found !")
  end
  self._skill_profile_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SkillIcon.BP_OnEntryInitialized, self, self._OnSkillProfileInitialized)
  self._skill_profile_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SkillIcon.BP_OnEntryReleased, self, self._OnSkillProfileReleased)
  self._skill_details_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryInitialized, self, self._OnSkillDetailsInitialized)
  self._skill_details_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryReleased, self, self._OnSkillDetailsReleased)
end

function c_UMG_CharacterTalent_ViewSkill:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.TopInfoController = nil
  if nil ~= self._skill_profile_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_profile_initialized_delegate_id)
    self._skill_profile_initialized_delegate_id = nil
  end
  if nil ~= self._skill_profile_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_profile_released_delegate_id)
    self._skill_profile_released_delegate_id = nil
  end
  if nil ~= self._skill_details_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_initialized_delegate_id)
    self._skill_details_initialized_delegate_id = nil
  end
  if nil ~= self._skill_details_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_released_delegate_id)
    self._skill_details_released_delegate_id = nil
  end
end

function c_UMG_CharacterTalent_ViewSkill:OnShow()
  self.bPlayTabAnimation = false
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity)
    return
  end
  local node_id_list = self:_GetSkillNodeIDList(character_data)
  if nil == node_id_list then
    self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity)
    return
  end
  self:SetWidgetLuaBindingValue("CharTal_Info_Preview_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", training_module:GetCurrentCharacterNameWithJob() or "")
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LevelUp_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingValue("CharTal_Info_HorizontalBox_Compare_Visibility", UE.ESlateVisibility.Collapsed)
  local training_func_cfg = training_module:GetTrainingFuncConfig(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillDetails) or nil
  if nil ~= training_func_cfg then
    if nil ~= training_func_cfg.Title then
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill:OnShow: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
      self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    end
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
  end
  for index, node_id in ipairs(node_id_list) do
    self._skill_node_ids[index] = node_id
  end
  self.WidgetBP.UniFallView_SkillIcon:BP_SetListItems(#node_id_list)
  self:_InitFillList()
  self:_UpdateSkill()
  self.TopInfoController:SetTag_SPNamedSlot_Custom2("Summary_Cell", 1010900106, training_module:GetBriefDescSetting(), self, self.OnSummaryCellClicked)
  self._brief_desc_setting_changed_bind_id = training_module:RegisterBriefDescSettingChangedDelegate(self, self._OnBriefDescSettingChanged)
  self.WidgetBP.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Info.ViewSkill_In)
  self.WidgetBP.CharTal_Info.SPScrollBox:SetScrollOffset(0)
end

function c_UMG_CharacterTalent_ViewSkill:OnHidden()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and nil ~= self._brief_desc_setting_changed_bind_id then
    training_module:UnRegisterBriefDescSettingChangedDelegate(self._brief_desc_setting_changed_bind_id)
    self._brief_desc_setting_changed_bind_id = nil
  end
  if nil ~= self._center_icon_handle then
    self.IconLoader:ReleaseHandle(self._center_icon_handle)
    self._center_icon_handle = nil
  end
  for index, _ in pairs(self._skill_profile_widgets) do
    self:_UnbindSkillProfileWidget(index)
  end
  for _, delegate_id in pairs(self._tab_click_delegate_id_list) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate_id)
  end
  for _, delegate_id in pairs(self._skill_profile_click_delegates) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate_id)
  end
  _SP.SPUtil.ResetTable(self._skill_profile_widgets)
  _SP.SPUtil.ResetTable(self._skill_node_ids)
  _SP.SPUtil.ResetTable(self._skill_details_widgets)
  _SP.SPUtil.ResetTable(self._skill_details_data_list)
  _SP.SPUtil.ResetTable(self._tab_click_delegate_id_list)
  self._current_skill_index = 1
  self._current_tab_index = 1
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillProfileInitialized(delegate_id, index, widget)
  index = index + 1
  if self._skill_node_ids[index] == nil then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_OnSkillProfileInitialized: node_id not found by index = %s", tostring(index))
    return
  end
  self:_BindSkillProfileWidget(index, widget)
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillProfileReleased(delegate_id, index, widget)
  index = index + 1
  self:_UnbindSkillProfileWidget(index)
end

function c_UMG_CharacterTalent_ViewSkill:_BindSkillProfileWidget(index, widget)
  if nil == widget then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_BindSkillProfileWidget: widget is nil at index = %s", tostring(index))
    return
  end
  self._skill_profile_widgets[index] = widget
  if nil ~= widget.Btn_Click then
    if nil ~= self._skill_profile_click_delegates[index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._skill_profile_click_delegates[index])
      self._skill_profile_click_delegates[index] = nil
    end
    self._skill_profile_click_delegates[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnSkillProfileBtnClicked, index)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_BindSkillProfileWidget: Btn_Click not found in UMG_CharacterTalent_Skill_4")
  end
  self:_UpdateSkillProfile(index)
end

function c_UMG_CharacterTalent_ViewSkill:_UnbindSkillProfileWidget(index)
  if self._skill_profile_click_delegates[index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._skill_profile_click_delegates[index])
    self._skill_profile_click_delegates[index] = nil
  end
  if nil ~= self._skill_profile_icon_handles[index] then
    self.IconLoader:ReleaseHandle(self._skill_profile_icon_handles[index])
    self._skill_profile_icon_handles[index] = nil
  end
  self._skill_profile_widgets[index] = nil
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateSkillProfile(index)
  local widget = self._skill_profile_widgets[index]
  if nil == widget then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local node_id = self._skill_node_ids[index]
  if nil == node_id then
    widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local level = self:_GetNodeSkillLevel(character_data, node_id)
  if nil == level then
    widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local icon_path = training_module.PlayerDetailData:GetTalentNodeIconPathFromTable(character_data.character_id, node_id)
  if nil ~= icon_path then
    if nil ~= self._skill_profile_icon_handles[index] then
      self.IconLoader:ReleaseHandle(self._skill_profile_icon_handles[index])
    end
    self._skill_profile_icon_handles[index] = self.IconLoader:LoadIcon(icon_path, self, self._OnSkillProfileIconLoaded, index)
  end
  local unlocked = level > 0
  widget.CharTal_SkillIcon.Activated:SetVisibility(unlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  widget.CharTal_SkillIcon.NotActivated:SetVisibility(unlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  widget.CharTal_SkillIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  widget.Text_SkillName:SetText(training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_data.character_id, node_id))
  widget.Text_SkillLevel:SetText(string.format("Lv.%d", level))
  widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:_UpdateSkillProfileSelected(index)
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillProfileIconLoaded(icon_texture, index)
  self._skill_profile_icon_handles[index] = nil
  local widget = self._skill_profile_widgets[index]
  if nil == widget then
    return
  end
  widget.CharTal_SkillIcon.Icon_Skill_Activated:SetBrushFromTexture(icon_texture)
  widget.CharTal_SkillIcon.Icon_Skill_NotActivated:SetBrushFromTexture(icon_texture)
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateSkillProfileSelected(index)
  local widget = self._skill_profile_widgets[index]
  if nil == widget then
    return
  end
  widget.Panel_Selected:SetVisibility(self._current_skill_index == index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if self._current_skill_index == index then
    widget:PlayAnimation(widget.Select)
  end
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillProfileBtnClicked(delegate_id, index)
  self.WidgetBP.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Info.Switch_In)
  self:PlayAnimation("Switch_In")
  self:ChooseSkill(index)
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillDetailsInitialized(delegate_id, index, widget)
  index = index + 1
  if nil == widget then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_OnSkillDetailsInitialized: widget is nil at index = %s", tostring(index))
    return
  end
  self._skill_details_widgets[index] = widget
  widget.Text_Value:SetColorAndOpacity(widget.TextColor[1])
  self:_UpdateSkillDetails(index)
end

function c_UMG_CharacterTalent_ViewSkill:_OnSkillDetailsReleased(delegate_id, index, widget)
  index = index + 1
  self._skill_details_widgets[index] = nil
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateSkillDetails(index)
  local widget = self._skill_details_widgets[index]
  if nil == widget then
    return
  end
  local details_data = self._skill_details_data_list[index]
  if nil == details_data then
    widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  widget.Text_Effect:SetText(details_data.name)
  widget.Text_Value:SetText(details_data.value)
  widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterTalent_ViewSkill:_InitFillList()
  local num = #UPGRADE_UI_TAB
  self.WidgetBP.CharTal_Info.CommonTab.List_Tab:SetItemsNum(num)
  for i = 1, num do
    local widget = self.WidgetBP.CharTal_Info.CommonTab.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:_OnTabInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterTalent_ViewSkill:_OnTabInitialized(index, widget)
  local tab_cfg = UPGRADE_UI_TAB[index]
  if nil == tab_cfg then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_OnTabInitialized: Tab config not found by index = %s", tostring(index))
    return
  end
  widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tab_cfg.Title))
  widget:WBPSetSelect(self._current_tab_index == index)
  if nil ~= self._tab_click_delegate_id_list[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._tab_click_delegate_id_list[index])
  end
  self._tab_click_delegate_id_list[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_ClickArea.OnClicked, self, self._OnTabClicked, index)
  _SP.UIManager:SetNavigationContextId(widget, 0, false)
end

function c_UMG_CharacterTalent_ViewSkill:_OnTabClicked(delegate_id, index)
  self.WidgetBP.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Info.SwitchTab_In)
  self.bPlayTabAnimation = true
  self:ChooseTab(index)
  self.bPlayTabAnimation = false
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateCenterIcon()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local node_id = self._skill_node_ids[self._current_skill_index]
  if nil == node_id then
    self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local level = self:_GetNodeSkillLevel(character_data, node_id)
  if nil == level then
    self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local icon_path = training_module.PlayerDetailData:GetTalentNodeIconPathFromTable(character_data.character_id, node_id)
  if nil ~= icon_path then
    if nil ~= self._center_icon_handle then
      self.IconLoader:ReleaseHandle(self._center_icon_handle)
    end
    self._center_icon_handle = self.IconLoader:LoadIcon(icon_path, self, self._OnCenterIconLoaded)
  else
    self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local unlocked = level > 0
  self:SetWidgetLuaBindingValue("CharT_SkillIcon_Activated_Visibility", unlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharT_SkillIcon_NotActivated_Visibility", unlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharT_SkillIcon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterTalent_ViewSkill:_OnCenterIconLoaded(icon_texture)
  self._center_icon_handle = nil
  if not self.bIsShow then
    return
  end
  self:SetWidgetLuaBindingValue("CharT_SkillIcon_Icon_Skill_NotActivated_SetBrushFromTexture", icon_texture)
  self:SetWidgetLuaBindingValue("CharT_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterTalent_ViewSkill:GetCurrentSkillIndex()
  return self._current_skill_index
end

function c_UMG_CharacterTalent_ViewSkill:ChooseSkill(index, no_update)
  if self._current_skill_index == index then
    return
  end
  self._current_skill_index = index
  if not no_update then
    self:_UpdateSkill()
  end
end

function c_UMG_CharacterTalent_ViewSkill:ChooseTab(index, no_update)
  if self._current_tab_index == index then
    return
  end
  self._current_tab_index = index
  if not no_update then
    self:_UpdateTab()
  end
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateSkill()
  for index, _ in pairs(self._skill_profile_widgets) do
    self:_UpdateSkillProfileSelected(index)
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local character_id = character_data.character_id
  local node_id = self._skill_node_ids[self._current_skill_index]
  if nil == node_id then
    return
  end
  local _, extra_level = self:_GetNodeLevelDetails(character_data, node_id)
  local level = self:_GetNodeSkillLevel(character_data, node_id)
  local has_details = self:_IsSkillHasDetails(character_data, node_id)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Name_Text", training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_id, node_id))
  if nil ~= level and level > 0 then
    self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Level_Text", string.format("Lv.%d", level))
  else
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharTal_BasicInfo_Text_Level_Text", 1010900109)
  end
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text", string.format("+%d", extra_level))
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility", extra_level > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Parts_Text", training_module.PlayerDetailData:GetTalentNodeTypeNameFromTable(character_id, node_id))
  self:SetWidgetLuaBindingValue("CharTal_Info_CommonTab_Visibility", has_details and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not has_details and self._current_tab_index > 1 then
    self:ChooseTab(1)
  else
    self:_UpdateTab()
  end
  self:_UpdateCenterIcon()
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateTab()
  for index, _ in ipairs(UPGRADE_UI_TAB) do
    local widget = self.WidgetBP.CharTal_Info.CommonTab.List_Tab:GetItemByIndex(index - 1)
    if nil ~= widget then
      local bSelect = self._current_tab_index == index
      widget:NativeSetPlayAnimation(self.bPlayTabAnimation)
      widget:NativeSetSelect(bSelect)
    end
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local character_id = character_data.character_id
  local node_id = self._skill_node_ids[self._current_skill_index]
  if nil == node_id then
    return
  end
  if 1 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text", training_module:GetBriefDescSetting() and training_module.PlayerDetailData:GetTalentNodeBriefDescFromTable(character_id, node_id) or training_module.PlayerDetailData:GetTalentNodeDescFromTable(character_id, node_id))
  elseif 2 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 1)
    self:_UpdateAllSkillDetails()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_UpdateTab: Invalid tab index = %s !", tostring(self._current_tab_index))
  end
end

function c_UMG_CharacterTalent_ViewSkill:_UpdateAllSkillDetails()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local node_id = self._skill_node_ids[self._current_skill_index]
  if nil == node_id then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local skill_details_list = self:_GetSkillDetails(character_data, node_id)
  if nil == skill_details_list then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  _SP.SPUtil.ResetTable(self._skill_details_data_list)
  for index, skill_details_data in ipairs(skill_details_list) do
    self._skill_details_data_list[index] = skill_details_data
  end
  self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(#skill_details_list)
end

function c_UMG_CharacterTalent_ViewSkill:_GetPreviewNodeLevel(character_id, node_id)
  if self._talent_data_system == nil then
    return 0
  end
  if self.ParentSubModule:GetIsPreviewMaxLevel() then
    return self._talent_data_system:GetNodeMaxLevelFromTable(character_id, node_id)
  end
  return 0
end

function c_UMG_CharacterTalent_ViewSkill:_GetNodeLevelDetails(character_data, node_id)
  if self._talent_data_system == nil then
    return 0, 0
  end
  if character_data:IsPreviewData() then
    return self:_GetPreviewNodeLevel(character_data.character_id, node_id), 0
  end
  return self._talent_data_system:GetNodeLevelDetails(character_data.inst_id, node_id)
end

function c_UMG_CharacterTalent_ViewSkill:_GetNodeSkillLevel(character_data, node_id)
  if self._talent_data_system == nil then
    return nil
  end
  if character_data:IsPreviewData() then
    local node_level = self:_GetPreviewNodeLevel(character_data.character_id, node_id)
    return self._talent_data_system:GetNodeSkillLevelFromTable(character_data.character_id, node_id, node_level)
  end
  return self._talent_data_system:GetNodeSkillLevel(character_data.inst_id, node_id)
end

function c_UMG_CharacterTalent_ViewSkill:_GetSkillNodeIDList(character_data)
  if nil == character_data then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_GetSkillNodeIDList: Parameter character data is nil !")
    return nil
  end
  if nil == self._talent_data_system then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_GetSkillNodeIDList: Talent data system not found")
    return nil
  end
  local list = self._talent_data_system:GetCharacterSkillIDList(character_data.character_id, nil, true)
  if nil == list then
    return nil
  end
  for index, skill_id in ipairs(list) do
    list[index] = self._talent_data_system:GetNodeIDBySkillIDFromTable(character_data.character_id, skill_id)
  end
  return list
end

function c_UMG_CharacterTalent_ViewSkill:_IsSkillHasDetails(character_data, node_id)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_IsSkillHasDetails: Talent data system not found")
    return false
  end
  if not self._talent_data_system:IsSkillNodeFromTable(character_data.character_id, node_id) then
    return false
  end
  local skill_id = self._talent_data_system:GetNodeSkillIDFromTable(character_data.character_id, node_id)
  if nil == skill_id then
    return false
  end
  local skill_template_data = self._talent_data_system:GetSkillGrowthTemplateData(skill_id)
  if nil == skill_template_data then
    return false
  end
  return nil ~= skill_template_data.DetailsList
end

function c_UMG_CharacterTalent_ViewSkill:_GetSkillDetails(character_data, node_id, level)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("c_UMG_CharacterTalent_ViewSkill:_GetSkillDetails: Talent data system not found")
    return nil
  end
  local skill_id = self._talent_data_system:GetNodeSkillIDFromTable(character_data.character_id, node_id)
  if nil == skill_id then
    return nil
  end
  local skill_template_data = self._talent_data_system:GetSkillGrowthTemplateData(skill_id)
  if nil == skill_template_data then
    return nil
  end
  if nil == skill_template_data.DetailsList then
    return nil
  end
  if nil == level then
    local skill_level = self:_GetNodeSkillLevel(character_data, node_id)
    if nil == skill_level then
      return nil
    end
    level = skill_level
  end
  local skill_details_list = {}
  for _, skill_details_template_data in ipairs(skill_template_data.DetailsList) do
    if nil ~= skill_details_template_data.LevelToValues[level] then
      skill_details_list[#skill_details_list + 1] = {
        name = _SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Name),
        value = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Format), table.unpack(skill_details_template_data.LevelToValues[level]))
      }
    end
  end
  return skill_details_list
end

function c_UMG_CharacterTalent_ViewSkill:OnSummaryCellClicked(bIsActive)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:SetBriefDescSetting(bIsActive)
end

function c_UMG_CharacterTalent_ViewSkill:_OnBriefDescSettingChanged(setting_value)
  self:_UpdateTab()
end

function c_UMG_CharacterTalent_ViewSkill:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute(false)
end

return c_UMG_CharacterTalent_ViewSkill
