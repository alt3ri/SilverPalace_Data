local v_CharacterTalent_SkillNode = {}

function v_CharacterTalent_SkillNode:OnConstruct(owner_controller)
  self._view_icon = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillIcon").New(owner_controller)
  self._view_hint = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingHint").New(owner_controller)
  self._owner = owner_controller
end

function v_CharacterTalent_SkillNode:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_SkillNode:Attach: Parameter widget is nil !")
    return false
  end
  self._view_icon:Attach(widget.CharTal_SkillIcon, no_update)
  self._view_hint:Attach(widget.CharTal_Hint, no_update)
  self._view_hint:Hide()
  self._widget = widget
  if nil ~= widget.Btn_Click then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTalent_SkillNode:Attach: Btn_Click not found in UMG_CharacterTalent_SkillItem")
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillNode:Detach()
  if self._widget == nil then
    return false
  end
  self._view_icon:Detach()
  self._view_hint:Detach()
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  return true
end

function v_CharacterTalent_SkillNode:Update()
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
  if nil == data_system then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local level, extra_level = data_system:GetNodeLevelDetails(character_data, node_id)
  if nil == level or nil == extra_level then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil ~= self._widget.Enhance then
    self._widget.Enhance:SetVisibility(extra_level > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    _SP.Logger.LogError("v_CharacterTalent_SkillNode:Update: Enhance not found in UMG_CharacterTalent_SkillItem !")
  end
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateSelected()
end

function v_CharacterTalent_SkillNode:GetWidget()
  return self._widget
end

function v_CharacterTalent_SkillNode:GetNodeID()
  return self._view_icon:GetNodeID()
end

function v_CharacterTalent_SkillNode:SetNodeID(node_id, no_update)
  if not self._view_icon:SetNodeID(node_id, no_update) then
    return false
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillNode:UpdateHint()
  local training_module = self._owner:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  if not character_data:IsServerData() then
    self._view_hint:Hide()
    return
  end
  local node_id = self:GetNodeID()
  local data_system = self._owner:GetSubModuleSystem("Data")
  if nil ~= data_system and data_system:IsNodeCanLevelUp(character_data, node_id) and data_system:IsNodeLevelUpCostEnough(character_data, node_id) then
    self._view_hint:Show()
  else
    self._view_hint:Hide()
  end
end

function v_CharacterTalent_SkillNode:HideHint()
  self._view_hint:Hide()
end

function v_CharacterTalent_SkillNode:UpdateSelected()
  if self._widget == nil then
    return
  end
  self._widget:MarkSelected(nil ~= self._owner.GetCurrentNodeID and self._owner:GetCurrentNodeID() == self:GetNodeID())
end

function v_CharacterTalent_SkillNode:PlayUnlockAnimation()
  return self._view_icon:PlayUnlockAnimation()
end

function v_CharacterTalent_SkillNode:PlayUpgradeAnimation()
  return self._view_icon:PlayUpgradeAnimation()
end

function v_CharacterTalent_SkillNode:_OnBtnClicked(delegate_id)
  self._owner:ChooseNode(self:GetNodeID())
end

return v_CharacterTalent_SkillNode
