local c_UMG_CharacterTalent = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterTalent:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._view_skill_nodes = {}
  self._view_attr_dot_chains = {}
  local template_id = 1
  local template_node_layout = self.ParentSubModule.SubModuleConfig.NodeLayout[template_id]
  if nil ~= template_node_layout then
    local v_CharacterTalent_SkillNodeWithDetails = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillNodeWithDetails")
    local v_CharacterTalent_AttributeDotChain = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_AttributeDotChain")
    for chain_id, chain_node_layout in ipairs(template_node_layout) do
      local view_skill_node = v_CharacterTalent_SkillNodeWithDetails.New(self)
      view_skill_node:SetNodeID(chain_node_layout.SkillNode, true)
      self._view_skill_nodes[chain_id] = view_skill_node
      local view_attr_dot_chain = v_CharacterTalent_AttributeDotChain.New(self)
      view_attr_dot_chain:SetNodeIDList(chain_node_layout.AttributeNodes, true)
      self._view_attr_dot_chains[chain_id] = view_attr_dot_chain
    end
  else
    _SP.Logger.LogError("c_UMG_CharacterTalent:OnConstruct: Template node layout not found by template id = %s !", tostring(template_id))
  end
end

function c_UMG_CharacterTalent:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_Text", 1010900120)
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_R_Text", 1010900121)
  self._data_system = self:GetSubModuleSystem("Data")
end

function c_UMG_CharacterTalent:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self, true)
  end
end

function c_UMG_CharacterTalent:IsPreviewData()
  local training_module = self:GetTrainingModule()
  if not training_module then
    return false
  end
  local curCharacterData = training_module:GetCurrentCharacterData()
  if not curCharacterData then
    return false
  end
  return curCharacterData:IsPreviewData()
end

function c_UMG_CharacterTalent:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:RegisterContent(self)
  end
  self:SetWidgetLuaBindingLocalizedText("", 1010900028)
  for chain_id, view_skill_node in pairs(self._view_skill_nodes) do
    local skill_node_widget = self.WidgetBP["CharTal_Skill_" .. tostring(chain_id)]
    if nil ~= skill_node_widget then
      view_skill_node:Attach(skill_node_widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterTalent:OnShow: CharTal_Skill_%s not found in UMG_CharacterTalent !", tostring(chain_id))
    end
  end
  for chain_id, view_attr_dot_chain in pairs(self._view_attr_dot_chains) do
    local attr_dot_chain_widget = self.WidgetBP["CharTal_SimpleList_" .. tostring(chain_id)]
    if nil ~= attr_dot_chain_widget then
      view_attr_dot_chain:Attach(attr_dot_chain_widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterTalent:OnShow: CharTal_SimpleList_%s not found in UMG_CharacterTalent !", tostring(chain_id))
    end
  end
  self:UpdateHint()
  if self:IsPreviewData() then
    self.WidgetBP.Btn_Preview.Key_L:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
    self.WidgetBP.Btn_Preview:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:InitPreviewBtnState()
  else
    self.WidgetBP.Btn_Preview:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterTalent:OnHidden()
  for _, view_skill_node in pairs(self._view_skill_nodes) do
    view_skill_node:Detach()
  end
  for _, view_attr_dot_chain in pairs(self._view_attr_dot_chains) do
    view_attr_dot_chain:Detach()
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CharacterTalent:Common_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self)
  end
  c_UMG_CharacterTalent.Super.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_CharacterTalent:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill and training_func_before ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select then
    self:PlayAnimation("First_In")
  end
end

function c_UMG_CharacterTalent:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill then
    if training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp then
      self:StopAnimation("Switch_Out")
      self:PlayAnimation("Switch_In")
    end
    self:UpdateNodes()
    self:UpdateHint()
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp and training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill then
    self:PlayAnimation("Switch_Out")
  end
end

function c_UMG_CharacterTalent:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
  self:UpdateNodes()
  self:UpdateHint()
  self:PlayAnimation("First_In")
end

function c_UMG_CharacterTalent:UpdateNodes()
  for _, view_skill_node in pairs(self._view_skill_nodes) do
    view_skill_node:Update()
  end
  for _, view_attr_dot_chain in pairs(self._view_attr_dot_chains) do
    view_attr_dot_chain:Update()
  end
end

function c_UMG_CharacterTalent:ChooseNode(node_id)
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp, node_id)
end

function c_UMG_CharacterTalent:UpdateHint()
  for _, view_skill_node in pairs(self._view_skill_nodes) do
    view_skill_node:UpdateHint()
  end
end

function c_UMG_CharacterTalent:Switch_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and training_module:GetCurrentTrainingFunction() ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp then
    return
  end
  for _, view_skill_node in pairs(self._view_skill_nodes) do
    view_skill_node:HideHint()
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterTalent:BindEvent_Button_Gamepad_IntoUpgradeUI_OnClicked()
  local character_data = self:GetCurrentCharacterData()
  if self._data_system ~= nil and nil ~= character_data then
    self:ChooseNode(self._data_system:ChooseNodeToUnlock(character_data))
  end
end

function c_UMG_CharacterTalent:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.Btn_Preview.Key_L:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Btn_Preview.Key_L:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterTalent:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  local bIsPreviewMaxLevel = self.ParentSubModule:GetIsPreviewMaxLevel()
  self.ParentSubModule:SetIsPreviewMaxLevel(not bIsPreviewMaxLevel)
  if self.ParentSubModule:GetIsPreviewMaxLevel() then
    self.WidgetBP.Btn_Preview:PlayAnimation(self.WidgetBP.Btn_Preview.Switch)
  else
    self.WidgetBP.Btn_Preview:PlayAnimationReverse(self.WidgetBP.Btn_Preview.Switch)
  end
  self:UpdateNodes()
  self:UpdateHint()
end

function c_UMG_CharacterTalent:InitPreviewBtnState()
  if not self:IsPreviewData() then
    return
  end
  local bIsPreviewMaxLevel = self.ParentSubModule:GetIsPreviewMaxLevel()
  if bIsPreviewMaxLevel then
    self.WidgetBP.Btn_Preview:PlayAnimationTimeRange(self.WidgetBP.Btn_Preview.Switch, self.WidgetBP.Btn_Preview.Switch:GetEndTime() - 0.02, 1, 1, UE.EUMGSequencePlayMode.Forward)
  else
    self.WidgetBP.Btn_Preview:PlayAnimationTimeRange(self.WidgetBP.Btn_Preview.Switch, self.WidgetBP.Btn_Preview.Switch:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

return c_UMG_CharacterTalent
