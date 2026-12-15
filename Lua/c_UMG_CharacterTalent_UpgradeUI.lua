local v_CharacterTalent_TrainingChain = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingChain")
local v_CharacterTalent_TrainingMaterial = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingMaterial")
local v_CharacterTalent_SkillDetails = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillDetails")
local c_UMG_CharacterTalent_UpgradeUI = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent_UpgradeUI:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._view_training_chains = {}
  self._view_training_materials = {}
  self._view_skill_details = {}
  self._tab_click_delegate_id_list = {}
  self._current_node_id = -1
  self._current_tab_index = 1
  local template_id = 1
  local template_node_layout = self.ParentSubModule.SubModuleConfig.NodeLayout[template_id]
  if nil ~= template_node_layout then
    for chain_id, chain_node_layout in ipairs(template_node_layout) do
      local training_chain = v_CharacterTalent_TrainingChain.New(self, chain_id)
      training_chain:SetNodeInfo(chain_node_layout.SkillNode, chain_node_layout.AttributeNodes, true)
      self._view_training_chains[chain_id] = training_chain
    end
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:OnConstruct: Template node layout not found by template id = %s !", tostring(template_id))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Currency_Cell_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Currency_Cell_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Parts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_Btn_LevelUp_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CommonTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Content_CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharShow_IntroTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_CharShow_ConsumeProp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_Btn_LevelUp_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharTal_Content_CharTal_Info_Btn_LevelUp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Content_CharTal_Info_Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Currency_Cell_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_HorizontalBox_Compare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Content_CharTal_Info_Btn_LevelUp_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Content_CharTal_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Currency_Cell_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._data_system = self:GetSubModuleSystem("Data")
  self.LimitedTextController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.CharTal_Content.CharTal_Info.Btn_LimitedText)
  self._training_chain_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.WheelView_Skill.BP_OnEntryInitialized, self, self._OnTrainingChainInitialized)
  self._training_chain_init_finished_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CharTal_Content.WheelView_Skill.BP_OnListInitFinished, self, self._OnTrainingChainInitFinished)
  self._training_chain_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.WheelView_Skill.BP_OnEntryReleased, self, self._OnTrainingChainReleased)
  self._training_material_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryInitialized, self, self._OnTrainingMaterialInitialized)
  self._training_material_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryReleased, self, self._OnTrainingMaterialReleased)
  self._skill_details_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryInitialized, self, self._OnSkillDetailsInitialized)
  self._skill_details_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails.BP_OnEntryReleased, self, self._OnSkillDetailsReleased)
end

function c_UMG_CharacterTalent_UpgradeUI:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self._training_chain_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_chain_initialized_delegate_id)
    self._training_chain_initialized_delegate_id = nil
  end
  if nil ~= self._training_chain_init_finished_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_chain_init_finished_delegate_id)
    self._training_chain_init_finished_delegate_id = nil
  end
  if nil ~= self._training_chain_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_chain_released_delegate_id)
    self._training_chain_released_delegate_id = nil
  end
  if nil ~= self._training_material_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_material_initialized_delegate_id)
    self._training_material_initialized_delegate_id = nil
  end
  if nil ~= self._training_material_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._training_material_released_delegate_id)
    self._training_material_released_delegate_id = nil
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

function c_UMG_CharacterTalent_UpgradeUI:_ParseParams(params)
  local node_id, tab_index
  if type(params) == "number" then
    node_id = params
  elseif type(params) == "table" then
    if "number" == type(params.node_id) then
      node_id = params.node_id
    end
    if "number" == type(params.tab_index) then
      tab_index = params.tab_index
    end
  end
  if nil ~= tab_index then
    self:ChooseTab(tab_index)
  end
  if nil ~= node_id then
    self:ChooseNode(node_id)
  end
end

function c_UMG_CharacterTalent_UpgradeUI:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  if nil == params then
    return
  end
  if training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp and training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview then
    return
  end
  self:_ParseParams(params)
end

function c_UMG_CharacterTalent_UpgradeUI:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if nil == params then
    return
  end
  if training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp then
    return
  end
  self:_ParseParams(params)
  if training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview then
    self:PlayAnimation("Top_In")
    self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Switch_In)
  end
end

function c_UMG_CharacterTalent_UpgradeUI:OnShow()
  self.bPlayTabAnimation = false
  local template_id = 1
  local template_node_layout = self.ParentSubModule.SubModuleConfig.NodeLayout[template_id]
  if nil ~= template_node_layout then
    self.WidgetBP.CharTal_Content.WheelView_Skill:BP_SetListItems(_SP.CountOfTableValue(template_node_layout))
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:OnShow: Template node layout not found by template id = %s !", tostring(template_id))
  end
  self:InitFillList()
  self:UpdateTitle()
  local training_module = self:GetTrainingModule()
  if self._current_node_id < 0 then
    local character_data = self:GetCurrentCharacterData()
    if nil ~= self._data_system and nil ~= character_data then
      self:ChooseNode(self._data_system:ChooseNodeToUnlock(character_data))
    end
  else
    self:UpdateNode()
  end
  if nil ~= training_module then
    if training_module:GetCurrentTrainingFunction() == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview then
      self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Switch_In, 0, 1, 1)
    else
      self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Content_In)
    end
    self._brief_desc_setting_changed_bind_id = training_module:RegisterBriefDescSettingChangedDelegate(self, self._OnBriefDescSettingChanged)
  else
    self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Content_In)
  end
  self.WidgetBP.CharTal_Content.CharTal_Info.SPScrollBox:SetScrollOffset(0)
  self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_Btn_LevelUp_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Currency_Cell_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Content.CharTal_Info.CommonTab, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_IntroTitle, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharTal_Content.CharTal_Info.Btn_LevelUp, 1, false)
end

function c_UMG_CharacterTalent_UpgradeUI:OnHidden()
  self.WidgetBP.CharTal_Content.WheelView_Skill:ClearItems()
  self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item:ClearItems()
  self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails:ClearItems()
  if self._title_icon_handle ~= nil then
    self.IconLoader:ReleaseHandle(self._title_icon_handle)
    self._title_icon_handle = nil
  end
  self._current_node_id = -1
  self._current_tab_index = 1
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and nil ~= self._brief_desc_setting_changed_bind_id then
    training_module:UnRegisterBriefDescSettingChangedDelegate(self._brief_desc_setting_changed_bind_id)
    self._brief_desc_setting_changed_bind_id = nil
  end
  for _, delegate_id in pairs(self._tab_click_delegate_id_list) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate_id)
  end
  _SP.SPUtil.ResetTable(self._tab_click_delegate_id_list)
  self.CurrencyController = nil
end

function c_UMG_CharacterTalent_UpgradeUI:Common_In_OnAnimationEnd()
  c_UMG_CharacterTalent_UpgradeUI.Super.Super.Common_In_OnAnimationEnd(self)
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTrainingChainInitialized(delegate_id, index, widget)
  local chain_id = index + 1
  local view_training_chain = self._view_training_chains[chain_id]
  if nil ~= view_training_chain then
    view_training_chain:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnTrainingChainInitialized: Training chain not found by ID = %s", tostring(chain_id))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTrainingChainInitFinished()
  local view_training_chain = self:_FindNode(self._current_node_id)
  if nil ~= view_training_chain then
    self.WidgetBP.CharTal_Content.WheelView_Skill:SetAttachedItemByIndex(view_training_chain:GetIndex() - 1)
  end
  self:UpdateHint()
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTrainingChainReleased(delegate_id, index, widget)
  local chain_id = index + 1
  local view_training_chain = self._view_training_chains[chain_id]
  if nil ~= view_training_chain then
    view_training_chain:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnTrainingChainReleased: Training chain not found by ID = %s", tostring(chain_id))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTrainingMaterialInitialized(delegate_id, index, widget)
  index = index + 1
  local view_training_material = self._view_training_materials[index]
  if nil ~= view_training_material then
    view_training_material:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnTrainingMaterialInitialized: Training material not found by index = %s", tostring(index))
  end
  _SP.UIManager:SetNavigationContextId(widget, 1, false)
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTrainingMaterialReleased(delegate_id, index, widget)
  index = index + 1
  local view_training_material = self._view_training_materials[index]
  if nil ~= view_training_material then
    view_training_material:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnTrainingMaterialReleased: Training material not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnSkillDetailsInitialized(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details[index]
  if nil ~= view_skill_details then
    view_skill_details:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnSkillDetailsInitialized: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnSkillDetailsReleased(delegate_id, index, widget)
  index = index + 1
  local view_skill_details = self._view_skill_details[index]
  if nil ~= view_skill_details then
    view_skill_details:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnSkillDetailsReleased: Skill details not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTabInitialized(index, widget)
  local tab_cfg = self.ParentSubModule.SubModuleConfig.UpgradeUITab[index]
  if nil == tab_cfg then
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_OnTabInitialized: Tab config not found by index = %s", tostring(index))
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

function c_UMG_CharacterTalent_UpgradeUI:_OnTabClicked(delegate_id, index)
  self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.SwitchTab_In)
  self.bPlayTabAnimation = true
  self:ChooseTab(index)
  self.bPlayTabAnimation = false
end

function c_UMG_CharacterTalent_UpgradeUI:_OnBriefDescSettingChanged(setting_value)
  self:UpdateTab()
end

function c_UMG_CharacterTalent_UpgradeUI:InitFillList()
  local num = #self.ParentSubModule.SubModuleConfig.UpgradeUITab
  self.WidgetBP.CharTal_Content.CharTal_Info.CommonTab.List_Tab:SetItemsNum(num)
  for i = 1, num do
    local widget = self.WidgetBP.CharTal_Content.CharTal_Info.CommonTab.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:_OnTabInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateTitle()
  self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_CharShow_IntroTitle_Text_Introduction_Text", 1010900004)
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Currency_Cell.UMG_Common_TopInfo_Group)
  if self.CurrencyController then
    self.CurrencyController:SetFeatureKey(nil)
    self.CurrencyController:SetCurrencyInfoList({
      {
        ItemID = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
      }
    })
  else
    _SP.Logger.LogWarn("c_UMG_CharacterTalent_UpgradeUI:UpdateTitle: CurrencyController is nil")
  end
  local training_module = self:GetTrainingModule()
  if self.CurrencyController then
    self.CurrencyController:SetTag_SPNamedSlot_Custom2("Summary_Cell", 1010900106, nil ~= training_module and training_module:GetBriefDescSetting() == true, self, self.OnSummaryCellClicked)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_System_Text", nil ~= training_module and training_module:GetCurrentCharacterName() or "")
  local training_func_cfg = nil ~= training_module and training_module:GetTrainingFuncConfig(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp) or nil
  if nil == training_func_cfg then
    self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text", "")
    return
  end
  if nil ~= training_func_cfg.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterTalent_UpgradeUI:UpdateTitle: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
    self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text", "")
  end
end

function c_UMG_CharacterTalent_UpgradeUI:_OnTitleIconLoaded(icon_texture)
  self._title_icon_handle = nil
  if not self.bIsShow then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Img_Icon_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterTalent_UpgradeUI:_FindNode(node_id)
  local template_id = 1
  local template_node_layout = self.ParentSubModule.SubModuleConfig.NodeLayout[template_id]
  if nil == template_node_layout then
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:_FindNode: Template node layout not found by template id = %s !", tostring(template_id))
    return nil, -1
  end
  for chain_id, chain_node_layout in ipairs(template_node_layout) do
    local view_training_chain = self._view_training_chains[chain_id]
    if nil ~= view_training_chain then
      if chain_node_layout.SkillNode == node_id then
        return view_training_chain, #chain_node_layout.AttributeNodes + 1
      else
        for index, attr_node_id in ipairs(chain_node_layout.AttributeNodes) do
          if attr_node_id == node_id then
            return view_training_chain, index
          end
        end
      end
    end
  end
  return nil, -1
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateChains()
  for _, view_training_chain in pairs(self._view_training_chains) do
    view_training_chain:Update()
  end
end

function c_UMG_CharacterTalent_UpgradeUI:GetCurrentNodeID()
  return self._current_node_id
end

function c_UMG_CharacterTalent_UpgradeUI:ChooseNode(node_id, no_update)
  if self._current_node_id == node_id then
    return
  end
  self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Switch_In)
  self._current_node_id = node_id
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    local character_data = training_module:GetCurrentCharacterData()
    training_module:SetCurrentTrainingParams({
      inst_id = nil ~= character_data and character_data.inst_id or -1,
      node_id = self._current_node_id,
      tab_index = self._current_tab_index
    })
  end
  if self.bIsShow and not no_update then
    local view_training_chain, index = self:_FindNode(node_id)
    if nil ~= view_training_chain then
      self.WidgetBP.CharTal_Content.WheelView_Skill:ScrollItemIntoSafeZone(view_training_chain:GetWidget())
      self.WidgetBP.CharTal_Content.WheelView_Skill:BP_SetSelectedItem(view_training_chain:GetIndex() - 1)
      local node = view_training_chain:GetNode(index)
      if nil ~= node then
        _SP.UIManager:SetCurrentNavigationChild(view_training_chain:GetWidget(), node:GetWidget(), false)
      end
    end
    for _, view_training_chain in pairs(self._view_training_chains) do
      view_training_chain:UpdateSelected()
    end
    self:UpdateNode()
  end
  self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Switch_In)
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateNode()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local IsCanUseExchange = false
  local character_id = character_data.character_id
  local node_id = self._current_node_id
  local is_skill_node = training_module.PlayerDetailData:IsSkillTalentNodeFromTable(character_id, node_id)
  local base_level, extra_level = self._data_system:GetNodeLevelDetails(character_data, node_id)
  local level = is_skill_node and self._data_system:GetNodeSkillLevel(character_data, node_id) or base_level + extra_level
  local has_details = is_skill_node and self._data_system:IsSkillHasDetails(character_data, node_id)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Name_Text", training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_id, node_id))
  if is_skill_node then
    if nil ~= level and level > 0 then
      self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Level_Text", string.format("Lv.%d", level))
    else
      self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Level_Text", 1010900109)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Level_Text", nil ~= level and level > 0 and 1010900110 or 1010900109)
  end
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text", string.format("+%d", extra_level))
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility", extra_level > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharTal_BasicInfo_Text_Parts_Text", training_module.PlayerDetailData:GetTalentNodeTypeNameFromTable(character_id, node_id))
  local can_level_up = self._data_system:IsNodeCanLevelUp(character_data, node_id)
  local UnLockParams = {}
  local is_max_level = self._data_system:IsNodeMaxLevel(character_data, node_id)
  if not can_level_up then
    if is_max_level then
      if self.LimitedTextController then
        self.LimitedTextController:SetLimitedParams(1, 1010900033)
      end
    else
      local AccessPathParamList = {}
      if not self._data_system:IsNodeParentUnlock(character_data, node_id) then
        AccessPathParamList[#AccessPathParamList + 1] = {
          Title = 1010900035,
          UnlockConditionCallback = self.OnCheckParentNodeUnlockCondition
        }
      end
      if not self._data_system:IsNodeUnlockLevelEnough(character_data, node_id) then
        AccessPathParamList[#AccessPathParamList + 1] = {
          Title = 1010900034,
          TitleParams = {
            training_module.PlayerDetailData:GetTalentNodeUnlockLevelFromTable(character_id, node_id)
          },
          UnlockConditionCallback = self.OnCheckCharacterLevelUpCondition
        }
      end
      if not self._data_system:IsNodeUpgradeBreakLevelEnough(character_data, node_id) then
        AccessPathParamList[#AccessPathParamList + 1] = {
          Title = 1622010008,
          TitleParams = {
            training_module.PlayerDetailData:GetTalentNodeUpgradeBreakLevelLimit(character_data.inst_id, node_id)
          },
          UnlockConditionCallback = self.OnCheckCharacterLevelUpCondition
        }
      end
      if self.LimitedTextController then
        UnLockParams = {AccessPathParamList = AccessPathParamList}
        self.LimitedTextController:SetLimitedParams(0, nil, UnLockParams)
      end
    end
  end
  local is_material_enough = true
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
    self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item:BP_SetListItems(#cost_item_list)
  else
    self.WidgetBP.CharTal_Content.CharTal_Info.CharShow_ConsumeProp.UniFallView_Item:BP_SetListItems(0)
  end
  local cost_currency_text = ""
  self.IsCurrencyEnough = true
  if nil ~= cost_currency then
    if cost_currency.current_count < cost_currency.cost_count then
      is_material_enough = false
      self.IsCurrencyEnough = false
      cost_currency_text = string.format("<S_Red20>%d</>", cost_currency.cost_count)
    else
      cost_currency_text = tostring(cost_currency.cost_count)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1011900046, nil, cost_currency_text)
  local TextId = level > 0 and 1010900009 or 1010900031
  IsCanUseExchange = false
  if nil ~= cost_currency and cost_currency.current_count >= cost_currency.cost_count and self:IsCanUseExchangePopup() then
    TextId = 1010900180
    IsCanUseExchange = true
  end
  self:SetWidgetLuaBindingLocalizedText("CharTal_Content_CharTal_Info_Btn_LevelUp_Text_Info_Text", TextId)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_Btn_LevelUp_bDisable", not IsCanUseExchange and (not is_material_enough or not can_level_up))
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_Btn_LevelUp_Visibility", can_level_up and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_HorizontalBox_Compare_Visibility", is_skill_node and not is_max_level and level > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_Btn_LimitedText_Visibility", can_level_up and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CommonTab_Visibility", has_details and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharShow_IntroTitle_Visibility", is_max_level and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_CharShow_ConsumeProp_Visibility", is_max_level and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_Preview_Visibility", character_data:IsServerData() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local TargetVisibility = UE.ESlateVisibility.Collapsed
  if character_data:IsServerData() and is_skill_node and not is_max_level and level > 0 then
    TargetVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_HorizontalBox_Compare_Visibility", TargetVisibility)
  if not has_details and self._current_tab_index > 1 then
    self:ChooseTab(1)
  else
    self:UpdateTab()
  end
end

function c_UMG_CharacterTalent_UpgradeUI:OnCheckParentNodeUnlockCondition()
  return false
end

function c_UMG_CharacterTalent_UpgradeUI:OnCheckCharacterLevelUpCondition()
  return false
end

function c_UMG_CharacterTalent_UpgradeUI:ChooseTab(index, no_update)
  if self._current_tab_index == index then
    return
  end
  self._current_tab_index = index
  if self.bIsShow and not no_update then
    self:UpdateTab()
  end
  self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.SwitchTab_In)
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateTab()
  if self.WidgetBP.CharTal_Content.CharTal_Info.CommonTab:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
    for index, _ in ipairs(self.ParentSubModule.SubModuleConfig.UpgradeUITab) do
      local widget = self.WidgetBP.CharTal_Content.CharTal_Info.CommonTab.List_Tab:GetItemByIndex(index - 1)
      if nil ~= widget then
        local bSelect = self._current_tab_index == index
        widget:NativeSetPlayAnimation(self.bPlayTabAnimation)
        widget:NativeSetSelect(bSelect)
      end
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
  local node_id = self._current_node_id
  if 1 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text", training_module:GetBriefDescSetting() and training_module.PlayerDetailData:GetTalentNodeBriefDescFromTable(character_id, node_id) or training_module.PlayerDetailData:GetTalentNodeDescFromTable(character_id, node_id))
  elseif 2 == self._current_tab_index then
    self:SetWidgetLuaBindingValue("CharTal_Content_CharTal_Info_WidgetSwitcher_ActiveWidgetIndex", 1)
    self:UpdateSkillDetails()
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:UpdateTab: Invalid tab index = %s !", tostring(self._current_tab_index))
  end
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateSkillDetails()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  local skill_details_list = self._data_system:GetSkillDetails(character_data, self._current_node_id)
  if nil == skill_details_list then
    self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(0)
    return
  end
  for index, skill_details_data in ipairs(skill_details_list) do
    local view_skill_details = self._view_skill_details[index]
    if nil == view_skill_details then
      view_skill_details = v_CharacterTalent_SkillDetails.New(self)
      self._view_skill_details[index] = view_skill_details
    end
    view_skill_details:SetDetailsData(skill_details_data)
  end
  self.WidgetBP.CharTal_Content.CharTal_Info.UniFallView_SkillDetails:BP_SetListItems(#skill_details_list)
end

function c_UMG_CharacterTalent_UpgradeUI:UpdateHint()
  for _, view_training_chain in pairs(self._view_training_chains) do
    view_training_chain:UpdateHint()
  end
end

function c_UMG_CharacterTalent_UpgradeUI:PlayChainLinkUnlockAnimation(node_id)
  local template_id = 1
  local template_node_layout = self.ParentSubModule.SubModuleConfig.NodeLayout[template_id]
  if nil == template_node_layout then
    _SP.Logger.LogError("c_UMG_CharacterTalent_UpgradeUI:PlayChainLinkUnlockAnimation: Template node layout not found by template id = %s !", tostring(template_id))
    return false
  end
  for chain_id, chain_node_layout in ipairs(template_node_layout) do
    local view_training_chain = self._view_training_chains[chain_id]
    if nil ~= view_training_chain then
      if chain_node_layout.SkillNode == node_id then
        view_training_chain:PlayLinkUnlockAnimation(#chain_node_layout.AttributeNodes)
        return true
      else
        for index, attr_node_id in ipairs(chain_node_layout.AttributeNodes) do
          if attr_node_id == node_id then
            if index > 1 then
              view_training_chain:PlayLinkUnlockAnimation(index - 1)
              return true
            else
              return false
            end
          end
        end
      end
    end
  end
  return false
end

function c_UMG_CharacterTalent_UpgradeUI:PlayChainNodeUnlockAnimation(node_id)
  local view_training_chain, index = self:_FindNode(node_id)
  if nil ~= view_training_chain then
    view_training_chain:PlayNodeUnlockAnimation(index)
    return true
  end
  return false
end

function c_UMG_CharacterTalent_UpgradeUI:PlayUpgradeAnimationSequence(node_id)
  local view_training_chain, index = self:_FindNode(node_id)
  if nil ~= view_training_chain then
    view_training_chain:PlayNodeUpgradeAnimation(index)
    return true
  end
  return false
end

function c_UMG_CharacterTalent_UpgradeUI:BindEvent_UMG_Common_Currency_Cell_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute()
end

function c_UMG_CharacterTalent_UpgradeUI:OnSummaryCellClicked()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:SetBriefDescSetting(not training_module:GetBriefDescSetting())
end

function c_UMG_CharacterTalent_UpgradeUI:BindEvent_CharTal_Content_CharTal_Info_Btn_Compare_ButtonClickedEvent()
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillPreview, {
    inst_id = character_data.inst_id,
    node_id = self._current_node_id,
    tab_index = self._current_tab_index
  })
  self.WidgetBP.CharTal_Content.CharTal_Info:PlayAnimation(self.WidgetBP.CharTal_Content.CharTal_Info.Switch_In, 0, 1, 1)
  self:PlayAnimation("Top_Out")
end

function c_UMG_CharacterTalent_UpgradeUI:BindEvent_CharTal_Content_CharTal_Info_Btn_LevelUp_ButtonClickedEvent()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  if not self._data_system:IsNodeCanLevelUp(character_data, self._current_node_id) or not self._data_system:IsNodeLevelUpCostEnough(character_data, self._current_node_id) then
    if self.IsCurrencyEnough and self:IsCanUseExchangePopup() then
      self:ShowMultiItemExchangePopup()
    else
      training_module:ShowToastWidgetByID(1010900138)
    end
    return
  end
  self._data_system:EnterLevelUpFlow(character_data.inst_id, self._current_node_id)
end

function c_UMG_CharacterTalent_UpgradeUI:ShowMultiItemExchangePopup()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local is_show = training_module:TryShowMultiItemExchangePopup(self:GetExchangePopupData(), self, self.TalentUpgrade)
  if not is_show then
    training_module:ShowToastWidgetByID(1010900138)
  end
end

function c_UMG_CharacterTalent_UpgradeUI:IsCanUseExchangePopup()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return false
  end
  local requirements = self:GetExchangePopupData()
  if type(requirements) ~= "table" or 0 == #requirements then
    return false
  end
  return training_module:HasItemExchangeRecipe(requirements)
end

function c_UMG_CharacterTalent_UpgradeUI:GetExchangePopupData()
  local args = {}
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data or nil == self._current_node_id then
    return args
  end
  local cost_item_list = self._data_system:GetNodeLevelUpCost(character_data, self._current_node_id)
  if nil == cost_item_list then
    return args
  end
  for _, cost_item in ipairs(cost_item_list) do
    local item_id = tonumber(cost_item.id) or 0
    local cost_count = tonumber(cost_item.cost_count) or 0
    local current_count = tonumber(cost_item.current_count) or 0
    local missing_count = cost_count - current_count
    if item_id > 0 and missing_count > 0 then
      args[#args + 1] = {item_id = item_id, count = missing_count}
    end
  end
  return args
end

function c_UMG_CharacterTalent_UpgradeUI:TalentUpgrade(result)
  if 0 ~= result then
    _SP.Logger.LogWarn("c_UMG_CharacterTalent_UpgradeUI:TalentUpgrade: Exchange failed")
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  self._data_system:EnterLevelUpFlow(character_data.inst_id, self._current_node_id)
end

return c_UMG_CharacterTalent_UpgradeUI
