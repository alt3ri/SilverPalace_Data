local v_CharacterTalent_TrainingMaterial = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingMaterial")
local v_CharacterTalent_SkillDetails = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillDetails")
local c_UMG_CharacterTalent_Preview = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent_Preview:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._inst_id = -1
  self._node_id = -1
  self._current_tab_index = 1
  self._tab_click_delegate_id_list = {}
  self._view_training_materials = {}
  self._view_skill_details_current = {}
  self._view_skill_details_next = {}
end

function c_UMG_CharacterTalent_Preview:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharTal_BasicInfo_Text_Parts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Btn_LevelUp_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Btn_Compare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Info_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_BasicInfo_Text_Parts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_CharTalent_SkillDesc_Text_SkillDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CommonTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharShow_IntroTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharShow_ConsumeProp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_Btn_LevelUp_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharTal_Info_Btn_LevelUp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_BasicInfo_Text_Level_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    CharTal_Info_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_HorizontalBox_Compare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_Btn_LevelUp_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
  self._training_material_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryInitialized, self, self._OnTrainingMaterialInitialized)
  self._training_material_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryReleased, self, self._OnTrainingMaterialReleased)
  self._skill_details_current_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryInitialized, self, self._OnSkillDetailsCurrentInitialized)
  self._skill_details_current_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryReleased, self, self._OnSkillDetailsCurrentReleased)
  self._skill_details_next_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SkillDetails.BP_OnEntryInitialized, self, self._OnSkillDetailsNextInitialized)
  self._skill_details_next_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SkillDetails.BP_OnEntryReleased, self, self._OnSkillDetailsNextReleased)
  self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
end

function c_UMG_CharacterTalent_Preview:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self._training_material_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_material_initialized_delegate_id)
    self._training_material_initialized_delegate_id = nil
  end
  if nil ~= self._training_material_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_material_released_delegate_id)
    self._training_material_released_delegate_id = nil
  end
  if nil ~= self._skill_details_current_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_current_initialized_delegate_id)
    self._skill_details_current_initialized_delegate_id = nil
  end
  if nil ~= self._skill_details_current_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_current_released_delegate_id)
    self._skill_details_current_released_delegate_id = nil
  end
  if nil ~= self._skill_details_next_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_next_initialized_delegate_id)
    self._skill_details_next_initialized_delegate_id = nil
  end
  if nil ~= self._skill_details_next_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._skill_details_next_released_delegate_id)
    self._skill_details_next_released_delegate_id = nil
  end
  self:_UnRegisterBriefDescSettingChanged()
  self.TopInfoController = nil
end

function c_UMG_CharacterTalent_Preview:OnShow()
  self.bPlayTabAnimation = false
  self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharShow_IntroTitle_Text_Introduction_Text", 1010900004)
  self:SetWidgetLuaBindingValue("CharTal_Info_HorizontalBox_Compare_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.CharTal_BasicInfo.Text_Level:SetColorAndOpacity(self.WidgetBP.CharTal_BasicInfo.TextColor[3])
  local training_module = self:GetTrainingModule()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", nil ~= training_module and training_module:GetCurrentCharacterName() or "")
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= self.TopInfoController then
    self.TopInfoController:SetFeatureKey(nil)
    self.TopInfoController:SetCurrencyInfoList({
      {
        ItemID = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
      }
    })
    self.TopInfoController:SetTag_SPNamedSlot_Custom2("Summary_Cell", 1010900106, nil ~= training_module and training_module:GetBriefDescSetting(), self, self.OnSummaryCellClicked)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterTalent_Preview:OnShow: TopInfoController is nil")
  end
  if nil ~= training_module then
    self:_UnRegisterBriefDescSettingChanged()
    self._brief_desc_setting_module = training_module
    self._brief_desc_setting_changed_bind_id = training_module:RegisterBriefDescSettingChangedDelegate(self, self._OnBriefDescSettingChanged)
  end
  self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LevelUp_Key_Console_WBPText", 1000001004)
  local training_func_cfg = nil ~= training_module and training_module:GetTrainingFuncConfig(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp) or nil
  if nil ~= training_func_cfg then
    if nil ~= training_func_cfg.Title then
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterTalent_Preview:OnShow: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
      self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    end
    if nil ~= training_func_cfg.IconPath then
      if nil ~= self._title_icon_handle then
        self.IconLoader:ReleaseHandle(self._title_icon_handle)
      end
      self._title_icon_handle = self.IconLoader:LoadIcon(training_func_cfg.IconPath, self, self._OnTitleIconLoaded)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterTalent_Preview:OnShow: IconPath not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
    end
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
  end
  self:_InitTabList()
  self:Update()
  self.WidgetBP.CharTal_Info.SPScrollBox:SetScrollOffset(0)
  self.WidgetBP.SPScrollBox:SetScrollOffset(0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Info.CommonTab, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Info.CharShow_IntroTitle, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Info.Btn_LevelUp, 1, false)
end

function c_UMG_CharacterTalent_Preview:OnExitKeyExecute()
  self.bExitFromKey = true
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp, {
    inst_id = self._inst_id,
    node_id = self._node_id,
    tab_index = self._current_tab_index
  })
  return true
end

function c_UMG_CharacterTalent_Preview:OnHidden()
  self._inst_id = -1
  self._node_id = -1
  self._current_tab_index = 1
  self:_UnRegisterBriefDescSettingChanged()
  if self._title_icon_handle ~= nil then
    self.IconLoader:ReleaseHandle(self._title_icon_handle)
    self._title_icon_handle = nil
  end
  for _, delegate_id in pairs(self._tab_click_delegate_id_list) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate_id)
  end
  _SP.SPUtil.ResetTable(self._tab_click_delegate_id_list)
end

function c_UMG_CharacterTalent_Preview:_ParseParams(params)
  if type(params) == "table" and type(params.inst_id) == "number" and "number" == type(params.node_id) then
    self._inst_id = params.inst_id
    self._node_id = params.node_id
    self._current_tab_index = params.tab_index
  end
end

function c_UMG_CharacterTalent_Preview:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  if nil ~= params and training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview then
    self:_ParseParams(params)
  end
end

function c_UMG_CharacterTalent_Preview:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if nil ~= params and training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview then
    self:_ParseParams(params)
  end
end

function c_UMG_CharacterTalent_Preview:_OnTitleIconLoaded(icon_texture)
  self._title_icon_handle = nil
  if not self.bIsShow then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterTalent_Preview:_InitTabList()
  local num = #self.ParentSubModule.SubModuleConfig.UpgradeUITab
  self.WidgetBP.CharTal_Info.CommonTab.List_Tab:SetItemsNum(num)
  for i = 1, num do
    local widget = self.WidgetBP.CharTal_Info.CommonTab.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:_OnTabInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterTalent_Preview:_OnTabInitialized(index, widget)
  local tab_cfg = self.ParentSubModule.SubModuleConfig.UpgradeUITab[index]
  if nil == tab_cfg then
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnTabInitialized: Tab config not found by index = %s", tostring(index))
    return
  end
  widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tab_cfg.Title))
  widget:NativeSetPlayAnimation(false)
  widget:NativeSetSelect(self._current_tab_index == index)
  if nil ~= self._tab_click_delegate_id_list[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._tab_click_delegate_id_list[index])
  end
  self._tab_click_delegate_id_list[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_ClickArea.OnClicked, self, self._OnTabClicked, index)
  _SP.UIManager:SetNavigationContextId(widget, 0, false)
end

function c_UMG_CharacterTalent_Preview:_OnTabClicked(delegate_id, index)
  self.bPlayTabAnimation = true
  self:ChooseTab(index)
  self.bPlayTabAnimation = false
  self.WidgetBP.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Info.SwitchTab_In)
end

function c_UMG_CharacterTalent_Preview:_OnTrainingMaterialInitialized(delegate_id, index, widget)
  index = index + 1
  local view_training_material = self._view_training_materials[index]
  if nil ~= view_training_material then
    view_training_material:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnTrainingMaterialInitialized: Training material not found by index = %s", tostring(index))
  end
  _SP.UIManager:SetNavigationContextId(widget, 1, false)
end

function c_UMG_CharacterTalent_Preview:_OnTrainingMaterialReleased(delegate_id, index, widget)
  index = index + 1
  local view_training_material = self._view_training_materials[index]
  if nil ~= view_training_material then
    view_training_material:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnTrainingMaterialReleased: Training material not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Preview:_OnSkillDetailsCurrentInitialized(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details_current[index]
  if nil ~= view_skill_details then
    view_skill_details:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnSkillDetailsCurrentInitialized: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Preview:_OnSkillDetailsCurrentReleased(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details_current[index]
  if nil ~= view_skill_details then
    view_skill_details:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnSkillDetailsCurrentReleased: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Preview:_OnSkillDetailsNextInitialized(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details_next[index]
  if nil ~= view_skill_details then
    view_skill_details:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnSkillDetailsNextInitialized: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Preview:_OnSkillDetailsNextReleased(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details_next[index]
  if nil ~= view_skill_details then
    view_skill_details:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:_OnSkillDetailsNextReleased: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_Preview:GetCurrentNodeID()
  return self._node_id
end

function c_UMG_CharacterTalent_Preview:Update()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local character_id = character_data.character_id
  local inst_id = self._inst_id
  local node_id = self._node_id
  local is_skill_node = training_module.PlayerDetailData:IsSkillTalentNodeFromTable(character_id, node_id)
  local base_level, extra_level = self._data_system:GetNodeLevelDetails(character_data, node_id)
  local level, level_max = base_level + extra_level, base_level + extra_level
  if is_skill_node then
    level, level_max = self._data_system:GetNodeSkillLevel(character_data, node_id)
    level = level or base_level + extra_level
    if not level_max then
      level_max = level
    end
  else
    level_max = training_module.PlayerDetailData:GetTalentNodeMaxLevelFromTable(character_id, node_id)
  end
  local level_next = math.min(level + 1, level_max)
  local has_details = is_skill_node and self._data_system:IsSkillHasDetails(character_data, node_id)
  local node_name = training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_id, node_id)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Name_Text", node_name)
  self:SetWidgetLuaBindingValue("CharTal_BasicInfo_Text_Name_Text", node_name)
  if is_skill_node then
    if nil ~= level and level > 0 then
      self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Level_Text", string.format("Lv.%d", level))
    else
      self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharTal_BasicInfo_Text_Level_Text", 1010900109)
    end
    if nil ~= level_next and level_next > 0 then
      self:SetWidgetLuaBindingValue("CharTal_BasicInfo_Text_Level_Text", string.format("Lv.%d", level_next))
    else
      self:SetWidgetLuaBindingLocalizedText("CharTal_BasicInfo_Text_Level_Text", 1010900109)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharTal_BasicInfo_Text_Level_Text", nil ~= level and level > 0 and 1010900110 or 1010900109)
    self:SetWidgetLuaBindingLocalizedText("CharTal_BasicInfo_Text_Level_Text", nil ~= level_next and level_next > 0 and 1010900110 or 1010900109)
  end
  local extra_level_str = string.format("+%d", extra_level)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text", extra_level_str)
  self:SetWidgetLuaBindingValue("CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text", extra_level_str)
  local extra_level_visibility = extra_level > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility", extra_level_visibility)
  self:SetWidgetLuaBindingValue("CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility", extra_level_visibility)
  local node_type_name = training_module.PlayerDetailData:GetTalentNodeTypeNameFromTable(character_id, node_id)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharTal_BasicInfo_Text_Parts_Text", node_type_name)
  self:SetWidgetLuaBindingValue("CharTal_BasicInfo_Text_Parts_Text", node_type_name)
  local can_level_up = false
  if self._data_system:IsNodeMaxLevel(character_data, node_id) then
    self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LimitedText_Text_Limited_Text", 1010900033)
  elseif not self._data_system:IsNodeParentUnlock(character_data, node_id) then
    self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LimitedText_Text_Limited_Text", 1010900035)
  elseif not self._data_system:IsNodeUnlockLevelEnough(character_data, node_id) then
    self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LimitedText_Text_Limited_Text", 1010900034, nil, training_module.PlayerDetailData:GetTalentNodeUnlockLevelFromTable(character_id, node_id))
  elseif not self._data_system:IsNodeUpgradeBreakLevelEnough(character_data, node_id) then
    self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LimitedText_Text_Limited_Text", 1622010008, nil, training_module.PlayerDetailData:GetTalentNodeUpgradeBreakLevelLimit(character_data.inst_id, node_id))
  else
    can_level_up = true
  end
  local is_material_enough = true
  if can_level_up then
    local cost_item_list, cost_currency = self._data_system:GetNodeLevelUpCost(character_data, node_id)
    if nil ~= cost_item_list then
      for index = 1, #cost_item_list do
        local view_training_material = self._view_training_materials[index]
        if nil == view_training_material then
          view_training_material = v_CharacterTalent_TrainingMaterial.New(self, index)
          self._view_training_materials[index] = view_training_material
        end
        local cost_item = cost_item_list[index]
        if cost_item.current_count < cost_item.cost_count then
          is_material_enough = false
        end
        view_training_material:SetMaterialData(cost_item)
      end
      for index = #cost_item_list + 1, #self._view_training_materials do
        local view_training_material = self._view_training_materials[index]
        if nil ~= view_training_material then
          view_training_material:Detach()
        end
      end
      self.WidgetBP.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item:BP_SetListItems(#cost_item_list)
    else
      self.WidgetBP.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item:BP_SetListItems(0)
    end
    local cost_currency_text = ""
    if nil ~= cost_currency then
      if cost_currency.current_count < cost_currency.cost_count then
        is_material_enough = false
        cost_currency_text = string.format("<S_Red20>%d</>", cost_currency.cost_count)
      else
        cost_currency_text = tostring(cost_currency.cost_count)
      end
    end
    self:SetWidgetLuaBindingLocalizedText("CharTal_Info_CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1011900046, nil, cost_currency_text)
  end
  self:SetWidgetLuaBindingLocalizedText("CharTal_Info_Btn_LevelUp_Text_Info_Text", level > 0 and 1010900009 or 1622010006)
  self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LevelUp_bDisable", not is_material_enough or not can_level_up)
  self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LevelUp_Visibility", can_level_up and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Info_Btn_LimitedText_Visibility", can_level_up and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharTal_Info_CommonTab_Visibility", has_details and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharShow_IntroTitle_Visibility", can_level_up and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Info_CharShow_ConsumeProp_Visibility", can_level_up and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Info_Preview_Visibility", character_data:IsServerData() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not has_details and self._current_tab_index > 1 then
    self:ChooseTab(1)
  else
    self:UpdateTab()
  end
end

function c_UMG_CharacterTalent_Preview:ChooseTab(index, no_update)
  if self._current_tab_index == index then
    return
  end
  self._current_tab_index = index
  if self.bIsShow and not no_update then
    self:UpdateTab()
  end
end

function c_UMG_CharacterTalent_Preview:UpdateTab()
  for index, _ in ipairs(self.ParentSubModule.SubModuleConfig.UpgradeUITab) do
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
  local node_id = self._node_id
  if 1 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", 0)
    local node_desc = training_module:GetBriefDescSetting() and training_module.PlayerDetailData:GetTalentNodeBriefDescFromTable(character_id, node_id) or training_module.PlayerDetailData:GetTalentNodeDescFromTable(character_id, node_id)
    self:SetWidgetLuaBindingValue("CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text", node_desc)
    self:SetWidgetLuaBindingValue("UMG_CharTalent_SkillDesc_Text_SkillDesc_Text", node_desc)
  elseif 2 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", 1)
    self:UpdateSkillDetails()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_Preview:UpdateTab: Invalid tab index = %s !", tostring(self._current_tab_index))
  end
end

function c_UMG_CharacterTalent_Preview:UpdateSkillDetails()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local level, level_max = self._data_system:GetNodeSkillLevel(character_data, self._node_id)
  if nil == level then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  if nil == level_max then
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local skill_details_list_current = self._data_system:GetSkillDetails(character_data, self._node_id, level)
  if nil ~= skill_details_list_current then
    for index, skill_details_data in ipairs(skill_details_list_current) do
      local view_skill_details = self._view_skill_details_current[index]
      if nil == view_skill_details then
        view_skill_details = v_CharacterTalent_SkillDetails.New(self)
        self._view_skill_details_current[index] = view_skill_details
      end
      view_skill_details:SetDetailsData(skill_details_data)
    end
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(#skill_details_list_current)
  else
    self.WidgetBP.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
  end
  local skill_details_list_next = self._data_system:GetSkillDetails(character_data, self._node_id, math.min(level + 1, level_max))
  if nil ~= skill_details_list_next then
    for index, skill_details_data in ipairs(skill_details_list_next) do
      local view_skill_details = self._view_skill_details_next[index]
      if nil == view_skill_details then
        view_skill_details = v_CharacterTalent_SkillDetails.New(self, 2)
        self._view_skill_details_next[index] = view_skill_details
      end
      view_skill_details:SetDetailsData(skill_details_data)
    end
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(#skill_details_list_next)
  else
    self.WidgetBP.UniFallView_SkillDetails:BP_SetListItems(0)
  end
end

function c_UMG_CharacterTalent_Preview:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp, {
    inst_id = self._inst_id,
    node_id = self._node_id,
    tab_index = self._current_tab_index
  })
end

function c_UMG_CharacterTalent_Preview:OnSummaryCellClicked()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:SetBriefDescSetting(not training_module:GetBriefDescSetting())
end

function c_UMG_CharacterTalent_Preview:_OnBriefDescSettingChanged(setting_value)
  self:UpdateTab()
end

function c_UMG_CharacterTalent_Preview:_UnRegisterBriefDescSettingChanged()
  if self._brief_desc_setting_changed_bind_id == nil or nil == self._brief_desc_setting_module then
    return
  end
  self._brief_desc_setting_module:UnRegisterBriefDescSettingChangedDelegate(self._brief_desc_setting_changed_bind_id)
  self._brief_desc_setting_changed_bind_id = nil
  self._brief_desc_setting_module = nil
end

function c_UMG_CharacterTalent_Preview:BindEvent_CharTal_Info_Btn_LevelUp_ButtonClickedEvent()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  if not self._data_system:IsNodeCanLevelUp(character_data, self._node_id) or not self._data_system:IsNodeLevelUpCostEnough(character_data, self._node_id) then
    return
  end
  self._data_system:EnterLevelUpFlow(self._inst_id, self._node_id)
end

return c_UMG_CharacterTalent_Preview
