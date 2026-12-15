local v_CharacterTalent_SkillProfile = {}

function v_CharacterTalent_SkillProfile:OnConstruct(owner_controller, index)
  self._view_icon = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillIcon").New(owner_controller)
  self._owner = owner_controller
  self._index = index
end

function v_CharacterTalent_SkillProfile:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_SkillProfile:Attach: Parameter widget is nil !")
    return false
  end
  self._view_icon:Attach(widget.CharTal_SkillIcon, no_update)
  self._widget = widget
  if nil ~= widget.Btn_Click then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTalent_SkillProfile:Attach: Btn_Click not found in UMG_CharacterTalent_Skill_4")
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillProfile:Detach()
  if self._widget == nil then
    return false
  end
  self._view_icon:Detach()
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  return true
end

function v_CharacterTalent_SkillProfile:Update()
  self._view_icon:Update()
  if self._widget == nil then
    return
  end
  local training_module = self._owner:GetTrainingModule()
  if nil == training_module then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local node_id = self:GetNodeID()
  local data_system = self._owner:GetSubModuleSystem("Data")
  local level = nil ~= data_system and data_system:GetNodeSkillLevel(character_data, node_id) or nil
  if nil == level then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self._widget.Text_SkillName:SetText(training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_data.character_id, node_id))
  self._widget.Text_SkillLevel:SetText(string.format("Lv.%d", level or 0))
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateSelected(self._owner:GetCurrentSkillIndex())
end

function v_CharacterTalent_SkillProfile:GetNodeID()
  return self._view_icon:GetNodeID()
end

function v_CharacterTalent_SkillProfile:SetNodeID(node_id, no_update)
  if not self._view_icon:SetNodeID(node_id, no_update) then
    return false
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillProfile:UpdateSelected(index)
  if self._widget == nil then
    return
  end
  self._widget.Img_Selected:SetVisibility(index == self._index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function v_CharacterTalent_SkillProfile:_OnBtnClicked(delegate_id)
  self._owner:ChooseSkill(self._index)
end

return v_CharacterTalent_SkillProfile
